# Beddo

Приложение для заявок на производство и экспорта номенклатуры на маркетплейсы (Ozon, WB, MVideo).

## Локальный запуск

```bash
cd /Users/admin/Documents/apps/beddo
bin/setup
bin/dev
```

## Вход

- email: `admin@beddo.local`
- password: `beddo123`

## Деплой

Kamal 2, домен `beddo.teletri.ru`, сервер `176.53.161.40`.

```bash
bin/kamal setup
bin/kamal deploy
```

## Следующие шаги

- импорт заказов Ozon/WB через API
- заполнение Excel-шаблонов Ozon/WB
- доработка UI по образцу t2
