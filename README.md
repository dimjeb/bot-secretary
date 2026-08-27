# Бот-секретарь

Личная система задач: диктуешь голосом в Telegram — задача распознаётся,
классифицируется, попадает в базу, ложится в календарь и потом сама
напоминает о себе.

Живёт на личной VPS **dimjeb.site**, отдельно от рабочей инфраструктуры.

## Как это работает

```
Голосовое / текст в Telegram
        ↓
   n8n (dimjeb.site)
        ↓
Cloudflare Whisper — распознавание речи
        ↓
DeepSeek — категория, приоритет, дата, время
        ↓
PostgreSQL ──→ Google Calendar (если указано время)
        ↓
Напоминания в Telegram: «Готово» и «Отложить»
```

## Что где

| Каталог | Содержимое |
|---|---|
| `sql/` | схема таблиц |
| `docs/` | описание системы, разбор граблей |
| `scripts/` | выгрузка и заливка workflow через API n8n |
| `workflows/` | экспорт workflow в JSON (складывается скриптом) |

## Компоненты

| Что | Где |
|---|---|
| Бот | `@dimjeb_secretary_bot` |
| n8n | dimjeb.site, контейнер `n8n-stack-n8n-1` |
| База | `n8n-stack-postgres-1`, postgres:16, роль `n8n` |
| Распознавание | Cloudflare Workers AI, `@cf/openai/whisper` |
| Классификация | DeepSeek, модель `deepseek-chat` |
| Календарь | Google Calendar, OAuth2 |
| Часовой пояс | Asia/Irkutsk |

## Workflows

| Название | ID | Что делает |
|---|---|---|
| Приём задач | `UsG3Vnly78BRI2K3` | приём, распознавание, классификация, кнопки |
| Напоминания по времени | `3Z503xXCUySN8Jh7` | каждые 15 мин: за 2 ч, 1 ч, 30 мин |
| Ежечасные | `Hx9s4SmdRnXRyuCI` | раз в час — незакрытые задачи одним списком |
| Сводка дня | `e8OC7culEFq9LKTX` | будни 8:00, выходные 12:00 |

## Первая установка

1. Создать базу: `psql -U n8n -f sql/schema.sql`
2. Завести credentials в n8n (см. `docs/setup.md`)
3. Залить workflow: `scripts/import-workflows.sh`
4. Опубликовать каждый workflow в интерфейсе n8n

## Резервная копия

```bash
export N8N_URL=https://dimjeb.site
export N8N_API_KEY=<ключ из Settings → n8n API>
scripts/export-workflows.sh
```

Скрипт складывает JSON в `workflows/`. Дальше обычный `git commit`.

## Секреты

В репозитории их нет и быть не должно. Токены и пароли живут только
в credentials n8n. Перед коммитом убедись, что выгруженные JSON не тянут
за собой ключи — `.gitignore` прикрывает часть случаев, но не заменяет
внимательность.
