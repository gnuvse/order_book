order_book
=====

An OTP application

Компонент	Тип процесса	Ответственность
TCP/HTTP Listener	gen_server	Принимает подключения, auth
User Handler	gen_server (по одному на клиента)	Сессия клиента, WebSocket/REST
Order Book	gen_server	Стакан: bids, asks, матчинг
Account Manager	gen_server	Балансы пользователей
Logger	gen_server	Асинхронная запись событий
Mnesia	База данных	Персистентность стакана и балансов

order_book/
├── include/
│   └── order_book.hrl    ← общие определения
├── src/
│   ├── ob_order_book.erl
│   ├── ob_account_manager.erl
│   └── ...
├── test/
│   └── ...
└── rebar.config




Build
-----

    $ rebar3 compile
