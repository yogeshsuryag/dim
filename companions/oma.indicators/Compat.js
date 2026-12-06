// Runtime Omarchy shell compatibility helpers.
//
// Omarchy 4.5 third-party widgets could often bind stock indicator services
// through firstPartyServiceFor. Omarchy 4.6 replacement bars scope that away,
// so indicators fall back to IndicatorsState (CLI + state files). Prefer the
// live service when the shell actually returns one.

function firstPartyService(bar, id) {
  if (!bar || !bar.shell) return null
  var fn = bar.shell.firstPartyServiceFor
  if (typeof fn !== "function") return null
  try {
    var service = fn.call(bar.shell, id)
    return service || null
  } catch (error) {
    return null
  }
}

function hasShared(host) {
  return !!(host && host.shared)
}
