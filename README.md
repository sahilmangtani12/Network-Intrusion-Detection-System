# 🛡️ NIDS – Network Intrusion Detection System with an AI Advisory Layer

A full-stack intrusion detection platform. Machine-learning models score network flows from **CIC-IDS2017**, every alert is explained against normal traffic, a **local LLM (Ollama)** drafts a structured security advisory, and a human analyst **edits, approves or rejects** it. Every prompt, model output and decision is stored in an audit trail.

> 🔗 **Live Demo:** _coming soon_ &nbsp;|&nbsp; 💻 **Stack:** Python · FastAPI · TensorFlow · scikit-learn · React · Ollama · SQLite

---

## ✨ Features

- **Three detectors, one switch** – Logistic Regression, Random Forest and a neural network (64-32), all served from one API
- **Explainable alerts** – each flagged flow shows the 5 features furthest from the benign baseline (z-scores)
- **AI-drafted advisories** – a local `qwen2.5:3b` model (via Ollama) writes a JSON incident brief from the detector's facts only
- **Guard-railed LLM output** – JSON-schema validation, one automatic retry, MITRE ATT&CK technique IDs restricted to an allow-list, and an **offline playbook fallback** if the model is unavailable
- **Human in the loop** – analysts edit, approve or reject drafts; nothing is blocked automatically
- **Full audit trail** – SQLite stores each prompt, raw model output, final brief and decision
- **Knowledge base search** – MITRE ATT&CK and NIST SP 800-61r3 indexed for reference (TF-IDF)
- **Six-page React dashboard** – Analyze, Alerts, Models, Knowledge, Audit, System (light and dark themes)

## 🖼️ Screenshots

> Add your screenshots to a `docs/screenshots/` folder and update the paths below.

| Analyze | Alerts |
|---|---|
| ![Analyze](docs/screenshots/analyze.png) | ![Alerts](docs/screenshots/alerts.png) |

| AI Advisory Draft | Audit Trail |
|---|---|
| ![Draft](docs/screenshots/draft.png) | ![Audit](docs/screenshots/audit.png) |

## 🏗️ How It Works

```
CSV upload (CICFlowMeter format)
        │
        ▼
 Clean + scale (12 features)
        │
        ▼
 LR / Random Forest / DNN  ──►  flagged flows
        │
        ▼
 Top-5 z-score explanation vs benign baseline
        │
        ▼
 Advisory generator:  Ollama (qwen2.5:3b) ─► Gemini (optional) ─► offline playbook
        │                 └─ schema-validated · retried once · ATT&CK allow-list
        ▼
 Analyst edits / approves / rejects  ──►  SQLite audit trail
```

## 🧰 Tech Stack

| Layer | Technology |
|---|---|
| ML | scikit-learn, TensorFlow/Keras, NumPy, pandas |
| Backend | FastAPI, Uvicorn, Pydantic, SQLite |
| LLM | Ollama (`qwen2.5:3b`), optional Google Gemini |
| Frontend | React 18, Vite, Tailwind CSS, Recharts |
| Testing | pytest (unit, API and regression tests) |

## 📊 Results

Held-out test split, mean ± std over 3 seeds. The threshold is chosen on the **validation** split (maximise F1 subject to benign false-positive rate ≤ 1 %), and the test set is used once.

| Model | Precision | Recall | F1 | ROC-AUC | FPR |
|---|---|---|---|---|---|
| Logistic Regression | 0.9400 | 0.7401 | 0.8282 | 0.9485 | 1.03 % |
| Random Forest | 0.9938 | 0.9849 | 0.9894 | 0.9998 | 0.13 % |
| Neural Network (64-32) | 0.9841 | 0.9798 | 0.9819 | 0.9995 | 0.34 % |

**Data cleaning:** 2,830,743 raw flows → **1,830,365** after removing exact duplicates and duplicates in the 12-feature space, with de-duplication done *before* splitting to avoid leakage.

### ⚠️ Honest limitations

- **Unseen attack families:** when trained on Mon–Wed and tested on Thu–Fri, F1 drops to LR 0.748, RF 0.289 and DNN 0.613. The scores above measure recognition of *known* attack types, not zero-day detection.
- **Binary detector:** it flags attack vs benign. Naming the attack family is a *hypothesis* from the LLM or the analyst, not a classifier output.
- **Uncalibrated scores:** the confidence bands are margins above the threshold, not probabilities.

