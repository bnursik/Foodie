# BaaS для двух Пользователей: что дают сегодня

Исследование к issue #3. Дата доступа ко всем источникам: **2026-12-02**. Только факты из первоисточников (официальные pricing/docs); это не рекомендация итогового решения.

Курс для пересчёта: **1 USD ≈ 456 KZT** ([Wise, mid-market](https://wise.com/us/currency-converter/usd-to-kzt-rate)). Курс плавает, цифры в KZT округлены и ориентировочны. Бюджет Foodie: ≤5 000 KZT/мес, в идеале 1–2 тыс.

## Сводная таблица

| | Supabase | PocketBase | Firebase | Appwrite | Convex | Nhost |
|---|---|---|---|---|---|---|
| Модель | Managed Postgres + Auth + PostgREST, open source | Один Go-бинарник + SQLite, только self-host | Проприетарный (Firestore, NoSQL) | Open source, Cloud или self-host | Проприетарное облако, бэкенд открыт (FSL) | Postgres + Hasura GraphQL, open source |
| Free: БД | 500 MB, 2 активных проекта | ограничено диском VPS | Firestore 1 GiB, 50K чтений / 20K записей в день | 2 проекта; при превышении лимита проект «замораживается» | 0.5 GB, 1M вызовов функций/мес | 1 GB |
| Пауза при неактивности | через 1 неделю без активности в БД; восстановить можно в течение 1 года | нет (свой сервер) | не описана | через 1 неделю; считается **только активность в Console**, трафик приложения не считается | в документации лимитов не упоминается | через 1 неделю |
| Google OAuth | да | да (OAuth2) | да | да | да (Convex Auth) | да |
| Вход только для двух email | хук Before User Created (Postgres-функция или HTTP), есть на Free | JS/Go-хук `onRecordAuthWithOAuth2Request`, в нём доступны `e.oauth2User` и `e.isNewRecord` | Security Rules по `request.auth.token.email`; blocking functions требуют апгрейда до Identity Platform | (не проверялось) | на уровне функций (не проверялось) | (не проверялось) |
| Серверная логика | Postgres-функции через RPC, триггеры, Edge Functions (Deno; 500K вызовов на Free) | хуки и роуты на JS или Go (как Go-фреймворк) | Cloud Functions **только на Blaze** (не на Spark) | Functions | TS-функции query/mutation/action — основная модель | Postgres-функции, Hasura, Functions (10 на Free) |
| Бэкапы на Free | **нет**; рекомендуют самим делать `supabase db dump` / `pg_dump` | копия `pb_data` или встроенный API бэкапов (ZIP) | managed export и scheduled backups **только на Blaze** | не найдено | ручные бэкапы, не больше 2, хранятся 7 дней; периодические — только Pro | нет |
| Экспорт / уход с платформы | стандартный Postgres-дамп | SQLite-файл | экспорт в формате LevelDB, проприетарная модель данных | open source, можно перенести в self-host | `npx convex export` (ZIP); модель данных и API свои | стандартный Postgres |
| Платный тариф | Pro от $25/мес (≈11 400 KZT), $10 компьюта включено, spend cap по умолчанию | VPS: Hetzner от €5.49/мес (≈2 900–3 200 KZT) | Blaze — оплата по факту использования, бесплатные квоты сохраняются | Pro $25/мес (≈11 400 KZT) | Pro $25 за разработчика в месяц (≈11 400 KZT) | Pro от $25/мес (≈11 400 KZT), $15 компьюта включено |
| Self-host: RAM | минимум 4 GB, рекомендуется 8 GB+ (2–4 ядра, 40 GB+ SSD) | нет официального минимума; для малых машин есть `GOMEMLIMIT` (пример — 512MiB) | нет | минимум 4 GB RAM + 2 GB swap, 2 ядра | официального минимума нет; по умолчанию SQLite, можно Postgres/MySQL | официального минимума не нашёл |

## Подводные камни по каждому варианту

### Supabase
- Пауза считается по активности **в базе** («несколько запросов в день за неделю»), поэтому два ежедневных Пользователя, скорее всего, удержат проект от паузы. Предупреждение приходит письмом примерно за неделю до паузы. Платные проекты на паузу не встают. [pausing](https://supabase.com/docs/guides/platform/free-plan-pausing)
- На Free автоматических бэкапов нет. Ответственность за `db dump` и хранение копий вне платформы лежит на нас. На Pro хранятся ежедневные бэкапы за 7 дней; PITR — от ~$100/мес. [backups](https://supabase.com/docs/guides/platform/backups)
- Pro за $25 — это ≈11 400 KZT, в два с лишним раза больше бюджета. Значит, на практике вариант укладывается в бюджет только на Free или в self-host.
- Self-host требует минимум 4 GB RAM на весь стек; часть сервисов (Realtime, Storage, Edge) можно отключить. Logs & Analytics по умолчанию выключены. [self-hosting](https://supabase.com/docs/guides/self-hosting/docker)
- Хуки Before User Created и Custom Access Token доступны на Free и Pro; хуки MFA и Password — только на Team/Enterprise. [auth hooks](https://supabase.com/docs/guides/auth/auth-hooks), [before-user-created](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook)
- Если доменная логика (снимки нутриентов, формула цели) живёт в Postgres-функциях или RLS, при уходе дамп переносится легко, а вот переписывать логику в Go придётся заново. Edge Functions работают на Deno/TS.

### PocketBase
- Официально: «NOT recommended for production critical applications yet», а обратная совместимость до v1.0 не гарантируется. Текущая версия — v0.43.0. Обновления могут требовать ручных миграций. [docs](https://pocketbase.io/docs/)
- Управляемого облака нет: нужен свой VPS, HTTPS, мониторинг и off-site копии `pb_data`. Для безопасного бэкапа приложение лучше остановить; для больших БД документация предлагает `sqlite3 .backup` + rsync. [production](https://pocketbase.io/docs/going-to-production/)
- Настройки, включая секреты (например, SMTP), по умолчанию хранятся в БД открытым JSON. [production](https://pocketbase.io/docs/going-to-production/)
- Ограничение входа двумя email: хук `onRecordAuthWithOAuth2Request` получает `oauth2User` и `isNewRecord`, в нём можно отклонить запрос. Применяется ли `createRule` при OAuth2-регистрации, документация явно не говорит. [js-event-hooks](https://pocketbase.io/docs/js-event-hooks/), [api-records](https://pocketbase.io/docs/api-records/)
- Логику можно писать на Go, используя PocketBase как фреймворк, — это ближе всего к текущему ADR 0001 (Go). Минус: база — SQLite, а не Postgres.

### Firebase
- На Spark (бесплатном) **нет Cloud Functions и Cloud Storage**. Серверная доменная логика (ADR 0002) требует Blaze, то есть привязанной карты; бесплатные квоты сохраняются. [pricing](https://firebase.google.com/pricing)
- Managed export/import и scheduled backups доступны только на Blaze. Экспорт идёт в формате LevelDB — это не переносимый SQL. [export](https://firebase.google.com/docs/firestore/manage-data/export-import), [backups](https://firebase.google.com/docs/firestore/backups)
- Blocking functions (отказ в регистрации по email) требуют апгрейда до Firebase Auth with Identity Platform. [blocking functions](https://firebase.google.com/docs/auth/extend-with-blocking-functions)
- Firestore — документная NoSQL-база; реляционная модель Foodie (продукты, партии, записи) потребует денормализации. Привязка к платформе здесь самая сильная из всех вариантов.
- Self-host отсутствует.

### Appwrite
- Free-проект встаёт на паузу через 1 неделю. По словам сотрудников Appwrite, неактивностью считается отсутствие **разработки в Console**, а API-трафик живых Пользователей не помогает. Для приложения, которым годами пользуются, но редко трогают в консоли, это критично. [thread](https://appwrite.io/threads/1481574986136158322)
- Лимиты Free (из выдачи поиска по appwrite.io; сама страница pricing рендерится через JS и целиком не извлеклась): 5 GB трафика, 750K выполнений функций, 2 GB хранилища, 75K MAU, 1 БД. При превышении проект «замораживается», а Console переходит в read-only. [pricing](https://appwrite.io/pricing)
- **Education plan через GitHub Student Pack**: 2 проекта с лимитами уровня Pro, без паузы, но только на **6 месяцев**, один раз на аккаунт и только для некоммерческого использования. Если по окончании не выбрать план, организация временно отключается. Для «годов» использования это только временный старт. [education](https://appwrite.io/education), [changelog](https://appwrite.io/changelog/entry/2026-04-07)
- Self-host: минимум 2 ядра, 4 GB RAM и 2 GB swap. [installation](https://appwrite.io/docs/advanced/self-hosting/installation)

### Convex
- Логика пишется на TypeScript (query/mutation/action) и живёт на сервере по умолчанию — это хорошо ложится на ADR 0002. Но отказ от Go и Postgres полный.
- Free: жёсткие лимиты; при превышении новые мутации могут падать. Пауза по неактивности для Free в документации лимитов не упоминается. [limits](https://docs.convex.dev/production/state/limits)
- Бэкапы на Free: только ручные, не больше 2 на деплоймент, хранятся 7 дней. Периодические — только на Pro. [backup-restore](https://docs.convex.dev/database/backup-restore)
- Pro стоит $25 **за разработчика**. [pricing](https://www.convex.dev/pricing)
- Self-host: лицензия FSL — через 2 года код переходит в Apache-2.0, но конкурирующий хостинг запрещён. По умолчанию SQLite, поддерживаются Postgres/MySQL. Convex Auth в self-host настраивается вручную. [self-hosting](https://docs.convex.dev/self-hosting), [README](https://github.com/get-convex/convex-backend/tree/main/self-hosted)

### Nhost
- Free: БД 1 GB, пауза через 1 неделю неактивности, бэкапов нет. Pro от $25. [pricing](https://nhost.io/pricing)
- В центре стоит Hasura GraphQL: логика живёт в Postgres-функциях, Hasura actions или Functions. Это расходится с ADR 0003 (контракт API), если тот предполагает REST.
- Официальных требований к RAM для self-host я не нашёл.

## Сквозные факты
- **Бюджет.** Ни один managed Pro-тариф не укладывается в ≤5 000 KZT: у всех от $25 (≈11 400 KZT). В бюджет попадают только Free-тарифы с их рисками (пауза, отсутствие бэкапов) или self-host на VPS за ≈3 000 KZT.
- **Self-host и RAM.** Supabase и Appwrite требуют от 4 GB RAM. PocketBase (и, вероятно, собственный Go+Postgres) работает на минимальной VPS.
- **GitHub Student Pack.** Из подходящего: Appwrite Education (6 мес), кредит Azure $100, Heroku $13/мес на 24 месяца. [pack](https://education.github.com/pack)
- **Бэкапы.** На бесплатных тарифах managed-платформ автоматических бэкапов нет (у Convex — 2 ручных на 7 дней). Off-site дампы в любом случае придётся делать самим.
