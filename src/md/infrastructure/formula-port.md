# Pure-Formula Port

This document records the design decisions behind the pure-Formula implementation (`src_fm/`, `build.fm`, `tests_fm/`) built on `gui_toolkit`'s Formula stack (`gt:*`).

## Purpose

The Formula port runs Inspecteur as one static executable with zero Odin, C, Rust, or Zig dependencies. It keeps the core invariants of the Odin application: never block the interface thread, compute rates on the neutral side, and do no per-frame work proportional to process count.

## Design Decisions

- **Double-buffered snapshots (`snapshots: [2]Monitor_Snapshot`)**: The interface thread owns `active_slot`. A `gt:tasks` worker writes exclusively into `1 - active_slot` while `refresh_in_flight` is true. On completion, the interface thread swaps `active_slot`, computes deltas, and rebuilds view indices once. This removes per-frame locking and per-refresh heap allocation.
- **Streaming procfs reads**: Linux virtual files in `/proc` report size `0` to `stat` and `lseek`. `read_proc_file` reads with repeated `linux.read_bytes` calls into a fixed worker buffer instead of calling `os.read_entire_file` on Linux. Directory enumeration uses `os.list_directory` on a worker-owned scratch arena.
- **Counters on workers, rates on the neutral side**: Workers fill raw tick counters (`utime`, `stime`, aggregate `Cpu_Ticks`). The interface thread computes aggregate and per-process CPU percentages when adopting a snapshot, matching each process by `(pid, starttime)` so a reused PID never spikes.
- **Strict O(N) tree build and O(N log N) sorting**: `monitor_rebuild_views` runs only when a fresh snapshot arrives, the filter text changes, or the sort order changes. Process sorting uses `formula:sort.pdq_sort`. Parent-child tree construction uses an open-addressed PID hash table, intrusive child/sibling arrays, and an iterative DFS with a `tree_visited` guard so malformed parent cycles always terminate.
- **Safe shutdown**: `monitor_shutdown` calls `tasks.pool_cancel_and_wait` on the monitor channel before freeing `Monitor_Store`. Workers cannot touch freed memory on exit.
- **Deterministic headless mode**: `--frames=N`, `--seed=N`, and `--bench` run strictly with `headless = true` in `gt:host`. Tests never open an OS window.

## Refused Alternatives

- **Per-frame sorting or filtering**: Sorting 5,000 processes inside `app_build` adds milliseconds to every frame. Precomputing `visible_keys`, `socket_keys`, and `tree_rows` keeps layout and draw under 100 microseconds per frame.
- **Recursive tree traversal**: Deep process chains or synthetic cycles can overflow the call stack. Iterative DFS over flat arrays in `Monitor_Store` uses fixed memory.
- **Formatting small scratch buffers through `format.format_arena`**: `strings.String_Builder` starts at a 64-byte minimum allocation. Compact IPv4/port and PID formatters write directly into caller byte slices so small buffers never fail.

## State Machines

- **Snapshot refresh**: `Idle` (`refresh_in_flight == false`) -> submit job to inactive slot (`In_Flight`) -> `pool_poll` returns -> swap `active_slot`, update 120-sample `History_Ring`, mark `view_dirty = true` -> `Idle`.
- **Tree collapse**: Collapsed PIDs live in a flat set (`collapsed_pids`). Toggling a parent updates the set and rebuilds `tree_rows` and `tree_idx` immediately.

## Subtleties

- `/proc/<pid>/stat` process names (`comm`) can contain spaces and nested parentheses. `parse_proc_pid_stat` splits on the first `(` and the last `)` in the line.
- `Inspecteur_App` embeds the double-buffered 8,192-process store (~6 MB) and must always be allocated with `os.memory_allocate`, never on the call stack.
- `monitor_send_signal` refuses PID `<= 1` and the current process PID. Synthetic `--seed` runs simulate signals with a warning toast instead of issuing `SYS_KILL`.
