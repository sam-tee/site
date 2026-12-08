// Display switches: plain layout and dark theme. Loaded synchronously in <head> so saved choices apply
// before first paint. Each sets an attribute on <html> that style.css reads, and remembers it in localStorage.
// With no saved theme the page follows the system. Without JavaScript the buttons stay hidden: visitors get the
// grid, in the system theme. Pages with data-layout-fixed (the Markdown pages) keep their layout whatever was saved.
(function () {
  var root = document.documentElement;
  var systemDark = window.matchMedia("(prefers-color-scheme: dark)");

  var switches = [
    // isOn when the attribute is unset: plain layout is opt-in; dark follows the system
    { id: "layout-toggle", attr: "data-layout", key: "layout", on: "plain", off: "grid", unset: function () { return false; } },
    { id: "theme-toggle", attr: "data-theme", key: "theme", on: "dark", off: "light", unset: function () { return systemDark.matches; } }
  ];

  function isOn(s) {
    var v = root.getAttribute(s.attr);
    return v ? v === s.on : s.unset();
  }

  function fixed(s) { return s.attr === "data-layout" && root.hasAttribute("data-layout-fixed"); }

  switches.forEach(function (s) {
    if (fixed(s)) return;
    var saved = null;
    try { saved = localStorage.getItem(s.key); } catch (e) { /* storage blocked */ }
    if (saved === s.on || saved === s.off) root.setAttribute(s.attr, saved);
  });

  document.addEventListener("DOMContentLoaded", function () {
    switches.forEach(function (s) {
      var btn = document.getElementById(s.id);
      if (!btn || fixed(s)) return;

      function sync() { btn.setAttribute("aria-pressed", String(isOn(s))); }

      btn.hidden = false;
      sync();
      btn.addEventListener("click", function () {
        var next = isOn(s) ? s.off : s.on;
        root.setAttribute(s.attr, next);
        try { localStorage.setItem(s.key, next); } catch (e) { /* storage blocked */ }
        sync();
        // the page reflows around the button; keep it, and focus, in view
        btn.scrollIntoView({ block: "nearest" });
      });
      if (s.key === "theme" && systemDark.addEventListener) systemDark.addEventListener("change", sync);
    });
  });
})();
