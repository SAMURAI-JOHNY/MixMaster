# Сборка, выпуск и развёртывание (ЛР6)

| Поле | Значение |
|------|----------|
| Версия | 1.0 |
| Дата | 2026-12-11 |
| Файл Compose | `docker-compose.yaml` в корне репозитория |
| Тег выпуска | `lab-6` (после merge в `main`) |

## 1. Предварительные требования

- Docker Engine 24+ / Docker Desktop с Compose V2
- Git
- Свободные порты: **8080** (приложение), **9000/9001** (MinIO)

На машине проверяющего достаточно Docker с Compose — Python и Node для штатного запуска **не** нужны.

## 2. Подготовка настроек

Из корня клона:

```bash
cp .env.example .env
# Windows PowerShell: Copy-Item .env.example .env
```

При необходимости измените секреты в `.env` (`JWT_SECRET_KEY`, пароли Postgres/MinIO). Для демонстрации достаточно значений по умолчанию из `.env.example`.

Проверка файла Compose:

```bash
docker compose config --quiet
```

## 3. Два режима запуска

### 3.1. Автотесты (однократный контейнер)

```bash
docker compose run --build --rm -T tests
```

- Собирает образ `backend` (target `tests`)
- Запускает `./run_tests.sh` → `pytest -q --tb=short`
- Использует **отдельную SQLite** внутри контейнера (не трогает Postgres стенда)
- Завершается сам: код **0** при успехе, ненулевой при падении тестов
- В выводе видны итоги pytest (число прошедших проверок)

### 3.2. Штатное приложение

```bash
docker compose up --build app
```

Поднимаются зависимости (`db`, `minio`, `minio-init`, `backend`) и сервис **`app`** (Nginx + SPA, порт **127.0.0.1:8080**).

Признак успеха:

1. В логах `backend` / `app` нет бесконечных рестартов; `docker compose ps` — healthy/up  
2. http://127.0.0.1:8080 открывает каталог  
3. http://127.0.0.1:8080/api/v1/cocktails/ → JSON, HTTP 200  
4. Опционально: `.\scripts\smoke-check.ps1` или `./scripts/smoke-check.sh`

Фоновый запуск: `docker compose up --build -d app`.

## 4. Демонстрационные данные

В чистой БД каталог пуст. Для защиты подготовьте данные одним из способов.

### Вариант A — через UI (рекомендуется на экзамене)

1. Откройте http://127.0.0.1:8080  
2. Зарегистрируйте бармена (роль «бармен»), например `demo_bartender` / `DemoPass123!`  
3. Создайте коктейль и рецепт (US-5)  
4. Зарегистрируйте любителя, отметьте «приготовил» (US-8)

### Вариант B — через API

```bash
# регистрация бармена
curl -s -X POST http://127.0.0.1:8080/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"demo_bartender\",\"password\":\"DemoPass123!\",\"role\":\"бармен\"}"

# вход → access_token
curl -s -X POST http://127.0.0.1:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"demo_bartender\",\"password\":\"DemoPass123!\"}"

# создание коктейля (подставьте TOKEN)
curl -s -X POST http://127.0.0.1:8080/api/v1/cocktails/ \
  -H "Authorization: Bearer TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"name\":\"Negroni\",\"description\":\"Классика на джине\",\"category\":\"classic\"}"
```

Сценарии для сопоставления со спецификацией — таблица в [04-testing.md](04-testing.md).

## 5. Остановка

```bash
docker compose down
```

С удалением томов БД и MinIO (полный сброс демо-данных):

```bash
docker compose down -v
```

## 6. Проверка выпуска с чистого клона

```bash
git clone https://github.com/SAMURAI-JOHNY/MixMaster.git MixMaster-lab6-verify
cd MixMaster-lab6-verify
git switch --detach lab-6   # или SHA итогового коммита main
cp .env.example .env
docker compose run --build --rm -T tests
docker compose up --build -d app
# пройти строки FR из docs/04-testing.md
docker compose down
```

## 7. Образы и сервисы

| Сервис | Назначение | Dockerfile |
|--------|------------|------------|
| `app` | SPA + reverse proxy | `docker/Dockerfile.gateway` |
| `backend` | FastAPI | `backend/Dockerfile` (target `app`) |
| `tests` | pytest | `backend/Dockerfile` (target `tests`) |
| `db` | PostgreSQL 16 | образ `postgres:16-alpine` |
| `minio` / `minio-init` | S3-хранилище | alpine/minio + aws-cli |
