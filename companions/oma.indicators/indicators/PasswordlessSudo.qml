import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

OmaIndicator {
  id: root

  property bool granted: false
  property bool refreshPending: false
  property int enablePollsLeft: 0

  active: granted
  activeText: "󰟵"
  inactiveText: "󰟵"
  activeTooltipText: I18n.t("bar.disablePasswordlessSudo")
  inactiveTooltipText: "Passwordless sudo"
  useActiveColor: true
  activeColor: Commons.Color.urgent

  function refresh() {
    if (!root.bar) return
    if (statusProc.running) {
      root.refreshPending = true
      return
    }
    root.refreshPending = false
    statusProc.running = true
  }

  function startEnablePoll() {
    root.enablePollsLeft = 40
    if (!enablePoll.running) enablePoll.start()
  }

  onBarChanged: refresh()
  Component.onCompleted: refresh()

  Connections {
    target: root.indicatorHost
    ignoreUnknownSignals: true
    function onRefreshRequested() { root.refresh() }
  }

  Timer {
    id: enablePoll
    interval: 500
    repeat: true
    onTriggered: {
      root.refresh()
      root.enablePollsLeft -= 1
      if (root.granted || root.enablePollsLeft <= 0) stop()
    }
  }

  Process {
    id: statusProc
    command: ["omarchy-sudo-passwordless", "--active"]
    onExited: function(exitCode, exitStatus) {
      root.granted = exitCode === 0 && exitStatus === 0
      if (root.granted) {
        root.enablePollsLeft = 0
        enablePoll.stop()
      }
      if (root.refreshPending) Qt.callLater(root.refresh)
    }
  }

  Process {
    id: disableProc
    command: ["omarchy-sudo-passwordless", "--disable"]
    onExited: function(exitCode, exitStatus) {
      if ((exitCode !== 0 || exitStatus !== 0) && root.bar)
        Util.execArgv(["omarchy-notification-send", I18n.t("bar.passwordlessSudoDisableFailed"), I18n.t("bar.passwordlessSudoDisableFailedBody")])
      root.granted = false
      if (root.indicatorHost) root.indicatorHost.refresh()
      else root.refresh()
    }
  }

  onPressed: function() {
    if (!root.bar || disableProc.running) return
    if (root.granted) {
      disableProc.running = true
      return
    }
    root.bar.run("omarchy-launch-floating-terminal-with-presentation omarchy-sudo-passwordless")
    root.startEnablePoll()
  }
}
