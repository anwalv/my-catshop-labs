FROM python:3.12-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-slim
WORKDIR /app
RUN groupadd -g 10001 appgroup && \
    useradd -u 10001 -g appgroup -s /usr/sbin/nologin appuser
COPY --from=builder /install /usr/local
COPY app.py .
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
ARG GIT_SHA=unknown
ENV GIT_SHA=${GIT_SHA}
USER appuser
EXPOSE 8080
CMD ["python", "app.py"]
