import QtQuick
import qs.Ui

OmaIndicator {
  id: root

  fontSize: 10
  active: indicatorHost && indicatorHost.shared ? indicatorHost.shared.screenDimOn : false
  activeText: "󰃠"
  inactiveText: "󰃠"
  activeTooltipText: "Screen dim off"
  inactiveTooltipText: "Screen dim on"

  onPressed: function() {
    if (root.indicatorHost && root.indicatorHost.shared)
      root.indicatorHost.shared.toggleScreenDim()
  }
}
