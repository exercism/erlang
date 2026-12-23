# Hints

## General

- Processes only communicate by [passing messages][message-passing].
  Think of your ships as independent beings, not as objects with methods.
- A ship can keep its state, such as its messages or the fleet registry, in the arguments of a recursive [receive][receive] loop.
- To get an answer from a ship, include your own process ID in the message, then wait for the reply.

## Monitoring your fleet

- A [link][links] is a connection between two processes, in both directions.
  When one of them dies, the other receives an exit signal.
- By default, an exit signal also terminates the process that receives it.
  A process that calls [`process_flag(trap_exit, true)`][process-flag] receives an `{'EXIT', Pid, Reason}` message instead.
- Only the process itself can change its own flags or links, so the command ship has to make these calls inside its own loop.
- The exit message contains a process ID, not a name, so the registry has to let you find a ship by its process ID.
- A replacement ship must be registered and linked too, or its loss will go unnoticed.

## Authenticating messages

- [`make_ref/0`][make-ref] creates a unique reference.
- Both ships need to know a reference before they can use it to authenticate a message.
- Never trust a message whose reference is unknown to the receiving ship.

[message-passing]: https://www.erlang.org/doc/system/conc_prog.html#message-passing
[receive]: https://www.erlang.org/doc/system/expressions.html#receive
[links]: https://www.erlang.org/doc/system/ref_man_processes.html#links
[process-flag]: https://www.erlang.org/doc/apps/erts/erlang.html#process_flag/2
[make-ref]: https://www.erlang.org/doc/apps/erts/erlang.html#make_ref/0
