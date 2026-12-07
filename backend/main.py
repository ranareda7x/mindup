"""MindUp FastAPI backend: /predict, /generate-analysis, /chat."""
import logging
import os
from pathlib import Path
from typing import Any, Literal, Optional

import joblib
import numpy as np
import pandas as pd
from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

load_dotenv()
import llm  # noqa: E402  (after load_dotenv so env vars are visible)
from features import ENGINEERED, RAW_FEATURES  # noqa: E402  (needed to unpickle)

log = logging.getLogger("mindup")
MODEL_PATH = Path(os.getenv("MINDUP_MODEL_PATH", Path(__file__).parent / "mindup_stress_model.pkl"))
model = joblib.load(MODEL_PATH)

app = FastAPI(title="MindUp API", version="2.0.0")
app.add_middleware(CORSMiddleware, allow_origins=os.getenv("CORS_ORIGINS", "*").split(","),
                   allow_methods=["*"], allow_headers=["*"])


class Features(BaseModel):
    Sleep_Hours: float = Field(ge=0, le=24)
    Sleep_Quality_Score: float = Field(ge=0, le=20)
    Daytime_Sleepiness: float = Field(ge=0, le=24)
    Stroop_Task_Reaction_Time: float = Field(ge=0)  # seconds, as in the dataset
    N_Back_Accuracy: float = Field(ge=0, le=100)
    Emotion_Regulation_Score: float = Field(ge=0)
    PVT_Reaction_Time: float = Field(ge=0)  # milliseconds
    Age: int = Field(ge=1, le=120)
    Gender: Literal["Female", "Male"]
    BMI: float = Field(gt=0)
    Caffeine_Intake: float = Field(ge=0)
    Physical_Activity_Level: float = Field(ge=0, le=10)


class PredictRequest(BaseModel):
    features: Features
    questionnaire: dict[str, Any] = {}
    game_results: dict[str, Any] = {}


class Prediction(BaseModel):
    stress_level: float            # 0-100 index derived from class probabilities
    stress_category: str           # Low | Medium | High (model class)
    confidence: float
    probabilities: dict[str, float]
    scale_min: float = 0
    scale_max: float = 100
    indices: dict[str, float] = {}


class AnalysisRequest(PredictRequest):
    prediction: Optional[Prediction] = None


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=2000)
    history: list[dict[str, Any]] = []
    context: dict[str, Any] = {}


def run_model(f: Features) -> Prediction:
    row = f.model_dump()
    row["Gender"] = {"Female": 0, "Male": 1}[row["Gender"]]  # same encoding as training
    df = pd.DataFrame([row])[RAW_FEATURES]
    probs = model.predict_proba(df)[0]
    p = {str(c): float(v) for c, v in zip(model.classes_, probs)}
    category = str(model.classes_[int(np.argmax(probs))])
    index = 100 * (0.5 * p.get("Medium", 0) + 1.0 * p.get("High", 0))
    eng = model.named_steps["features"].transform(df)[ENGINEERED].iloc[0]
    return Prediction(
        stress_level=round(index, 1), stress_category=category,
        confidence=round(max(p.values()), 4),
        probabilities={k: round(v, 4) for k, v in p.items()},
        indices={k: round(float(v), 4) for k, v in eng.items()},
    )


@app.get("/")
def home():
    return {"project": "MindUp", "status": "running", "llm_configured": bool(os.getenv("TOKENROUTER_API_KEY"))}


@app.post("/predict", response_model=Prediction)
def predict(req: PredictRequest):
    try:
        return run_model(req.features)
    except Exception as e:  # pragma: no cover
        log.exception("prediction failed")
        raise HTTPException(500, f"Prediction failed: {e}")


@app.post("/generate-analysis")
async def generate_analysis(req: AnalysisRequest):
    pred = req.prediction or run_model(req.features)  # always recomputed from features if absent
    payload = {
        "ml_prediction": pred.model_dump(),
        "assessment": req.features.model_dump(),
        "questionnaire": req.questionnaire,
        "game_results": {k: v for k, v in req.game_results.items() if v},
    }
    try:
        out = await llm.generate_analysis(payload)
    except llm.LLMUnavailable as e:
        raise HTTPException(503, str(e))
    except Exception as e:
        log.exception("LLM analysis failed")
        raise HTTPException(502, "The AI analysis service failed. Please try again.")
    return {**pred.model_dump(), "explanation": out.stress_interpretation, **out.model_dump()}


@app.post("/chat")
async def chat(req: ChatRequest):
    try:
        reply = await llm.chat(req.message, req.history, req.context)
    except llm.LLMUnavailable as e:
        raise HTTPException(503, str(e))
    except Exception:
        log.exception("LLM chat failed")
        raise HTTPException(502, "The AI chat service failed. Please try again.")
    return {"reply": reply}
