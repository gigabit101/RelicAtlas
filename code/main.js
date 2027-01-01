// Origin badges and artwork repair: no edits to gameplay or multiplayer state.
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

const SOURCE = "data-relic-atlas-tooltip-source";
const ROUTE_CHIP = ".route-relic-chip[data-relic], .run-relic[data-relic]";
const TIP_ROOT = ".route-relic-hover[role=tooltip]";
const ROUTE_TIP = TIP_ROOT + ":not(.route-pack-hover)";
const SOURCE_SELECTOR = "[" + SOURCE + "]";
const confirmed = new WeakMap();

export function relicSource(api, id) {
  const content = api.content?.();
  if (!id || !Object.hasOwn(content?.artifacts || {}, id)) return null;
  const info = content?.artifactInfo?.[id];
  if (typeof info?.relicAtlasSource === "string" && info.relicAtlasSource.trim()) return info.relicAtlasSource;
  if (!info) return null;
  return info.mod ? "Modded relic (source unavailable)" : "Base game";
}

function fitOriginTooltip(tip, doc) {
  const height = doc.defaultView?.innerHeight;
  const top = Number.parseFloat(tip.style.top);
  if (!height || !Number.isFinite(top) || !tip.offsetHeight) return;
  let rect = tip.getBoundingClientRect();
  const scale = Number.parseFloat(/^scale\(([^)]+)\)$/.exec(tip.style.transform)?.[1]) || 1;
  const zoom = rect.height / (tip.offsetHeight * scale);
  if (!(zoom > 0)) return;
  if (rect.height > height - 16) {
    tip.style.transform = "scale(" + Math.min(scale, (height - 16) / (tip.offsetHeight * zoom)) + ")";
    rect = tip.getBoundingClientRect();
  }
  const overflow = rect.bottom - (height - 8);
  if (overflow > 0) tip.style.top = Math.max(8 / zoom, top - overflow / zoom) + "px";
}

const normalized = value => String(value ?? "").replace(/\s+/g, " ").trim();
const clearLabels = tip => tip.querySelectorAll(SOURCE_SELECTOR).forEach(label => label.remove());
const nativeTitle = heading => normalized([...heading.childNodes]
  .filter(node => !node.matches?.(SOURCE_SELECTOR)).map(node => node.textContent).join(""));

// The native tooltip carries no relic ID. Confirm its displayed content against
// the exact hovered chip, never infer an ID from artwork or the tooltip title alone.
function matchesNativeRelic(api, chip, tip, heading, detail) {
  const id = chip.getAttribute("data-relic");
  const artifacts = api.content?.()?.artifacts;
  const row = artifacts && Object.hasOwn(artifacts, id) ? artifacts[id] : null;
  const title = nativeTitle(heading);
  const name = normalized(row?.[0]);
  if (!id || !name || !title) return false;
  const description = normalized(detail.querySelector("p")?.textContent);
  const expectedDescription = normalized(row?.[2]);
  const others = Object.entries(artifacts).filter(([key]) => key !== id);
  const sameName = others.some(([, value]) => normalized(value?.[0]) === name);
  const conflictingTitle = title !== name && others.some(([, value]) => normalized(value?.[0]) === title);
  const exactDescription = !!expectedDescription && description === expectedDescription;
  const uniqueDescription = exactDescription && !others.some(([, value]) => normalized(value?.[2]) === description);
  const conflictingDescription = !!description && !exactDescription && others.some(([, value]) => normalized(value?.[2]) === description);
  const aria = normalized(chip.getAttribute("aria-label"));
  const translatedName = aria === title || (aria.includes(": ") && aria.slice(aria.indexOf(": ") + 2) === title);
  const prior = confirmed.get(tip);
  // A translation can replace the heading text after native insertion. Keep
  // a confirmed association only while the same detail node and exact ID survive.
  const retained = prior?.valid !== false && prior?.id === id && prior.detail === detail && !conflictingTitle && !conflictingDescription &&
    (prior.heading === heading || prior.description === description);
  const staleDetail = prior?.id !== id && prior?.detail === detail && !exactDescription;
  if (!conflictingTitle && !conflictingDescription && !staleDetail && (
      (title === name && (!sameName || uniqueDescription)) ||
      (!sameName && translatedName) || uniqueDescription || retained
  )) {
    confirmed.set(tip, {id, detail, heading, description, valid:true});
    return true;
  }
  // Keep the last native detail association until that node is replaced. A
  // partially rebuilt heading alone must not reattribute the old description.
  if (prior?.detail === detail) {
    if (prior.id === id && (conflictingTitle || conflictingDescription)) prior.valid = false;
  } else confirmed.delete(tip);
  return false;
}

