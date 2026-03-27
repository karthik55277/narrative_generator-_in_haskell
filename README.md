# Behavioral Narrative Generator
## AI-Assisted Explainable Security Alert System

A full-stack, real-time security monitoring system combining **Haskell** (functional backend), **Python + Isolation Forest** (ML), and a **live web dashboard**.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        SYSTEM ARCHITECTURE                       │
│                                                                   │
│  ┌──────────────────┐    JSON POST     ┌──────────────────────┐  │
│  │  Haskell Backend │ ──────────────► │  Python Flask API    │  │
│  │                  │                 │                      │  │
│  │  • Simulator.hs  │ ◄────────────── │  • Isolation Forest  │  │
│  │  • SSLModel.hs   │  anomaly result │  • /analyze endpoint │  │
│  │  • Anomaly.hs    │                 │  • /alerts endpoint  │  │
│  │  • NLG.hs        │                 └──────────┬───────────┘  │
│  │  • APIClient.hs  │                            │              │
│  └──────────────────┘                            │ GET /alerts  │
│                                                   │ (polling)    │
│                                          ┌────────▼───────────┐  │
│                                          │  Web Dashboard     │  │
│                                          │                    │  │
│                                          │  • Metric Cards    │  │
│                                          │  • Live Alert Feed │  │
│                                          │  • Stats Summary   │  │
│                                          └────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Flow

```
1. Simulator.hs        → generates SystemSnapshot (cpu, mem, logins, network)
2. SSLModel.hs         → normalizes snapshot into FeatureVector
                         computes Euclidean distance from normal baseline
3. Anomaly.hs          → combines rule-based thresholds + SSL score
4. APIClient.hs        → POSTs JSON to Flask /analyze
5. anomaly_model.py    → Isolation Forest predicts anomaly
6. api.py              → merges ML result, builds alert, stores in deque
7. app.js              → polls /alerts every 3s, renders to dashboard
8. NLG.hs / api.py     → generates human-readable narrative message
```

---

## Component Roles

| Component | Language | Role |
|-----------|----------|------|
| `Simulator.hs` | Haskell | Generates synthetic system telemetry |
| `SSLModel.hs` | Haskell | SSL-inspired feature extraction & scoring |
| `Anomaly.hs` | Haskell | Rule-based detection + score thresholding |
| `NLG.hs` | Haskell | Template-based natural language generation |
| `APIClient.hs` | Haskell | HTTP client to Flask API |
| `anomaly_model.py` | Python | Isolation Forest ML model |
| `api.py` | Python/Flask | REST API, alert store, CORS |
| `simulator.py` | Python | Standalone demo simulator |
| `index.html/style.css/app.js` | Web | Live dashboard UI |

---

## How SSL Concept Is Simulated

Self-Supervised Learning (SSL) in this system is simulated as follows:

1. **Representation**: Each snapshot is encoded into a 4D normalized feature vector — analogous to how SSL encoders project inputs into a latent space.
2. **Baseline**: A "normal" prototype vector is defined (like a learned cluster center in contrastive SSL).
3. **Anomaly Score**: Euclidean distance from the baseline measures deviation — mimicking how SSL detects out-of-distribution samples by their distance from learned representations.
4. **No Labels Needed**: The system detects anomalies without labeled training data, which is the core SSL principle.

---

## How NLG Improves Explainability

Instead of showing raw numbers or binary flags, the NLG module:
- Identifies **which specific metrics** triggered the alert
- Assigns a **severity level** with human-readable label
- Provides a **recommended action** (monitor / investigate / escalate)
- Produces a **complete sentence** readable by non-technical stakeholders

Example: `"[HIGH] Anomaly detected via rule-based. Score: 71%. Elevated: CPU at 91%, 18 login attempts. Immediate investigation required."`

---

## Project Structure

```
narattive/
├── haskell-core/
│   ├── behavioral-narrative.cabal
│   └── src/
│       ├── Types.hs        # Domain types
│       ├── SSLModel.hs     # Feature extraction
│       ├── Anomaly.hs      # Detection logic
│       ├── NLG.hs          # Alert narration
│       ├── Simulator.hs    # Data simulation
│       ├── Utils.hs        # JSON + utilities
│       ├── APIClient.hs    # HTTP client
│       └── Main.hs         # Entry point
├── python-api/
│   ├── anomaly_model.py    # Isolation Forest
│   ├── api.py              # Flask REST API
│   ├── simulator.py        # Python demo simulator
│   └── requirements.txt
├── frontend/
│   ├── index.html
│   ├── style.css
│   └── app.js
├── SAMPLE_OUTPUT.md
└── README.md
```

---

## Deployment Guide

### Step 1 — Python Flask API

```bash
cd python-api
pip install -r requirements.txt
python anomaly_model.py   # train model once
python api.py             # starts on http://localhost:5000
```

