"""SageMaker inference handler for RandomForest model saved as model.joblib"""
import json
import joblib
import os
import pandas as pd


def model_fn(model_dir):
    return joblib.load(os.path.join(model_dir, "model.joblib"))


def _prepare_features(df, model):
    # Mirror training preprocessing: one-hot encode sensor_id and align columns.
    if "sensor_id" in df.columns:
        df = pd.get_dummies(df, columns=["sensor_id"])

    if hasattr(model, "feature_names_in_"):
        expected = list(model.feature_names_in_)
        df = df.reindex(columns=expected, fill_value=0.0)

    return df


def predict_fn(input_data, model):
    prepared = _prepare_features(input_data, model)
    return model.predict(prepared)


def input_fn(request_body, content_type="application/json"):
    if content_type == "application/json":
        payload = json.loads(request_body)
        return pd.DataFrame([payload])
    raise ValueError(f"Unsupported content type: {content_type}")


def output_fn(prediction, accept="application/json"):
    if accept == "application/json":
        return json.dumps({"predictions": prediction.tolist()}), accept
    raise ValueError(f"Unsupported accept: {accept}")