export function decorateRouteTooltip(api, chip, doc = document) {
  const tips = [...doc.querySelectorAll(TIP_ROOT)];
  const shown = tips.filter(tip => tip.matches(ROUTE_TIP) && !tip.hidden);
  const tip = shown.length === 1 ? shown[0] : null;
  for (const other of tips) if (other !== tip) {
    confirmed.delete(other);
    clearLabels(other);
  }
  if (!tip) return;
  if (!chip?.isConnected || !chip.matches(ROUTE_CHIP)) { clearLabels(tip); return; }
  const heading = tip.querySelector("h3");
  const detail = tip.querySelector(".route-relic-detail");
  if (!heading || !detail || !matchesNativeRelic(api, chip, tip, heading, detail)) {
    clearLabels(tip);
    return;
  }
  const id = chip.getAttribute("data-relic");
  const source = relicSource(api, id);
  if (!source) { clearLabels(tip); return; }
  const existing = heading.querySelector(":scope > " + SOURCE_SELECTOR);
  for (const other of tip.querySelectorAll(SOURCE_SELECTOR)) if (other !== existing) other.remove();
  if (existing?.textContent === source && existing.getAttribute(SOURCE) === id) return;
  const label = existing || doc.createElement("span");
  label.setAttribute(SOURCE, id);
  label.setAttribute("data-no-i18n", "");
  label.textContent = source;
  label.style.cssText = "display:block;margin-top:3px;font-size:11px;line-height:1.25;font-weight:600;overflow-wrap:anywhere;pointer-events:none;color:" +
    (source === "Relic Atlas" ? "#a9ecff" : source === "Tag Teamwork" ? "#f5d77e" : "#9bb5c6") + ";";
  if (!existing) heading.append(label);
  fitOriginTooltip(tip, doc);
}

