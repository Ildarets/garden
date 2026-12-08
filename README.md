# «Урожай» (SmartGarden)

## Краткое резюме архитектуры

«Урожай» разделён по продуктовым функциям и следует облегчённой Clean Architecture: интерфейс на Material 3 получает состояние из Riverpod-контроллеров, доменные модели не зависят от Firebase, а внешние API подключаются через репозитории и сервисы. Это оставляет расчёт подкормок и фаз Луны тестируемым обычными unit-тестами. Firestore хранит пользовательские посадки и задачи, а идемпотентная Cloud Function раз в день создаёт задачи подкормки и отправляет FCM.

Проект запускается с демонстрационным набором культур, но получает реальную дневную погоду из Open-Meteo. Пользователь выбирает дату и один из 16 регионов России, после чего план и советы пересчитываются по сезону и погодным условиям. Платформенная обвязка для Android и Web уже создана. Для реального окружения остаётся добавить Firebase-конфигурацию и адаптеры пользовательских посадок, описанные в [архитектуре](docs/architecture.md).

## 1. Архитектура

```text
lib/
├── app/                         # MaterialApp, тема и композиция приложения
├── core/l10n/                   # RU/EN строки без кодогенерации
└── features/
    ├── calendar/
    │   ├── application/         # Расчёт лунного дня
    │   └── domain/              # Задача, погода, лунный день
    ├── fertilizers/
    │   ├── application/         # График, доза, совместимость
    │   ├── domain/              # Удобрения и диагностика
    │   └── presentation/        # Карточка совета дня
    └── today/
        ├── application/         # Riverpod-состояние экрана
        └── presentation/        # Экран «Сегодня»
functions/                       # Firebase Functions, TypeScript, Node.js 22
docs/                            # Схема данных, архитектура, roadmap и риски
test/                            # Unit- и widget-тесты Flutter
```

Ключевые зависимости `pubspec.yaml`: `flutter_riverpod` для состояния, `material_ui` для Material 3, `http` для Open-Meteo, Firebase SDK для Auth/Firestore/FCM/Analytics, `flutter_localizations` + `intl` для RU/EN, `purchases_flutter` для будущей подписки RevenueCat. Полное назначение слоёв, поток данных и правила конфигурации приведены в [docs/architecture.md](docs/architecture.md).

## 2. Схема данных

Основные связи:

```text
users/{uid}
  ├── plantings/{plantingId} ── plant_id ──> plants/{plantId}
  └── devices/{deviceId}

tasks/{taskId} ── uid ──> users/{uid}
               ├─ plant_id ──> plants/{plantId}
               └─ fertilizer_ref ──> fertilizers/{fertilizerId}

diary/{entryId} ── uid + planting_id ──> пользовательская посадка
```

Поля, типы, nullable-ограничения, денормализация, индексы и политика удаления описаны в [docs/firestore-schema.md](docs/firestore-schema.md). Правила доступа находятся в [firestore.rules](firestore.rules), индексы — в [firestore.indexes.json](firestore.indexes.json).

## 3. Главный экран «Сегодня»

Экран реализован в `lib/features/today/presentation/today_screen.dart`. Он содержит выбор даты, поисковый выбор региона, фазу Луны, актуальную погоду и предупреждение, прогресс дня, задачи с чекбоксами, проверенные советы и диагностику питания. Диапазон дат охватывает последние 30 и следующие 16 дней. При каждом выборе Open-Meteo запрашивается заново, а сервисы пересчитывают работы и советы с учётом регионального сдвига сезона, осадков, температуры и ветра. Компоненты используют Material 3, крупные размеры касаний и адаптивную раскладку. Критерии отбора рекомендаций и ссылки на источники приведены в [docs/advice-sources.md](docs/advice-sources.md).

```dart
Checkbox(
  value: task.isCompleted,
  onChanged: (value) {
    ref.read(todayControllerProvider.notifier).toggleTask(
      task.id,
      isCompleted: value ?? false,
    );
  },
)
```

Демонстрационные данные изолированы в `TodayController`; при подключении Firestore их заменяет репозиторий, не меняя виджеты.

## 4. Модуль удобрений

Модели `Fertilizer`, `NpkRatio`, `FertilizerSchedule` и результаты проверок находятся в `lib/features/fertilizers/domain/`. Сервис реализует три обязательные операции:

```dart
final plan = service.generateSchedule(
  plantingDate: DateTime(2026, 5, 1),
  schedules: tomatoSchedules,
);

final grams = service.calculateDose(
  fertilizer: fertilizer,
  areaSquareMeters: 6,
  doseMultiplier: 0.75,
);

final compatibility = service.checkCompatibility([first, second]);
```

Расчёты валидируют площадь и коэффициенты, сортируют график по дате и считают несовместимость симметрично: запрет достаточно указать хотя бы у одного удобрения.

## 5. Лунный календарь

`LunarCalendarService.forDate()` возвращает возраст Луны, одну из восьми фаз, освещённость, направление цикла и рекомендацию по подкормке. Для автономного MVP используется синодическая аппроксимация относительно известного новолуния:

```dart
final lunarDay = const LunarCalendarService().forDate(DateTime.now());
print(lunarDay.fertilizerRecommendation);
```

Аппроксимация подходит для советов по дням, но не для астрономически точного времени смены фаз; переход на проверенные эфемериды указан в рисках.

## 6. Cloud Function

`functions/src/index.ts` содержит ежедневную задачу `generateDailyFertilizerTasks`, запускаемую в 05:00 по Москве. Функция:

1. выбирает активные посадки с `next_fertilizer_on` на текущую или просроченную дату;
2. создаёт задачи с детерминированными ID, поэтому повторный запуск не дублирует данные;
3. пересчитывает ближайшую дату подкормки;
4. отправляет FCM только для новых задач и удаляет невалидные токены.

```bash
cd functions
npm install
npm test
npm run build
firebase deploy --only functions,firestore:rules,firestore:indexes
```

## 7. Карточка «Совет дня по удобрениям»

`FertilizerAdviceCard` позволяет выбрать симптом, показывает вероятную причину, безопасную рекомендацию и обязательное предупреждение. Диагноз представлен типизированной моделью `FertilizerAdvice`, поэтому позже его можно получать из Firestore или Cloud Function без изменения UI.

## 8. Roadmap и риски

План от MVP до v2, критерии готовности, технические риски и способы снижения находятся в [docs/roadmap-and-risks.md](docs/roadmap-and-risks.md). Критичные меры: серверная валидация, идемпотентные задачи, проверенные погодные/астрономические источники, локальный кеш, доступность для аудитории 45+ и отдельная агрономическая верификация рекомендаций.

## Запуск и проверка

Требования: Flutter 3.47+ с Dart 3.13+, Node.js 22, Firebase CLI. Проект проверен на Flutter 3.50.2 и Dart 3.14.2.

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d edge
```

Для Android потребуется установить Android Studio и Android SDK, затем запустить эмулятор и выполнить `flutter run`. Секреты и платформенные Firebase-файлы намеренно исключены из Git.

