# Process publication

A process projection borrows a reading. The window owns the pending reading until rows for the latest request are
ready. Admission refusal, stale completion and preparation failure cannot consume the reading. The last display stays
valid. A newer reading can replace a pending reading when no worker borrows it.

The window tries admission between builds. A bounded retry timer also runs during pause. When the retry budget expires,
the request enters a failed state. A new reading or a new view request starts a new budget.

One worker returns data through a single completion slot. The wake carries no data and cannot block on the window's
post queue. The window joins the chores before detaching its displayed rows. Refused retirement stays with the
window until a worker accepts it. The shutdown worker releases any remaining rows and readings.

A filter or reveal records the selection version when requested. A later selection change takes precedence over that
request's automatic selection. If the rows change, the worker projects that selection by stable row ID. If the rows
stay the same, publication leaves the selection alone. If the selection changes again, only the selection projection
needs to run again.
