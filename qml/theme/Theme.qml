pragma Singleton
import QtQuick

// Design tokens for the cockpit. `accent` follows the active drive mode and
// `motionScale` follows the Reduce Motion setting; both are bound in Main.qml.
QtObject {
    id: theme

    // Surfaces
    readonly property color background: "#05070B"
    readonly property color backgroundTop: "#0A0E16"
    readonly property color backgroundBottom: "#030406"
    readonly property color surface: "#0E121A"
    readonly property color surfaceElevated: "#151A24"
    readonly property color glassTop: "#10FFFFFF"
    readonly property color glassBottom: "#06FFFFFF"
    readonly property color glassFill: "#0AFFFFFF"
    readonly property color glassHover: "#14FFFFFF"
    readonly property color glassStroke: "#14FFFFFF"
    readonly property color glassHighlight: "#26FFFFFF"
    readonly property color divider: "#10FFFFFF"

    // Text
    readonly property color text: "#EEF2F7"
    readonly property color textSecondary: "#8E98AB"
    readonly property color textTertiary: "#5A6477"

    // Semantic
    property color accent: "#6FD3FF"
    readonly property color charge: "#3EE08F"
    readonly property color regen: "#46E3B0"
    readonly property color warning: "#FFB547"
    readonly property color danger: "#FF5A64"
    readonly property color cool: "#5AB8FF"
    readonly property color warm: "#FF8A4C"
    readonly property color lightBeam: "#E8F4FF"

    function accentFor(mode) {
        switch (mode) {
        case "Eco": return "#4BE3A0"
        case "Sport": return "#FFB04A"
        case "Performance": return "#FF4F6E"
        default: return "#6FD3FF"
        }
    }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    function temperatureColor(celsius) {
        return celsius < 20.5 ? cool : (celsius > 23.5 ? warm : "#C9D6E8")
    }

    // Typography
    // Avenir Next / Helvetica Neue ship with macOS; Windows uses its system UI font.
    readonly property string fontFamily: Qt.platform.os === "windows" ? "Segoe UI" : "Avenir Next"
    readonly property string numberFamily: Qt.platform.os === "windows" ? "Segoe UI" : "Helvetica Neue"
    readonly property int sizeHero: 148
    readonly property int sizeDisplay: 60
    readonly property int sizeTitle: 30
    readonly property int sizeHeading: 20
    readonly property int sizeBody: 15
    readonly property int sizeCaption: 12
    readonly property int sizeMicro: 10

    // Large numerals (hero speed, battery, temperatures, stat values) use the
    // GPU curve rasterizer: the default distance-field renderer distorts thin
    // strokes at large sizes. Body and caption text keep the default renderer.
    readonly property int displayTextRenderType: Text.CurveRendering

    // Spacing & shape
    readonly property int spacingXs: 4
    readonly property int spacingSm: 8
    readonly property int spacingMd: 12
    readonly property int spacingLg: 16
    readonly property int spacingXl: 24
    readonly property int spacingXxl: 32
    readonly property int radiusSm: 10
    readonly property int radiusMd: 16
    readonly property int radiusLg: 22
    readonly property int radiusXl: 28
    readonly property int navRailWidth: 92
    readonly property int statusBarHeight: 50

    // Motion
    property real motionScale: 1.0
    readonly property int durFast: 160 * motionScale
    readonly property int durMed: 320 * motionScale
    readonly property int durSlow: 650 * motionScale
}
