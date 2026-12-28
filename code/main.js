// Origin badges only: no edits to relic definitions, gameplay or multiplayer state.
const BADGE = "data-relic-atlas-origin";
const SHOP = ".product-art[data-shop-item]";
const DETAIL = "[data-relic-card]";
const ICON = ".relic-icon-grid [data-relic-pick], .owned-relic-icons [data-relic], .active-relic-strip [data-relic], .active-curse-strip [data-enemy-relic]";
const TARGETS = [SHOP, DETAIL, ICON].join(", ");

export function isAtlasRelic(id) {
  return typeof id === "string" && (id.startsWith("relic_atlas_") || id === "dimensional_vault");
}

function directBadge(element) {
  return element.querySelector(":scope > [" + BADGE + "]");
}

function paint(element, own, compact, doc, shop = false) {
  const existing = directBadge(element);
  if (!own) { existing?.remove(); return; }
  const width = element.clientWidth;
  const mode = shop && width < 68 ? "tiny" : compact || (shop && width < 145) ? "compact" : "full";
  const label = mode === "tiny" ? "\u2726" : mode === "compact" ? "\u2726 RA" : "\u2726 Relic Atlas";
  if (existing?.textContent === label) return;
  const badge = existing || doc.createElement("span");
  badge.setAttribute(BADGE, "");
  badge.setAttribute("role", "img");
  badge.setAttribute("aria-label", "Relic Atlas");
  badge.title = "Relic Atlas";
  badge.textContent = label;
  // Bottom-left leaves price, lock, banish, partner and purchase controls alone.
  badge.style.cssText = "position:absolute;left:4px;bottom:4px;z-index:4;pointer-events:none;display:block;box-sizing:border-box;white-space:nowrap;background:#132c39;color:#a9ecff;border:1px solid #52becf;border-radius:5px;font-weight:700;line-height:1.15;" +
    (mode !== "full" ? "padding:1px 3px;font-size:9px;" : "padding:3px 6px;font-size:11px;") +
    (shop ? "max-width:calc(100% - 36px);overflow:hidden;" : "");
  if (!existing) {
    if (getComputedStyle(element).position === "static") element.style.position = "relative";
    element.append(badge);
  }
}

export function decorateRelics(api, doc = document) {
  // Tag and solo both expose the current run via api.state(), and shop
  // products carry their original shop-array index (not their visual order).
  const shop = api.state()?.run?.shop;
  for (const art of doc.querySelectorAll(SHOP)) {
    const index = art.getAttribute("data-shop-item");
    const item = /^\d+$/.test(index || "") && Array.isArray(shop) ? shop[Number(index)] : null;
    paint(art, item?.kind === "artifact" && isAtlasRelic(item.id) &&
      !!art.querySelector("img.relic-artwork"), false, doc, true);
  }
  for (const card of doc.querySelectorAll(DETAIL)) {
    const art = card.querySelector(".relic-card-art");
    if (art) paint(art, isAtlasRelic(card.getAttribute("data-relic-card")), false, doc);
  }
  for (const icon of doc.querySelectorAll(ICON)) {
    const id = icon.getAttribute("data-relic-pick") ?? icon.getAttribute("data-relic") ?? icon.getAttribute("data-enemy-relic");
    paint(icon, isAtlasRelic(id), true, doc);
  }
}

export default function install(api) {
  // Coalesce relevant changes without repeatedly scanning during unrelated
  // duel animation or chat updates. Own badge mutations are ignored.
  // Observe actual tile width, including changes caused by additional
  // shop slots rather than only window resize.
  const watched = new Set();
  const resize = typeof ResizeObserver === "function" ? new ResizeObserver(() => decorateRelics(api)) : null;
  const apply = () => {
    decorateRelics(api);
    if (!resize) return;
    const next = new Set([...document.querySelectorAll(SHOP)].filter(directBadge));
    for (const tile of watched) if (!next.has(tile)) { resize.unobserve(tile); watched.delete(tile); }
    for (const tile of next) if (!watched.has(tile)) { watched.add(tile); resize.observe(tile); }
  };
  const observer = new MutationObserver(records => {
    if (records.some(record => [...record.addedNodes, ...record.removedNodes].some(node =>
      node.nodeType === 1 && !node.hasAttribute(BADGE) &&
      (node.matches(TARGETS) || node.querySelector(TARGETS))) ||
      (record.target.nodeType === 1 && record.target.closest(TARGETS) &&
        [...record.addedNodes].some(node => node.nodeType === 1 && !node.hasAttribute(BADGE))))) apply();
  });
  observer.observe(document.body, {childList:true, subtree:true});
  addEventListener("pagehide", () => { observer.disconnect(); resize?.disconnect(); watched.clear(); }, {once:true});
  apply();
}
