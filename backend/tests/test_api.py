import json, sys
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import AsyncMock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from fastapi.testclient import TestClient  # noqa: E402

import llm  # noqa: E402
import main  # noqa: E402

c = TestClient(main.app)
FEATS = dict(Sleep_Hours=5.2, Sleep_Quality_Score=6, Daytime_Sleepiness=15, Stroop_Task_Reaction_Time=3.1,
             N_Back_Accuracy=70, Emotion_Regulation_Score=30, PVT_Reaction_Time=350, Age=25,
             Gender="Female", BMI=24, Caffeine_Intake=3, Physical_Activity_Level=4)
ANALYSIS = {"stress_interpretation": "x", "cognitive_analysis": "y",
            "cognitive_indicators": [{"key": "attention", "label": "Attention", "score": 70,
                                      "performance_label": "Average", "description": "d"}],
            "strengths": ["a"], "weaknesses": ["b"],
            "recommendations": [{"title": "t", "description": "d", "category": "sleep", "priority": "High"}],
            "recommended_games": [{"game": "stroop", "reason": "r"}],
            "daily_plan": [{"time_block": "Morning", "activity": "walk", "duration_minutes": 10}]}


def fake_client(contents):
    it = iter(contents)
    create = AsyncMock(side_effect=lambda **kw: SimpleNamespace(
        choices=[SimpleNamespace(message=SimpleNamespace(content=next(it)))]))
    return SimpleNamespace(chat=SimpleNamespace(completions=SimpleNamespace(create=create))), create


def test_predict():
    r = c.post("/predict", json={"features": FEATS})
    assert r.status_code == 200, r.text
    d = r.json()
    assert d["stress_category"] in ("Low", "Medium", "High")
    assert abs(sum(d["probabilities"].values()) - 1) < 1e-3
    assert 0 <= d["stress_level"] <= 100 and "Sleep_Health_Index" in d["indices"]


def test_predict_validation():
    assert c.post("/predict", json={"features": {**FEATS, "Gender": "Other"}}).status_code == 422


def test_analysis_with_retry_and_fenced_json(monkeypatch):
    cl, create = fake_client(["not json", "```json\n" + json.dumps(ANALYSIS) + "\n```"])
    monkeypatch.setattr(llm, "_client", cl)
    r = c.post("/generate-analysis", json={"features": FEATS, "game_results": {"stroop": {"accuracy_percent": 80}}})
    assert r.status_code == 200, r.text
    d = r.json()
    assert d["explanation"] == "x" and d["stress_category"] and d["daily_plan"][0]["time_block"] == "Morning"
    assert create.await_count == 2
    sent = json.loads(create.await_args.kwargs["messages"][1]["content"])
    assert sent["ml_prediction"]["probabilities"] and sent["game_results"]["stroop"]
    assert create.await_args.kwargs["model"] == llm.MODEL_NAME


def test_chat_uses_context(monkeypatch):
    cl, create = fake_client(["Hello!"])
    monkeypatch.setattr(llm, "_client", cl)
    r = c.post("/chat", json={"message": "why?", "history": [{"role": "user", "content": "hi"}],
                              "context": {"stress_analysis": {"stress_category": "High"}}})
    assert r.json() == {"reply": "Hello!"}
    msgs = create.await_args.kwargs["messages"]
    assert "High" in msgs[0]["content"] and msgs[-1]["content"] == "why?"


def test_missing_key_returns_503(monkeypatch):
    monkeypatch.setattr(llm, "_client", None)
    monkeypatch.delenv("TOKENROUTER_API_KEY", raising=False)
    assert c.post("/chat", json={"message": "hi"}).status_code == 503


def test_flutter_shaped_payload(monkeypatch):
    """Body exactly as AnalysisService builds it (nulls in game_results, extra questionnaire keys)."""
    cl, create = fake_client([json.dumps(ANALYSIS)])
    monkeypatch.setattr(llm, "_client", cl)
    body = {"features": {**FEATS, "Age": 25, "Physical_Activity_Level": 7.0, "Stroop_Task_Reaction_Time": 0.82},
            "questionnaire": {**FEATS},
            "game_results": {"stroop": None, "n_back": {"accuracy_percent": 80.0}, "pvt": None,
                             "emotion_regulation_activity": None}}
    pred = c.post("/predict", json=body).json()
    r = c.post("/generate-analysis", json={**body, "prediction": pred})
    assert r.status_code == 200, r.text
    sent = json.loads(create.await_args.kwargs["messages"][1]["content"])
    assert list(sent["game_results"]) == ["n_back"]
