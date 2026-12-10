# Протокол проверки (ЛР5, вариант 1Б)

| Поле | Значение |
|------|----------|
| Версия | 1.0 |
| Дата | 2026-12-10 |
| Ветка / коммит | `lab-5` / зафиксировать SHA при прогоне |
| Связанный CR | CR-1 → [02-validation.md](02-validation.md) |

## Цель

Показать, что сейчас соблюдается свойство, которое CR-1 позже изменит только в части «как вернуть доступ без старого пароля», но не отменит правило «неверный пароль → нет токена»:

> При неверном пароле `POST /api/v1/auth/login` отвечает **401**, в теле нет `access_token` / `refresh_token`.

Связь: **FR-1**, **NFR-3**, **US-2**  
(см. [01-requirements.md](01-requirements.md)).

## Код, который обеспечивает свойство

| Файл | Что делает |
|------|------------|
| `backend/api/routers/auth.py` → `login` | при неуспешной проверке поднимает `HTTPException` **401** |
| `backend/crud/users.py` → `authenticate_user` | ищет пользователя и вызывает `verify_password` (bcrypt); при ошибке возвращает `False` |

Схема связей UI → auth → БД: [03-architecture.md](03-architecture.md), [diagrams/cr1-impact.png](diagrams/cr1-impact.png).

## Окружение

| Параметр | Значение |
|----------|----------|
| Стенд | Docker Compose (`docker compose up -d`) |
| База API | `http://localhost:8080/api/v1` |
| Инструмент | PowerShell / curl |
| Учётная запись | существующий пользователь (или созданный через register) |

## Шаги

### Подготовка

1. Убедиться, что сервисы подняты (`docker compose ps`).  
2. Зафиксировать коммит: `git rev-parse HEAD`.  
3. Иметь валидные `username` / `password` (при необходимости зарегистрировать).

### Шаг 1. Успешный вход (контроль)

```powershell
$body = '{"username":"USER","password":"CORRECT"}'
Invoke-RestMethod -Method POST -Uri "http://localhost:8080/api/v1/auth/login" `
  -ContentType "application/json; charset=utf-8" -Body ([System.Text.Encoding]::UTF8.GetBytes($body))
```

**Ожидание:** HTTP 200, в ответе есть `access_token` и `refresh_token`.

### Шаг 2. Неверный пароль (свойство для 1Б)

```powershell
$body = '{"username":"USER","password":"WRONG_PASSWORD"}'
try {
  Invoke-WebRequest -Method POST -Uri "http://localhost:8080/api/v1/auth/login" `
    -ContentType "application/json; charset=utf-8" -Body ([System.Text.Encoding]::UTF8.GetBytes($body))
} catch {
  $_.Exception.Response.StatusCode.value__
  $reader = [System.IO.StreamReader]::new($_.Exception.Response.GetResponseStream())
  $reader.ReadToEnd()
}
```

**Ожидание:** HTTP **401**; в теле нет выдачи токенов доступа.

### Шаг 3. (Опционально) Несуществующий пользователь

Тот же запрос с неизвестным `username` и любым паролем.

**Ожидание:** HTTP **401** (без раскрытия, существует ли пользователь — по возможности единообразно).

## Критерий «пройдено»

| # | Проверка | Результат |
|---|----------|-----------|
| 1 | Верный пароль → 200 + токены | |
| 2 | Неверный пароль → 401, без токенов | |
| 3 | Коммит стенда записан | |

## Журнал прогона

| Поле | Значение |
|------|----------|
| Дата/время | 2026-12-10 ~15:01 (UTC+3) |
| Коммит | `6e37d3babe75db2f4553f1c405d53b4d65af344c` (`lab-5`) |
| Пользователь теста | `lab5_20261210150115` (создан через register) |
| Шаг 1 | 200, `access_token` и `refresh_token` есть |
| Шаг 2 | **401**, тело без токенов |
| Вердикт | **пройдено** |

## После реализации CR-1 

Добавить к протоколу: после confirm-reset вход со **старым** паролем → 401; с **новым** → 200.  
Контракт коктейлей ЛР3 при этом не перепроверять как изменённый — он не входит в CR-1.
