//@ pragma UseQApplication

import Quickshell
import qs.PowerApp

// Entry point of the SAL1E Power Menu. Start it with:
//
//   qs -p ~/.local/share/sal1e-powermenu
//
// and control it over IPC (qs ipc show lists the functions):
//
//   qs -p ~/.local/share/sal1e-powermenu ipc call power toggle
ShellRoot {
    PowerWindow {}
}
