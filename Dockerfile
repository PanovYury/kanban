# Делаем образ на основе официального образа ubuntu с python 3.8
FROM python:3.13-slim
# Добавление uv в контейнер
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/
ENV UV_COMPILE_BYTE=1
ENV UV_LINK_MODE=copy
ENV PATH="/app/.venv/bin:$PATH"
# Отключаем буферизацию кода
ENV PYTHONUNBUFFERED=1
# отключаем запись байт-кода в pyc файлы
ENV PYTHONDONTWRITEBYTECODE=1
# Устанавливаем в контейнере рабочую директорию
WORKDIR /app
# Копируем файл зависимостей в контейнер
COPY ./pyproject.toml ./uv.lock ./.python-version /app/

# Устанаваливаем необходимые для работы компоненты и зависимости
RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --frozen --no-install-project --no-dev

# После успешной установки зависимсотей копируем исходный код проекта в контейнер
COPY . .

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --frozen --no-dev

