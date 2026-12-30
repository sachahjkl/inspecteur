# Process Properties on macOS

Use the existing Properties view, task lifecycle and history. General uses BSD process
metadata and an independently permitted executable query. A parent PID does not
prove the parent's current identity. The Permissions tab shows effective and real
owner IDs and the selected process's resource limits when it is Inspecteur itself.
Darwin `getrlimit` has no target PID. Do not present Inspecteur's limits for another
process. Do not read arguments, environment, task memory or authentication data.

Use libproc thread IDs and native scheduler state, CPU time and priority. A thread
can exit between enumeration and detail queries. Keep readable rows and mark partial
results. List file descriptors with their native kind. Do not resolve descriptor names
after enumeration: the descriptor number can be reused. Bound list size and retry
a full buffer before calling it partial. Apply list filters on the Properties worker.
Pass one page at a time to the toolkit so the view does not index all descriptors.

Verify `(PID, BSD start time)` in Unix microseconds before and after each read.
Use the sampler's timestamp validation and include unreaped processes in both BSD
queries. Use the verified BSD state in the title and General, including zombie state.
Discard the result if the identity changes or cannot be verified. A missing sampler
row triggers an immediate worker read. Hide old details and history while it runs.
Discard any in-flight result from before the row disappeared. The absent row alone
does not prove exit: a zombie can still have a valid BSD identity.
Treat a missing process, a denied query and unavailable data as separate outcomes.
No read gains privileges. Keep shared history graphs, with a resident-memory series
only when the sampler supplies one under that name.

Sources: Ventura [libproc.h](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/libsyscall/wrappers/libproc/libproc.h),
[proc_info.h](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/proc_info.h),
[thread accounting](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/osfmk/kern/bsd_kern.c),
[proc.h](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/proc.h)
and [resource.h](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/resource.h).
