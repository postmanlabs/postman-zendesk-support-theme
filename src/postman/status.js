// Postman status widget: fills #pm-status (home page hero) with the current
// status from status.postman.com. `StatusPage` comes from
// cdn.statuspage.io/se-v2.js, loaded in document_head.hbs. If that script is
// blocked (ad blocker, consent), the widget stays empty instead of throwing.

const STATUS_PAGE_ID = "ms1frkqnsp7r";
const SVG_NS = "http://www.w3.org/2000/svg";

// Inline icons (replace the old Font Awesome dependency).
const ICONS = {
  check: "M3 8.5l3.5 3.5L13 4.5",
  minus: "M2.5 2.5h11v11h-11zM5 8h6",
  cross: "M4 4l8 8M12 4l-8 8",
  wrench:
    "M10.5 2a3.5 3.5 0 0 0-3.3 4.6L2.5 11.3a1.4 1.4 0 0 0 2 2l4.7-4.7A3.5 3.5 0 0 0 13.6 5l-2 2-2-.6-.6-2 2-2a3.5 3.5 0 0 0-.5 0z",
};

// Statuspage indicator -> [icon, color class]. Same mapping as the previous theme.
const INDICATORS = {
  none: ["check", "status-green"],
  minor: ["minus", "status-yellow"],
  major: ["cross", "status-red"],
  critical: ["wrench", "status-blue"],
};

function statusIcon(name, colorClass) {
  const svg = document.createElementNS(SVG_NS, "svg");
  svg.setAttribute("viewBox", "0 0 16 16");
  svg.setAttribute("width", "14");
  svg.setAttribute("height", "14");
  svg.setAttribute("aria-hidden", "true");
  svg.setAttribute("focusable", "false");
  svg.setAttribute("class", `icon-indicator ${colorClass}`);

  const path = document.createElementNS(SVG_NS, "path");
  path.setAttribute("d", ICONS[name]);
  path.setAttribute("fill", "none");
  path.setAttribute("stroke", "currentColor");
  path.setAttribute("stroke-width", "1.75");
  path.setAttribute("stroke-linecap", "round");
  path.setAttribute("stroke-linejoin", "round");
  svg.appendChild(path);
  return svg;
}

window.addEventListener("DOMContentLoaded", () => {
  const target = document.getElementById("pm-status");
  if (!target || typeof window.StatusPage === "undefined") return;

  new window.StatusPage.page({ page: STATUS_PAGE_ID }).status({
    success(data) {
      const { indicator, description } = (data && data.status) || {};
      const match = INDICATORS[indicator];

      if (!match) {
        target.textContent =
          "We're having issues retrieving data for Postman. ";
        return;
      }

      // textContent, never innerHTML: the description is third-party data.
      target.textContent =
        indicator === "none" ? "All systems operational. " : `${description}. `;
      target.prepend(statusIcon(match[0], match[1]));
    },
  });
});
