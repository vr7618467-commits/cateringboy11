FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .
RUN mkdir -p /var/data/storage

ENV APP_ENV=production
ENV COOKIE_SECURE=true
ENV DATABASE_PATH=/var/data/catering_boy.db
ENV STORAGE_DIR=/var/data/storage

EXPOSE 8000

CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "8000"]
