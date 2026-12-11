#!/usr/bin/env sh
# Команда автотестов для сервиса tests (ЛР4 / ЛР6).
set -eu
exec pytest -q --tb=short "$@"
