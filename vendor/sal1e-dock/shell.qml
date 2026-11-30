//@ pragma UseQApplication

import Quickshell
import qs.DockApp

// Entry point of the SAL1E Dock. Start it with:
//
//   qs -p ~/.local/share/sal1e-dock
//
// and control it over IPC (qs ipc show lists the functions):
//
//   qs -p ~/.local/share/sal1e-dock ipc call dock toggle
ShellRoot {
    // Creates the dock window only while the dock is enabled in its config.json.
    DockLoader {}
}
