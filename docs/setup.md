# Настройка с нуля

## Credentials в n8n

Создаются вручную в интерфейсе — через API их завести нельзя.

| Название | Тип | Что внутри |
|---|---|---|
| Бот - секретарь в тг | Telegram API | токен бота от @BotFather |
| Cloudflare AI | Header Auth | имя `Authorization`, значение `Bearer <токен>` |
| Бот - секретарь | OpenAI API | ключ DeepSeek (узел ходит на api.deepseek.com) |
| Postgres account | Postgres | доступ к базе |
| Google Calendar account | Google Calendar OAuth2 | client id и secret |

DeepSeek подключён через credential типа OpenAI — протокол совпадает,
адрес задан в самом узле.

## Cloudflare Workers AI

1. Аккаунт на dash.cloudflare.com, привязка домена и карты не нужна
2. Account ID — на главной аккаунта
3. My Profile → API Tokens → Create Custom Token
4. Права: `Account` → `Workers AI` → `Read`

Account ID подставляется в URL узла транскрибации.

## Google Calendar

1. Google Cloud Console → APIs & Services → Library → включить **Google Calendar API**
2. Credentials → Create OAuth client ID → Web application
3. В **Authorized redirect URIs** добавить:
   `https://dimjeb.site/rest/oauth2-credential/callback`
4. Client ID и secret вписать в credential n8n, нажать Sign in with Google

Адрес возврата должен совпадать с тем, что показывает n8n в credential.
При переезде на другой домен старый URI перестаёт подходить и вход падает
с `redirect_uri_mismatch`.

## Telegram

Бот создаётся через @BotFather. Токен идёт в credential.

Webhook n8n регистрирует сам при публикации workflow.

## Порядок

1. `psql -U n8n -f sql/schema.sql`
2. Завести credentials
3. `scripts/import-workflows.sh`
4. Привязать credentials к узлам
5. Опубликовать все четыре workflow
6. Написать боту тестовую задачу
