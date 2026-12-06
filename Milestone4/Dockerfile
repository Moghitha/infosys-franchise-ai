# FranchiseOps Docker image - CPU-compatible base (Apple Silicon friendly)
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    APP_KIND=Franchise \
    AI_MODE=off \
    APP_DATA_DIR=/data \
    HF_HOME=/models \
    TRANSFORMERS_CACHE=/models

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt /app/requirements.txt
RUN python -m pip install --upgrade pip \
    && python -m pip install -r /app/requirements.txt

COPY app/ /app/
COPY entrypoint.sh /app/entrypoint.sh

RUN useradd --create-home --uid 10001 appuser \
    && mkdir -p /data /models \
    && chmod +x /app/entrypoint.sh \
    && chown -R appuser:appuser /app /data /models

EXPOSE 8000

USER appuser

ENTRYPOINT ["/app/entrypoint.sh"]
CMD ["uvicorn", "server:app", "--host", "0.0.0.0", "--port", "8000"]
