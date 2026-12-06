import QtQuick
import qs.Commons
import qs.Ui
import "../Compat.js" as Compat

OmaIndicator {
  id: root

  readonly property var notificationService: Compat.firstPartyService(bar, "omarchy.notifications")

  active: notificationService
    ? notificationService.doNotDisturb
    : (Compat.hasShared(indicatorHost) ? indicatorHost.shared.dnd : false)

  activeText: "󰂛"
  inactiveText: "󰂛"
  activeTooltipText: I18n.t("bar.allowNotifications")
  inactiveTooltipText: I18n.t("bar.silenceNotifications")

  onPressed: function() {
    if (root.notificationService) {
      root.notificationService.setDoNotDisturb(!root.notificationService.doNotDisturb)
      return
    }
    if (Compat.hasShared(root.indicatorHost))
      root.indicatorHost.shared.toggleDnd()
  }
}
