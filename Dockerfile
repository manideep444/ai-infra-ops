FROM python:3.15-alpine@sha256:13776e2caf0d34b5e76aedb7cec8682d4912b694e2cfda15ec7391124c1d211b AS base
RUN apk upgrade --no-cache

FROM base AS builder
WORKDIR /build
ENV UV_PROJECT_ENVIRONMENT=/opt/venv
RUN pip install --no-cache-dir uv==0.13.10
COPY pyproject.toml uv.lock README.md ./
COPY src ./src
RUN uv sync --frozen --no-dev --no-editable --python /usr/local/bin/python

FROM base
RUN python -m pip uninstall --yes pip \
    && rm -r /usr/local/lib/python3.15/ensurepip \
    && addgroup -S -g 10001 airp && adduser -S -D -H -u 10001 -G airp airp
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH" PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
COPY policies ./policies
COPY demo ./demo
COPY LICENSE ./LICENSE
USER 10001:10001
ENTRYPOINT ["python", "-m", "airp.cli"]