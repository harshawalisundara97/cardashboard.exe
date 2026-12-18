#!/usr/bin/env bash
# Builds a Release SmartCarDashboard.app, bundles the Qt runtime with
# macdeployqt, trims Qt modules the app never imports, ad-hoc signs it and
# writes release/macOS/SmartCarDashboard-macOS.zip.
#
# Usage: scripts/package-macos.sh [path/to/Qt/6.x/macos]
set -euo pipefail

QT_DIR="${1:-$HOME/Qt/6.10.2/macos}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/build/release"
STAGE="$ROOT/build/macpkg/SmartCarDashboard-macOS"
APP="$STAGE/SmartCarDashboard.app"
OUT="$ROOT/release/macOS/SmartCarDashboard-macOS.zip"

echo "==> Release build ($QT_DIR)"
mkdir -p "$BUILD"
(cd "$BUILD" && "$QT_DIR/bin/qmake" "$ROOT/SmartCarDashboard.pro" CONFIG+=release CONFIG-=debug \
    && make -j"$(sysctl -n hw.ncpu)")

echo "==> Stage and deploy Qt"
rm -rf "$ROOT/build/macpkg" && mkdir -p "$STAGE"
cp -R "$BUILD/SmartCarDashboard.app" "$STAGE/"
/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier com.harsha.SmartCarDashboard" "$APP/Contents/Info.plist"
# macdeployqt reports errors for optional SQL driver plugins whose client
# libraries are not installed; those plugins are removed below.
"$QT_DIR/bin/macdeployqt" "$APP" -qmldir="$ROOT/qml" -always-overwrite || true

echo "==> Trim modules the app does not import"
C="$APP/Contents"; Q="$C/Resources/qml"
rm -rf "$C"/Frameworks/{Qt3D*,QtSql,QtVirtualKeyboard*,QtQuickTimeline*,QtQmlLocalStorage,QtQuickDialogs2*,QtQmlXmlListModel,QtStateMachine*,QtQuickEffects,QtQuickVectorImage*,QtWidgets}.framework \
       "$C"/Frameworks/QtQuickControls2{Fusion,Material,Imagine,Universal}.framework \
       "$C"/Frameworks/QtQuickControls2{FluentWinUI3,IOS,MacOS,Fusion,Material,Imagine,Universal}StyleImpl.framework \
       "$C"/PlugIns/{sqldrivers,platforminputcontexts,geometryloaders,renderers,sceneparsers,styles} \
       "$Q"/Qt3D "$Q"/QtQuick/{VirtualKeyboard,Scene2D,Scene3D,Timeline,LocalStorage,Dialogs,NativeStyle,Effects,VectorImage} \
       "$Q"/QtQml/{XmlListModel,StateMachine} \
       "$Q"/QtQuick/Controls/{Fusion,Material,Imagine,Universal,FluentWinUI3,macOS,iOS,designer}
# Drop QML plugin binaries whose module framework was removed, then dangling links.
find "$C/PlugIns/quick" -name '*.dylib' | while read -r lib; do
    otool -L "$lib" | tail -n +2 | awk '{print $1}' | grep '^@rpath/' | while read -r dep; do
        [ -e "$C/Frameworks/${dep#@rpath/}" ] || { rm -f "$lib"; break; }
    done
done
find "$APP" -type l ! -exec test -e {} \; -delete

echo "==> Sign (ad hoc) and zip"
xattr -cr "$STAGE"
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"
cp "$ROOT/release/macOS/README-macOS.txt" "$STAGE/"
mkdir -p "$(dirname "$OUT")" && rm -f "$OUT"
(cd "$(dirname "$STAGE")" && ditto -c -k --norsrc --noextattr --keepParent "$(basename "$STAGE")" "$OUT")
du -h "$OUT"
echo "Done: $OUT"
