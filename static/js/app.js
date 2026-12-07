(function () {
  const params = new URLSearchParams(window.location.search);
  let token = params.get("t");
  if (token) sessionStorage.setItem("tif_t", token);
  token = token || sessionStorage.getItem("tif_t");
  if (!token) return;

  document.querySelectorAll("a[href]").forEach((link) => {
    const href = link.getAttribute("href");
    if (!href || href.startsWith("#") || href.startsWith("mailto:")) return;
    const url = new URL(link.href, window.location.origin);
    if (url.origin !== window.location.origin || url.searchParams.get("t")) return;
    url.searchParams.set("t", token);
    link.href = url.pathname + url.search + url.hash;
  });

  document.querySelectorAll("form").forEach((form) => {
    if (!form.querySelector('input[name="t"]')) {
      const input = document.createElement("input");
      input.type = "hidden";
      input.name = "t";
      input.value = token;
      form.appendChild(input);
    }
    const action = form.getAttribute("action");
    if (!action) return;
    const url = new URL(action, window.location.origin);
    if (url.origin !== window.location.origin || url.searchParams.get("t")) return;
    url.searchParams.set("t", token);
    form.setAttribute("action", url.pathname + url.search);
  });
})();

document.querySelectorAll("[data-holiday-carousel]").forEach((card) => {
  const track = card.querySelector(".holiday-track");
  const slides = card.querySelectorAll(".holiday-slide");
  if (!track || slides.length < 2) return;
  let index = Number(card.dataset.start || 0);
  if (index < 0 || index >= slides.length) index = 0;
  const show = (next) => {
    index = (next + slides.length) % slides.length;
    track.style.transform = "translateX(-" + index * 100 + "%)";
  };
  show(index);
  card.querySelector("[data-hol-prev]").addEventListener("click", () => show(index - 1));
  card.querySelector("[data-hol-next]").addEventListener("click", () => show(index + 1));
});

document.addEventListener("click", (event) => {
  const open = event.target.closest("[data-comment-open]");
  if (open) {
    const card = open.closest(".feed-item");
    const form = card.querySelector(".comment-form");
    form.hidden = false;
    form.querySelector("input, textarea").focus();
  }
});

document.addEventListener("click", (event) => {
  const insert = event.target.closest("[data-insert]");
  if (insert) {
    const area = insert.closest("form").querySelector("textarea");
    const start = area.selectionStart ?? area.value.length;
    const end = area.selectionEnd ?? start;
    area.value = area.value.slice(0, start) + insert.dataset.insert + area.value.slice(end);
    area.focus();
    return;
  }
  const emoji = event.target.closest("[data-emoji-toggle]");
  if (emoji) {
    const pop = emoji.closest("form").querySelector(".emoji-pop");
    pop.hidden = !pop.hidden;
  }
});

document.addEventListener("click", (event) => {
  const button = event.target.closest("[data-confirm]");
  if (button && !window.confirm(button.dataset.confirm)) {
    event.preventDefault();
  }
});
