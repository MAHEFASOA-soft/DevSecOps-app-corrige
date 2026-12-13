FROM localhost:5000/devsecops/python-base:1

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1
WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir --timeout 100 --retries 10 -r requirements.txt

ARG PLATFORM_CACHE_DATE=none
RUN echo "Mise à jour système du $PLATFORM_CACHE_DATE" \
    && apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends libzstd1 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY app.py .
RUN useradd --system --uid 10001 --no-create-home appuser
USER 10001
# SECRET_KEY recommandée, à fournir à l'exécution (-e SECRET_KEY=...), jamais dans l'image
EXPOSE 5000
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health', timeout=2)"
CMD ["gunicorn", "--workers", "2", "--threads", "4", "--preload", "--bind", "0.0.0.0:5000", "app:app"]
