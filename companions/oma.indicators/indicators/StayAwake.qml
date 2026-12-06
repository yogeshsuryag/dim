import QtQuick
import qs.Commons
import qs.Ui
import "../Compat.js" as Compat

OmaIndicator {
  id: root

  readonly property var idleService: Compat.firstPartyService(bar, "omarchy.idle")

  active: idleService
    ? idleService.stayAwake
    : (Compat.hasShared(indicatorHost) ? indicatorHost.shared.stayAwake : false)

  activeText: "󰅶"
  inactiveText: "󰅶"
  activeTooltipText: I18n.t("bar.allowIdleLock")
  inactiveTooltipText: I18n.t("bar.stayAwake")

  onPressed: function() {
    if (root.idleService) {
      root.idleService.setIdleEnabled(root.active)
      return
    }
    if (Compat.hasShared(root.indicatorHost))
      root.indicatorHost.shared.toggleStayAwake()
  }
}
