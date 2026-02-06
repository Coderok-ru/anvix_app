# Anvix App

Flutter‑клиент для общения с OpenClaw Gateway через SSH‑туннель (GetX + Dio).

## Что умеет
- Чат с Anvix через OpenClaw Gateway
- Потоковые ответы (SSE streaming)
- История сообщений (локально)
- Подключение через SSH + Gateway token

## Важно: включить OpenClaw HTTP endpoint
В OpenClaw нужно включить OpenAI‑совместимый endpoint:

```json5
{
  "gateway": {
    "http": {
      "endpoints": {
        "chatCompletions": { "enabled": true }
      }
    }
  }
}
```

После изменения — перезапусти gateway.

## Настройки подключения
Открой **Настройки** в приложении и заполни:
- SSH Host, Port, User
- OPENCLAW_GATEWAY_TOKEN
- Agent ID (обычно `main`)
- Способ аутентификации: пароль (менее безопасно) или SSH‑ключ

## Запуск
```bash
flutter pub get
flutter run
```

## Технологии
- Flutter
- GetX
- Dio
- flutter_secure_storage
- dartssh2

---
Автор: Andrey Lyubichenko (Coderok)
