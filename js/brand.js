(function () {
  "use strict";

  function fill(selector, value) {
    if (!value) return;
    document.querySelectorAll(selector).forEach(function (el) {
      el.textContent = value;
    });
  }

  function apply(brand) {
    var colors = brand.colors || {};
    var style = document.documentElement.style;
    if (colors.ink) style.setProperty("--ink", colors.ink);
    if (colors.paper) style.setProperty("--paper", colors.paper);
    if (colors.muted) style.setProperty("--muted", colors.muted);
    if (colors.accent) style.setProperty("--green", colors.accent);
    if (colors.accentBright) style.setProperty("--green-bright", colors.accentBright);
    if (colors.mark) style.setProperty("--green-light", colors.mark);

    fill(".wordmark-lead", brand.wordmarkLead);
    fill(".wordmark-accent", brand.wordmarkAccent);
    fill(".loader-tag", brand.loaderTag);
    fill(".brand-line, .footer-slogan", brand.tagline);
    if (brand.title) document.title = brand.title;

    if (brand.email) {
      document.querySelectorAll('a[href^="mailto:"]').forEach(function (el) {
        el.href = "mailto:" + brand.email;
        if (el.textContent.indexOf("@") !== -1) el.textContent = brand.email;
      });
      var form = document.getElementById("quote-form");
      if (form) form.setAttribute("action", "mailto:" + brand.email);
    }

    if (brand.icon) {
      var icon = document.querySelector('link[rel="icon"]');
      if (icon) icon.href = brand.icon;
    }

    if (brand.logo && !apply.logoDone) {
      apply.logoDone = true;
      document.querySelectorAll("svg.mark").forEach(function (svg) {
        var img = document.createElement("img");
        img.className = "mark" + (svg.classList.contains("mark-lg") ? " mark-lg" : "");
        img.src = brand.logo;
        img.alt = "";
        svg.replaceWith(img);
      });
    }
  }

  fetch("brand.json")
    .then(function (response) {
      if (!response.ok) throw new Error("brand");
      return response.json();
    })
    .then(function (brand) {
      window.BRAND = brand;
      apply(brand);
      if (window.Rhinovate && window.Rhinovate.onChange) {
        window.Rhinovate.onChange(function () { apply(brand); });
      }
    })
    .catch(function () {});
})();
