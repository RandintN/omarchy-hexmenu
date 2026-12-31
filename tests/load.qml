import QtQuick
import Quickshell

// Started by load.sh.
ShellRoot {
  id: test

  property var plugin: null
  property int hidden: 0
  property bool failed: false

  function check(ok, name) {
    if (!ok) { failed = true; console.log("FAIL " + name) }
  }

  function finish() {
    if (!failed) console.log("RESULT ok")
    Qt.quit()
  }

  Component.onCompleted: {
    var component = Qt.createComponent("file://" + Quickshell.env("PLUGIN") + "/HexMenu.qml")
    if (component.status !== Component.Ready) {
      check(false, component.errorString())
      Qt.callLater(finish)
      return
    }
    plugin = component.createObject(test, { shell: { hide: function() { test.hidden++ } } })
    afterLoad.start()
  }

  Timer {
    id: afterLoad
    interval: 700
    onTriggered: {
      var p = test.plugin
      test.check(p.menu.root.J.label === "Mine", "reads hexmenu.json")
      test.check(({}).K === undefined, "leaves other objects alone")
      test.check(p.gridOptions.nudge === 7, "reads the grid options")
      test.check(p.open("{}") === "ok" && p.opened && !p.gridding, "opens the menu")
      p.dismiss()
      test.check(!p.opened && test.hidden === 1, "closes and tells the shell")
      test.check(p.open("not json") === "ok" && !p.gridding, "ignores a bad payload")
      p.dismiss()
      p.open('{"mode":"grid"}')
      afterGrid.start()
    }
  }

  Timer {
    id: afterGrid
    interval: 200
    onTriggered: {
      test.check(test.plugin.gridding, "opens the grid")
      test.plugin.close()
      test.check(!test.plugin.opened, "closes the grid")
      test.finish()
    }
  }
}
