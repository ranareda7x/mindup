"""TokenRouter LLM layer (OpenAI-compatible). API key comes from the environment."""
import json
import os
import re
from typing import Any, Literal, Optional

from openai import AsyncOpenAI
from pydantic import BaseModel, Field, ValidationError

BASE_URL = os.getenv("TOKENROUTER_BASE_URL", "https://api.tokenrouter.com/v1")
MODEL_NAME = os.getenv("TOKENROUTER_MODEL", "deepseek/deepseek-v4.1-flash-1017-free")


class LLMUnavailable(Exception):
    pass


_client: Optional[AsyncOpenAI] = None


def get_client() -> AsyncOpenAI:
    global _client
    if _client is None:
        key = os.getenv("sk-6RAz9EOhelCmshfbfDbx6A5NQnxPKr0wqCX9wbwSt0LP6TR4")
        if not key:
            raise LLMUnavailable("TOKENROUTER_API_KEY is not set on the server.")
        _client = AsyncOpenAI(api_key=key, base_url=BASE_URL)
    return _client


# ---------- Output schema ----------
class Indicator(BaseModel):
    key: Literal["attention", "working_memory", "reaction_time", "game_performance"]
    label: str = ""
    score: Optional[float] = Field(default=None, ge=0, le=100)
    performance_label: str = ""
    description: str = ""


class Recommendation(BaseModel):
    title: str
    description: str
    category: str = ""
    priority: str = ""
    icon: str = ""
    action: str = ""


class GameSuggestion(BaseModel):
    game: Literal["stroop", "n_back", "pvt", "emotion_regulation"]
    reason: str
    frequency: str = ""


class PlanItem(BaseModel):
    time_block: str
    activity: str
    duration_minutes: Optional[int] = None
    purpose: str = ""


class LLMAnalysis(BaseModel):
    stress_interpretation: str
    cognitive_analysis: str = ""
    cognitive_indicators: list[Indicator] = []
    strengths: list[str] = []
    weaknesses: list[str] = []
    recommendations: list[Recommendation] = []
    recommended_games: list[GameSuggestion] = []
    daily_plan: list[PlanItem] = []


GLOSSARY = """Data units (model/dataset scales):
- Sleep_Hours: hours/night. Sleep_Quality_Score 0-20. Daytime_Sleepiness 0-24 (higher = sleepier).
- Stroop_Task_Reaction_Time: SECONDS (dataset range 1.6-4.5). N_Back_Accuracy: percent 0-100.
- Emotion_Regulation_Score: 10-67 (higher = better regulation). PVT_Reaction_Time: ms (dataset range ~200-495).
- Caffeine_Intake: cups/day 0-5. Physical_Activity_Level 0-10. BMI, Age as usual.
In-app game results (game_results) are raw measurements from the user's own play: Stroop (accuracy, reaction ms),
N-Back (accuracy, level), PVT (reaction ms, errors, misses), Emotion Regulation activity (score/max)."""

ANALYSIS_SYSTEM = f"""You are MindUp's wellness analyst. You receive the output of an ML stress classifier
(Low/Medium/High with probabilities and confidence), the user's assessment, and cognitive game results when present.
Ground every statement in the supplied numbers; never invent measurements. If a game was not played, do not
comment on it and omit its indicator. Mention uncertainty when confidence is below 0.6 or probabilities are close.
This is an experimental wellness tool, NOT a diagnosis; do not diagnose or give medical treatment advice.
{GLOSSARY}

Return ONLY one JSON object (no markdown) with exactly these keys:
stress_interpretation (string, 2-4 sentences, plain language),
cognitive_analysis (string, 2-4 sentences; "" if no games played),
cognitive_indicators (array, only for games played: key one of attention[Stroop]|working_memory[N-Back]|reaction_time[PVT]|game_performance[Emotion activity]; label; score 0-100; performance_label e.g. Strong/Average/Needs work; description 1 sentence),
strengths (array of 2-4 short strings), weaknesses (array of 2-4 short strings),
recommendations (array of 4-6 objects: title, description, category[sleep|focus|stress|activity|training|break], priority[High|Medium|Low], icon, action),
recommended_games (array of 1-3 objects: game one of stroop|n_back|pvt|emotion_regulation, reason, frequency),
daily_plan (array of 4-6 objects: time_block like "Morning", activity, duration_minutes int, purpose) aimed at improving focus."""

CHAT_SYSTEM = f"""You are MindUp AI, a supportive assistant inside a cognitive training and stress assessment app.
Use the user's assessment context below to answer; refer to their actual numbers when relevant. Be warm, concise
(under ~150 words unless asked for more), practical. You are not a doctor: no diagnoses; for persistent distress,
severe symptoms or thoughts of self-harm, encourage contacting a professional or local emergency services.
If asked about something not in the context, say so rather than guessing. Stay on topic (stress, sleep, focus,
cognitive games, wellbeing).
{GLOSSARY}"""


def _extract_json(text: str) -> dict[str, Any]:
    text = re.sub(r"^```(?:json)?\s*|\s*```$", "", text.strip(), flags=re.I)
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        start, end = text.find("{"), text.rfind("}")
        if start == -1 or end <= start:
            raise
        return json.loads(text[start:end + 1])


async def _complete(messages: list[dict], temperature: float, max_tokens: int) -> str:
    resp = await get_client().chat.completions.create(
        model=MODEL_NAME, messages=messages,
        temperature=temperature, max_tokens=max_tokens,
    )
    content = resp.choices[0].message.content if resp.choices else None
    if not content or not content.strip():
        raise ValueError("Empty LLM response")
    return content


async def generate_analysis(payload: dict) -> LLMAnalysis:
    messages = [
        {"role": "system", "content": ANALYSIS_SYSTEM},
        {"role": "user", "content": json.dumps(payload, ensure_ascii=False, default=str)},
    ]
    last_err: Exception | None = None
    for _ in range(2):  # one retry on malformed JSON
        raw = await _complete(messages, temperature=0.4, max_tokens=2500)
        try:
            return LLMAnalysis.model_validate(_extract_json(raw))
        except (json.JSONDecodeError, ValidationError) as e:
            last_err = e
            messages += [
                {"role": "assistant", "content": raw},
                {"role": "user", "content": "Invalid. Return ONLY the JSON object matching the schema."},
            ]
    raise ValueError(f"LLM returned malformed analysis: {last_err}")


async def chat(message: str, history: list[dict], context: dict) -> str:
    ctx = json.dumps(context, ensure_ascii=False, default=str)[:12000]
    messages = [{"role": "system", "content": CHAT_SYSTEM + "\n\nUSER CONTEXT (JSON):\n" + ctx}]
    for m in history[-20:]:
        if m.get("role") in ("user", "assistant") and str(m.get("content", "")).strip():
            messages.append({"role": m["role"], "content": str(m["content"])[:2000]})
    messages.append({"role": "user", "content": message})
    return (await _complete(messages, temperature=0.6, max_tokens=700)).strip()
