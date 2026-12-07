import QtQuick
import Quickshell

QtObject {
    id: root

    readonly property var theme: Variables {}

    readonly property string variant: root.theme.darkMode ? "dark" : "light"

    // `variantOverride` is optional: pass "light" or "dark" to bypass the
    // variant selected by Variables.darkMode.
    function path(name, variantOverride) {
        const variant = variantOverride || root.variant;

        // Image treats a bare leading "/" as relative to the QML base URL, so
        // the absolute filesystem path has to be wrapped in a file:// URL.
        return "file://" + Quickshell.shellPath("icons/" + variant + "/" + name + ".svg");
    }
}
