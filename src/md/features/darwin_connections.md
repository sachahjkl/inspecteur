# Darwin connections

The Connections page and Mission Control share the socket snapshot. Darwin reports TCP and UDP sockets held by readable processes. It cannot provide a system-wide socket table, unowned sockets, or sockets kept only by the kernel.

Use `proc_listpids`, `proc_pidinfo(PROC_PIDLISTFDS)`, and `proc_pidfdinfo(PROC_PIDFDSOCKETINFO)` on the existing Connections worker. Ventura's [libproc API](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/libsyscall/wrappers/libproc/libproc.h), [record layouts](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/proc_info.h), [descriptor queries](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/kern/proc_info.c), and [socket field population](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/kern/socket_info.c) define the ABI and the limits. IPv4 addresses occupy the last four bytes of the address union. Use the PCB version flags to distinguish IPv4 traffic on a dual-stack socket. Clear the embedded zone word from link-local unicast addresses and report incomplete details. The shared endpoints cannot represent the zone.

A socket belongs to a verified process only if its PID and BSD start time match before and after the descriptor scan. Drop that process's rows if the check fails. The row key describes a descriptor of that process instance. The PCB generation distinguishes reuse when the kernel supplies it. Do not retain opaque kernel handles or use row keys for process actions. Duplicate descriptors and inherited sockets can appear as separate rows.

The shared BSD reader validates the timestamp and the UTF-8 name. Store a terminated copy of that name with the
socket. A missing or invalid name leaves the PID visible and cannot affect identity checks.

XNU can insert a zone in the second word of a scoped IPv6 address. Follow the [Ventura rules](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/netinet6/scope6.c)
for link-local unicast, interface-local multicast and link-local multicast. A unicast-based multicast address
uses the second word for its prefix. Keep that word intact. A removed zone makes the endpoint incomplete.

Keep verified rows when other processes deny access, exit, or return incomplete data. Report restricted or incomplete results even if they contain no sockets. On total failure, discard old rows so the table cannot offer a stale owner. The scan has bounded retries and storage, and checks for cancellation between processes and socket descriptors. It never opens a connection or asks for more privileges.

Build the socket counts, holder ranking, and table projection on the Connections worker. A partial count describes only
observed sockets. Before the first reading or after a failed reading, leave counts out. The network rate is independent
of socket coverage. Group Darwin holders by PID and Unix start time in microseconds. The worker projects the BSD
name verified during the socket scan. Mission Control names and process actions require an exact match in the current
process sample. A PID filter from a verified holder keeps that start time until edited, so a recycled PID cannot
silently change the target. Restore the table cursor by socket ID and check the current row again when a menu action
runs. On Darwin, connection actions operate on one selected socket.

The Connections task reserves its reply before it starts. The busy flag protects the snapshot and reader until
delivery or disposal. A lost reply releases the flag without changing the displayed projection.

Mission Control uses the selected launchd domain's reading. Distinguish stale counts from a fresh list and link to
Services without selecting a job. Startup reports readable LaunchAgent definitions and incomplete access separately.
It does not infer that a definition is enabled or running, or count Login Items that only System Settings can show.