// Both relic mods own one ref-counted observer/listener per document.
const ORIGIN_LISTENER = Symbol.for("gigabit101.relicTooltipOrigins.v1");
export function installRouteTooltipOrigins(api, doc = document) {
  let shared = doc[ORIGIN_LISTENER];
  if (shared) {
    shared.references++;
    let released = false;
    return () => {
      if (!released) { released = true; shared.release(); }
    };
  }

  let current = null, point = null, seenPointer = false, scheduled = false, disposed = false;
  const mouse = event => !event.pointerType || event.pointerType === "mouse";
  const chipOf = node => node?.closest?.(ROUTE_CHIP) || null;
  const hit = (x, y) => chipOf(doc.elementFromPoint?.(x, y));
  function readPointer(event, node = event.target) {
    if (!mouse(event)) return;
    seenPointer = true;
    current = chipOf(node);
    const x = event.clientX, y = event.clientY;
    // Native gamepad-generated pointer events can target a chip without moving
    // the real mouse. Trust coordinates only if hit-testing confirms the target.
    point = Number.isFinite(x) && Number.isFinite(y) &&
      (event.isTrusted || hit(x, y) === current) ? {x, y} : null;
    schedule();
  }
  const onOver = event => readPointer(event);
  const onMove = event => {
    if (!mouse(event)) return;
    const previous = current;
    const next = chipOf(event.target);
    if (next !== previous || !point) readPointer(event);
    else if (Number.isFinite(event.clientX) && Number.isFinite(event.clientY)) point = {x:event.clientX, y:event.clientY};
  };
  const onOut = event => {
    if (!mouse(event)) return;
    if (chipOf(event.target) !== chipOf(event.relatedTarget)) {
      if (event.relatedTarget) readPointer(event, event.relatedTarget);
      else clearPointer();
    }
  };
  function clearPointer() { seenPointer = true; current = null; point = null; schedule(); }
  function resolveChip() {
    if (point) return hit(point.x, point.y);
    if (current?.isConnected && current.matches(ROUTE_CHIP)) return current;
    if (!seenPointer) return [...doc.querySelectorAll(":hover")].reverse().map(chipOf).find(Boolean) || null;
    return null;
  }
  function schedule() {
    if (disposed || scheduled) return;
    scheduled = true;
    queueMicrotask(() => {
      scheduled = false;
      if (!disposed) decorateRouteTooltip(api, resolveChip(), doc);
    });
  }
  const relevantNode = node => node.nodeType === 1 &&
    (node.matches?.(TIP_ROOT) || node.matches?.(ROUTE_CHIP) || node.querySelector?.(TIP_ROOT + ", " + ROUTE_CHIP));
  const Observer = doc.defaultView?.MutationObserver || globalThis.MutationObserver;
  const observer = Observer ? new Observer(records => {
    // A label write can yield one extra observer pass; painting is idempotent,
    // so there is no mutation loop. Ignore unrelated chat/animation updates.
    if (current && !current.isConnected || records.some(record => {
      const target = record.target.nodeType === 1 ? record.target : record.target.parentElement;
      return !!target?.closest?.(TIP_ROOT) ||
        record.type === "attributes" && !!chipOf(target) ||
        record.type === "childList" && [...record.addedNodes, ...record.removedNodes].some(relevantNode);
    })) schedule();
  }) : null;
  observer?.observe(doc.body || doc.documentElement, {childList:true,subtree:true,characterData:true,
    attributes:true,attributeFilter:["hidden","class","data-relic","aria-label"]});
  const listeners = [["pointerover",onOver],["pointermove",onMove],["pointerout",onOut],
    ["pointerdown",clearPointer],["scroll",clearPointer],["visibilitychange",clearPointer]];
  for (const [type,fn] of listeners) doc.addEventListener(type,fn,true);
  doc.defaultView?.addEventListener("resize",clearPointer,true);
  doc.defaultView?.addEventListener("blur",clearPointer,true);
  shared = {
    references:1,
    release() {
      if (--shared.references !== 0) return;
      disposed = true; current = null; point = null;
      observer?.disconnect();
      for (const [type,fn] of listeners) doc.removeEventListener(type,fn,true);
      doc.defaultView?.removeEventListener("resize",clearPointer,true);
      doc.defaultView?.removeEventListener("blur",clearPointer,true);
      for (const tip of doc.querySelectorAll(TIP_ROOT)) { confirmed.delete(tip); clearLabels(tip); }
      if (doc[ORIGIN_LISTENER] === shared) delete doc[ORIGIN_LISTENER];
    }
  };
  doc[ORIGIN_LISTENER] = shared;
  schedule();
  let released = false;
  return () => {
    if (!released) { released = true; shared.release(); }
  };
}