## 🚀 Getting Started

### Prerequisites

- Python **3.12** (TensorFlow 2.18 does not support 3.13)
- Node.js 18+
- [Ollama](https://ollama.com) _(optional – the offline playbook works without it)_

### Run locally

```bash
git clone https://github.com/sahilmangtani12/Network-Intrusion-Detection-System.git
cd Network-Intrusion-Detection-System

python -m venv .venv
# Windows (cmd):   .venv\Scripts\activate
# Mac / Linux:     source .venv/bin/activate

pip install -r requirements.txt

ollama pull qwen2.5:3b      # optional, ~2 GB
python run.py               # opens http://127.0.0.1:8000
```

The first run builds the React UI automatically. Trained models, the knowledge-base index and two held-out demo CSVs are included, so no dataset download is needed.

### Commands

| Command | What it does |
|---|---|
| `python run.py` | Serve API + dashboard on port 8000 |
| `python run.py dev` | Backend with reload + Vite dev server on port 5173 |
| `python run.py test` | Run the test suite (LLM forced offline) |
| `python run.py reproduce` | Retrain and regenerate every table and figure from the raw CSVs |

### Try it

1. Open the **Analyze** page and run the sample `demo_mixed_2k.csv`
2. Go to **Alerts**, open a record and click **Write draft**
3. Edit the draft, then **Approve** or **Reject**
4. Check the **Audit** page to see the stored prompt, output and decision

## 📁 Project Structure

```
src/
  data/       cleaning, seeded split, demo samples
  detect/     features, models, training
  explain/    z-score explanations
  kb/         ATT&CK + NIST ingestion and TF-IDF index
  advisory/   prompts, schema, LLM providers, playbooks
  eval/       metrics, retrieval eval, figures
backend/app/  FastAPI app, detector service, SQLite audit store
frontend/     React + Vite dashboard
artifacts/    trained model bundle, metrics, tables, figures
tests/        unit, API and regression tests
```

## 🔌 API Overview

| Endpoint | Purpose |
|---|---|
| `POST /api/detect` | Upload a CSV and score it |
| `GET /api/analyses/{id}/detections` | Paged, filterable alerts |
| `GET /api/analyses/{id}/records/{n}` | One flow with its explanation |
| `POST /api/analyses/{id}/records/{n}/brief` | Stream an AI advisory (NDJSON) |
| `POST /api/decisions` | Save an analyst approve / reject |
| `GET /api/audit` | Audit trail |
| `GET /api/kb/search` | Search the knowledge base |
| `GET /api/health` | System and LLM status |

Interactive docs are available at `/docs` while the server is running.

## ⚙️ Configuration

Copy `backend/.env.example` to `backend/.env` (done automatically on first run):

| Variable | Default | Description |
|---|---|---|
| `LLM_PROVIDERS` | `ollama` | Provider chain; add `gemini` for the cloud option |
| `OLLAMA_MODEL` | `qwen2.5:3b` | Local model name |
| `LLM_TIMEOUT_S` | `60` | Raise this on machines without a GPU |
| `GEMINI_API_KEY` | – | Only needed if `gemini` is enabled |
| `MAX_UPLOAD_MB` | `300` | Upload size limit |

Never commit `.env`.

## 🔭 Roadmap

- [ ] Multi-class model to name attack families directly
- [ ] Benign-only autoencoder for zero-day detection
- [ ] SHAP-based explanations
- [ ] Retrieval-augmented advisories using the ATT&CK/NIST knowledge base
- [ ] Docker image and hosted demo

## 👤 Author

**Sahil Mangtani** – Computer Engineering student, Thadomal Shahani Engineering College, Mumbai

[GitHub](https://github.com/sahilmangtani12) · sahilmangtani70@gmail.com

## 📚 Acknowledgements

- [CIC-IDS2017](https://www.unb.ca/cic/datasets/ids-2017.html) dataset, Canadian Institute for Cybersecurity
- [MITRE ATT&CK](https://attack.mitre.org/) and NIST SP 800-61r3
