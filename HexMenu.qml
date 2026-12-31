import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import "Grid.js" as Grid
import "Menu.js" as Menu

// The overlay window and everything that touches the system: the user's menu
// file, which programs are installed, and running what was picked. HexView
// draws the menu and PointerGrid the pointer grid; each handles its own keys.
Item {
  id: root

  // Injected by omarchy-shell before open() is called.
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  property bool opened: false
  property bool gridding: false
  property var menu: Menu.build("").menu
  property var gridOptions: Grid.DEFAULTS
  property var missing: ({})
  property var pending: null

  readonly property string tiledLayout: {
    var workspace = Hyprland.focusedWorkspace
    return String((workspace && workspace.lastIpcObject && workspace.lastIpcObject.tiledLayout) || "")
  }

  // A payload of {"mode": "grid"} goes straight to the pointer grid.
  function open(payloadJson) {
    var payload = null
    try { payload = JSON.parse(payloadJson || "{}") } catch (e) {}
    root.gridding = false
    root.opened = true
    if (payload && payload.mode === "grid") {
      Qt.callLater(root.startGrid)
      return "ok"
    }
    Hyprland.refreshWorkspaces()
    view.reset()
    Qt.callLater(view.takeFocus)
    return "ok"
  }

  function startGrid() {
    root.gridding = true
    pointerGrid.begin()
  }

  // Called by the shell; dismiss() is the way out from in here, so that the
  // shell knows the menu is closed.
  function close() {
    root.opened = false
    pointerGrid.cancel()
  }

  function dismiss() {
    root.close()
    if (root.shell && typeof root.shell.hide === "function")
      root.shell.hide((root.manifest && root.manifest.id) || "robson.hexmenu")
  }

  function runAfterClose(item) {
    root.pending = item
    root.close()
    afterClose.restart()
  }

  function execute(item) {
    if (item.hypr) Hyprland.dispatch(item.hypr)
    else if (item.run) Quickshell.execDetached(item.run)
  }

  function loadMenu(text) {
    var built = Menu.build(text)
    built.problems.forEach(function(problem) { console.warn("HexMenu: hexmenu.json: " + problem) })
    root.menu = built.menu
    var grid = Grid.options(built.grid)
    grid.problems.forEach(function(problem) { console.warn("HexMenu: hexmenu.json: " + problem) })
    root.gridOptions = grid.options
    probe.running = false
    probe.command = ["sh", "-c", "for c; do command -v -- \"$c\" >/dev/null 2>&1 || printf '%s\\n' \"$c\"; done", "sh"]
      .concat(Menu.programs(built.menu))
    probe.running = true
  }

  FileView {
    path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/omarchy/hexmenu.json"
    watchChanges: true
    printErrors: false
    onLoaded: root.loadMenu(text())
    onLoadFailed: root.loadMenu("")
    onFileChanged: reload()
  }

  // Prints the programs that aren't installed; their tiles are dimmed.
  Process {
    id: probe
    stdout: StdioCollector {
      onStreamFinished: {
        var next = {}
        text.split("\n").forEach(function(name) { if (name) next[name] = true })
        root.missing = next
      }
    }
  }

  // Lets the overlay leave the screen first, so that a window action finds
  // its window focused and a capture doesn't show the menu. The shell unloads
  // the plugin, this timer included, as soon as it is told the menu is
  // closed, so it is told only once the action has run.
  Timer {
    id: afterClose
    interval: 60
    onTriggered: {
      var item = root.pending
      root.pending = null
      if (item) root.execute(item)
      if (!root.opened) root.dismiss()
    }
  }

  PanelWindow {
    id: panel
    visible: root.opened
    mask: root.gridding ? nothing : null
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.namespace: "omarchy-hexmenu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore

    // Takes no pointer input at all, for the grid.
    Region { id: nothing }

    PointerGrid {
      id: pointerGrid
      anchors.fill: parent
      visible: root.gridding
      options: root.gridOptions
      screenX: panel.screen ? panel.screen.x : 0
      screenY: panel.screen ? panel.screen.y : 0
      onDispatched: function(expression) { Hyprland.dispatch(expression) }
      onFinished: if (root.opened) root.dismiss()
      onDragged: function(command) { root.runAfterClose({ run: command }) }
    }

    HexView {
      id: view
      anchors.fill: parent
      visible: !root.gridding
      menu: root.menu
      missing: root.missing
      tiledLayout: root.tiledLayout
      onDismissed: root.dismiss()
      onPicked: function(item) {
        if (item.grid) { root.startGrid(); return }
        if (item.repeat) { root.execute(item); return }
        root.runAfterClose(item)
      }
    }
  }
}
