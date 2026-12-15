"""Turns Omarchy's Tray.qml into the tray without a drawer.

Usage: patch.py Tray.qml overflow.qml popup.qml out.qml
Every piece of Omarchy's code that is replaced must be found exactly as many
times as expected; otherwise nothing is written and the reason is printed.
"""
import pathlib
import sys

src, overflow, popup, out = (pathlib.Path(p) for p in sys.argv[1:5])
s = src.read_text()


def swap(old, new, count=1):
    global s
    found = s.count(old)
    if found != count:
        sys.exit(f"expected {count} of this, found {found}: {old.strip().splitlines()[0]}")
    s = s.replace(old, new)


# The drawer is always out: no growing on hover, no shrinking after.
swap("  readonly property bool drawerOpen: expanded || holdOpen\n",
     "  readonly property bool drawerOpen: true\n")

# The icons that fit stay on the bar; the rest go to the popup (overflow.qml).
swap('  readonly property var drawerItems: bucket("drawer")\n', overflow.read_text())

# The arrow is there only while some icons do not fit.
swap("readonly property int chevronWidth: root.hasDrawer ?", "readonly property int chevronWidth: root.overflowing ?")
swap("readonly property int chevronHeight: root.hasDrawer ?", "readonly property int chevronHeight: root.overflowing ?")
# With no arrow, the icons start where the arrow was, not one slot further.
swap("x: root.fixedAtStart ? 0 : expandIcon.width\n", "x: root.fixedAtStart ? 0 : horizontalTrayRoot.chevronWidth\n")
swap("y: root.fixedAtStart ? 0 : expandIcon.height\n", "y: root.fixedAtStart ? 0 : verticalTrayRoot.chevronHeight\n")
swap('          text: root.fixedAtStart ? "\\uf054" : "\\uf053"\n', '          text: "\\uf078"\n', 2)
swap("""          onPressed: function(button) {
            if (button === Qt.LeftButton || button === Qt.RightButton) root.managePopupOpen = !root.managePopupOpen
          }
""", """          visible: root.overflowing
          onPressed: function(button) {
            if (button === Qt.LeftButton) root.toggleOverflow()
            else if (button === Qt.RightButton) {
              root.overflowPopupOpen = false
              root.managePopupOpen = !root.managePopupOpen
            }
          }
""", 2)

# On a clear bar the bar's text has a color of its own, the one that reads on
# the wallpaper, while popups keep the theme's. A recolored (symbolic) icon
# takes the first on the bar and the second in the popup; Omarchy's tray gives
# it the theme's color in both, which vanishes on a light wallpaper.
swap("""    required property var icon
    readonly property bool symbolic: root.iconIsSymbolic(icon)
""", """    required property var icon
    property color tint: root.foreground
    readonly property bool symbolic: root.iconIsSymbolic(icon)
""")
swap("""      color: root.foreground
      visible: trayIconRoot.symbolic
""", """      color: trayIconRoot.tint
      visible: trayIconRoot.symbolic
""")
swap("""      height: Style.bar.iconSize
      icon: trayItemRoot.modelData.icon
""", """      height: Style.bar.iconSize
      icon: trayItemRoot.modelData.icon
      tint: !trayItemRoot.inOverflow && root.bar ? root.bar.barForeground : root.foreground
""")

swap("""  function close() {
    managePopupOpen = false
""", """  function close() {
    overflowPopupOpen = false
    managePopupOpen = false
""")

# An icon in the popup opens its menu under the tray, in place of the popup.
swap("""    function displayMenu(mouse) {
      root.openTrayMenu(trayItemRoot.modelData, trayItemRoot, mouse)
    }
""", """    property bool inOverflow: false

    function displayMenu(mouse) {
      if (inOverflow) {
        root.overflowPopupOpen = false
        root.openTrayMenu(trayItemRoot.modelData, root, { x: 0, y: root.height })
      } else {
        root.openTrayMenu(trayItemRoot.modelData, trayItemRoot, mouse)
      }
    }
""")

swap("  QsMenuOpener {\n    id: trayMenuOpener\n", popup.read_text() + "\n  QsMenuOpener {\n    id: trayMenuOpener\n")

out.write_text(s)
