# Habit Tracker 🌱

Мобильное приложение для отслеживания привычек, разработанное на Flutter как финальный проект курса.

---

## Описание

**Habit Tracker** помогает пользователю формировать полезные привычки — добавлять их, отмечать выполнение каждый день и отслеживать прогресс через статистику и графики.

---

## Технологии

| Технология | Назначение |
|---|---|
| **Flutter** | UI фреймворк |
| **Dart** | Язык программирования |
| **Supabase** | Backend (база данных, REST API) |
| **flutter_bloc / Cubit** | Управление состоянием |
| **GoRouter** | Навигация |
| **fl_chart** | Графики и диаграммы |
| **intl** | Форматирование дат |
| **equatable** | Сравнение объектов в BLoC |

---

## Архитектура

```
lib/
├── main.dart
├── core/
│   └── constants.dart
├── models/
│   ├── habit.dart
│   └── habit_log.dart
├── services/
│   └── supabase_service.dart
├── repositories/
│   └── habit_repository.dart
├── cubits/
│   ├── habit/
│   │   ├── habit_cubit.dart
│   │   └── habit_state.dart
│   └── progress/
│       ├── progress_cubit.dart
│       └── progress_state.dart
├── router/
│   └── app_router.dart
├── views/
│   ├── home_screen.dart
│   ├── add_habit_screen.dart
│   ├── habit_detail_screen.dart
│   └── progress_screen.dart
└── widgets/
    ├── habit_card.dart
    └── progress_chart.dart
```

**Слои приложения:**
- **Presentation** → `views/`, `widgets/` — UI экраны и компоненты
- **Domain** → `cubits/` — бизнес-логика и управление состоянием
- **Data** → `repositories/`, `services/`, `models/` — работа с данными

---

## Требования проекта

- [x] Минимум 3–4 экрана с навигацией (GoRouter)
- [x] Управление состоянием (Cubit / BLoC)
- [x] Подключение к Supabase (база данных)
- [x] Форма с валидацией (добавление привычки)
- [x] Архитектурное разделение: models, services, repositories, views, widgets
- [x] Git-репозиторий с историей коммитов

---

## Экраны приложения

### 1. Главный экран (Home)
- Список всех привычек
- Прогресс-бар «выполнено сегодня»
- Отметка выполнения одним нажатием
- Удаление привычки свайпом влево

### 2. Добавление / редактирование привычки
- Валидация формы (название обязательно, мин. 3 символа)
- Выбор эмодзи из набора
- Выбор цвета (6 вариантов)
- Выбор дней недели

### 3. Детали привычки
- Мини-календарь последних 28 дней
- Счётчик серии выполнений (streak)
- Общее количество выполнений
- Кнопка «Отметить сегодня»

### 4. Прогресс (Statistics)
- Сводные карточки: выполнено / успешность / дней в месяце
- Столбчатый график по дням недели
- Прогресс по каждой привычке за месяц
- Переключение между месяцами

---

## Установка и запуск

### 1. Клонировать репозиторий

```bash
git clone https://github.com/taikmaison/Habit-Tracker.git
cd Habit-Tracker
```

### 2. Установить зависимости

```bash
flutter pub get
```

### 3. Настроить Supabase

Создать проект на [supabase.com](https://supabase.com) и выполнить SQL из файла `supabase_schema.sql`.

Затем обновить `lib/core/constants.dart`:

```dart
class AppConstants {
  static const supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const supabaseAnonKey = 'YOUR_ANON_KEY';
}
```

### 4. Запустить

```bash
flutter run
```

---

## База данных (Supabase)

**Таблица `habits`:**
| Поле | Тип | Описание |
|---|---|---|
| id | uuid | Уникальный ID |
| title | text | Название привычки |
| description | text | Описание |
| emoji | text | Эмодзи иконка |
| week_days | integer[] | Дни недели (1–7) |
| color | text | HEX цвет |
| created_at | timestamptz | Дата создания |

**Таблица `habit_logs`:**
| Поле | Тип | Описание |
|---|---|---|
| id | uuid | Уникальный ID |
| habit_id | uuid | Ссылка на привычку |
| date | date | Дата выполнения |
| completed | boolean | Выполнена или нет |

---

## Автор

**Естібай Еркебай** ([@taikmaison](https://github.com/taikmaison))

Разработано в рамках финального проекта курса Flutter.
