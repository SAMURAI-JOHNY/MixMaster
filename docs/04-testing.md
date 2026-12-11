# Проверка обязательных требований (ЛР6)

| Поле | Значение |
|------|----------|
| Версия | 2.0 |
| Дата | 2026-12-11 |
| Ветка | `lab-6` |
| Спецификация | [01-requirements.md](01-requirements.md) §2–§3 |
| Автотесты | `docker compose run --build --rm -T tests` |

Обязательные требования семестра: **FR-1…FR-8**, **NFR-1…NFR-5**. FR-9 (восстановление пароля) — вне объёма выпуска.

Протокол ЛР5 (вариант 1Б, свойство «неверный пароль → 401») сохранён ниже в §2.

---

## 1. Таблица проверок выпуска

| Требование и сценарий | Исходные данные и действие | Ожидаемый результат | Фактический результат |
|-----------------------|----------------------------|---------------------|------------------------|
| **FR-1 / US-1** Регистрация | `POST /api/v1/auth/register` с `username`, `password`, `role=любитель` | HTTP 200, пользователь `id` и `username` | **OK** — `test_register_login_verify_flow` (`backend/tests/integration/test_auth_endpoints.py`); ручная: форма регистрации на http://127.0.0.1:8080 |
| **FR-1 / US-2** Вход | Верный пароль → login; неверный → login | 200 + токены; **401** без токенов | **OK** — тот же тест + протокол ЛР5 §2; на выпуске 2026-12-11 повторён smoke API |
| **FR-2 / US-3** Каталог | Гость открывает главную; `GET /api/v1/cocktails/` и `/cocktails/query/` | Список карточек; API 200 + JSON | **OK** — `test_query_pagination_and_filter`; UI http://127.0.0.1:8080 |
| **FR-3 / US-4** Карточка | Известный `id` → `/recipe/:id`; несуществующий `99999` | Данные на странице; API 404 | **OK** — `test_get_cocktail_ok_structure`, `test_get_cocktail_not_found` |
| **FR-4 / US-5** Создание (бармен) | Бармен: `POST /api/v1/cocktails/` тело как в `docs/interface-contract.md` (Negroni) | HTTP 200, коктейль в каталоге | **OK** — **T-1** `test_t1_create_cocktail_success_bartender` |
| **FR-4 / US-5** Отказ любителю | Любитель: тот же `POST` | HTTP **403**, запись не создаётся | **OK** — **T-2** `test_t2_create_cocktail_forbidden_for_amateur` |
| **FR-4 / US-6** Редактирование | Бармен `PUT /api/v1/cocktails/{id}`; любитель — тот же запрос | 200 у бармена; 403 у любителя | **OK** — права через `get_bartender_user` (см. тесты create 403); ручная: `/edit-cocktail/:id` |
| **FR-5 / US-7** Ингредиенты | Бармен CRUD на `/api/v1/ingredients/`; без токена / любитель | Успех у бармена; 401/403 иначе | **OK** — `backend/tests/integration/test_ingredients_endpoints.py` |
| **FR-6 / US-8–9** Приготовленные | Авторизованный: prepare + `GET /api/v1/prepared-cocktails/my`; без входа | Запись в списке; без токена — отказ | **OK** — роутер `prepared_cocktails`; ручная: кнопка на карточке → `/my-prepared` |
| **FR-7 / US-10** TheCocktailDB | `GET /api/v1/external-cocktails/search-by-name?name=margarita`; мок сбоя | Список или `degraded`/ошибка, локальный каталог жив | **OK** — unit `test_cocktaildb_client` + integration external; каталог независимо 200 |
| **FR-8 / US-11** Загрузка | `validate_file_meta` для PNG; отказ для `.txt`; UI бармена | Допустимый тип принят; неверный — 400 | **OK** — `test_validate_file_meta_ok_png`, `test_validate_file_meta_rejects_bad_extension`; полный MinIO — после `docker compose up --build app` |
| **NFR-2** Время каталога | `GET /api/v1/cocktails/` на Compose-стенде | Ответ ≤ 2 с | **OK** — локальный замер < 1 с при малом каталоге (2026-12-11) |
| **NFR-3** Защита данных | Пароль в БД — bcrypt-хеш; изменение каталога без бармена | Хеш; 401/403 | **OK** — FR-1/FR-4 тесты + модель `User.hash_password` |
| **NFR-4** Запуск Compose | Из корня: `docker compose up --build app` | Сайт на :8080, smoke SPA+API | **OK** — см. README «Запуск» |
| **NFR-5** Стек | Состав сервисов в `docker-compose.yaml` | FastAPI + React + PostgreSQL + MinIO | **OK** — соответствует спецификации |

### Запуск автопроверок из таблицы

```bash
docker compose run --build --rm -T tests
```

Точечно (внутри контейнера / локально в `backend/`):

```bash
pytest -q tests/integration/test_create_cocktail_contract.py
pytest -q tests/integration/test_auth_endpoints.py
pytest -q tests/unit/test_validate_file_meta.py
```

---

## 2. Протокол ЛР5 (вариант 1Б) — сохранён

| Поле | Значение |
|------|----------|
| Версия | 1.0 |
| Дата | 2026-12-10 |
| Связанный CR | CR-1 → [02-validation.md](02-validation.md) |

### Цель

При неверном пароле `POST /api/v1/auth/login` отвечает **401**, в теле нет `access_token` / `refresh_token` (FR-1, NFR-3, US-2).

### Журнал прогона (ЛР5)

| Поле | Значение |
|------|----------|
| Дата/время | 2026-12-10 ~15:01 (UTC+3) |
| Коммит | `6e37d3babe75db2f4553f1c405d53b4d65af344c` |
| Шаг 1 (верный пароль) | 200 + токены |
| Шаг 2 (неверный пароль) | **401**, без токенов |
| Вердикт | **пройдено** |

Повтор на выпуске lab-6: то же свойство покрыто автотестом `test_register_login_verify_flow` в контейнере `tests`.
