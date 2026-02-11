FROM python:3.13-slim

WORKDIR /app
COPY example_simulation /app

COPY wheelhouse/*.whl /app/

RUN pip install --no-cache-dir *.whl
