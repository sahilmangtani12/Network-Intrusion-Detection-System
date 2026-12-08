# ---- Stage 1: build the React dashboard ----
FROM node:22-slim AS ui
WORKDIR /ui
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY frontend/ ./
RUN npm run build

# ---- Stage 2: Python API + built UI (no TensorFlow: the DNN is served with numpy) ----
FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
WORKDIR /app

COPY requirements-serve.txt .
RUN pip install --no-cache-dir -r requirements-serve.txt

COPY src ./src
COPY backend ./backend
COPY artifacts ./artifacts
COPY data/samples ./data/samples
COPY --from=ui /ui/dist ./frontend/dist

# Hosted defaults: cloud LLM (Ollama is not available), small uploads. Override in the host's settings.
ENV LLM_PROVIDERS=gemini \
    MAX_UPLOAD_MB=25 \
    CORS_ORIGINS=*

RUN useradd -m app && mkdir -p backend/data && chown -R app /app
USER app

EXPOSE 10000
# Render/Railway provide $PORT; 10000 is the fallback for local `docker run`.
CMD ["sh", "-c", "uvicorn backend.app.main:app --host 0.0.0.0 --port ${PORT:-10000}"]
