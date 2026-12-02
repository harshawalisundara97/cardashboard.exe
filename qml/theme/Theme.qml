pragma Singleton
import QtQuick

QtObject {
    readonly property Colors _colors: Colors {}
    readonly property Typography typography: Typography {}
    readonly property Dimensions dimensions: Dimensions {}

    readonly property color background: _colors.background
    readonly property color backgroundTop: _colors.backgroundTop
    readonly property color backgroundBottom: _colors.backgroundBottom
    readonly property color surface: _colors.surface
    readonly property color surfaceElevated: _colors.surfaceElevated
    readonly property color surfaceHighlight: _colors.surfaceHighlight
    readonly property color border: _colors.border
    readonly property color primary: _colors.primary
    readonly property color accent: _colors.accent
    readonly property color glow: _colors.glow
    readonly property color text: _colors.text
    readonly property color secondaryText: _colors.secondaryText
    readonly property color warning: _colors.warning
    readonly property color danger: _colors.danger
    readonly property color success: _colors.success
}
