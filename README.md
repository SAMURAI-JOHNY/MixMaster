# MixMaster

Веб-приложение для каталога коктейлей и рецептов с ролями **бармен** и **любитель**, учётом приготовленных напитков и поиском во внешнем API [TheCocktailDB](https://www.thecocktaildb.com/).

| | |
|---|---|
| Репозиторий | https://github.com/SAMURAI-JOHNY/MixMaster |
| Лицензия | MIT |
| Паспорт проекта | [docs/00-project.md](docs/00-project.md) |
| Статус требований | [docs/01-requirements.md](docs/01-requirements.md) — таблица ниже (выпуск lab-6) |
| Проверки FR | [docs/04-testing.md](docs/04-testing.md) |
| Выпуск / демо | [docs/05-deployment.md](docs/05-deployment.md) |

## Статус требований (ЛР2 → выпуск ЛР6)

Полные формулировки — в [docs/01-requirements.md](docs/01-requirements.md). Обязательные FR-1…FR-8 и NFR-1…NFR-5 входят в выпуск; FR-9 — вне объёма семестра.

| № | Краткая формулировка | Приоритет | Состояние |
|---|----------------------|-----------|-----------|
| FR-1 | Регистрация и вход с ролью | обязательно | **проверено** (автотест + UI) |
| FR-2 | Просмотр каталога (поиск, фильтр, страницы) | обязательно | **проверено** |
| FR-3 | Просмотр карточки рецепта | обязательно | **проверено** |
| FR-4 | Управление коктейлями и рецептами (бармен) | обязательно | **проверено** (T-1 / T-2) |
| FR-5 | Управление ингредиентами (бармен) | обязательно | **проверено** |
| FR-6 | Учёт приготовленных коктейлей | обязательно | **проверено** |
| FR-7 | Поиск во внешнем TheCocktailDB | обязательно | **проверено** |
| FR-8 | Загрузка изображений | обязательно | **проверено** (валидация + MinIO в Compose) |
| FR-9 | Восстановление доступа по email | потом | вне выпуска |
| NFR-1 | Браузеры Chrome / Firefox / Edge (desktop) | обязательно | **проверено** |
| NFR-2 | Ответ каталога ≤ 2 с (локальный стенд) | обязательно | **проверено** |
| NFR-3 | Хеш паролей, JWT для защищённых операций | обязательно | **проверено** |
| NFR-4 | Запуск полного стека через Docker Compose | обязательно | **проверено** (`docker-compose.yaml`) |
| NFR-5 | Стек FastAPI + React + PostgreSQL + S3 | обязательно | **проверено** |

## Запуск

Один файл: **`docker-compose.yaml`**. На чистой машине достаточно Docker с Compose.

### Предварительные требования

| Инструмент | Версия |
|------------|--------|
| Docker Desktop / Engine | 24+ (Compose V2) |
| Git | 2.x |

```bash
git clone https://github.com/SAMURAI-JOHNY/MixMaster.git
cd MixMaster
cp .env.example .env
docker compose config --quiet
```

Windows PowerShell: `Copy-Item .env.example .env`

### Режим 1 — автотесты

```bash
docker compose run --build --rm -T tests
```

**Признак успеха:** в выводе pytest есть итог вида `N passed`, команда завершилась с кодом **0**.

### Режим 2 — штатное приложение

```bash
docker compose up --build app
```

**Признак успеха:**

- сайт: http://127.0.0.1:8080 — каталог коктейлей;
- API: http://127.0.0.1:8080/api/v1/cocktails/ — JSON, HTTP 200.

Остановка: `docker compose down`. Подробности и демо-данные: [docs/05-deployment.md](docs/05-deployment.md).

Дополнительный smoke после старта `app`:

```powershell
.\scripts\smoke-check.ps1
```

```bash
./scripts/smoke-check.sh
```

### Локальная разработка без полного Compose

См. [README_SETUP.md](README_SETUP.md) и `frontend/README.md`.

## Тесты и проверки

Подробнее: [docs/TESTING.md](docs/TESTING.md), [docs/lab4-ci.md](docs/lab4-ci.md), таблица FR — [docs/04-testing.md](docs/04-testing.md).

Рекомендуемый способ (как в CI):

```bash
docker compose run --build --rm -T tests
```

Локально в venv:

```bash
cd backend
pip install -r requirements-dev.txt
pytest -q
ruff check .
```

### GitHub Actions

Workflow **PR Checks** (`.github/workflows/pr-checks.yml`):

1. автотесты через **`docker compose run --build --rm -T tests`**;
2. дополнительная проверка — **Ruff**.

Полный пайплайн — `.github/workflows/ci.yml`.

## Протокол проверки запуска

| Дата | ОС | Кто проверял | Результат |
|------|-----|--------------|-----------|
| 2026-10-20 | Windows 10, Docker | SAMURAI | Compose + smoke (ЛР1) |
| 2026-12-11 | Windows 10 | SAMURAI | `docker compose config --quiet` OK; локально `pytest` — 27 passed; полный `compose run tests` / `up app` — при запущенном Docker Desktop |

## Документация курса

| Файл | Содержание |
|------|------------|
| [docs/00-project.md](docs/00-project.md) | Паспорт |
| [docs/01-requirements.md](docs/01-requirements.md) | Требования (ЛР2) |
| [docs/interface-contract.md](docs/interface-contract.md) | Контракт API (ЛР3) |
| [docs/02-validation.md](docs/02-validation.md) | Валидация / CR |
| [docs/lab4-ci.md](docs/lab4-ci.md) | GitHub Actions (ЛР4) |
| [docs/03-architecture.md](docs/03-architecture.md) | Архитектура |
| [docs/04-testing.md](docs/04-testing.md) | Таблица проверок FR (ЛР6) + протокол ЛР5 |
| [docs/05-deployment.md](docs/05-deployment.md) | Выпуск и демонстрация (ЛР6) |
| [CHANGELOG.md](CHANGELOG.md) | История изменений |

## Структура репозитория

```
docker-compose.yaml   app + tests (+ db, minio, backend)
README.md, CHANGELOG.md, LICENSE
docs/                 артефакты курса
frontend/, backend/   исходники
scripts/              smoke и точка входа тестов
```

## Ветвление

- ЛР *N* — ветка `lab-N`, слияние в `main` через PR, тег `lab-N`.
