# Machine publication and Performance controls

A refused process list leaves the last process generation and its selection in place. Mark those rows stale until a new
generation reaches the window. Clear the worker's process rate baselines so the next successful list starts a new interval.

The worker can still publish a complete machine snapshot when the process list fails, even before the first process
generation. Successful process generations still install together with their rows. A machine-only install does not touch
process rows, ranking or selection. The reading takes the displaced machine data back to the worker for reclamation.

The Performance selection follows the disk or interface name that keys its history. Resolve that name in the sorted incoming
inventory before exchanging snapshots. If the device is absent, show the CPU page. The Metal inventory on supported
hosts is fixed once enumeration succeeds.

The window owns the CPU chart cursor. Select the newest point when entering pause. A later reading must not reset a point
the user chose while paused.

An account cache entry owns its text. If allocating that text fails, leave the entry absent so the next scheduled lookup can
retry.
