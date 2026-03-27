# Sample Outputs — Behavioral Narrative Generator

## 1. Normal System State
```json
{
  "id": "a3f1b2c4",
  "time": "2025-01-15T14:23:01Z",
  "is_anomaly": false,
  "anomaly_score": 0.0182,
  "severity": "low",
  "message": "System nominal. CPU: 38.4%, Memory: 55.2%, Logins: 2.",
  "metrics": {
    "cpu": 38.4,
    "memory": 55.2,
    "logins": 2,
    "network": 87.3
  }
}
```

## 2. High CPU + Login Spike (Rule-Based Trigger)
```json
{
  "id": "d9e2f3a1",
  "time": "2025-01-15T14:23:07Z",
  "is_anomaly": true,
  "anomaly_score": 0.1423,
  "severity": "high",
  "message": "[HIGH] Anomaly detected. Elevated: CPU at 91.2%, 18 login attempts. Immediate investigation required.",
  "metrics": {
    "cpu": 91.2,
    "memory": 72.1,
    "logins": 18,
    "network": 145.6
  }
}
```

## 3. Critical — All Metrics Spiked
```json
{
  "id": "b7c4d5e6",
  "time": "2025-01-15T14:23:13Z",
  "is_anomaly": true,
  "anomaly_score": 0.2891,
  "severity": "critical",
  "message": "[CRITICAL] Anomaly detected. Elevated: CPU at 97.8%, Memory at 95.3%, 35 login attempts, Network 462.0 MB/s. Isolate system immediately.",
  "metrics": {
    "cpu": 97.8,
    "memory": 95.3,
    "logins": 35,
    "network": 462.0
  }
}
```

## 4. ML-Only Detection (Subtle Anomaly)
```json
{
  "id": "c1d2e3f4",
  "time": "2025-01-15T14:23:19Z",
  "is_anomaly": true,
  "anomaly_score": 0.0612,
  "severity": "medium",
  "message": "[MEDIUM] Anomaly detected. Elevated: multiple metrics elevated. Investigate within 30 minutes.",
  "metrics": {
    "cpu": 78.1,
    "memory": 82.4,
    "logins": 7,
    "network": 310.5
  }
}
```

## 5. Haskell Console Output (stdout)
```
=== Behavioral Narrative Generator — Starting ===
{
  "id": "ALT-142301",
  "time": "2025-01-15T14:23:01Z",
  "message": "System nominal. CPU: 38%, Memory: 55%, Logins: 2.",
  "severity": "low",
  "is_anomaly": false,
  "metrics": {
    "cpu": 38.40,
    "memory": 55.20,
    "logins": 2,
    "network": 87.30
  }
}
{
  "id": "ALT-142307",
  "time": "2025-01-15T14:23:07Z",
  "message": "[High] Anomaly detected via rule-based. Score: 71%. Elevated: CPU at 91%, 18 login attempts. Immediate investigation required.",
  "severity": "high",
  "is_anomaly": true,
  ...
}
```

## 6. Python Simulator Console Output
```
=== Python Simulator → Flask API ===
[14:23:01] ✅ [LOW     ] System nominal. CPU: 38.4%, Memory: 55.2%, Logins: 2.
[14:23:04] ✅ [LOW     ] System nominal. CPU: 44.1%, Memory: 61.8%, Logins: 1.
[14:23:07] 🚨 [HIGH    ] [HIGH] Anomaly detected. Elevated: CPU at 91.2%, 18 login attempts.
[14:23:10] ✅ [LOW     ] System nominal. CPU: 29.7%, Memory: 48.3%, Logins: 0.
[14:23:13] 🚨 [CRITICAL] [CRITICAL] Anomaly detected. Elevated: CPU at 97.8%, Memory at 95.3%...
```
