# Хостинг: актуальные условия бесплатных и дешёвых вариантов

Тикет: #4. Дата сбора фактов: **2026-12-02**. Это факты для решения, а не само решение.

Нагрузка: Docker (Go API + Postgres + Caddy), нужно ≥2 ГБ RAM, бюджет ≤5000 KZT/мес (лучше 1–2k).
Фронтенд — Cloudflare Pages, ночной `pg_dump` в Cloudflare R2.

Курс на 2026-12-02 (open.er-api.com): **1 USD ≈ 454 KZT, 1 EUR ≈ 494 KZT**. Все суммы в KZT примерные,
без учёта комиссии банка за конвертацию и без налогов.

## Сводная таблица

| Вариант | Что даёт под нашу нагрузку | KZT/мес | Сколько длится бесплатное | Главный подвох |
|---|---|---|---|---|
| Oracle Always Free (A1 Arm) | 1 VM до 2 OCPU / 12 ГБ, 200 ГБ диска | 0 | Бессрочно («for the life of the account») | Отказ карты при регистрации; «out of host capacity»; удаление простаивающих VM |
| Azure for Students | $100 кредита. Бесплатные (12 мес) VM — только 1 ГБ RAM; VM на 4 ГБ (B2pls_v2) ≈ $28/мес | 0 пока есть кредит; 4 ГБ VM съест $100 за ~3.5 мес | 12 мес, продление повторной регистрацией (пока студент) | Нет бесплатной VM с ≥2 ГБ; кончился кредит — подписка отключается |
| Heroku + Student Pack | $13/мес кредита: Basic dyno ($7, 0.5 ГБ) + Postgres Essential-0 ($5, 1 ГБ) = $12 | 0 первые 24 мес; потом ≈ 5450 | 24 мес, один раз, без повторной подачи | Не VM: нет своего Postgres/Caddy в контейнере; 0.5 ГБ на dyno; после 2 лет выше бюджета |
| Hetzner CX23 | 2 vCPU / 4 ГБ / 40 ГБ, 20 ТБ трафика, IPv4 включён | €5.99 ≈ 2960 | Нет | На 2026-12-02 **недоступен к заказу** («currently unavailable») |
| Hetzner CAX11 (Arm) | 2 vCPU / 4 ГБ / 40 ГБ | €6.49 ≈ 3200 | Нет | Тоже недоступен (вся линейка Cost-Optimized) |
| Hetzner CPX12 | 1 vCPU / 2 ГБ / 40 ГБ (EU) | €9.99 ≈ 4930 | Нет | Доступная замена, но на границе бюджета |
| Fly.io | shared-cpu 2 ГБ $13.39; 1 ГБ $6.70; Managed Postgres от $4 | 1 ГБ + MPG ≈ 4860; 2 ГБ ≈ 6080 | Нет (стартовые $1/$5 кредита) | Нужна карта; 2 ГБ уже выше бюджета |
| Railway Hobby | $5/мес, включает $5 usage; RAM ≈ $10/ГБ·мес | ≈ 2270–4500+ (зависит от RAM) | Trial $5 на 30 дней | Оплата за фактическое RAM; 1 ГБ постоянно = $10 сверх подписки |
| DigitalOcean | Student Pack-кредит больше не значится | — | — | Ушёл из Student Pack (вторичный источник: июль 2026) |

## Oracle Cloud Always Free (Ampere A1)

- **Лимит A1 сейчас:** 1 500 OCPU-часов и 9 000 ГБ-часов в месяц, что для Always Free-тенанси
  «equivalent to 2 OCPUs and 12 GB of memory». Одна VM 2 OCPU/12 ГБ или две по 1 OCPU/6 ГБ.
  Внимание: старые гайды в интернете пишут «4 OCPU / 24 ГБ» — по текущей документации это уже не так. [1]
