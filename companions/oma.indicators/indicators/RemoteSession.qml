import QtQuick
import qs.Commons as Commons
import qs.Ui
import "../Compat.js" as Compat

OmaIndicator {
  id: root

  readonly property var remoteSessionService: Compat.firstPartyService(bar, "omarchy.remote-session")
  readonly property var peers: remoteSessionService && Array.isArray(remoteSessionService.peers)
    ? remoteSessionService.peers
    : (Compat.hasShared(indicatorHost) && Array.isArray(indicatorHost.shared.remotePeers)
      ? indicatorHost.shared.remotePeers : [])

  active: remoteSessionService
    ? remoteSessionService.active
    : (Compat.hasShared(indicatorHost) ? indicatorHost.shared.remoteSessionActive : false)

  activeText: "󰢹"
  activeTooltipText: peers.length > 0
    ? Commons.I18n.t("bar.remoteSessionFrom").arg(peers.join(", "))
    : Commons.I18n.t("bar.remoteSession")
  useActiveColor: true
  activeColor: Commons.Color.urgent
  revealWhenInactive: false
  pressable: false

  Connections {
    target: root.indicatorHost
    ignoreUnknownSignals: true
    function onRefreshRequested() {
      if (root.remoteSessionService && typeof root.remoteSessionService.refresh === "function") {
        root.remoteSessionService.refresh()
        return
      }
      if (Compat.hasShared(root.indicatorHost))
        root.indicatorHost.shared.refreshRemoteSession()
    }
  }
}
