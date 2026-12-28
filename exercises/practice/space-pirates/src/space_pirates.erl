-module(space_pirates).

-export([start_command_ship/0, spawn_pirate_ship/2, ship_exists/2, create_mission_ref/0,
         send_message/3, message_received/2, get_last_message/2, enable_distress_beacon/1,
         link_ships/2, destroy_ship/2, get_last_distress_signal/1, enable_auto_replacement/2,
         count_ships_by_name/2, get_ship_by_name/2, send_distress_signal/4,
         get_distress_signal_by_ref/2, create_auth_ref/2, send_authenticated_message/4,
         authenticate_message/2]).


start_command_ship() -> undefined.

spawn_pirate_ship(_CommandShip, _Name) -> undefined.

ship_exists(_CommandShip, _Name) -> undefined.

create_mission_ref() -> undefined.

send_message(_FromShip, _ToShip, _Message) -> undefined.

message_received(_Ship, _Ref) -> undefined.

get_last_message(_Ship, _Ref) -> undefined.

enable_distress_beacon(_CommandShip) -> undefined.

link_ships(_ShipA, _ShipB) -> undefined.

destroy_ship(_Ship, _Reason) -> undefined.

get_last_distress_signal(_CommandShip) -> undefined.

enable_auto_replacement(_CommandShip, _Enable) -> undefined.

count_ships_by_name(_CommandShip, _Name) -> undefined.

get_ship_by_name(_CommandShip, _Name) -> undefined.

send_distress_signal(_Ship, _CommandShip, _Ref, _Message) -> undefined.

get_distress_signal_by_ref(_CommandShip, _Ref) -> undefined.

create_auth_ref(_FromShip, _ToShip) -> undefined.

send_authenticated_message(_FromShip, _ToShip, _AuthRef, _Message) -> undefined.

authenticate_message(_Ship, _AuthRef) -> undefined.
