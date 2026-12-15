  // Tray without drawer: every icon is on the bar at all times. Only when the
  // right side of the bar would run into the widgets around the clock do the
  // icons that do not fit move into a popup, opened by an arrow.
  readonly property var unpinnedItems: bucket("drawer")
  readonly property int shownCount: {
    var all = unpinnedItems.length
    if (vertical || trayRoom < 0) return all
    var fixed = pinnedItems.length * trayItemExtent + sectionExtent
    if (fixed + all * trayItemExtent <= trayRoom) return all
    // One slot goes to the arrow.
    return Math.max(0, Math.min(all, Math.floor((trayRoom - fixed) / trayItemExtent) - 1))
  }
  // The hidden icons are the ones next to the arrow.
  readonly property var drawerItems: shownCount >= unpinnedItems.length ? unpinnedItems
    : (fixedAtStart ? unpinnedItems.slice(0, shownCount) : unpinnedItems.slice(unpinnedItems.length - shownCount))
  readonly property var overflowItems: shownCount >= unpinnedItems.length ? []
    : (fixedAtStart ? unpinnedItems.slice(shownCount) : unpinnedItems.slice(0, unpinnedItems.length - shownCount))
  readonly property bool overflowing: overflowItems.length > 0
  property bool overflowPopupOpen: false
  onOverflowingChanged: if (!overflowing) overflowPopupOpen = false

  function toggleOverflow() {
    managePopupOpen = false
    trayMenuOpen = false
    overflowPopupOpen = !overflowPopupOpen
  }

  // The length of bar the tray may take: from the widgets after the clock to
  // the screen edge, less the other widgets of the tray's section. -1 while
  // it is not known; then nothing is hidden. The bar gives a widget no word
  // on this, so the tray finds the two sections in the bar itself: the one it
  // sits in, and "centerEnd", the one that ends the group around the clock.
  property real trayRoom: -1
  property Item ownSection: null
  property Item clockEndSection: null

  function findSections() {
    var own = null, top = root
    for (var p = root.parent; p; p = p.parent) {
      if (!own && p.region === "right" && "keys" in p) own = p
      top = p
    }
    ownSection = own
    clockEndSection = own ? findClockEnd(top, 0) : null
    measureRoom()
  }

  function findClockEnd(item, depth) {
    if (!item || depth > 40) return null
    if (item.region === "centerEnd" && "keys" in item && item.parent
        && item.parent.active !== false && item.parent.besideRight !== true) return item
    var kids = item.children
    for (var i = 0; kids && i < kids.length; i++) {
      var found = findClockEnd(kids[i], depth + 1)
      if (found) return found
    }
    return null
  }

  // The tray's own length cancels out: when it shrinks, its section starts
  // that much later, so the result does not change with what it decides.
  function measureRoom() {
    if (!ownSection || !clockEndSection || vertical) {
      trayRoom = -1
      return
    }
    var sectionStart = ownSection.mapToItem(null, 0, 0).x
    var clockEnd = clockEndSection.mapToItem(null, clockEndSection.width, 0).x
    var others = ownSection.width - root.width
    var room = sectionStart + ownSection.width - clockEnd - others - trayItemExtent / 2
    if (Math.abs(room - trayRoom) >= 1) trayRoom = room
  }

  onParentChanged: sectionFinder.restart()
  onWidthChanged: Qt.callLater(measureRoom)
  Timer {
    id: sectionFinder
    interval: 300
    running: true
    onTriggered: root.findSections()
  }
  // A section found once can be replaced when the bar is rebuilt.
  Timer {
    interval: 5000
    running: true
    repeat: true
    onTriggered: if (!root.ownSection || !root.clockEndSection) root.findSections(); else root.measureRoom()
  }
  Connections {
    target: root.ownSection
    function onXChanged() { Qt.callLater(root.measureRoom) }
    function onWidthChanged() { Qt.callLater(root.measureRoom) }
  }
  Connections {
    target: root.clockEndSection
    function onXChanged() { Qt.callLater(root.measureRoom) }
    function onWidthChanged() { Qt.callLater(root.measureRoom) }
  }
