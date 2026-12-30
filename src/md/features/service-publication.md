# Services publication on macOS

The Services worker prepares the rows that the window can display. A generation owns a reference to its immutable
launchd reading and contains the filtered and sorted data indices, fixed rows, and stable ID index. A projection
can share a reading with Go to and with the preceding generation. The window does not scan or copy either generation.
Trame recovers the scroll anchor from the last visible rows and the new ID index.

The worker checks each allocation before it publishes a generation. A failed refresh or projection keeps the last
complete generation of the active domain. A domain change hides it immediately. Coalesce new requests while a
generation is pending. Apply Go to only after the projection matches the requested filter and sort.
Derive the requested domain on the worker from the same manager that owns the reading. Retain the last read result with that domain.
For capture, distinguish a read that has not started, a pending read and a refused read.
Distinguish a pending projection, a failed projection and a complete projection with no visible rows.

Reserve a Trame reply before admitting a request to the Services pool. The worker can publish even when the post
ring is full. A refusal keeps the current generation. A dropped reply frees only its request and releases the
busy flag. Close post admission before joining the pool and keep the application alive through reply disposal.
Retire the previous generation on the Services worker.