- **Диск:** 200 ГБ блочного хранилища суммарно (boot + block), минимум boot ~47–50 ГБ; 5 бэкапов томов. [1]
- **Трафик:** 10 ТБ исходящего в месяц. [1]
- **Только домашний регион**, выбирается при регистрации и не меняется; ресурсы вне его платные. [1]
- **Capacity:** ошибка «out of host capacity» = временно нет свободных A1 в домашнем регионе. Официальные
  советы: другой availability domain, повторить позже, или перейти на Pay As You Go
  («Oracle doesn't charge for Always Free resources after you upgrade»). [1]
- **Удаление простаивающих VM:** Oracle может забрать Always Free VM, если за 7 дней одновременно
  95-й перцентиль CPU < 20 %, сеть < 20 % и память < 20 % (память — только для A1). [1]
  Наш трекер на двоих почти всё время простаивает, так что CPU и сеть будут ниже порога. Защищает
  только память: Postgres + Go + Caddy вряд ли займут 20 % от 12 ГБ (2.4 ГБ). Это реальный риск.
  В документации не сказано, распространяется ли это правило на аккаунты Pay As You Go. В сообществе
  принято считать, что переход на PAYG его снимает, но первичным источником это не подтверждено.
- **Карта при регистрации:** принимают Visa/Mastercard/Amex/Discover и дебетовые карты с логотипом,
  которые не требуют PIN; делается временное авторизационное списание, деньги потом возвращаются. [2]
  Часть стран не может получить промо через сайт — им предлагают обращаться в Sales. [2]
  На форумах Oracle частые причины отказа: предоплаченные, виртуальные и одноразовые карты, а также
  расхождение адреса/имени с данными карты; отказ показывается общей фразой «We're unable to complete
  your sign up». [3] Обходные пути (по отзывам, не официально): физическая кредитная карта крупного банка,
  данные в точности как в карте, без VPN, другая карта при повторной попытке.
- **Arm (aarch64):** нужны образы под arm64. У Go, Postgres и Caddy они есть.

## Azure for Students

- **$100 кредита на 12 месяцев, карта не нужна;** нужно быть 18+, очно учиться и подтвердить статус
  университетской почтой. [4][5]
- **Продление:** FAQ Microsoft пишет: «You can renew your subscription after one year» — нужно заново
  оформить оффер, пока ты студент. [5] При этом страница условий оффера называет его «non-renewable».
  Источники противоречат друг другу; более свежий и более конкретный — FAQ. [4][5]
- **Кончился кредит или прошли 12 месяцев:** подписку отключают, ресурсы выводят из эксплуатации;
  на апгрейд до pay-as-you-go даётся 90 дней. [5]
- **Какие VM бесплатны 12 месяцев:** по 750 часов B1s, B2pts v2 (Arm) и B2ats v2 (AMD). [6]
  У них **по 1 ГБ RAM** (B2pts_v2 — 2 vCPU / 1 GiB, 20 % базовой производительности CPU) [7], то есть
  требование ≥2 ГБ не выполняется — разве что со swap и на свой риск.
- **VM, которые подходят, платные и списываются с кредита** (Linux, West Europe, розничный прайс
  на 2026-12-02): B2pls_v2 (2 vCPU Arm / 4 ГБ) ≈ $28.0/мес, B2als_v2 (2 vCPU / 4 ГБ) ≈ $31.5/мес,
  B1ms (1 vCPU / 2 ГБ) ≈ $17.5/мес — без диска и публичного IP. [8] $100 хватит примерно на 3–5 месяцев.
- Отдельно 12 месяцев бесплатно даются 750 ч Azure Database for PostgreSQL Flexible Server (32 ГБ). [6]
- Условие использования: «education… noncommercial research… develop, test, and demonstrate» —
  для личного некоммерческого проекта формально подходит. [5]

## Heroku + GitHub Student Developer Pack

- **$13/мес кредита на 24 месяца** ($312 всего); неиспользованное за месяц сгорает; один период на
  студента, повторно не дают; нужны 18+ и **карта**; всё, что сверх $13, списывается с карты. [9]
- Кредит покрывает dyno, Heroku Postgres и Key-Value Store, но не сторонние аддоны. [9]
- **Dyno:** Eco — $5, 0.5 ГБ, засыпает после 30 мин без трафика (первый запрос после этого медленный);
  Basic — $7, 0.5 ГБ, работает постоянно. [10] ≥2 ГБ в пределах кредита не получить, но Go API в 0.5 ГБ
  обычно помещается: требование «2 ГБ» касается VM, на которой живёт ещё и Postgres.
- **Postgres:** Essential-0 — $5, 1 ГБ, 20 соединений, до 4 ч простоя в месяц, неанонсированное
  обслуживание и автоматические обновления версии. [11]
- **Docker:** деплой через Container Registry / `heroku.yml` поддерживается, но файловая система эфемерная,
  `VOLUME` не поддерживается, нужно слушать `$PORT`, контейнеры не видят друг друга по сети. [12]
  Значит, Postgres в контейнере и Caddy не нужны и невозможны: TLS и роутинг делает Heroku,
  БД — управляемый Heroku Postgres.
- **После 24 месяцев:** Basic + Essential-0 = $12/мес ≈ 5 450 KZT — выше бюджета; Eco + Essential-0
  = $10 ≈ 4 540 KZT.

## Hetzner Cloud

- **CX23:** 2 vCPU / 4 ГБ / 40 ГБ SSD / 20 ТБ трафика (EU), €5.99/мес (€0.0096/ч) без НДС, цена с IPv4. [13]
  **На 2026-12-02 помечен «This product is currently unavailable. Please check back later».** [13]
  По вторичным источникам, вся линейка Cost-Optimized (CX/CAX) недоступна с сентября 2026 из-за нехватки
  старого железа, а в июне 2026 цены подняли; уже работающие серверы продолжают работать. [14]
- **Доступные замены (Regular Performance):** CPX12 — 1 vCPU / 2 ГБ / 40 ГБ, €9.99 (≈ 4 930 KZT);
  CPX22 — 2 vCPU / 4 ГБ / 80 ГБ, €16.99 (≈ 8 390 KZT). [15]
- **Локации:** Фалькенштайн, Нюрнберг, Хельсинки, Ашберн, Хиллсборо, Сингапур. [13]
- **Оплата:** Visa/Mastercard/AMEX/UnionPay, PayPal (только вручную), банковский перевод; SEPA только
  для EUR. «We do not offer all payment options in every country» — список зависит от страны аккаунта.
  Валюта аккаунта (EUR или USD) выбирается один раз. Оплата постфактум, раз в месяц. [16]
- **Верификация:** у нового клиента могут попросить скан паспорта или предоплату своей картой. [17]
  Отдельного запрета для Казахстана в документации не нашлось; итог проверки — только при регистрации.

## Другие варианты (кратко)

- **Fly.io:** shared-cpu-1x 1 ГБ — $6.70/мес, 2 ГБ — $13.39; Managed Postgres от $4 (Developer);
  тома — $0.15/ГБ; выделенный IPv4 — $2/мес; карта обязательна. [18]
- **Railway:** Hobby $5/мес, включает $5 usage; RAM ≈ $10/ГБ·мес, vCPU ≈ $20/мес, диск $0.15/ГБ;
  на бесплатном плане сервисы засыпают; Trial — $5 на 30 дней без карты. [19]
- **DigitalOcean:** на странице Student Pack на 2026-12-02 его нет, а страница DO для студентов не упоминает
  оффер. [20] По вторичным данным, программа закрыта 7 июля 2026. [21]
- **Appwrite** (BaaS, есть в Student Pack): Education-план, эквивалент $40/мес, на 6 месяцев. [20]

## Если бэкенд уйдёт в BaaS

- **PocketBase (self-hosted):** один бинарник на Go + SQLite, без внешних зависимостей; можно запускать
  за Caddy или в Docker с volume `/pb/pb_data`; бэкап — копия `pb_data` или встроенные бэкапы в
  S3-совместимое хранилище (то есть R2). [22] Отдельный Postgres не нужен, по памяти укладывается
  в сотни МБ. Значит, хватит маленькой VM: Oracle A1, Hetzner CPX12, даже Azure B2pts_v2 с 1 ГБ.
  Хостинг-развилка остаётся той же, просто требования ниже. Текущая версия — 0.x (0.43.0), до 1.0.
- **Supabase Cloud:** VM не нужна вообще. Free — 500 МБ БД, 2 активных проекта,
  **проект ставится на паузу после 1 недели без активности**; Pro — от $25/мес ≈ 11 350 KZT (выше бюджета),
  включает $10 compute-кредита и 7 дней бэкапов. [23] Если двое пользуются ежедневно, пауза не грозит,
  но после отпуска возможна. Ночной `pg_dump` в R2 на Free придётся запускать снаружи (например, cron в CI).

## Источники (доступ 2026-12-02)

1. Oracle — Always Free Resources: https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm
2. Oracle — Sign Up for Free Oracle Cloud Promotion: https://docs.oracle.com/en-us/iaas/Content/GSG/Tasks/signingup_topic-Sign_Up_for_Free_Oracle_Cloud_Promotion.htm
3. Oracle Forums — signup issues (пример): https://forums.oracle.com/ords/apexds/post/signup-issues-with-oracle-cloud-free-tier-account-7894
4. Azure for Students — offer terms: https://azure.microsoft.com/en-us/pricing/offers/ms-azr-0170p/
5. Microsoft Learn — Azure Education Hub FAQ: https://learn.microsoft.com/en-us/azure/education-hub/azure-dev-tools-teaching/program-faq
6. Azure for Students — landing: https://azure.microsoft.com/en-us/free/students/
7. Microsoft Learn — Bpsv2 series sizes: https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/bpsv2-series
8. Azure Retail Prices API (westeurope, Consumption, Linux): https://prices.azure.com/api/retail/prices
9. Heroku — GitHub Students offer: https://www.heroku.com/github-students/
10. Heroku Dev Center — Dyno Types: https://devcenter.heroku.com/articles/dyno-types
11. Heroku Dev Center — Heroku Postgres Plans: https://devcenter.heroku.com/articles/heroku-postgres-plans
12. Heroku Dev Center — Container Registry & Runtime: https://devcenter.heroku.com/articles/container-registry-and-runtime
13. Hetzner — Cost-Optimized cloud: https://www.hetzner.com/cloud/cost-optimized/
14. Вторичный: bitdoze, Hetzner Cloud Pricing 2026: https://www.bitdoze.com/hetzner-cloud-cost-optimized-plans/
15. Hetzner — Regular Performance cloud: https://www.hetzner.com/cloud/regular-performance/
16. Hetzner Docs — Payment overview: https://docs.hetzner.com/general/billing-and-account-management/billing-at-hetzner/payment-overview/
17. Hetzner Docs — Fraud prevention FAQ: https://docs.hetzner.com/general/security-and-identify/fraud-prevention-faq/
18. Fly.io — Pricing: https://docs.fly.io/about/pricing
19. Railway — Pricing: https://railway.com/pricing
20. GitHub Student Developer Pack: https://education.github.com/pack
21. Вторичный: поисковая сводка о выходе DigitalOcean из Pack; первичного объявления не найдено. Ср. https://www.digitalocean.com/github-students
22. PocketBase — Going to production: https://pocketbase.io/docs/going-to-production/
23. Supabase — Pricing: https://supabase.com/pricing
24. Курс валют: https://open.er-api.com/v6/latest/USD (обновлено 2026-12-02 00:02 UTC)
