# Action targets

The command form captures its target when Trame asks for the initial value. That hook runs when the form opens,
including forms opened by native commands. A sample can publish before the next build, so that build is too late.

Set Priority compares the selected process's full PID and start stamp when the form is submitted. The same process
can move to a different row. A new selection, a recycled PID and an unknown start stamp cannot authorize an action.
Send a Signal uses the same rule for a single process. For groups and multiple selections, it requires the original
reading and selection. Resolving all those identities in the form would require a pass over the rows.
On Windows, Startup Type requires the original service reading and selection. Refresh Speed and Launchd Domain
do not act on selected rows.

Confirmations and workers keep the captured target values. The native worker rechecks identity before it acts.
An action owns its requested targets only after allocation succeeds. The action queue never receives an empty request.

On macOS, each new target resolution supersedes the last, even if the queue refuses the new request.
The submitting thread reports admission failures. Only the current request can report a resolution failure.
An accepted job reserves delivery before admission and owns its snapshot until delivery or disposal.
Confirmation reports a refusal to queue the signal. Once accepted, the signal uses the exact confirmed identities.

Suspend and Resume read the state and verify the start stamp from the same BSD record.
A process that has ended or been replaced, an access denial and an unreadable state have distinct results.
The signal worker checks identity again before dispatch.

An icon request owns its name and pixels until delivery or disposal. Linux and Windows keep a task ticket after admission.
On macOS, the [two read places](darwin_process_sampling.md) track admission before dispatch. A refusal or loss allows another
request. A delivered missing icon is cached.
