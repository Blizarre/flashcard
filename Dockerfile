FROM dhi.io/python:3.13-dev AS builder

COPY --from=dhi.io/uv:0 /usr/local/bin/uv /usr/local/bin/uvx /usr/local/bin/

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never

WORKDIR /app

COPY .python-version uv.lock pyproject.toml ./
RUN uv sync --locked --no-dev --no-install-project

COPY main.py ./
COPY static/ ./static/
COPY data/ ./data/

FROM dhi.io/python:3.13

WORKDIR /app

COPY --from=builder --chown=65532:65532 /app /app

ENV PATH="/app/.venv/bin:$PATH"

EXPOSE 8000
CMD ["uvicorn", "--host", "0.0.0.0", "main:app"]
