FROM python:3.12-slim AS base
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PORT=5000
WORKDIR /app
RUN addgroup --system app && adduser --system --ingroup app app
COPY requirements.txt .
RUN python -m pip install --no-cache-dir --upgrade pip && python -m pip install --no-cache-dir --force-reinstall "setuptools>=78.1.1" && python -m pip install --no-cache-dir -r requirements.txt
RUN find / -xdev \( -name 'setuptools-*.whl' -o -name 'setuptools-[0-6]*.dist-info' -o -name 'setuptools-[0-6]*.egg-info' -o -name 'setuptools-7[0-7]*.dist-info' -o -name 'setuptools-7[0-7]*.egg-info' \) -exec rm -rf {} + 2>/dev/null || true
COPY app.py .
COPY templates/ templates/
COPY static/ static/

FROM base AS test
COPY requirements-dev.txt .
RUN pip install --no-cache-dir -r requirements-dev.txt
COPY tests/ tests/
RUN python -m pytest -q

FROM base AS runtime
USER app
EXPOSE 5000
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "1", "--access-logfile", "-", "app:app"]
