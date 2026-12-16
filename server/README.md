# HomeLab API

REST-бекенд для застосунку HomeLab Monitor (ЛР5): користувачі, JWT-автентифікація, CRUD пристроїв.
Стек: Dart + [shelf](https://pub.dev/packages/shelf), сховище — JSON-файл.

## Ендпоінти

| Метод | Шлях | Опис | Відповідь |
|---|---|---|---|
| GET | `/health` | перевірка, що сервер живий | 200 |
| POST | `/auth/register` | `{name, email, password}` | 201 `{token, user}` · 400 · 409 |
| POST | `/auth/login` | `{email, password}` | 200 `{token, user}` · 401 |
| GET | `/me` | профіль 🔒 | 200 · 401 |
| PATCH | `/me` | `{name}` 🔒 | 200 · 400 |
| GET | `/devices` | пристрої користувача 🔒 | 200 `[...]` |
| POST | `/devices` | `{name, location, type}` 🔒 | 201 · 400 |
| PUT | `/devices/{id}` | `{name, location, type, isOn}` 🔒 | 200 · 404 |
| DELETE | `/devices/{id}` | 🔒 | 204 · 404 |

🔒 — потрібен заголовок `Authorization: Bearer <jwt>`. Помилки завжди мають вигляд `{"error": "текст"}`.

## Запуск локально

```powershell
cd server
C:\Users\vital\develop\flutter\bin\dart.bat pub get
C:\Users\vital\develop\flutter\bin\dart.bat run bin/server.dart
```

Змінні середовища: `PORT` (8080), `JWT_SECRET`, `DATA_FILE` (data/db.json), `SIMULATED_DELAY_MS` (0).

## Запуск на Raspberry Pi (Docker)

```bash
git clone -b feature/lab-5-network https://github.com/markovychvito/mobile-app-development-labs.git
cd mobile-app-development-labs/server
cp .env.example .env
sed -i "s|JWT_SECRET=.*|JWT_SECRET=$(openssl rand -base64 32)|" .env
docker compose up -d --build
curl http://localhost:8080/health
```

## Тести

```powershell
C:\Users\vital\develop\flutter\bin\dart.bat test
```
