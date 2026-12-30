# Services on macOS

A command-line domain choice can be locked. Refuse a domain change before clearing the current table or
starting a new request. Keep the table, selection and preference on the same domain.

Inspect loaded launchd jobs in the system domain, the current user's background domain, and the current user's GUI login domain. User and GUI jobs can have the same label. The table, deferred selection, and details use the domain and label together. A registered job with no PID can start on demand; a previous nonzero exit is not a permanent failure.

The supported [launchctl commands](https://keith.github.io/xcode-man-pages/launchctl.1.html) can inspect these domains without a privileged helper. macOS does not document a structured job enumeration for these domains. Treat the human-readable `print` output as a versioned observation: check the returned domain, service table and selected job header. Refuse an unrecognized format. Use absolute arguments and bound each query. Only extract the job label, reported process and exit status, state, and definition path. Do not retain, log or display arguments, environment variables, or raw diagnostics.
In `launchctl print`, spaces align the PID and status. A single tab separates them from the entire label.
This differs from the columns in `launchctl list`. Keep spaces in labels because a service target is one argument.
Only a numeric status reports an exit. A dash and the observed `(pe)` and `(jt)` markers leave the exit unknown.
Do not infer a process state from these markers. Reject extra fields and unrecognized status tokens.
See the [macOS 26.5 sample](https://github.com/osapi-io/gohai/tree/v1.26.0/pkg/gohai/collectors/services/testdata/macos-26.5)
and the [Apple Silicon status samples](https://github.com/mondoohq/mql/pull/13449).
Require a standalone domain close after the services table. A nested close cannot complete the domain.
On a rejected list, report only the parser stage and line number. For an invalid row, count the column tabs without reading their values into the diagnostic.

A job's path, label prefix, or owner does not prove that Inspecteur manages the job. Inspecteur installs no managed jobs. Leave launchd jobs read-only and explain this in their details. Keep copy, process navigation, and reveal of a reported local definition. Inspecteur neither unloads jobs nor changes their launch policy. The Services view does not read a journal or imply that a loaded job is a login item.

Requests run on the Services worker. Keep one in-flight request and coalesce later requests. Apply Go to after the projection matches the current filter and sort.
A failed list refresh keeps the last list and details, and invalidates their use for actions. Read the selected job again when the domain recovers.
Each opening of Job Details needs its own reading, even during pause. Ignore details from an earlier opening, domain or selection.
An action can finish after a tab change if the selected job and domain still match a current reading.
For process navigation, check the sampled process identity before and after the job read. Both checks use the sampler's Unix microsecond start time. A missing start time cannot identify a process.
