-- Бот-секретарь: схема базы
-- psql -U n8n -f schema.sql

CREATE TABLE IF NOT EXISTS tasks (
  id                 SERIAL PRIMARY KEY,
  title              TEXT NOT NULL,
  description        TEXT,
  category           TEXT,          -- Работа, Личное, Покупки, Здоровье, Дом, Финансы, Учёба
  priority           TEXT,          -- Высокий, Средний, Низкий
  due_date           DATE,
  due_time           TIME,
  status             TEXT DEFAULT 'active',   -- active | done
  chat_id            BIGINT,        -- куда слать напоминания
  calendar_event_id  TEXT,          -- id события в Google Calendar
  reminded_2h        BOOLEAN DEFAULT FALSE,
  reminded_1h        BOOLEAN DEFAULT FALSE,
  reminded_30m       BOOLEAN DEFAULT FALSE,
  reminded_hourly_at TIMESTAMP,
  created_at         TIMESTAMP DEFAULT NOW(),
  updated_at         TIMESTAMP,
  completed_at       TIMESTAMP
);

-- Защита от повторных оповещений (используется в GLPI-оповещениях)
CREATE TABLE IF NOT EXISTS notify_dedup (
  key        TEXT PRIMARY KEY,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Выборки идут по статусу и сроку
CREATE INDEX IF NOT EXISTS tasks_active_due_idx
  ON tasks (status, due_date, due_time);
