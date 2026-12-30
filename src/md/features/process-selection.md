# Process selection and actions

The row order is a projection of one sample and one view request. The selection refers to that order. Keep the same
generation when only cell values change. Across a replacement, keep the visible selected identities and the cursor.
Never treat a selection rank or a recycled PID as identity.
The macOS projection assigns a row ID only after comparing the full start stamp. The packed tree key is not sufficient.
A process without a start stamp has no persistent row identity and cannot receive an action.
Install a reading with its row projection so a displayed row never indexes a different sample.

Trame's fixed rows represent Select All and ranges without listing selected IDs in the window. An action takes a
selection snapshot and retains its row generation while a worker resolves the targets. Tree actions use the sampled
parent links, including hidden descendants; collapsing a row changes the table, not the process tree. Reject stale
selection preparation. After confirmation, use exactly the captured targets and recheck each identity before dispatch.
A refusal on one target does not stop the other targets.
The confirmation previews a bounded list and counts all targets. An unavailable or protected target is excluded before confirmation.

The process palette retains the published projection while the worker builds its answer. The launchd palette retains its
snapshot and discards an answer after a domain or reading change. Reveal clears the filter and opens the sampled group or
ancestry before it selects an exact process.

Linux pins a process with a pidfd. Windows checks the creation time on a process handle. macOS checks the libproc
start stamp immediately before sending to a PID. macOS does not expose a pidfd; the identity read and signal are two
system calls. Do not retry with elevated privileges or offer process affinity on macOS.
