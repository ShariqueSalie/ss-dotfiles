import Quickshell
import QtQuick

// Power menu -> toggles the SAL1E Power Menu (github.com/ShariqueSalie/ss-dotfiles/tree/main/vendor/sal1e-powermenu).
// Goes through sal1e-power-menu so the button also works when the menu's
// quickshell process is not running.
BarButton {
    iconSrc: "../shared/icons/power.svg"
    onClicked: {
        Quickshell.execDetached(["bash", "-c",
            Quickshell.env("HOME") + "/.config/sal1e/scripts/sal1e-power-menu"])
    }
}
