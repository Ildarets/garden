# Архитектура SmartGarden

## Цели

- одинаковая бизнес-логика на iOS и Android;
- работа главного экрана при временной потере сети;
- тестируемые расчёты без Firebase и Flutter UI;
- минимальная вложенность интерфейса и доступность для пользователей 45+;
- возможность последовательно добавлять модули без переписывания MVP.

## Слои

### Presentation

Виджеты Material 3 отвечают только за отображение и пользовательские события. `TodayScreen` читает неизменяемое `TodayState` через Riverpod. UI не выполняет запросы Firestore и не содержит формул расчёта.

### Application

Контроллеры координируют сценарии: загрузка дня, отметка задачи, выбор симптома. Сервисы `FertilizerService` и `LunarCalendarService` реализуют чистую бизнес-логику. После подключения backend контроллер получает интерфейсы `TaskRepository`, `WeatherRepository` и `PlantRepository` через Riverpod providers.

### Domain

Доменные модели используют только типы Dart. В них нет `DocumentSnapshot`, `BuildContext` или сетевых исключений. Преобразование `Timestamp` и JSON выполняется в data-адаптерах.

### Data / Infrastructure

Адаптеры данных:

```text
FirestoreTaskRepository      -> tasks, users/{uid}/plantings (следующий шаг)
FirestoreCatalogRepository   -> plants, fertilizers (следующий шаг)
OpenMeteoWeatherService      -> актуальная дневная погода без API-ключа (реализован)
FirebaseNotificationService  -> FCM token lifecycle (следующий шаг)
RevenueCatBillingRepository  -> entitlement Premium (после MVP)
```

Каждый адаптер реализует доменный интерфейс. Ошибки преобразуются в типизированные сбои (`offline`, `permissionDenied`, `invalidData`, `rateLimited`), а UI показывает сохранённое состояние и ненавязчивое действие повторной загрузки.

## Поток данных экрана «Сегодня»

```text
Firestore snapshot ─┐
Weather API/cache ──┼─> TodayController -> TodayState -> TodayScreen
LunarCalendarService┘          │                │
                              └── toggleTask ──┘
```

При отметке задачи применяется optimistic update. Репозиторий записывает `completed_at` серверным временем. При отказе записи контроллер возвращает предыдущее значение и публикует понятную ошибку.

## Зависимости

| Пакет | Назначение | Граница использования |
|---|---|---|
| `material_ui`, `cupertino_ui` | Material 3 и платформенные локализации Flutter 3.47+ | presentation |
| `flutter_riverpod` | DI и асинхронное состояние | application/presentation |
| `http` | Запросы дневной погоды Open-Meteo | infrastructure |
| `firebase_core` | инициализация Firebase | data/bootstrap |
| `firebase_auth` | вход и анонимный профиль | data |
| `cloud_firestore` | онлайн-данные и локальный кеш | data |
| `firebase_messaging` | push-токены и события | data |
| `firebase_analytics` | продуктовые события без PII | data |
| `flutter_localizations`, `intl` | RU/EN и форматы дат | core/presentation |
| `purchases_flutter` | RevenueCat Premium | data, после MVP |

Геолокацию и HTTP-клиент следует добавлять вместе с погодным модулем, когда определены требования к согласию пользователя и хранению координат. Это не раздувает разрешения MVP.

## Окружения и секреты

- отдельные Firebase projects: `smartgarden-dev`, `smartgarden-stage`, `smartgarden-prod`;
- `google-services.json` и `GoogleService-Info.plist` генерируются FlutterFire CLI и не хранятся в репозитории;
- Open-Meteo не требует ключа; источник отображается в UI, запрос ограничен одной датой и координатами выбранного региона;
- App Check обязателен перед production;
- Emulator Suite используется для Auth, Firestore и Functions в CI.

## Нефункциональные решения

- даты пользовательских работ хранятся парой `date` (UTC timestamp) + `date_key` (`YYYY-MM-DD` в часовом поясе пользователя);
- все массовые операции Cloud Function идемпотентны и используют детерминированные ID;
- минимальная цель касания 48 dp, базовый текст 16 sp, интерфейс проверяется при масштабе шрифта 200%;
- Analytics не получает заметки, фотографии, координаты или симптомы пользователя;
- фото дневника хранятся в Cloud Storage, в Firestore остаются URL и метаданные.

