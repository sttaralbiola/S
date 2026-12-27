# Build the patched Luau command-line tools once during the image build.
FROM python:3.12-slim AS luau-builder

ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /build

RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential cmake git ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY build_luau.py /build/build_luau.py
RUN LUAU_BUILD_JOBS=2 python build_luau.py --portable

# Runtime image: no compiler or git required after the Luau tools are built.
FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY . /app
COPY --from=luau-builder /build/bin/luau /app/bin/luau
COPY --from=luau-builder /build/bin/luau-ast /app/bin/luau-ast

RUN python -m py_compile bot.py build_luau.py \
    && rm -rf __pycache__ \
    && chmod 755 /app/bin/luau /app/bin/luau-ast \
    && groupadd --system app \
    && useradd --system --uid 10001 --gid app --home-dir /app --no-create-home --shell /usr/sbin/nologin app \
    && chown -R app:app /app

USER app
CMD ["python", "-u", "bot.py"]