// Card artwork supplied late by Complete Collection can leave the native
// relic loader pointing at a missing assets/cards/<id>.jpg. Repair failed
// relic images only, using the same live registry as the native deck UI.
export function relicArtRegistryBinding(source) {
  for (const m of String(source).matchAll(/import\s*\{([^}]+)\}\s*from\s*["']\.\/(client-mod-loader-[A-Za-z0-9_-]+\.js)["']/g)) {
    const binding=m[1].match(/(?:^|,)\s*([\w$]+)\s+as\s+cardImages\s*(?:,|$)/);
    if (binding) return {file:m[2],name:binding[1]};
  }
  if (/from\s*["']\.\/card-assets\.js["']/.test(source)) return {file:"card-assets.js",name:"cardImages"};
  return null;
}
export async function loadRelicArtRegistry(doc,fetchImpl=globalThis.fetch,importImpl=url=>import(url)) {
  try {
    const entry=new URL("mobile.js",doc.baseURI),response=await fetchImpl(entry.href);
    if (!response.ok) return null;
    const binding=relicArtRegistryBinding(await response.text());
    if (!binding) return null;
    const url=new URL(binding.file,entry);
    if (url.origin!==entry.origin) return null;
    const registry=(await importImpl(url.href))[binding.name];
    return registry instanceof Map ? registry : null;
  } catch { return null; }
}
const RELIC_IMAGE = "img.relic-artwork, .fusion-hint img";
const NO_ART = "data:image/svg+xml;charset=utf-8,"+encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120"><rect width="120" height="120" rx="12" fill="#0b2836"/><path d="M60 12 104 60 60 108 16 60Z" fill="#17394b" stroke="#69d6ee" stroke-width="3"/><path d="M60 25 70 50 95 60 70 70 60 95 50 70 25 60 50 50Z" fill="#a9ecff"/><circle cx="60" cy="60" r="9" fill="#17394b"/></svg>');

// Resolve actual native file paths (including thumbnails) and recover identities
// from the Atlas relic key when the loader has already replaced a path with a blob.
const ART_HOLDER = "[data-relic-card],[data-relic-pick],[data-relic],[data-enemy-relic],[data-relic-show]";
const ROUTE_ART = ".route-relic-chip[data-relic] .route-relic-art";
const ART_NODES = RELIC_IMAGE + ", " + ROUTE_ART;
function numericArt(value) {
  const m=String(value??"").match(/^(\d+)(?:\.jpe?g|\.png|\.webp)?$/i);
  return m && Number.isSafeInteger(Number(m[1])) && Number(m[1])>0 ? Number(m[1]) : null;
}
function assetCardId(value) {
  const match=String(value||"").match(/(?:^|\/)assets\/(?:relics|relic-icons|cards|cards-thumb)\/(\d+)(?:\.jpe?g|\.png|\.webp){1,2}(?:[?#]|$)/i);
  return match ? numericArt(match[1]) : null;
}
function holderKey(node) {
  const holder=node.closest(ART_HOLDER);
  return holder?.getAttribute("data-relic-card") ?? holder?.getAttribute("data-relic-pick") ??
    holder?.getAttribute("data-relic") ?? holder?.getAttribute("data-enemy-relic") ?? holder?.getAttribute("data-relic-show");
}
function tooltipKey(node) {
  const tip=node.closest(ROUTE_TIP);
  if (!tip || tip.hidden) return null;
  const entry=confirmed.get(tip);
  // The tooltip source label is attached only after the native ID and detail
  // have been independently confirmed; it is also shared with Tag Teamwork.
  const label=tip.querySelector("h3 > "+SOURCE_SELECTOR);
  return entry?.valid && entry.detail===tip.querySelector(".route-relic-detail")
    ? entry.id : label?.getAttribute(SOURCE);
}
function contextualArtKey(api,node,content) {
  const hint=node.closest(".fusion-hint");
  if (hint) {
    const known=hint.getAttribute("data-relic");
    if (known) return known;
    const parent=node.closest(".route-relic-detail,[data-relic-card]");
    const base=parent && (holderKey(parent) || tooltipKey(parent));
    if (!isAtlasRelic(base)) return null;
    const hints=[...parent.querySelectorAll(".fusion-hint")];
    const results=Object.entries(content.fusionMaterials||{}).filter(([,row])=>row?.pieces?.includes(base));
    if (hints.length===results.length) return results[hints.indexOf(hint)]?.[0];
    return null;
  }
  const direct=holderKey(node) || tooltipKey(node);
  if (direct) return direct;
  const tile=node.closest(SHOP);
  const idx=tile?.getAttribute("data-shop-item");
  const item=/^\d+$/.test(idx||"") ? api.state?.()?.run?.shop?.[Number(idx)] : null;
  return item?.kind==="artifact" ? item.id : null;
}
export function relicArtworkCardId(api,node) {
  if (!node?.matches?.(ART_NODES)) return null;
  const content=api.content?.(),info=content?.artifactInfo;
  if (!info) return null;
  const key=contextualArtKey(api,node,content);
  if (key) return isAtlasRelic(key) ? numericArt(info[key]?.art) : null;
  const id=assetCardId(node.getAttribute("src")) || assetCardId(node.getAttribute("data-full-art"));
  if (!id) return null;
  return Object.entries(info).some(([key,row])=>isAtlasRelic(key)&&numericArt(row?.art)===id) ? id : null;
}
async function croppedRelicArt(doc,src) {
  const img=new doc.defaultView.Image();img.src=src;await img.decode();
  if (!img.naturalWidth || !img.naturalHeight) throw Error("Card artwork unavailable");
  const w=img.naturalWidth,h=img.naturalHeight,left=Math.round(w*.12),top=Math.round(h*.192);
  const cw=Math.round(w*.88)-left,ch=Math.round(h*.7)-top,scale=Math.min(1,512/Math.max(cw,ch));
  if (cw<1||ch<1) return src;
  const canvas=doc.createElement("canvas");canvas.width=Math.max(1,Math.round(cw*scale));canvas.height=Math.max(1,Math.round(ch*scale));
  try {
    canvas.getContext("2d").drawImage(img,left,top,cw,ch,0,0,canvas.width,canvas.height);
    return canvas.toDataURL("image/jpeg",.9);
  } catch { return src; }
}
// Some Complete Collection card blobs need its DOM error handler to rebuild
// an inline URL. A detached Image.decode() alone cannot trigger that recovery.
// Ask the native card path once, using a short-lived hidden ordinary image.
function nativeCardSource(doc,id) {
  return new Promise(resolve=>{
    const probe=doc.createElement("img");probe.hidden=true;probe.alt="";
    let done=false;
    const finish=value=>{if(done)return;done=true;clearTimeout(timer);probe.remove();resolve(value);};
    probe.addEventListener("load",()=>finish(probe.naturalWidth>0?probe.src:null),{once:true});
    const timer=setTimeout(()=>finish(null),1200);
    probe.src=new URL("assets/cards/"+id+".jpg",doc.baseURI).href;
    (doc.body||doc.documentElement).append(probe);
  });
}
export function installRelicArtRepair(api,doc=document,getRegistry=()=>loadRelicArtRegistry(doc),{
  delays=[0,200,700,1500],crop=src=>croppedRelicArt(doc,src)
}={}) {
  let disposed=false,registry=null,registryRequest=null;
  const attempts=new WeakMap(),inFlight=new Map(),cache=new Map();
  const wait=ms=>new Promise(resolve=>setTimeout(resolve,ms));
  async function getImages() {
    if (registry) return registry;
    if (!registryRequest) registryRequest=Promise.resolve().then(getRegistry).catch(()=>null).then(value=>{
      if (value instanceof Map) registry=value;
      registryRequest=null;return registry;
    });
    return registryRequest;
  }
  function resolveArt(id) {
    if (cache.has(id)) return Promise.resolve(cache.get(id));
    if (inFlight.has(id)) return inFlight.get(id);
    const task=(async()=>{
      for (const delay of delays) {
        if (delay) await wait(delay);
        if (disposed) return null;
        const images=await getImages();let src;
        try {
          src=images?.get(id) ?? images?.get(String(id));
          if(typeof src==="function")src=await src();
        } catch {}
        if (typeof src==="string" && src) {
          try {
            const art=await crop(src);
            if (art) {
              cache.set(id,art);
              if(cache.size>128)cache.delete(cache.keys().next().value);
              return art;
            }
          } catch {}
        }
      }
      // The actual installed game may have native art even when the Map omits
      // this card. Preserve its cropped art before using the full-card fallback.
      for (const path of ["assets/relics/"+id+".jpg","assets/cards/"+id+".jpg"]) {
        try {
          const url=new URL(path,doc.baseURI).href;
          if(path.startsWith("assets/relics/")) {
            const probe=new doc.defaultView.Image();probe.src=url;await probe.decode();
            return url;
          }
          const art=await crop(url);
          if(art)return art;
        } catch {}
      }
      try {
        const recovered=await nativeCardSource(doc,id);
        if(recovered&&!disposed) {
          const art=await crop(recovered);
          if(art) {
            cache.set(id,art);
            if(cache.size>128)cache.delete(cache.keys().next().value);
            return art;
          }
        }
      } catch {}
      return null;
    })().finally(()=>inFlight.delete(id));
    inFlight.set(id,task);return task;
  }
  function sourceOf(node) {
    return node.matches(ROUTE_ART) ? node.style.backgroundImage : node.getAttribute("src");
  }
  function update(node,source) {
    if(node.matches(ROUTE_ART))node.style.backgroundImage='url("'+source+'")';
    else node.setAttribute("src",source);
  }
  function repair(node) {
    if (disposed || !node?.isConnected || !node.matches?.(ART_NODES)) return;
    const background=node.matches(ROUTE_ART);
    if (!background && (!node.complete || node.naturalWidth>0)) return;
    const original=sourceOf(node);
    if (!background && !original) return;
    const id=relicArtworkCardId(api,node);
    if (!id || (attempts.get(node)?.src===original && attempts.get(node)?.id===id)) return;
    const attempt={src:original,id};attempts.set(node,attempt);
    const current=()=>!disposed&&node.isConnected&&attempts.get(node)===attempt&&
      sourceOf(node)===original&&relicArtworkCardId(api,node)===id&&(background||node.naturalWidth===0);
    void (async()=>{
      // CSS backgrounds have no element error event. Probe only Atlas route
      // chips, not every image on the page, and leave healthy assets alone.
      if (background) {
        const match=/^url\(["']?(.*?)["']?\)$/i.exec(original||"");
        if(match?.[1]) {
          try { const probe=new doc.defaultView.Image();probe.src=match[1];await probe.decode();return; } catch {}
        }
        if(!current())return;
      }
      const art=await resolveArt(id);
      if (!current()) return;
      update(node,art||NO_ART);
      attempts.set(node,{src:sourceOf(node),id});
    })().catch(()=>{});
  }
  // Native thumbnail fallback and asset rewriting may change src inside the
  // same error event. Recheck after those handlers settle, including reused DOM.
  const onError=event=>{const node=event.target;if(node?.matches?.(RELIC_IMAGE))queueMicrotask(()=>repair(node));};
  doc.addEventListener("error",onError,true);
  const scan=node=>{
    if (node.nodeType!==1) return;
    if (node.matches?.(ART_NODES)) repair(node);
    for (const img of node.querySelectorAll?.(ART_NODES)||[]) repair(img);
  };
  const Observer=doc.defaultView?.MutationObserver;
  const observer=Observer?new Observer(records=>{
    const tooltips=new Set();
    for (const record of records) {
      if (record.type==="attributes") {
        if(record.target.matches?.(ART_NODES))repair(record.target);
        else if(record.target.matches?.(ROUTE_TIP))tooltips.add(record.target);
      } else {
        for (const node of record.addedNodes) scan(node);
        // A previously anonymous broken blob can now be attributed after
        // the origin observer confirms the reused tooltip.
        const tip=record.target.closest?.(ROUTE_TIP);
        if(tip)tooltips.add(tip);
      }
    }
    for(const tip of tooltips)scan(tip);
  }):null;
  observer?.observe(doc.body||doc.documentElement,{childList:true,subtree:true,attributes:true,attributeFilter:["src","style","data-full-art","hidden"]});
  scan(doc.body||doc.documentElement);
  return ()=>{disposed=true;observer?.disconnect();doc.removeEventListener("error",onError,true);cache.clear();inFlight.clear();};
}
export default function install(api) {
  installGithubReleaseLink(globalThis.document);
  const stopOrigins = installRouteTooltipOrigins(api);
  const stopArt = installRelicArtRepair(api);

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
  addEventListener("pagehide", () => { observer.disconnect(); resize?.disconnect(); watched.clear(); stopOrigins(); stopArt(); }, {once:true});
  apply();
}
/* Mod-menu share link (UI only; no automatic clipboard or network access). */
export function installGithubReleaseLink(doc=globalThis.document) {
  const id="relic-atlas", repository="https://github.com/gigabit101/RelicAtlas";
  const link=repository.replace(/\/+$/,"")+"/releases/latest";
  const noop=()=>{};
  if(!doc?.body||!doc.querySelectorAll||!doc.createElement)return noop;
  const view=doc.defaultView||globalThis;
  const Observer=view.MutationObserver;
  if(typeof Observer!=="function")return noop;
  const toggleSelector='.mod-manager [data-mod-do="auto-update"][data-mod="'+id+'"]';
  const controlSelector='[data-gigabit-copy-release="'+id+'"]';
  let stopped=false;
  function add(toggle){
    const row=toggle.closest(".mod-update");
    if(!row||row.querySelector(controlSelector))return;
    const group=doc.createElement("span");
    group.setAttribute("data-gigabit-copy-release",id);
    group.setAttribute("data-no-i18n","");
    group.style.cssText="display:inline-flex;flex-wrap:wrap;align-items:center;gap:4px;max-width:100%;margin-inline-start:6px;vertical-align:middle";
    const button=doc.createElement("button");
    button.type="button";
    button.textContent="Copy GitHub link";
    button.title=link;
    button.setAttribute("aria-label","Copy GitHub link for "+"Relic Atlas");
    button.style.cssText="max-width:100%;white-space:normal;overflow-wrap:anywhere";
    const status=doc.createElement("span");
    status.className="mod-update-note";
    status.setAttribute("role","status");
    status.hidden=true;
    const manual=doc.createElement("input");
    manual.type="text";
    manual.readOnly=true;
    manual.value=link;
    manual.hidden=true;
    manual.setAttribute("aria-label","GitHub release link");
    manual.style.cssText="flex:1 0 100%;max-width:100%;min-width:0;box-sizing:border-box";
    manual.addEventListener("click",()=>manual.select());
    button.addEventListener("click",async event=>{
      event.preventDefault();
      event.stopPropagation();
      manual.hidden=true;
      status.hidden=true;
      try {
        await view.navigator.clipboard.writeText(link);
        if(stopped||!group.isConnected)return;
        status.textContent="Copied!";
      } catch {
        if(stopped||!group.isConnected)return;
        status.textContent="Copy this link:";
        manual.hidden=false;
        manual.focus();
        manual.select();
      }
      status.hidden=false;
    });
    group.append(button,status,manual);
    toggle.after(group);
  }
  function inspect(node){
    if(stopped||!node||!node.querySelectorAll)return;
    if(node.matches?.(toggleSelector))add(node);
    for(const toggle of node.querySelectorAll(toggleSelector))add(toggle);
  }
  const observer=new Observer(records=>{
    for(const record of records){
      // Native menu rerenders replace the row or button. Ignore unrelated
      // game mutations and never scan the full duel/shop on each update.
      if(record.target.nodeType===1&&record.target.closest?.(".mod-update")){
        inspect(record.target.closest(".mod-update"));
      }
      for(const node of record.addedNodes)if(node.nodeType===1)inspect(node);
    }
  });
  const host=doc.getElementById?.("modal")||doc.body;
  observer.observe(host,{childList:true,subtree:true});
  inspect(host);
  function cleanup(){
    if(stopped)return;
    stopped=true;
    observer.disconnect();
    view.removeEventListener?.("pagehide",cleanup);
    for(const node of doc.querySelectorAll(controlSelector))node.remove();
  }
  view.addEventListener?.("pagehide",cleanup,{once:true});
  return cleanup;
}
