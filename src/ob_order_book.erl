-module(ob_order_book).
-include("order_book.hrl").

-behaviour(gen_server).

-export([init/1, handle_call/3, handle_cast/2, handle_info/2, 
    terminate/2, code_change/3]).


-export([add_order/4]).


% -spec()

start_link() ->
    gen_server:start_link({local, ?MODULE}, ?MODULE, [], []).

init([]) ->
    AskT = ets:new(asks, [ordered_set, protected, named_table]),
    BidT = ets:new(bids, [ordered_set, protected, named_table]),   
    State = #{
        orders => #{} 
    },
    {ok, State}.


add_order(Side, Price, Qty, UserID) ->
    gen_server:call(?MODULE, {add_order, Side, Price, Qty, UserID}).


handle_call({add_order, Side, Price, Qty, UserID}, _From, State) 
  when is_number(Price), is_number(Qty), Price > 0, Qty > 0 ->
    #{orders := Orders} = State,
    case account_manager:find_user(UserID) of 
        {ok, UserID} ->
            case Side of 

                sell -> 
                    {Order, NewOrders} = make_order(ask, Price, Qty, UserID, Orders),
                    {reply, {ok, {order_ask_added, Order}}, #{orders => NewOrders} = State};

                buy  ->
                    {Order, NewOrders} = make_order(bid, Price, Qty, UserID, Orders),
                    {reply, {ok, {order_bid_added, Order}}, #{orders => NewOrders} = State};

                _ -> 
                    {reply, {error, unknown_side_for_book}, State}
            end
        {error, Reason} -> {reply, {error, Reason}, State}
    end;


make_order(Side, Price, Qty, UserID, Orders) ->
    Id = erlang:unique_integer(),

    NewOrder = #order{
       id = Id,
       side = Side,
       price = Price,
       qty = Qty,
       filled_qty = 0,
       user_id = UserID
    },

    NewOrders = case Side of
        ask -> 
            ets:insert(asks, {{Price, Id}, UserID, Qty, 0}),
            maps:put(Id, NewOrder, Orders);
            
        bid ->
            ets:insert(bids, {{Price, Id}, UserID, Qty, 0}),
            maps:put(Id, NewOrder, Orders)
    end,
    {NewOrder, NewOrders}.



handle_call(_Request, _From, State) ->
    {reply, {error, unknown_request}, State}.

handle_cast(_Msg, State) ->
    {noreply, State}.

handle_info(_Info, State) ->
    {noreply, State}.

terminate(_Reason, _State) ->
    ok.

code_change(_OldVsn, State, _Extra) ->
    {ok, State}.