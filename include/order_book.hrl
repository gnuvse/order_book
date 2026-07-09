% order_book.hrl

-record(order {
    id,
    side,
    price,
    qty,
    filled_qty = 0,
    user_id
    }).