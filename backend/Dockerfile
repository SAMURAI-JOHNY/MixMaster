FROM python:3.12-slim-bookworm AS app

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

ENV PYTHONUNBUFFERED=1

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --retries=3 \
    CMD curl -f http://127.0.0.1:8000/health || exit 1

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]


# Образ для однократного прогона автотестов (сервис tests в docker-compose.yaml).
FROM app AS tests

COPY requirements-dev.txt .
RUN pip install --no-cache-dir -r requirements-dev.txt

ENV DATABASE_URL=sqlite:////tmp/mixmaster_pytest.db
ENV JWT_SECRET_KEY=test-jwt-secret-key-min-32-characters!!
ENV STORAGE_PROVIDER=local
ENV CORS_ORIGINS=http://test
ENV PUBLIC_SITE_URL=http://test.example
ENV PYTHONPATH=/app

RUN chmod +x /app/run_tests.sh

# Итог pytest и код завершения передаются наружу (0 = успех).
CMD ["./run_tests.sh"]
