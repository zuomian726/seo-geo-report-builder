document.querySelector("[data-refresh]")?.addEventListener("click", () => {
  window.location.reload();
});

document.querySelectorAll("[data-bar]").forEach((bar, index) => {
  window.setTimeout(() => {
    bar.style.width = bar.style.getPropertyValue("--target-width") || "0%";
  }, 80 + index * 45);
});

document.querySelectorAll("[data-count]").forEach((node, index) => {
  const raw = node.textContent.trim();
  const match = raw.match(/^(\d[\d,]*)$/);
  if (!match) return;

  const target = Number(match[1].replace(/,/g, ""));
  const start = performance.now();
  const duration = 650 + index * 80;

  const tick = (time) => {
    const progress = Math.min((time - start) / duration, 1);
    const eased = 1 - Math.pow(1 - progress, 3);
    node.textContent = Math.round(target * eased).toLocaleString();
    if (progress < 1) requestAnimationFrame(tick);
  };

  requestAnimationFrame(tick);
});
