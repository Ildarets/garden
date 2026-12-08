# Финальная схема Firestore

## Общие соглашения

- `timestamp` — Firestore Timestamp в UTC.
- Локальная календарная дата дополнительно хранится как `string` в формате `YYYY-MM-DD`.
- Ссылки представлены стабильными строковыми ID. Это упрощает офлайн-кеш и миграции.
- Обязательные поля помечены `required`; `nullable` означает явное `null`.
- Пользовательские данные всегда содержат `uid`, даже если документ лежит в подколлекции пользователя. Это упрощает collection-group запросы и аудит.

## `users/{uid}`

| Поле | Тип | Ограничение / смысл |
|---|---|---|
| `display_name` | `string?` | не более 120 символов |
| `region_code` | `string` | required, код региона приложения |
| `climate_zone` | `string` | required, справочный ID |
| `soil_type` | `string` | required, enum: `clay`, `loam`, `sandy`, `peat`, `unknown` |
| `garden_type` | `string` | required, enum: `organic`, `traditional` |
| `timezone` | `string` | required, IANA, например `Europe/Moscow` |
| `locale` | `string` | required, `ru` или `en` |
| `my_plants` | `array<string>` | быстрый фильтр каталога; источник истины — `plantings` |
| `notification_settings` | `map` | `{tasks: bool, weather: bool, quiet_start: string, quiet_end: string}` |
| `subscription_tier` | `string` | `free` или `premium`; изменяет только доверенный backend |
| `created_at` | `timestamp` | required |
| `updated_at` | `timestamp` | required |

### `users/{uid}/plantings/{plantingId}`

Конкретная посадка культуры пользователя.

| Поле | Тип | Ограничение / смысл |
|---|---|---|
| `uid` | `string` | required, равен родительскому uid |
| `plant_id` | `string` | required -> `plants/{plantId}` |
| `bed_name` | `string` | required, до 80 символов |
| `planting_date` | `string` | required, локальная дата `YYYY-MM-DD` |
| `area_sqm` | `number` | required, `> 0` |
| `active` | `bool` | required |
| `growth_phase` | `string` | required, справочный код фенологии |
| `next_fertilizer_on` | `string?` | индексируемая ближайшая дата |
| `schedule_version` | `number` | версия правил, по которым рассчитан график |
| `created_at` | `timestamp` | required |
| `updated_at` | `timestamp` | required |

### `users/{uid}/devices/{deviceId}`

| Поле | Тип | Ограничение / смысл |
|---|---|---|
| `token` | `string` | required, FCM registration token |
| `platform` | `string` | `ios` или `android` |
| `notifications_enabled` | `bool` | required |
| `updated_at` | `timestamp` | required |

`deviceId` — хеш токена, чтобы повторная регистрация не создавала дубликаты.

## `plants/{plantId}`

| Поле | Тип | Ограничение / смысл |
|---|---|---|
| `name` | `map<string,string>` | required, локализованные названия |
| `family` | `string` | required |
| `type` | `string` | enum: `vegetable`, `fruit`, `herb`, `flower`, `siderate` |
| `planting_dates` | `map<string,map>` | регион -> `{start: string, end: string}` |
| `care_schedule` | `array<map>` | `{id, type, days_after_planting, priority, description}` |
| `fertilizer_schedule` | `array<map>` | `{id, phase, days_after_planting, fertilizer_id, dose_multiplier, method, note}` |
| `companion_plants` | `array<string>` | ID совместимых культур |
| `incompatible_plants` | `array<string>` | ID несовместимых культур |
| `soil_requirements` | `map` | `{ph_min: number, ph_max: number, types: array<string>}` |
| `schedule_version` | `number` | required, растёт при изменении правил |
| `updated_at` | `timestamp` | required |

Элементы расписания вложены, потому что читаются вместе с культурой и меняются редко. При превышении лимита документа 1 MiB расписания переносятся в подколлекцию.

## `fertilizers/{fertilizerId}`

| Поле | Тип | Ограничение / смысл |
|---|---|---|
| `name` | `map<string,string>` | required |
| `type` | `string` | `organic` или `mineral` |
| `npk_ratio` | `map` | `{nitrogen: number, phosphorus: number, potassium: number}` |
| `application_method` | `array<string>` | `root`, `foliar` |
| `dosage_per_sqm` | `number` | граммы базового продукта на м², `> 0` |
| `safety_notes` | `map<string,string>` | required |
| `incompatible_with` | `array<string>` | ID удобрений; сервис проверяет связь в обе стороны |
| `active` | `bool` | required |
| `updated_at` | `timestamp` | required |

## `tasks/{taskId}`

| Поле | Тип | Ограничение / смысл |
|---|---|---|
| `uid` | `string` | required -> `users/{uid}` |
| `planting_id` | `string` | required -> посадка пользователя |
| `plant_id` | `string` | required -> `plants/{plantId}` |
| `date` | `timestamp` | required, начало локального дня в UTC |
| `date_key` | `string` | required, `YYYY-MM-DD` пользователя |
| `type` | `string` | `sow`, `transplant`, `water`, `fertilize`, `treat`, `prune`, `mulch`, `harvest` |
| `description` | `string` | required |
| `lunar_status` | `string?` | сохранённый контекст совета |
| `priority` | `string` | `low`, `normal`, `high`, `critical` |
| `priority_rank` | `number` | `0..3`, требуется для корректной сортировки по важности |
| `fertilizer_ref` | `string?` | required для `fertilize` -> `fertilizers/{id}` |
| `schedule_entry_id` | `string?` | правило, породившее задачу |
| `completed_at` | `timestamp?` | `null`, пока задача не выполнена |
| `rescheduled_from` | `string?` | предыдущая задача при переносе |
| `source` | `string` | `system`, `user`, `weather` |
| `created_at` | `timestamp` | required |
| `updated_at` | `timestamp` | required |

Для системных задач ID детерминирован: `uid_plantingId_type_scheduleEntryId_plannedDateKey`. При догоняющем запуске `date_key` становится текущей датой, а исходный срок записывается в `rescheduled_from`. Повторный cron делает `set(..., merge: true)` и не создаёт дубль.

## `diary/{entryId}`

| Поле | Тип | Ограничение / смысл |
|---|---|---|
| `uid` | `string` | required |
| `planting_id` | `string` | required |
| `plant_id` | `string` | required |
| `photo_urls` | `array<string>` | Storage download URLs, максимум 10 |
| `note` | `string` | до 10 000 символов |
| `date` | `timestamp` | required |
| `harvest_kg` | `number?` | `>= 0` |
| `fertilizer_used` | `map?` | `{fertilizer_id: string, dose_grams: number}` |
| `created_at` | `timestamp` | required |
| `updated_at` | `timestamp` | required |

## Связи и удаление

- удаление пользователя запускает callable/trigger, который удаляет `plantings`, `devices`, его `tasks`, `diary` и Storage-файлы;
- удаление культуры или удобрения запрещено: справочник переводится в `active: false`, чтобы исторические ссылки оставались валидными;
- Cloud Function использует Admin SDK и обходит rules; входные справочники публикуются только административным pipeline;
- обязательные composite indexes зафиксированы в `firestore.indexes.json`.

