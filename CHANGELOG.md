# Changelog

Все значимые изменения проекта документируются в этом файле.

Формат основан на [Keep a Changelog](https://keepachangelog.com/ru/1.1.0/).

## [Unreleased]

## [1.0.0] — 2026-12-11 — выпуск lab-6

### Added

- Единый `docker-compose.yaml` с сервисами **`app`** (штатный запуск) и **`tests`** (однократный pytest).
- Multi-stage `backend/Dockerfile` (targets `app` / `tests`) и `backend/run_tests.sh`.
- Таблица проверок обязательных FR в `docs/04-testing.md`.
- Инструкция выпуска и демо-данных в `docs/05-deployment.md`.
- CI/PR Checks запускают автотесты командой Compose.

### Changed

- README: два режима запуска (`tests` / `app`), статусы требований обновлены до «проверено».
- Сервис шлюза переименован в `app` (порт `127.0.0.1:8080`).
- Удалён устаревший `docker-compose.yml` (заменён на `.yaml`).

## [0.2.0] — 2026

### Added

- ЛР4: тесты контракта `POST /api/v1/cocktails/` (T-1 / T-2), `validate_file_meta`, workflow PR Checks.
- ЛР5: протокол проверки 1Б, материалы CR-1.
- ЛР1–3: паспорт, требования, контракт API, структура docs/.

## [0.1.0] — 2025

### Added

- Frontend (React) и backend (FastAPI) приложения MixMaster.
- Роли пользователей: бармен и любитель.
- Интеграция TheCocktailDB, SEO, S3/MinIO, Docker Compose, CI.
