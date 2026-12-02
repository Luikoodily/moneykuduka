-- Ledger schema version 1.
-- Independent SQLite DDL. Do not run this against any existing database.
-- Amounts are integer minor units. Dates are civil YYYY-MM-DD.
-- GRDB applies this inside the v1 migration with foreign_keys ON.

PRAGMA foreign_keys = ON;

CREATE TABLE currencies (
  code TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  symbol TEXT NOT NULL,
  decimal_places INTEGER NOT NULL CHECK (decimal_places BETWEEN 0 AND 4),
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE account_groups (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE accounts (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  group_id TEXT REFERENCES account_groups (id) ON DELETE SET NULL,
  kind TEXT NOT NULL CHECK (kind IN ('cash', 'bank', 'card')),
  currency_code TEXT NOT NULL REFERENCES currencies (code),
  opening_balance_minor INTEGER NOT NULL DEFAULT 0,
  card_statement_day INTEGER CHECK (card_statement_day BETWEEN 1 AND 28),
  card_due_day INTEGER CHECK (card_due_day BETWEEN 1 AND 28),
  archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)),
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE INDEX idx_accounts_group ON accounts (group_id);
CREATE INDEX idx_accounts_currency ON accounts (currency_code);

CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  parent_id TEXT REFERENCES categories (id) ON DELETE RESTRICT,
  kind TEXT NOT NULL CHECK (kind IN ('income', 'expense')),
  archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)),
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  CHECK (parent_id IS NULL OR parent_id <> id)
);

CREATE INDEX idx_categories_parent ON categories (parent_id);

CREATE TABLE schedules (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL DEFAULT '',
  kind TEXT NOT NULL CHECK (kind IN ('income', 'expense', 'transfer')),
  interval TEXT NOT NULL CHECK (interval IN (
    'daily', 'weekly', 'biweekly', 'monthly', 'bimonthly', 'quarterly', 'semiannual', 'yearly'
  )),
  amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
  account_id TEXT NOT NULL REFERENCES accounts (id) ON DELETE RESTRICT,
  counter_account_id TEXT REFERENCES accounts (id) ON DELETE RESTRICT,
  category_id TEXT REFERENCES categories (id) ON DELETE RESTRICT,
  currency_code TEXT NOT NULL REFERENCES currencies (code),
  note TEXT NOT NULL DEFAULT '',
  start_on TEXT NOT NULL,
  next_on TEXT NOT NULL,
  end_on TEXT,
  paused INTEGER NOT NULL DEFAULT 0 CHECK (paused IN (0, 1)),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  CHECK (end_on IS NULL OR end_on >= start_on),
  CHECK (
    (kind = 'transfer'
      AND counter_account_id IS NOT NULL
      AND counter_account_id <> account_id
      AND category_id IS NULL)
    OR
    (kind IN ('income', 'expense')
      AND counter_account_id IS NULL
      AND category_id IS NOT NULL)
  )
);

CREATE INDEX idx_schedules_next ON schedules (next_on) WHERE paused = 0;

CREATE TABLE transactions (
  id TEXT PRIMARY KEY,
  kind TEXT NOT NULL CHECK (kind IN ('income', 'expense', 'transfer')),
  amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
  base_amount_minor INTEGER NOT NULL CHECK (base_amount_minor > 0),
  currency_code TEXT NOT NULL REFERENCES currencies (code),
  account_id TEXT NOT NULL REFERENCES accounts (id) ON DELETE RESTRICT,
  counter_account_id TEXT REFERENCES accounts (id) ON DELETE RESTRICT,
  category_id TEXT REFERENCES categories (id) ON DELETE RESTRICT,
  occurred_on TEXT NOT NULL,
  note TEXT NOT NULL DEFAULT '',
  schedule_id TEXT REFERENCES schedules (id) ON DELETE SET NULL,
  occurrence_on TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  CHECK (
    (kind = 'transfer'
      AND counter_account_id IS NOT NULL
      AND counter_account_id <> account_id
      AND category_id IS NULL)
    OR
    (kind IN ('income', 'expense')
      AND counter_account_id IS NULL
      AND category_id IS NOT NULL)
  )
);

CREATE INDEX idx_tx_occurred ON transactions (occurred_on);
CREATE INDEX idx_tx_account ON transactions (account_id, occurred_on);
CREATE INDEX idx_tx_counter ON transactions (counter_account_id, occurred_on);
CREATE INDEX idx_tx_category ON transactions (category_id, occurred_on);
CREATE INDEX idx_tx_kind ON transactions (kind, occurred_on);

CREATE UNIQUE INDEX ux_tx_schedule_occurrence
  ON transactions (schedule_id, occurrence_on)
  WHERE schedule_id IS NOT NULL AND occurrence_on IS NOT NULL;

CREATE TABLE schedule_occurrences (
  schedule_id TEXT NOT NULL REFERENCES schedules (id) ON DELETE CASCADE,
  occurrence_on TEXT NOT NULL,
  transaction_id TEXT REFERENCES transactions (id) ON DELETE SET NULL,
  status TEXT NOT NULL CHECK (status = 'posted'),
  created_at TEXT NOT NULL,
  PRIMARY KEY (schedule_id, occurrence_on)
);

CREATE TABLE transaction_photos (
  id TEXT PRIMARY KEY,
  transaction_id TEXT NOT NULL REFERENCES transactions (id) ON DELETE CASCADE,
  relative_path TEXT NOT NULL UNIQUE,
  created_at TEXT NOT NULL
);

CREATE INDEX idx_photos_tx ON transaction_photos (transaction_id);

CREATE TABLE notes (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL DEFAULT '',
  body TEXT NOT NULL DEFAULT '',
  noted_on TEXT NOT NULL,
  pinned INTEGER NOT NULL DEFAULT 0 CHECK (pinned IN (0, 1)),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE INDEX idx_notes_date ON notes (noted_on);

CREATE TABLE tags (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL COLLATE NOCASE UNIQUE,
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE transaction_tags (
  transaction_id TEXT NOT NULL REFERENCES transactions (id) ON DELETE CASCADE,
  tag_id TEXT NOT NULL REFERENCES tags (id) ON DELETE CASCADE,
  PRIMARY KEY (transaction_id, tag_id)
);

CREATE TABLE budgets (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category_id TEXT REFERENCES categories (id) ON DELETE RESTRICT,
  archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX ux_budget_category
  ON budgets (category_id)
  WHERE archived = 0 AND category_id IS NOT NULL;

CREATE UNIQUE INDEX ux_budget_overall
  ON budgets (archived)
  WHERE archived = 0 AND category_id IS NULL;

CREATE INDEX idx_budgets_category ON budgets (category_id);

CREATE TABLE budget_amounts (
  budget_id TEXT NOT NULL REFERENCES budgets (id) ON DELETE CASCADE,
  period_start TEXT NOT NULL,
  amount_minor INTEGER NOT NULL CHECK (amount_minor >= 0),
  PRIMARY KEY (budget_id, period_start)
);

CREATE TABLE app_settings (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  base_currency_code TEXT NOT NULL REFERENCES currencies (code),
  month_start_day INTEGER NOT NULL DEFAULT 1 CHECK (month_start_day BETWEEN 1 AND 28),
  theme TEXT NOT NULL DEFAULT 'system' CHECK (theme IN ('system', 'light', 'dark')),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
