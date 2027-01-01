# The install's choices

Inspecteur installs itself with trame's setup (`src/setup.fm`, the toolkit's docs/setup.md). Its own boxes are
the parts of the integration that it offers: each box is tied to its part, so with an install there it shows what the
system has, and what is ticked is what Install writes.

## The boxes

- **Inspecteur in the terminal (on the PATH)**, on at first. On Windows the console launcher `inspecteur.com` goes
  with it (the build embeds it), so `inspecteur --status` in cmd or PowerShell gives its output and its exit code.
- **Open Ctrl+Shift+Esc and Task Manager with Inspecteur (in place of Task Manager)**, off at first, on Windows only,
  with "Everyone on this computer": Task Manager is the machine's, so it runs the install for everyone, which is in
  Program Files where only an administrator writes. With "Only me" the box is off and says why. The toolkit's
  `Part.Task_Manager` does the work; its reasons are in trame's src/md/features/default-task-manager.md and
  install-scope.md. Linux has no system task manager and no shortcut that the system owns: no box.

The words of the task manager's box are Windows' (`SETUP_TASK_MANAGER_WORDS`, system_windows.fm): Task Manager is a
name of that system.

## A start from Task Manager

Windows starts the Debugger of taskmgr.exe, the install for everyone, with taskmgr's path and options after it.
`main.fm` calls `setup.task_manager_start` before anything else: taskmgr's arguments are taken away, and the start
is the plain one.

- Elevated (an administrator's Ctrl+Shift+Esc: Windows elevates taskmgr.exe with no prompt), Inspecteur is restricted by
  the toolkit (trame's src/md/features/elevated-process.md): its Installation and Updates pages say why they do
  nothing, "Open file location", a link or a terminal open nothing, and its title says "(Administrator)".
- A start from Task Manager never offers the install (`Run_Options.from_task_manager`): who presses Ctrl+Shift+Esc wants
  a task manager, not a setup dialog.

Refused: mapping taskmgr's options (`/7 /startup` from the Startup apps' link) to a section. Their numbers are not
documented and change between versions of Windows; a wrong guess opens a section that the person did not ask for.

## Updates

Initialize Setup before starting the updater on Linux and Windows. For a Setup install, Trame records the new
version during placement. The interface reads the resulting status to offer restart.

## Shutdown

After the last build, capture the main placement and withdraw all hosts before detaching Setup. Detach on the
interface thread while the views, renderer and preferences still exist, even if opening the window failed.
This removes the preference watch and vendor texture before their owners go away. Finish on a worker with the same
Install and keep the window state alive until its direct publishers return. Release queued reader results without
building frames. Keep the native hosts and render surfaces alive until retirement.
The main thread pumps native completions without builds while a worker stops the publishers and saves preferences.
The final worker finishes detached storage, releases the profile endpoint and ends the program session.
Begin and finish main host retirement on the interface thread, including after a failed launch attachment.
If retirement must wait, wait on the shutdown worker and keep pumping native completions.
Arm Trame's watchdog before withdrawing the hosts or detaching Setup. Keep one 10-second deadline through
native destruction and final cleanup. Each worker inherits that deadline. A refused admission leaves the close state
untouched, and a retry uses the original deadline. If the admitted shutdown expires, exit with status 124.
Start an installed copy or a requested update restart only after the profile endpoint is released.
Cancel either launch if the final preference save fails, even if the interface already reported the write failure.
