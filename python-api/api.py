"""
api.py — Flask API for Behavioral Narrative Generator
Endpoints:
  POST /analyze  — ML anomaly prediction (called by Haskell)
  GET  /alerts   — Latest alerts for frontend polling
  GET  /health   — Health check
"""
from flask import Flask, request, jsonify
from flask_cors import CORS
from datetime import datetime, timezone
from collections import deque
import uuid, threading

from anomaly_model import load_or_train, predict

app = Flask(__name__)
CORS(app)  # Allow frontend on any origin

model = load_or_train()
alert_store = deque(maxlen=50)   # Keep last 50 alerts in memory
store_lock  = threading.Lock()

def severity_from_score(score: float, is_anomaly: bool) -> str:
    if not is_anomaly:
        return "low"
    if score >= 0.15:
        return "critical"
    if score >= 0.10:
        return "high"
    if score >= 0.05:
        return "medium"
    return "low"

def build_message(data: dict, is_anomaly: bool, severity: str) -> str:
    if not is_anomaly:
        return (f"System nominal. CPU: {data['cpu']:.1f}%, "
                f"Memory: {data['memory']:.1f}%, Logins: {data['logins']}.")
    parts = []
    if data["cpu"]     > 85:  parts.append(f"CPU at {data['cpu']:.1f}%")
    if data["memory"]  > 88:  parts.append(f"Memory at {data['memory']:.1f}%")
    if data["logins"]  > 10:  parts.append(f"{data['logins']} login attempts")
    if data["network"] > 380: parts.append(f"Network {data['network']:.1f} MB/s")
    context = ", ".join(parts) if parts else "multiple metrics elevated"
    actions = {"critical": "Isolate system immediately.",
               "high":     "Immediate investigation required.",
               "medium":   "Investigate within 30 minutes.",
               "low":      "Monitor closely."}
    return f"[{severity.upper()}] Anomaly detected. Elevated: {context}. {actions[severity]}"

@app.post("/analyze")
def analyze():
    data = request.get_json(force=True)
    required = {"cpu", "memory", "logins", "network"}
    if not required.issubset(data):
        return jsonify({"error": f"Missing fields: {required - data.keys()}"}), 400

    result   = predict(model, data["cpu"], data["memory"], data["logins"], data["network"])
    severity = severity_from_score(result["anomaly_score"], result["is_anomaly"])
    message  = build_message(data, result["is_anomaly"], severity)

    alert = {
        "id":           str(uuid.uuid4())[:8],
        "time":         datetime.now(timezone.utc).isoformat(),
        "is_anomaly":   result["is_anomaly"],
        "anomaly_score": result["anomaly_score"],
        "severity":     severity,
        "message":      message,
        "metrics": {
            "cpu":     data["cpu"],
            "memory":  data["memory"],
            "logins":  data["logins"],
            "network": data["network"],
        },
    }
    with store_lock:
        alert_store.appendleft(alert)

    return jsonify(alert), 200

@app.get("/alerts")
def get_alerts():
    """Frontend polls this endpoint every few seconds."""
    with store_lock:
        return jsonify(list(alert_store)), 200

@app.get("/health")
def health():
    return jsonify({"status": "ok", "model": "IsolationForest"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
