import QtQuick
import Quickshell
import Quickshell.Io

// Single shared state for indicators that stock binds through first-party
// services. Replacement bars do not expose those services to third-party
// widgets, so both active/inactive loaders read this instead.
Item {
  id: root

  property var bar: null

  property bool stayAwake: false
  property bool nightlightOn: false
  property bool dnd: false
  property bool screenDimOn: false
  property bool remoteSessionActive: false
  property var remotePeers: []

  readonly property string stateHome: (Quickshell.env("XDG_STATE_HOME") || ((Quickshell.env("HOME") || "") + "/.local/state"))
  readonly property string stayAwakeDir: stateHome + "/omarchy/indicators"
  readonly property string quietPath: stateHome + "/omarchy/notifications/quiet.json"
  readonly property string screenDimPath: stateHome + "/omarchy/screendim/active.json"

  function runCmd(command) {
    if (root.bar && typeof root.bar.run === "function")
      root.bar.run(command)
    else
      Quickshell.execDetached(["bash", "-lc", command])
  }

  function parseFlag(raw, key) {
    var parsed = null
    try { parsed = raw ? JSON.parse(String(raw)) : null } catch (error) { parsed = null }
    return !!(parsed && parsed[key] === true)
  }

  function toggleStayAwake() {
    root.stayAwake = !root.stayAwake
    root.runCmd("omarchy-toggle-idle")
    stayAwakeConfirm.restartBurst()
  }

  function toggleNightlight() {
    root.nightlightOn = !root.nightlightOn
    root.runCmd("omarchy-toggle-nightlight")
    nightlightConfirm.restartBurst()
  }

  function toggleDnd() {
    root.dnd = !root.dnd
    root.runCmd("omarchy-toggle-notification-silencing")
    dndConfirm.restartBurst()
  }

  function toggleScreenDim() {
    root.runCmd("omarchy-shell oma.screendim toggle")
  }

  function refreshNightlight() {
    if (!nightlightStatus.running) nightlightStatus.running = true
  }

  function refreshRemoteSession() {
    if (!remoteStatus.running) remoteStatus.running = true
  }

  function refreshStayAwake() {
    if (!stayAwakeProbe.running) stayAwakeProbe.running = true
  }

  function refreshAll() {
    refreshStayAwake()
    quietFile.reload()
    screenDimFile.reload()
    refreshNightlight()
    refreshRemoteSession()
  }

  Component.onCompleted: refreshAll()
  onBarChanged: refreshAll()

  FileView {
    path: root.stayAwakeDir
    watchChanges: true
    printErrors: false
    onFileChanged: root.refreshStayAwake()
  }

  Process {
    id: stayAwakeProbe
    command: ["bash", "-lc", "test -f \"$HOME/.local/state/omarchy/indicators/stay-awake\""]
    onExited: function(exitCode) { root.stayAwake = exitCode === 0 }
  }

  Timer {
    id: stayAwakeConfirm
    interval: 120
    repeat: true
    property int left: 0
    onTriggered: {
      root.refreshStayAwake()
      left -= 1
      if (left <= 0) stop()
    }
    function restartBurst() {
      left = 8
      if (!running) start()
    }
  }

  Process {
    id: nightlightStatus
    command: ["omarchy-toggle-nightlight", "--status"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.nightlightOn = root.parseFlag(text, "enabled")
    }
  }

  Timer {
    id: nightlightConfirm
    interval: 150
    repeat: true
    property int left: 0
    onTriggered: {
      root.refreshNightlight()
      left -= 1
      if (left <= 0) stop()
    }
    function restartBurst() {
      left = 20
      if (!running) start()
    }
  }

  Timer {
    interval: 3000
    running: true
    repeat: true
    onTriggered: {
      if (nightlightConfirm.running) return
      root.refreshNightlight()
    }
  }

  FileView {
    id: quietFile
    path: root.quietPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.dnd = root.parseFlag(text(), "dnd")
    onLoadFailed: root.dnd = false
  }

  Timer {
    id: dndConfirm
    interval: 120
    repeat: true
    property int left: 0
    onTriggered: {
      quietFile.reload()
      left -= 1
      if (left <= 0) stop()
    }
    function restartBurst() {
      left = 8
      if (!running) start()
    }
  }

  FileView {
    id: screenDimFile
    path: root.screenDimPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.screenDimOn = root.parseFlag(text(), "enabled")
    onLoadFailed: root.screenDimOn = false
  }

  Process {
    id: remoteStatus
    command: ["bash", Quickshell.env("OMARCHY_PATH") + "/shell/plugins/services/remote-session/probe.sh"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var lines = String(text || "").split(/\n/).map(function(line) {
          return line.trim()
        }).filter(function(line) { return line.length > 0 })
        root.remotePeers = lines
        root.remoteSessionActive = lines.length > 0
      }
    }
    onExited: function(exitCode) {
      if (exitCode !== 0) {
        root.remoteSessionActive = false
        root.remotePeers = []
      }
    }
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    onTriggered: root.refreshRemoteSession()
  }
}
