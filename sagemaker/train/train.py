"""
SageMaker training script (scikit-learn container).
Reads CSV from /opt/ml/input/data/train/ and saves model to /opt/ml/model/
"""
import argparse
import os
import glob
import joblib
import pandas as pd
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import train_test_split

TARGET_COLUMN = "sensor_value"
FEATURE_COLUMNS = ["sensor_id", "temperature", "humidity"]


def model_fn(model_dir):
    return joblib.load(os.path.join(model_dir, "model.joblib"))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model-dir", type=str, default=os.environ.get("SM_MODEL_DIR", "/opt/ml/model"))
    parser.add_argument("--train", type=str, default=os.environ.get("SM_CHANNEL_TRAIN", "/opt/ml/input/data/train"))
    args, _ = parser.parse_known_args()

    train_path = args.train
    files = sorted(
        f
        for f in glob.glob(os.path.join(train_path, "**", "*.csv"), recursive=True)
        if os.path.isfile(f)
    )
    if not files:
        raise FileNotFoundError(f"No CSV in {train_path}")
    frames = []
    for f in files:
        try:
            frames.append(pd.read_csv(f, engine="python", on_bad_lines="skip"))
        except TypeError:
            frames.append(pd.read_csv(f, engine="python", error_bad_lines=False, warn_bad_lines=False))
    df = pd.concat(frames, ignore_index=True)

    features = [c for c in FEATURE_COLUMNS if c in df.columns]
    if TARGET_COLUMN not in df.columns:
        raise ValueError(f"Missing target column {TARGET_COLUMN}")

    X = pd.get_dummies(df[features], columns=["sensor_id"] if "sensor_id" in features else [])
    y = df[TARGET_COLUMN]
    X_train, _, y_train, _ = train_test_split(X, y, test_size=0.2, random_state=42)

    model = RandomForestRegressor(n_estimators=50, random_state=42)
    model.fit(X_train, y_train)

    os.makedirs(args.model_dir, exist_ok=True)
    joblib.dump(model, os.path.join(args.model_dir, "model.joblib"))


if __name__ == "__main__":
    main()
