FROM python:3.12-alpine
WORKDIR /app
COPY main.py .
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION
EXPOSE 8080
CMD ["python", "main.py"]
