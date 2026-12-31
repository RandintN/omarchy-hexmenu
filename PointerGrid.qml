import QtQuick
import qs.Commons
import qs.Commons as Commons
import "Grid.js" as Grid

// The pointer grid: draws the quarters of the current area and turns keys into
// Hyprland expressions, or into a drag once both of its ends are picked.
FocusScope {
  id: root

  property var options: Grid.DEFAULTS
  // Where this screen starts in Hyprland's layout.
  property real screenX: 0
  property real screenY: 0

  signal dispatched(string expression)
  signal finished()
  // In place of finished(): the drag has to wait until the grid is gone.
  signal dragged(var command)

  property bool running: false
  property var grid: Grid.start(1, 1)
  property var dragFrom: null
  property bool moved: false

  readonly property bool armed: Grid.nextClicks(grid, options)
  readonly property bool lookahead: !armed && Math.min(grid.area.width, grid.area.height) / 4 >= 26
  readonly property color line: armed ? Commons.Color.urgent : Commons.Color.accent
  readonly property color badge: Util.alpha(Commons.Color.menu.background, 0.85)

  function begin() {
    grid = Grid.start(width, height)
    dragFrom = null
    moved = false
    running = true
    dispatched(Grid.remember())
    keys.forceActiveFocus()
  }

  // Closes without clicking and puts the cursor back.
  function cancel() {
    if (!running) return
    if (moved) dispatched(Grid.restore())
    finish()
  }

  function finish() {
    running = false
    dragFrom = null
    finished()
  }

  function target() { return { x: screenX + grid.cursor.x, y: screenY + grid.cursor.y } }

  function show(next) {
    grid = next
    moved = true
    dispatched(Grid.move(target()))
  }

  function click(button) {
    if (dragFrom) {
      if (button !== "left") return
      running = false
      dragged(Grid.drag(dragFrom, target()))
      dragFrom = null
      return
    }
    dispatched(Grid.click(target(), button))
    finish()
  }

  function toggleDrag() {
    if (dragFrom) { click("left"); return }
    dragFrom = target()
    // The other end can be anywhere, so the grid starts over.
    grid = Grid.start(width, height)
  }

  function pickQuarter(index, modifiers) {
    var next = Grid.select(grid, index)
    if (modifiers & Qt.ShiftModifier || modifiers & Qt.ControlModifier || Grid.arrived(next, options)) {
      grid = next
      click(modifiers & Qt.ShiftModifier ? "right" : "left")
    } else {
      show(next)
    }
  }

  // The screen's size arrives after the window when the grid opens first.
  onWidthChanged: if (running) grid = Grid.start(width, height)
  onHeightChanged: if (running) grid = Grid.start(width, height)

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Item {
    id: keys
    focus: true
    Keys.onPressed: function(event) {
      event.accepted = true
      if (!root.running) return
      var step = event.modifiers & Qt.ShiftModifier ? 2 : root.options.nudge
      switch (event.key) {
      case Qt.Key_Left: root.show(Grid.nudge(root.grid, -step, 0)); return
      case Qt.Key_Right: root.show(Grid.nudge(root.grid, step, 0)); return
      case Qt.Key_Up: root.show(Grid.nudge(root.grid, 0, -step)); return
      case Qt.Key_Down: root.show(Grid.nudge(root.grid, 0, step)); return
      }
      // Only the arrows repeat while held.
      if (event.isAutoRepeat) return
      switch (event.key) {
      case Qt.Key_Escape:
      case Qt.Key_Super_L:
      case Qt.Key_Super_R: root.cancel(); return
      case Qt.Key_Space: root.click(event.modifiers & Qt.ShiftModifier ? "right" : "left"); return
      case Qt.Key_Return:
      case Qt.Key_Enter: root.click("right"); return
      case Qt.Key_M: root.click("middle"); return
      case Qt.Key_V: root.toggleDrag(); return
      case Qt.Key_Tab:
        root.dispatched(Grid.move(root.target()))
        root.finish()
        return
      case Qt.Key_Backspace: if (root.grid.history.length) root.show(Grid.undo(root.grid)); return
      case Qt.Key_R: root.show(Grid.start(root.width, root.height)); return
      }
      var quarter = event.key > 32 && event.key < 127 ? root.options.cells.indexOf(String.fromCharCode(event.key)) : -1
      if (quarter >= 0) root.pickQuarter(quarter, event.modifiers)
    }
  }

  component Rule: Rectangle { color: root.line; antialiasing: true }

  component Badge: Rectangle {
    property alias text: label.text
    property real size: 14
    width: label.implicitWidth + size * 0.9
    height: size * 1.7
    radius: Math.min(Style.cornerRadius, height / 2)
    color: root.badge
    border.color: Util.alpha(root.line, 0.7)
    border.width: 1
    Text {
      id: label
      anchors.centerIn: parent
      textFormat: Text.PlainText
      color: Commons.Color.menu.text
      font.family: Style.font.menuFamily
      font.pixelSize: Math.round(parent.size)
      font.bold: true
    }
  }

  Item {
    id: area
    x: root.grid.area.x
    y: root.grid.area.y
    width: root.grid.area.width
    height: root.grid.area.height

    Rectangle { anchors.fill: parent; color: Util.alpha(Commons.Color.menu.background, 0.18) }

    Repeater {
      model: root.lookahead ? [0.25, 0.75] : []
      Item {
        required property real modelData
        anchors.fill: parent
        opacity: 0.45
        Rule { x: parent.width * parent.modelData; width: 1; height: parent.height }
        Rule { y: parent.height * parent.modelData; height: 1; width: parent.width }
      }
    }
    Rule { x: parent.width / 2 - 1; width: 2; height: parent.height }
    Rule { y: parent.height / 2 - 1; height: 2; width: parent.width }
    Rectangle { anchors.fill: parent; color: "transparent"; border.color: root.line; border.width: 2 }

    // Two keys ahead while there is room for it, otherwise the next one.
    Repeater {
      model: root.lookahead ? 16 : 4
      Badge {
        required property int index
        readonly property int first: root.lookahead ? Math.floor(index / 4) : index
        readonly property int second: index % 4
        readonly property var part: {
          var quarter = Grid.quarter({ x: 0, y: 0, width: area.width, height: area.height }, first)
          return Grid.middle(root.lookahead ? Grid.quarter(quarter, second) : quarter)
        }
        size: Math.max(9, Math.min(20, Math.min(area.width, area.height) * (root.lookahead ? 0.06 : 0.16)))
        text: root.options.cells.charAt(first) + (root.lookahead ? root.options.cells.charAt(second) : "")
        x: part.x - width / 2
        y: part.y - height / 2
      }
    }
  }

  // Where the drag starts.
  Rectangle {
    visible: !!root.dragFrom
    width: 18
    height: 18
    radius: 9
    x: root.dragFrom ? root.dragFrom.x - root.screenX - 9 : 0
    y: root.dragFrom ? root.dragFrom.y - root.screenY - 9 : 0
    color: "transparent"
    border.color: Commons.Color.urgent
    border.width: 3
  }

  Item {
    x: root.grid.cursor.x
    y: root.grid.cursor.y
    readonly property real reach: 9
    Rectangle { x: -parent.reach; y: -1; width: parent.reach * 2; height: 2; color: Commons.Color.urgent }
    Rectangle { x: -1; y: -parent.reach; width: 2; height: parent.reach * 2; color: Commons.Color.urgent }
  }

  Badge {
    // Out of the way of what is being aimed at.
    readonly property bool low: root.grid.cursor.y < root.height * 0.7
    anchors.horizontalCenter: parent.horizontalCenter
    y: low ? root.height - height - Style.space(24) : Style.space(24)
    size: Style.font.caption
    text: strings.t(root.dragFrom ? "hint.drag" : "hint.grid").arg(root.options.cells.split("").join(" "))
  }
}
