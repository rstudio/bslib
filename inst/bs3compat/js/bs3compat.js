// Inform the world that we have the ability to use BS3 nav/navbar markup in BS4
window.BS3_COMPAT = true;

// This logic needs to execute after both the BS4+ (new) as well as BS3 (legacy)
// jQuery plugins have been registered. For BS5, plugin registration happens
// after DOM content is loaded, which is why we do the same here.
// https://github.com/twbs/bootstrap/blob/08139c22/js/dist/tab.js#L87
$(function() {

  // The legacy plugin needs to be registered after the new one
  if (!$.fn.tab.Constructor.VERSION.match(/^3\./)) {
    (console.warn || console.error || console.log)("bs3compat.js couldn't find bs3 tab impl; bs3 tabs will not be properly supported");
    return;
  }
  var legacyTabPlugin = $.fn.tab.noConflict();

  if (!$.fn.tab || !$.fn.tab.Constructor || !$.fn.tab.noConflict) {
    (console.warn || console.error || console.log)("bs3compat.js couldn't find a jQuery tab impl; bs3 tabs will not be properly supported");
  }
  var newTabPlugin = $.fn.tab.noConflict();

  // Re-define the tab click event
  // https://github.com/twbs/bootstrap/blob/08139c2/js/src/tab.js#L33
  var EVENT_KEY = "click.bs.tab.data-api";
  $(document).off(EVENT_KEY);

  var SELECTOR = '[data-toggle="tab"], [data-toggle="pill"], [data-bs-toggle="tab"], [data-bs-toggle="pill"]';
  $(document).on(EVENT_KEY, SELECTOR, function(event) {
    event.preventDefault();
    $(this).tab("show");
  });

  function TabPlugin(config) {
    // Legacy (bs3) tabs: li.active > a
    // New (bs4+) tabs: li.nav-item > a.active.nav-link
    var legacy = $(this).closest(".nav").find("li:not(.dropdown).active > a").length > 0;
    var plugin = legacy ? legacyTabPlugin : newTabPlugin;
    plugin.call($(this), config);
  }

  var noconflict = $.fn.tab;
  $.fn.tab = TabPlugin;
  $.fn.tab.Constructor = newTabPlugin.Constructor;
  $.fn.tab.noConflict = function() {
    $.fn.tab = noconflict;
    return TabPlugin;
  };

  if (newTabPlugin.Constructor.VERSION.startsWith("5.")) {
    var navbarToggle = ".bslib-page-navbar .navbar-nav > li.dropdown > [data-bs-toggle='dropdown']";

    $(document).on("hide.bs.dropdown", navbarToggle, function() {
      var toggle = this;
      var menu = toggle.nextElementSibling;
      if (!menu || !menu.contains(document.activeElement)) return;

      // A selected tab is hidden with its menu. Keep focus on its visible trigger.
      queueMicrotask(function() {
        var focus = document.activeElement;
        if (toggle.getAttribute("aria-expanded") === "false" &&
            (menu.contains(focus) || focus === document.body)) {
          toggle.focus();
        }
      });
    });

    $(document).on("keydown", navbarToggle, function(event) {
      if (event.key !== "ArrowLeft" && event.key !== "ArrowRight") return;
      if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;
      if (this.getAttribute("aria-expanded") === "true") return;

      var nav = this.closest(".navbar-nav");
      var controls = $(nav).children("li").children(".nav-link")
        .filter("[data-bs-toggle='tab'], [data-bs-toggle='dropdown']")
        .not(".disabled, [disabled], [aria-disabled='true']")
        .filter(":visible").get();
      var index = controls.indexOf(this);
      if (index === -1 || controls.length < 2) return;

      var step = event.key === "ArrowLeft" ? -1 : 1;
      var next = controls[(index + step + controls.length) % controls.length];
      event.preventDefault();
      next.focus();
      if (next.getAttribute("data-bs-toggle") === "tab") $(next).tab("show");
    });
  }
});
