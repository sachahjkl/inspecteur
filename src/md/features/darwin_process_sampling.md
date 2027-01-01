# Darwin process sampling

The shared sampler owns rates and histories. The Darwin worker reuses the Libproc PID buffer and Mach timebase.
As in `std:os`, the PID buffer is limited to 4 MiB. Connections keeps its stricter limit of 32,768 PIDs.
Apply each limit before allocation. A callback that checks only the system call can let the buffer grow past that limit.
After sizing, the worker can read the list up to three times. If the buffer fills, grow it up to the byte limit.
A full buffer at the limit gives no complete list. A failed list leaves the last sample intact.
The worker sorts and deduplicates PIDs before the merge.
If Libproc reports `ESRCH` during measurement, omit that PID. Do not retry a query for that PID after `ESRCH`.
A different creation stamp on a subsequent query also ends the observation. Neither result identifies a replacement.
A denied BSD read leaves only the PID. It cannot inherit identity, history or action permissions.
If a later sample verifies the PID, learn the process and start its rates from that sample.

Processes, Properties, Services and Connections use the BSD record and Libproc bindings from `std:sys/darwin`.
They share one conversion to Unix microseconds. A short read, an invalid timestamp or a mismatched PID cannot identify a
process. A socket owner name is display text from that same verified record.

The portable metadata API allocates its PID list and does not return the creation stamp or task counters.
The task-all record gives Inspecteur the task counters and their BSD identity in one call.
The creation stamp is Unix microseconds, as in Trame's `process_start_time`.
Keep a BSD-only row if task data is refused. Recheck the stamp around separate Libproc reads, including the executable query.
Use the registered name, the BSD command name or the verified executable's last path component, in that order.
The table marks an absent name as unavailable. Do not query arguments or environment.
Look up only the account name and keep bounded ownership because the sampler borrows it.

Use physical footprint for Darwin's main memory column. It is the kernel's memory charge to a process and includes compressed memory. Resident bytes describe memory currently resident and can include shared pages. Neither counter is private bytes. Track availability separately from zero and require two consecutive CPU totals for a rate. Disk I/O comes from per-process storage byte counters; a refused reading breaks the rate baseline.

Match an app by its verified bundle executable. Check path length and UTF-8 before passing a path to Core Foundation.
Read the bundle's metadata dictionary on the sampling worker without adding a bundle to Core Foundation's global cache.
Keep the exact bundle path as the catalog identity so installed copies stay separate.
Read the Finder icon for the exact bundle path. A short chore dispatches the read to GCD because IconServices can block indefinitely.
Each instance admits two reads. This lets a second read proceed when one stalls and bounds the work that can outlive the window.
Reserve a cache entry and a Trame reply before submitting. Keep the name and pixels on the heap, outside the cache and frame.
The reader has no owner pointer or application context. Only the interface consumes a delivered reply and creates the texture.
Cache a missing icon so the next visible row can use the freed place. A refusal or loss leaves the name eligible on a later frame.
On shutdown, release the cache's claims before withdrawing the hosts. Disconnect the closed post queues without waiting for GCD.
The reply disposes of a late result without delivery or a wake. The shared grouping code attaches children to their app.
The demo supplies its own catalog keys and counter availability. It does not read local bundles.

The common process tab displays these readings. The previous monitor's fixed pages, time conversion and rate state are removed.

Sources: Ventura [libproc.h](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/libsyscall/wrappers/libproc/libproc.h), [proc_info.h](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/proc_info.h), [proc.h](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/proc.h), [resource.h](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/resource.h), [CFBundle](https://developer.apple.com/documentation/corefoundation/cfbundle).
