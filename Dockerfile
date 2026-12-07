FROM python:3.13.18-trixie

RUN apt-get update \
    && apt-get install -y --no-install-recommends locales \
    && localedef -i ru_RU -f UTF-8 ru \
    && rm -rf /var/lib/apt/lists/*

RUN python -c "import locale; locale.setlocale(locale.LC_TIME, 'ru')"

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

WORKDIR /app

COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project

COPY . .

RUN uv sync --frozen --no-dev

CMD ["sh", "-c", "uv run --no-sync alembic upgrade head && exec uv run --no-sync python bot.py"]