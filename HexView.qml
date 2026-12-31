import QtQuick
import QtQuick.Shapes
import qs.Commons
import qs.Commons as Commons
import "Menu.js" as Menu

// The honeycomb: seven tiles showing either a layer of the menu, one key
// each, or the best matches of a search across all of it.
FocusScope {
  id: root

  property var menu: ({})
  property var missing: ({})
  property string tiledLayout: ""

  signal dismissed()
  signal picked(var item)

  property var layers: [{ name: "root", title: "" }]
  property bool searching: false
  property int current: -1
  property double lastRepeatMs: 0

  readonly property string layerName: layers[layers.length - 1].name
  readonly property var entries: Menu.index(menu, labelOf).filter(function(entry) { return root.available(entry.item) })
  readonly property var results: searching ? Menu.search(entries, field.text, 7) : []
  readonly property var tiles: searching
    ? results.map(function(entry) { return { item: entry.item, label: entry.label, group: entry.group } })
    : Menu.SLOTS.map(function(key) {
        var item = root.menu[root.layerName] && root.menu[root.layerName][key]
        return item ? { item: item, label: root.labelOf(item), group: "" } : null
      })

  readonly property real sqrt3: Math.sqrt(3)
  readonly property var unitX: [0, -0.5, 0.5, 1, 0.5, -0.5, -1]
  readonly property var unitY: [0, -sqrt3 / 2, -sqrt3 / 2, 0, sqrt3 / 2, sqrt3 / 2, 0]
  readonly property real radius: Math.max(54, Math.min(76, Math.min(width, height) / 7.2))
  readonly property real pitch: sqrt3 * radius + 9

  readonly property color tileBackground: Commons.Color.menu.background
  readonly property color tileText: Commons.Color.menu.text
  readonly property string fontFamily: Style.font.menuFamily
  readonly property bool lightTheme: Util.luminance(tileBackground) > 0.4
  readonly property var hues: ({
    windows: "#89b4fa", workspaces: "#cba6f7", apps: "#a6e3a1",
    system: "#f9e2af", capture: "#fab387", media: "#f38ba8"
  })
  readonly property color accent: accentOf(layerName)

  // The pastels are made for dark tiles; a light theme gets them deeper.
  function accentOf(name) {
    var hue = hues[name]
    if (!hue) return Commons.Color.accent
    return lightTheme ? Qt.darker(hue, 2.4) : hue
  }

  function labelOf(item) { return item.label || strings.t(item.id) }

  function available(item) {
    if (item.run && missing[item.run[0]] === true) return false
    return !item.layout || !tiledLayout || item.layout === tiledLayout
  }

  function reset() {
    endSearch()
    layers = [{ name: "root", title: "" }]
    lastRepeatMs = 0
  }

  function takeFocus() { (searching ? field : keys).forceActiveFocus() }

  function startSearch() {
    field.text = ""
    searching = true
    current = 0
    field.forceActiveFocus()
  }

  function endSearch() {
    searching = false
    current = -1
    keys.forceActiveFocus()
  }

  function goBack() {
    if (searching) endSearch()
    else if (layers.length > 1) { layers = layers.slice(0, -1); current = -1 }
    else dismissed()
  }

  function activate(slot, held) {
    var tile = tiles[slot]
    if (!tile || !available(tile.item)) return
    var item = tile.item
    if (held && !item.repeat) return
    if (item.search) { startSearch(); return }
    if (item.open) {
      if (searching) endSearch()
      layers = layers.concat([{ name: item.open, title: tile.label }])
      current = -1
      return
    }
    if (item.repeat) {
      var now = Date.now()
      if (now - lastRepeatMs < 100) return
      lastRepeatMs = now
    }
    picked(item)
  }

  function moveBy(step) {
    if (tiles.length) current = (Math.max(0, current) + step + tiles.length) % tiles.length
  }

  function slotAt(x, y) {
    for (var i = 0; i < 7; i++) {
      var dx = Math.abs(x - width / 2 - unitX[i] * pitch), dy = Math.abs(y - height / 2 - unitY[i] * pitch)
      if (dx <= sqrt3 / 2 * radius && dx / sqrt3 + dy <= radius) return i
    }
    return -1
  }

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  component Label: Text {
    anchors.horizontalCenter: parent.horizontalCenter
    horizontalAlignment: Text.AlignHCenter
    textFormat: Text.PlainText
    elide: Text.ElideRight
    font.family: root.fontFamily
    font.pixelSize: Style.font.body
  }

  Rectangle { anchors.fill: parent; color: Commons.Color.menu.scrim }

  // One area for the whole surface: the tiles' bounding boxes overlap, so
  // areas of their own would flicker along the edges they share.
  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onPositionChanged: function(mouse) {
      var slot = root.slotAt(mouse.x, mouse.y)
      if (slot >= 0 && root.tiles[slot]) root.current = slot
      else if (!root.searching) root.current = -1
    }
    onPressed: function(mouse) {
      var slot = root.slotAt(mouse.x, mouse.y)
      if (mouse.button === Qt.RightButton) root.goBack()
      else if (slot < 0) root.dismissed()
      else root.activate(slot, false)
    }
  }

  Item {
    id: keys
    focus: true
    Keys.onPressed: function(event) {
      event.accepted = true
      if (event.key === Qt.Key_Escape || event.key === Qt.Key_Super_L || event.key === Qt.Key_Super_R) {
        if (!event.isAutoRepeat) root.dismissed()
      } else if (event.key === Qt.Key_Backspace) {
        if (!event.isAutoRepeat) root.goBack()
      } else if (event.key === Qt.Key_Space || event.text === "/") {
        if (!event.isAutoRepeat) root.startSearch()
      } else {
        var slot = event.text ? Menu.SLOTS.indexOf(event.text.toUpperCase()) : -1
        if (slot >= 0) root.activate(slot, event.isAutoRepeat)
        else event.accepted = false
      }
    }
  }

  Label {
    visible: !root.searching
    y: Math.max(Style.space(28), root.height / 2 - root.radius * 3.15)
    text: [strings.t("root.title")].concat(root.layers.slice(1).map(function(l) { return l.title })).join("  ›  ")
    color: root.accent
    font.pixelSize: Style.font.title
    font.bold: true
  }

  Rectangle {
    visible: root.searching
    anchors.horizontalCenter: parent.horizontalCenter
    y: Math.max(Style.space(16), root.height / 2 - root.radius * 3.4)
    width: Math.min(root.width - Style.space(32), root.pitch * 3)
    height: field.implicitHeight + Style.space(18)
    radius: Style.cornerRadius
    color: root.tileBackground
    border.color: Commons.Color.accent
    border.width: 2

    TextInput {
      id: field
      anchors { left: parent.left; right: parent.right; margins: Style.space(12); verticalCenter: parent.verticalCenter }
      clip: true
      maximumLength: 80
      color: root.tileText
      selectionColor: Commons.Color.accent
      font.family: root.fontFamily
      font.pixelSize: Style.font.title
      Accessible.role: Accessible.EditableText
      Accessible.name: strings.t("search.placeholder")
      onTextChanged: if (root.searching) root.current = 0
      Keys.onPressed: function(event) {
        event.accepted = true
        if (event.key === Qt.Key_Super_L || event.key === Qt.Key_Super_R) root.dismissed()
        else if (event.key === Qt.Key_Escape) { if (!event.isAutoRepeat) root.endSearch() }
        else if (event.key === Qt.Key_Backspace && !text) { if (!event.isAutoRepeat) root.endSearch() }
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.activate(root.current, event.isAutoRepeat)
        else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Right || event.key === Qt.Key_Down) root.moveBy(1)
        else if (event.key === Qt.Key_Backtab || event.key === Qt.Key_Left || event.key === Qt.Key_Up) root.moveBy(-1)
        else event.accepted = false
      }

      Text {
        visible: !field.text && !field.preeditText
        width: parent.width
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: strings.t("search.placeholder")
        color: Util.alpha(root.tileText, 0.5)
        font: field.font
      }
    }
  }

  Label {
    visible: root.searching && root.tiles.length === 0
    y: (root.height - height) / 2
    text: strings.t("search.empty")
    color: root.tileText
    font.pixelSize: Style.font.title
  }

  Repeater {
    model: 7

    Item {
      id: tile
      required property int index
      readonly property var content: root.tiles[index] || null
      readonly property var item: content ? content.item : ({})
      readonly property bool usable: !!content && root.available(item)
      readonly property bool lit: usable && root.current === index
      readonly property color hue: item.open ? root.accentOf(item.open) : root.searching ? Commons.Color.accent : root.accent

      visible: !!content
      opacity: usable ? 1 : 0.35
      width: root.sqrt3 * root.radius
      height: 2 * root.radius
      x: root.width / 2 + root.unitX[index] * root.pitch - width / 2
      y: root.height / 2 + root.unitY[index] * root.pitch - height / 2
      z: lit ? 1 : 0
      scale: lit ? 1.09 : 1
      Behavior on scale {
        NumberAnimation { duration: Style.duration(120); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
      }

      Accessible.role: Accessible.Button
      Accessible.name: content ? (content.group ? content.group + ", " : "") + content.label : ""
      Accessible.focused: lit
      Accessible.onPressAction: root.activate(index, false)

      Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        // The stroke width stays put: changing it would rebuild the path.
        ShapePath {
          strokeWidth: 2.3
          strokeColor: tile.lit ? Qt.lighter(tile.hue, 1.15) : tile.hue
          fillColor: tile.lit ? Qt.tint(root.tileBackground, Util.alpha(tile.hue, 0.22)) : Util.alpha(root.tileBackground, 0.94)
          joinStyle: ShapePath.RoundJoin
          startX: tile.width / 2; startY: 0
          PathLine { x: tile.width; y: tile.height * 0.25 }
          PathLine { x: tile.width; y: tile.height * 0.75 }
          PathLine { x: tile.width / 2; y: tile.height }
          PathLine { x: 0; y: tile.height * 0.75 }
          PathLine { x: 0; y: tile.height * 0.25 }
          PathLine { x: tile.width / 2; y: 0 }
        }
      }

      Rectangle {
        visible: !root.searching
        anchors.horizontalCenter: parent.horizontalCenter
        y: tile.height * 0.14
        width: Style.space(24)
        height: width
        radius: width / 2
        color: Util.alpha(tile.hue, tile.lit ? 0.30 : 0.14)
        border.color: tile.hue
        border.width: 1.5
        Label {
          anchors.verticalCenter: parent.verticalCenter
          text: Menu.SLOTS[tile.index]
          color: tile.hue
          font.pixelSize: Style.font.caption
          font.bold: true
        }
      }

      // Which submenu a match comes from: "Next" alone could be three things.
      Label {
        visible: root.searching
        y: tile.height * 0.22
        width: tile.width * 0.72
        text: tile.content ? tile.content.group : ""
        color: Util.alpha(root.tileText, 0.65)
        font.pixelSize: Style.font.caption
      }

      Label {
        y: tile.height * 0.40
        text: tile.item.icon || ""
        color: tile.hue
        font.pixelSize: Math.round(root.radius * 0.30)
      }

      Label {
        y: tile.height * 0.64
        width: tile.width * 0.84
        text: tile.content ? tile.content.label : ""
        color: root.tileText
        font.bold: tile.lit
      }

      Rectangle {
        visible: !!tile.item.open
        anchors.horizontalCenter: parent.horizontalCenter
        y: tile.height * 0.84
        width: 6
        height: 6
        radius: 3
        color: tile.hue
      }
    }
  }

  Label {
    y: Math.min(root.height - Style.space(36), root.height / 2 + root.radius * 3)
    width: root.width - Style.space(32)
    text: strings.t(root.searching ? "hint.search" : "hint.footer")
    color: Util.alpha(root.tileText, 0.65)
    font.pixelSize: Style.font.caption
  }
}
