// Light/dark toggle. Loaded synchronously in <head> so a saved choice applies before first paint.
// With no saved choice the page follows the system theme. Without JavaScript the button stays hidden.
(function () {
  var root = document.documentElement;
  var KEY = "theme";
  var mq = window.matchMedia("(prefers-color-scheme: dark)");

  var saved = null;
  try { saved = localStorage.getItem(KEY); } catch (e) { /* storage blocked */ }
  if (saved === "light" || saved === "dark") root.setAttribute("data-theme", saved);

  function current() {
    return root.getAttribute("data-theme") || (mq.matches ? "dark" : "light");
  }

  document.addEventListener("DOMContentLoaded", function () {
    var btn = document.getElementById("theme-toggle");
    if (!btn) return;

    function sync() { btn.setAttribute("aria-pressed", String(current() === "dark")); }

    btn.hidden = false;
    sync();
    btn.addEventListener("click", function () {
      var next = current() === "dark" ? "light" : "dark";
      root.setAttribute("data-theme", next);
      try { localStorage.setItem(KEY, next); } catch (e) { /* storage blocked */ }
      sync();
    });
    if (mq.addEventListener) mq.addEventListener("change", sync);
  });
})();
