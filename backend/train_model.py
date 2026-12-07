"""Rebuilds the notebook's tuned SVM (C=10, gamma=0.01, rbf, balanced) on the
SAME 15 engineered features used for evaluation/tuning, and saves it."""
import joblib
import pandas as pd
from sklearn.metrics import accuracy_score, f1_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

from features import RAW_FEATURES, FeatureEngineer

URL = ("https://raw.githubusercontent.com/aditi-138/Sleep_Analysis/main/"
       "sleep_deprivation_dataset_detailed.csv")


def main(out="mindup_stress_model.pkl"):
    df = pd.read_csv(URL).drop(columns=["Participant_ID"], errors="ignore")
    df["Gender"] = df["Gender"].map({"Female": 0, "Male": 1})
    X, y = df[RAW_FEATURES], df["Stress_Level"]
    y_cls = pd.qcut(y, q=3, labels=["Low", "Medium", "High"], duplicates="drop").astype(str)
    Xtr, Xte, ytr, yte = train_test_split(
        X, y_cls, test_size=0.2, random_state=42, stratify=y_cls)
    model = Pipeline([
        ("features", FeatureEngineer()),
        ("scaler", StandardScaler()),
        ("svm", SVC(C=10, gamma=0.01, kernel="rbf", probability=True,
                    class_weight="balanced", random_state=42)),
    ])
    model.fit(Xtr, ytr)
    pred = model.predict(Xte)
    print("Test accuracy:", round(accuracy_score(yte, pred), 4),
          "F1 macro:", round(f1_score(yte, pred, average="macro"), 4))
    joblib.dump(model, out)
    print("Saved", out)


if __name__ == "__main__":
    main()
