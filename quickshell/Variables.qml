import QtQuick

QtObject {
    //  Theme mode
    // Toggle this to switch between light and dark palettes.
    readonly property bool darkMode: false
    readonly property bool modernBackdrop: true

    //  Bar palette selection
    //
    // The modern backdrop gradient is always dark, so bar text and icons use
    // the dark palette whenever it is enabled, even if darkMode is off.
    // Panels and popups keep following darkMode.
    readonly property bool barDarkPalette: modernBackdrop || darkMode

    //  Shared text colors
    //
    // Primary text color used across all labels and text elements
    readonly property color textColor: darkMode ? "#E0E0E0" : "#202020"

    // Primary text color for the bar only (see barDarkPalette)
    readonly property color barTextColor: barDarkPalette ? "#E0E0E0" : "#202020"

    // Secondary / muted text
    readonly property color textSecondary: darkMode ? "#909090" : "#666666"

    // Secondary / muted text for the bar only (see barDarkPalette)
    readonly property color barTextSecondary: barDarkPalette ? "#909090" : "#666666"

    //  Bar icon variant ─
    // Icon set variant for icons drawn on the bar (see IconTheme).
    readonly property string barIconVariant: barDarkPalette ? "dark" : "light"

    // Section header text (semi-transparent)
    readonly property color textHeader: darkMode ? "#90FFFFFF" : "#90000000"

    // Placeholder / disabled text
    readonly property color textPlaceholder: darkMode ? "#909090" : "#70000000"

    //  Shared popup colors ─
    // Popup dropdown / card background
    readonly property color popupBackground: darkMode ? "#b1303030" : "#b1e4e7ef"

    // Opaque popup background, for cards shown over a dimmed backdrop where a
    // translucent fill would let the blur underneath show through the card.
    readonly property color popupBackgroundOpaque: darkMode ? "#303030" : "#e4e7ef"

    // Popup dropdown / card border
    readonly property color popupBorder: darkMode ? "#C0909090" : "#c0ffffff"

    // Outer contour border (1px outside card fill)
    readonly property color outerBorderColor: darkMode ? "#90303030" : "#20404040"

    //  Menu colors ─
    // Menu divider / separator line
    readonly property color menuDividerColor: darkMode ? "#33ffffff" : "#33000000"

    //  Widget highlight ─
    // Active/pressed/hovered widget background overlay
    readonly property color widgetHighlight: darkMode ? "#20ffffff" : "#20000000"

    //  Accent ─
    // Active/selected accent fill (toggles, selected items, highlights)
    readonly property color accentColor: "#1071db"

    // Muted/track fill for inactive toggles
    readonly property color accentMuted: "#afb0b5"

    // Foreground (knob/icon) drawn on top of accent fills
    readonly property color accentForeground: "#ffffff"

    //  Shadow ─
    // Drop shadow color
    readonly property color shadowColor: darkMode ? "#80000000" : "#60000000"

    //  Bar colors
    // Top bar background
    readonly property color barBackground: darkMode ? "#b134373f" : "#a0e4e7ef"
    // Bottom bar borderc
    readonly property color barBorder: darkMode ? "#60606060" : "#a0a0a0"

    readonly property color dockBackground: darkMode ? "#b134373f" : "#70e4e7ef"

}
