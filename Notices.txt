            
        account_manager

        user (simple_one_for_one)
            State = #{
                orders,
                name,
                userid,
                balance,
                stock_balance
            },

            % API
            send_order(Price) -> {ok, order_sended} | {error, Reason} # Send order to order_book
            addtitional_funcs(get_data)

        
        logger
            get
            log
            dump

        balance_db

        tcp/http_handler
            post
            get
            update
            delete

Компонент	Тип процесса	Ответственность
TCP/HTTP Listener	gen_server	Принимает подключения, auth
User Handler	gen_server (по одному на клиента)	Сессия клиента, WebSocket/REST
Order Book	gen_server	Стакан: bids, asks, матчинг
Account Manager	gen_server	Балансы пользователей
Logger	gen_server	Асинхронная запись событий
Mnesia	База данных	Персистентность стакана и балансов