### Step 2 — Data Simulator (choose one)

**Option A — Python Simulator (no Haskell needed):**
```bash
cd python-api
python simulator.py
```

**Option B — Haskell Backend:**
```bash
cd haskell-core
cabal update
cabal build
cabal run behavioral-narrative
```
> Requires GHC 9.x and Cabal 3.x. Install via [GHCup](https://www.haskell.org/ghcup/).

### Step 3 — Frontend Dashboard

Open `frontend/index.html` directly in a browser, **or** serve it:

```bash
cd frontend
npx serve .          # Node.js
# OR
python -m http.server 8080   # Python
```

Then visit: `http://localhost:8080`

> The dashboard polls `http://localhost:5000/alerts` every 3 seconds.

---

## Cloud Deployment

| Component | Platform | Notes |
|-----------|----------|-------|
| Flask API | **Render** (free tier) | `render.yaml` with `python api.py` |
| Frontend | **GitHub Pages** / **Vercel** | Static HTML/CSS/JS |
| Haskell | **Render** (Docker) | Use `haskell:9.4` base image |

Update `API_BASE` in `app.js` to your Render URL before deploying frontend.

---

## Resume Bullet Points

- Architected a **full-stack real-time security monitoring system** in Haskell + Python + JavaScript, integrating ML anomaly detection with explainable NLG alerts
- Implemented **SSL-inspired anomaly scoring** in Haskell using normalized feature vectors and Euclidean distance from learned behavioral baselines
- Trained an **Isolation Forest model** (scikit-learn) on 2,000 synthetic samples achieving unsupervised anomaly detection without labeled data
- Built a **Flask REST API** with CORS support, in-memory alert store, and dual endpoints consumed by both Haskell backend and JavaScript frontend
- Designed a **live web dashboard** with real-time polling, severity-coded alert feed, animated metric bars, and responsive dark-theme UI
- Applied **template-based NLG** to convert raw anomaly scores into actionable human-readable security narratives for non-technical stakeholders

---

## How to Explain in Viva

> "I built a three-tier security system. The Haskell core simulates system telemetry, extracts SSL-style feature vectors, and applies rule-based detection. It sends data to a Python Flask API where an Isolation Forest model provides a second opinion. The combined result is stored and served to a JavaScript dashboard that polls every 3 seconds. The NLG module converts raw scores into plain-English alerts — making the system explainable, not just accurate."

---

## Interview Questions & Answers

**Q: Why Haskell for the backend?**
A: Haskell's strong type system and pure functions make the detection pipeline provably correct — each transformation from snapshot → feature vector → anomaly event is type-safe and side-effect-free. It also demonstrates polyglot architecture skills.

**Q: What is SSL and how did you simulate it?**
A: Self-Supervised Learning learns representations without labels. I simulated it by normalizing each metric into a unit feature space and measuring Euclidean distance from a "normal" prototype — the same principle SSL uses to detect out-of-distribution samples via representation distance.

**Q: Why Isolation Forest over other models?**
A: Isolation Forest is ideal for anomaly detection because it doesn't require labeled data, works well on high-dimensional data, and is computationally efficient. It isolates anomalies by randomly partitioning the feature space — anomalies require fewer splits to isolate.

**Q: How does the system handle the Flask API being down?**
A: The Haskell `APIClient.hs` wraps the HTTP call in `try` and returns `Nothing` on failure. The main loop falls back to rule-based detection only — graceful degradation without crashing.

**Q: How would you scale this to production?**
A: Replace polling with WebSockets for push-based updates, use a time-series database (InfluxDB/TimescaleDB) instead of an in-memory deque, deploy the ML model behind a proper model server (TorchServe/BentoML), and add authentication to the API.

**Q: What does NLG add over just showing numbers?**
A: Numbers require domain expertise to interpret. NLG bridges the gap for SOC analysts and managers — "Isolate system immediately" is actionable; "score: 0.89" is not. It also makes the system auditable and explainable under AI governance requirements.

---

## Future Improvements

1. **Deep Learning**: Replace Isolation Forest with an LSTM Autoencoder for temporal anomaly detection across sequences of snapshots
2. **WebSockets**: Replace polling with Socket.IO for true push-based real-time updates (sub-second latency)
3. **React Dashboard**: Migrate frontend to React + Recharts for interactive time-series graphs and drill-down views
4. **Cloud Deployment**: Deploy on AWS (ECS for Flask, S3+CloudFront for frontend, RDS for alert history)
5. **Real Data**: Integrate with actual system metrics via `psutil` (Python) or `/proc` filesystem
6. **Alert Correlation**: Group related alerts into incidents using clustering (DBSCAN)
7. **Authentication**: Add JWT-based auth to the Flask API for multi-user SOC environments
8. **Explainability**: Add SHAP values to show which features contributed most to each anomaly score
