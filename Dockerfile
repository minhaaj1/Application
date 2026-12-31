
FROM python:3.12-slim AS base

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PORT=5000

WORKDIR /app

RUN addgroup --system app && adduser --system --ingroup app app

COPY requirements.txt .

# Install application dependencies first
RUN python -m pip install --no-cache-dir --upgrade pip && \
    python -m pip install --no-cache-dir -r requirements.txt

# Upgrade setuptools after installing dependencies
RUN python -m pip install --no-cache-dir --upgrade --force-reinstall "setuptools>=78.1.1"

# Verify setuptools version
RUN python -m pip show setuptools

COPY app.py .
COPY templates/ templates/
COPY static/ static/


FROM base AS test

COPY requirements-dev.txt .

RUN python -m pip install --no-cache-dir -r requirements-dev.txt

COPY tests/ tests/

RUN python -m pytest -q


FROM python:3.12-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PORT=5000

WORKDIR /app

RUN addgroup --system app && adduser --system --ingroup app app

COPY --from=base /usr/local/lib/python3.12/site-packages /usr/local/lib/python3.12/site-packages
COPY --from=base /usr/local/bin /usr/local/bin

COPY app.py .
COPY templates/ templates/
COPY static/ static/

# Verify the runtime package version
RUN python -m pip show setuptools

USER app

EXPOSE 5000

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "1", "--access-logfile", "-", "app:app"]
