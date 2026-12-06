import QtQuick
import qs.Commons
import qs.Ui
import "../Compat.js" as Compat

OmaIndicator {
  id: root

  readonly property var nightlightService: Compat.firstPartyService(bar, "omarchy.nightlight")

  active: nightlightService
    ? nightlightService.enabled
    : (Compat.hasShared(indicatorHost) ? indicatorHost.shared.nightlightOn : false)

  activeText: "󰔎"
  inactiveText: "󰔎"
  activeTooltipText: I18n.t("bar.dayLight")
  inactiveTooltipText: I18n.t("bar.nightLight")

  onPressed: function() {
    if (root.nightlightService) {
      root.nightlightService.setNightlight(!root.active)
      return
    }
    if (Compat.hasShared(root.indicatorHost))
      root.indicatorHost.shared.toggleNightlight()
  }
}
