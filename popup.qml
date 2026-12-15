  // Tray without drawer: the icons that did not fit on the bar.
  PopupCard {
    id: overflowPopup
    anchorItem: root
    owner: root
    bar: root.bar
    open: root.overflowPopupOpen && root.overflowing
    padding: Style.space(8)
    // Up to eight icons in a row; the card's width includes its padding and border.
    contentWidth: overflowPopup.fittedContentWidth(Math.min(Math.max(1, root.overflowItems.length), 8) * root.trayItemExtent + overflowPopup.padding * 2 + Border.left(overflowPopup.borderSpec) + Border.right(overflowPopup.borderSpec))
    contentHeight: overflowPopup.fittedContentHeight(overflowFlow.implicitHeight, Style.space(420))

    Flow {
      id: overflowFlow
      width: parent.width

      Repeater {
        model: root.overflowItems
        TrayItem { inOverflow: true }
      }
    }
  }
