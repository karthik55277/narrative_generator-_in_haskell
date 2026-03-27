"""
anomaly_model.py — Isolation Forest anomaly detector
Trained on synthetic normal system behavior data.
"""
import numpy as np
from sklearn.ensemble import IsolationForest
import joblib, os

MODEL_PATH = "model.pkl"

def generate_training_data(n=2000):
    """Synthetic normal behavior: cpu 20-65, mem 40-75, logins 0-5, net 10-200"""
    rng = np.random.default_rng(42)
    cpu     = rng.uniform(20, 65, n)
    memory  = rng.uniform(40, 75, n)
    logins  = rng.integers(0, 6, n).astype(float)
    network = rng.uniform(10, 200, n)
    return np.column_stack([cpu, memory, logins, network])

def train():
    X = generate_training_data()
    model = IsolationForest(n_estimators=100, contamination=0.05, random_state=42)
    model.fit(X)
    joblib.dump(model, MODEL_PATH)
    print(f"[Model] Trained on {len(X)} samples → saved to {MODEL_PATH}")
    return model

def load_or_train():
    if os.path.exists(MODEL_PATH):
        return joblib.load(MODEL_PATH)
    return train()

def predict(model, cpu: float, memory: float, logins: int, network: float) -> dict:
    X = np.array([[cpu, memory, logins, network]])
    score  = model.decision_function(X)[0]   # higher = more normal
    label  = model.predict(X)[0]             # -1 = anomaly, 1 = normal
    return {
        "is_anomaly": bool(label == -1),
        "anomaly_score": round(float(-score), 4),  # invert: higher = more anomalous
    }

if __name__ == "__main__":
    train()
