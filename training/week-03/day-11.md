Day 11 — Asynchronous & Stream Architecture

- Asynchronous architecture
- Broadcast streams
- Stream controllers
- Lifecycle management
- Compact state-table prompting
- Building a reactive Stream engine
- Verifying controller disposal to prevent memory leaks

Future - produces one result. one time operation. EX - API Fetch.
strams - produces multiple values over time. continous updates. EX - Live task Updates

stream emits/ produce multiple value overtime and listen() will receive them.

How do we manually control what values stream emits. that's where StreamController comes in.

1. What is StreamController?
   A StreamController allows us to:

- Add values to a Stream.
- Send errors.
- Close the Stream.
- Control when data is emitted.

Single subscription stram or broadcast stream.
Important difference
Single-subscription Broadcast
Listeners One Multiple
Multiple consumers No Yes
Typical use One data consumer Shared events
Controller StreamController() StreamController.broadcast()

Operation Responsibility
subscription.cancel() Stops one listener from receiving events
controller.close() Stops the controller from emitting future events and closes the stream

5. AI technique for Day 11: Compact State-Table Prompting
   This is the special AI/token-efficiency technique mentioned in your PDF.

Instead of explaining a complex asynchronous feature in paragraphs, describe it using a State Transition Table.
This table gives an AI agent a precise contract before it writes code.
