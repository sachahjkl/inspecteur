type: Fixed

**Keep opening and closing responsive.** Inspecteur prepares preferences before opening the window.
On quit, the main window and detached windows leave the screen before Inspecteur waits for its workers.
Inspecteur saves the final window placement and cancels any restart if it cannot save the preferences.
It also retries preferences that were not yet queued and reports write errors while readings are paused.
