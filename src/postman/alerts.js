// Notification banner: shows Help Center articles labeled "Alert" at the top
// of every page (in .alertbox, header.hbs). Runs only on the production host,
// so previews on other hosts don't show live alerts.

const ALERT_LABEL = "Alert";
const PRODUCTION_HOST = "support.postman.com";

function renderAlert(article) {
  const box = document.createElement("div");
  box.className = "ns-box ns-bar";
  box.setAttribute("role", "status");

  const inner = document.createElement("div");
  inner.className = "ns-box-inner";

  // Title as text, never HTML.
  const heading = document.createElement("p");
  const strong = document.createElement("strong");
  strong.textContent = article.title;
  heading.appendChild(strong);
  inner.appendChild(heading);

  // Article body is agent-authored HTML that Zendesk already sanitizes on
  // save (the same HTML the article page renders).
  const body = document.createElement("div");
  body.innerHTML = article.body;
  inner.appendChild(body);

  const close = document.createElement("button");
  close.type = "button";
  close.className = "ns-close";
  close.setAttribute("aria-label", "Dismiss alert");
  close.addEventListener("click", () => box.remove());

  box.appendChild(inner);
  box.appendChild(close);
  return box;
}

window.addEventListener("DOMContentLoaded", () => {
  const container = document.querySelector(".alertbox");
  if (!container || window.location.hostname !== PRODUCTION_HOST) return;

  const locale = (
    document.documentElement.getAttribute("lang") || "en-us"
  ).toLowerCase();
  const url = `/api/v2/help_center/${encodeURIComponent(
    locale
  )}/articles.json?label_names=${ALERT_LABEL}`;

  fetch(url)
    .then((response) => (response.ok ? response.json() : null))
    .then((data) => {
      const articles = (data && data.articles) || [];
      articles
        .filter((article) => article.body)
        .forEach((article) => container.appendChild(renderAlert(article)));
    })
    .catch(() => {
      // No banner is better than a broken page.
    });
});
