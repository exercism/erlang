-module(space_pirates_tests).

-include_lib("eunit/include/eunit.hrl").

'1_command_ship_can_be_started_test_'() ->
    {"Command ship can be started and is a valid process",
     ?_assertMatch(Pid when is_pid(Pid), space_pirates:start_command_ship())}.

'2_pirate_ship_can_be_spawned_with_a_name_test_'() ->
    {"A pirate ship can be spawned with a name and returns a valid process ID",
     ?_test(begin
        CommandShip = space_pirates:start_command_ship(),
        PirateShip = space_pirates:spawn_pirate_ship(CommandShip, "Black Pearl"),
        ?assert(is_pid(PirateShip)),
        ?assertEqual(true, space_pirates:ship_exists(CommandShip, "Black Pearl"))
     end)}.

'3_mission_references_are_unique_test_'() ->
    {"Mission references are created as unique references",
     ?_test(begin
        Ref1 = space_pirates:create_mission_ref(),
        Ref2 = space_pirates:create_mission_ref(),
        ?assert(is_reference(Ref1)),
        ?assert(is_reference(Ref2)),
        ?assertNotEqual(Ref1, Ref2)
     end)}.

'4_ships_can_send_and_receive_messages_test_'() ->
    {"Ships can send and receive messages with a mission reference",
     ?_test(begin
        CommandShip = space_pirates:start_command_ship(),
        ShipA = space_pirates:spawn_pirate_ship(CommandShip, "Stellar Blade"),
        ShipB = space_pirates:spawn_pirate_ship(CommandShip, "Crimson Raider"),
        MissionRef = space_pirates:create_mission_ref(),
        Message = "Coordinates to treasure: Sector 7G",
        ?assertEqual(ok, space_pirates:send_message(ShipA, ShipB, {MissionRef, Message})),
        wait_until(fun() -> space_pirates:message_received(ShipB, MissionRef) end),
        ?assertEqual(true, space_pirates:message_received(ShipB, MissionRef)),
        ?assertEqual(Message, space_pirates:get_last_message(ShipB, MissionRef))
     end)}.

'5_command_ship_can_enable_distress_beacon_test_'() ->
    {"Command ship can enable distress beacon to trap exit signals",
     ?_test(begin
        CommandShip = space_pirates:start_command_ship(),
        ?assertEqual(ok, space_pirates:enable_distress_beacon(CommandShip))
     end)}.

'6_command_ship_is_notified_when_a_ship_is_destroyed_test_'() ->
    {"When a ship is destroyed, the command ship receives an exit signal",
     ?_test(begin
        CommandShip = space_pirates:start_command_ship(),
        space_pirates:enable_distress_beacon(CommandShip),
        PirateShip = space_pirates:spawn_pirate_ship(CommandShip, "Doomed Vessel"),
        Signal = {ship_lost, "Doomed Vessel", "Hit by asteroid"},
        ?assertEqual(ok, space_pirates:link_ships(CommandShip, PirateShip)),
        ?assertEqual(ok, space_pirates:destroy_ship(PirateShip, "Hit by asteroid")),
        wait_until(fun() -> space_pirates:get_last_distress_signal(CommandShip) =:= Signal end),
        ?assertEqual(Signal, space_pirates:get_last_distress_signal(CommandShip))
     end)}.

'7_command_ship_can_replace_destroyed_ships_test_'() ->
    {"Command ship can automatically replace destroyed ships",
     ?_test(begin
        CommandShip = space_pirates:start_command_ship(),
        space_pirates:enable_distress_beacon(CommandShip),
        space_pirates:enable_auto_replacement(CommandShip, true),
        OriginalShip = space_pirates:spawn_pirate_ship(CommandShip, "Replaceable"),
        space_pirates:link_ships(CommandShip, OriginalShip),
        ?assertEqual(1, space_pirates:count_ships_by_name(CommandShip, "Replaceable")),
        space_pirates:destroy_ship(OriginalShip, "Battle damage"),
        wait_until(fun() ->
            Ship = space_pirates:get_ship_by_name(CommandShip, "Replaceable"),
            is_pid(Ship) andalso Ship =/= OriginalShip
        end),
        ?assertEqual(1, space_pirates:count_ships_by_name(CommandShip, "Replaceable")),
        NewShip = space_pirates:get_ship_by_name(CommandShip, "Replaceable"),
        ?assert(is_pid(NewShip)),
        ?assertNotEqual(OriginalShip, NewShip)
     end)}.

'8_distress_signals_include_references_test_'() ->
    {"Distress signals include unique references for tracking",
     ?_test(begin
        CommandShip = space_pirates:start_command_ship(),
        space_pirates:enable_distress_beacon(CommandShip),
        PirateShip = space_pirates:spawn_pirate_ship(CommandShip, "Imperiled"),
        Ref = make_ref(),
        Signal = {distress, "Imperiled", "Under attack", Ref},
        ?assertEqual(ok, space_pirates:send_distress_signal(PirateShip, CommandShip, Ref, "Under attack")),
        wait_until(fun() -> space_pirates:get_distress_signal_by_ref(CommandShip, Ref) =:= Signal end),
        ?assertEqual(Signal, space_pirates:get_distress_signal_by_ref(CommandShip, Ref))
     end)}.

'9_messages_must_be_authenticated_test_'() ->
    {"Messages between ships must be properly authenticated with references",
     ?_test(begin
        CommandShip = space_pirates:start_command_ship(),
        ShipA = space_pirates:spawn_pirate_ship(CommandShip, "Sender"),
        ShipB = space_pirates:spawn_pirate_ship(CommandShip, "Receiver"),
        AuthRef = space_pirates:create_auth_ref(ShipA, ShipB),
        ?assertEqual(ok, space_pirates:send_authenticated_message(ShipA, ShipB, AuthRef, "Secret plans")),
        wait_until(fun() -> space_pirates:authenticate_message(ShipB, AuthRef) end),
        ?assertEqual(true, space_pirates:authenticate_message(ShipB, AuthRef)),
        FakeRef = make_ref(),
        ?assertEqual(ok, space_pirates:send_authenticated_message(ShipA, ShipB, FakeRef, "Fake message")),
        timer:sleep(50), % Leave a wrong solution time to accept the fake message
        ?assertEqual(false, space_pirates:authenticate_message(ShipB, FakeRef))
     end)}.

%% Ships handle messages asynchronously, so check repeatedly for up to a second.
%% If the condition never holds, the assertion that follows reports the failure.
wait_until(Condition) ->
    wait_until(Condition, erlang:monotonic_time(millisecond) + 1000).

wait_until(Condition, Deadline) ->
    case Condition() =:= true orelse erlang:monotonic_time(millisecond) >= Deadline of
        true -> ok;
        false ->
            timer:sleep(10),
            wait_until(Condition, Deadline)
    end.
