-- Таблица привычек
create table habits (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  description text default '',
  emoji text default '✅',
  week_days integer[] not null default '{1,2,3,4,5,6,7}',
  color text default '#6C63FF',
  created_at timestamptz default now()
);

-- Таблица журнала выполнения
create table habit_logs (
  id uuid default gen_random_uuid() primary key,
  habit_id uuid references habits(id) on delete cascade,
  date date not null,
  completed boolean default true,
  created_at timestamptz default now(),
  unique(habit_id, date)
);

-- Индексы для быстрого поиска
create index idx_habit_logs_habit_id on habit_logs(habit_id);
create index idx_habit_logs_date on habit_logs(date);

-- Разрешения (если используется Row Level Security)
alter table habits enable row level security;
alter table habit_logs enable row level security;

-- Политика: все могут читать и писать (для учебного проекта без авторизации)
create policy "allow all" on habits for all using (true) with check (true);
create policy "allow all" on habit_logs for all using (true) with check (true);
