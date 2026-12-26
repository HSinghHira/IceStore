// IceStore: crypto.randomUUID only exists on https and localhost pages.
// MacroTrackr's web app calls it on start, so over plain http on your
// network (http://192.168.1.20:7490) the page stayed blank. This adds the
// same function, made from crypto.getRandomValues, where it is missing.
(function () {
  var c = window.crypto;
  if (!c || typeof c.randomUUID === "function" || typeof c.getRandomValues !== "function") return;
  c.randomUUID = function () {
    var b = c.getRandomValues(new Uint8Array(16));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    var h = Array.prototype.map.call(b, function (x) { return (x + 0x100).toString(16).slice(1); }).join("");
    return h.slice(0, 8) + "-" + h.slice(8, 12) + "-" + h.slice(12, 16) + "-" + h.slice(16, 20) + "-" + h.slice(20);
  };
})();
