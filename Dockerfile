FROM python:3.10-bookworm
COPY --from=ghcr.io/astral-sh/uv:0.11.3 /uv /uvx /bin/

LABEL maintainer="dev@togglecorp.com"
LABEL org.opencontainers.image.source="https://github.com/idmc-labs/gidd-server"

ENV PYTHONUNBUFFERED=1

ENV UV_COMPILE_BYTECODE=1
ENV UV_LINK_MODE=copy
ENV UV_PROJECT_ENVIRONMENT="/usr/local/"
ENV UV_CACHE_DIR="/root/.cache/uv"

WORKDIR /code

# NOTE: git, gcc and libpq-dev (psycopg2) already ship in the python:*-bookworm base
# image, so only the translation toolchain has to be installed here.
RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    apt-get update -y \
    && apt-get install -y --no-install-recommends \
        # Required by ./manage.py compilemessages
        gettext \
    && uv lock --locked --offline \
    && uv sync --frozen --no-install-project --all-groups \
    # Clean-up
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

# NOTE: .git is intentionally part of the image - config/sentry.py resolves the release
# from it via fetch_git_sha(). Do not exclude it with a .dockerignore.
COPY . /code/

CMD ["./scripts/run_prod.sh"]
