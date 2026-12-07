"""Feature engineering from the MindUp notebook (Step 3), as a sklearn transformer
so it is fitted on training data only and travels inside the saved pipeline."""
import numpy as np
import pandas as pd
from sklearn.base import BaseEstimator, TransformerMixin
from sklearn.preprocessing import MinMaxScaler

RAW_FEATURES = [
    "Sleep_Hours", "Sleep_Quality_Score", "Daytime_Sleepiness",
    "Stroop_Task_Reaction_Time", "N_Back_Accuracy", "Emotion_Regulation_Score",
    "PVT_Reaction_Time", "Age", "Gender", "BMI", "Caffeine_Intake",
    "Physical_Activity_Level",
]
SLEEP_COLS = ["Sleep_Quality_Score", "Daytime_Sleepiness"]
COGNITIVE_COLS = ["Stroop_Task_Reaction_Time", "N_Back_Accuracy",
                  "Emotion_Regulation_Score", "PVT_Reaction_Time"]
ENGINEERED = ["Sleep_Health_Index", "Cognitive_Performance_Index",
              "Physical_Activity_Score"]


class FeatureEngineer(BaseEstimator, TransformerMixin):
    def fit(self, X, y=None):
        self.sleep_scaler_ = MinMaxScaler().fit(X[SLEEP_COLS])
        self.cognitive_scaler_ = MinMaxScaler().fit(X[COGNITIVE_COLS])
        self.activity_scaler_ = MinMaxScaler().fit(X[["Physical_Activity_Level"]])
        return self

    def transform(self, X):
        out = X.copy()
        s = self.sleep_scaler_.transform(X[SLEEP_COLS])
        c = self.cognitive_scaler_.transform(X[COGNITIVE_COLS])
        a = self.activity_scaler_.transform(X[["Physical_Activity_Level"]])
        out["Sleep_Health_Index"] = (
            s[:, 0] + (1 - s[:, 1]) + (1 - np.abs(X["Sleep_Hours"].values - 8) / 8)
        ) / 3
        out["Cognitive_Performance_Index"] = (
            (1 - c[:, 0]) + c[:, 1] + c[:, 2] + (1 - c[:, 3])
        ) / 4
        out["Physical_Activity_Score"] = a[:, 0]
        return out
