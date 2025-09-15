# CHAT

## Структура папок

- `centrifugo_config` -- инициализация Centrifugo
- `keycloak` -- инициализация Keycloak
- `init.sql` -- инициализация PostgreSQL
- `docker-compose.yaml` -- инициализация проекта

## Требования к среде разработки

- [Docker Compose](https://docs.docker.com/compose/) - рекомендуются версии 2.32

## Начало работы

### Шаг 1

Для установки зависимостей переходим в корневую директорию проекта и запускаем команду:

```sh
docker compose up --build
```
