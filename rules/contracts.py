"""Relic Atlas contract rewards. No I/O, random rolls or persistent state."""
from collections import Counter

PREFIX = "relic_atlas_"
FUSION, RITUAL, SYNCHRO, XYZ, PENDULUM, LINK = 0x40, 0x80, 0x2000, 0x800000, 0x1000000, 0x4000000
EXTRA = FUSION | SYNCHRO | XYZ | LINK
SPELL, TRAP = 2, 4
NORMAL, MONSTER = 0x10, 1
SPELL_SUBTYPES = (0x10000, 0x20000, 0x40000, 0x80000, RITUAL)
TRAP_SUBTYPES = (0x20000, 0x100000)
GOLD_CAP, HEAL_CAP = 160, 1200
BOUNTIES = {
    "spectrum_ledger": (45, 0), "level_manifest": (40, 0),
    "rank_manifest": (45, 0), "balanced_supplies": (35, 0),
    "museum_curator": (45, 0), "spare_blueprints": (30, 0),
    "full_house": (40, 0), "paired_collection": (45, 0),
    "reserve_archive": (35, 0), "spell_palette": (45, 0),
    "trap_palette": (35, 0), "extra_quartet": (60, 0),
    "vanilla_bridge": (0, 600), "ritual_inventory": (0, 700),
    "pendulum_compromise": (0, 600), "bastion_blueprints": (0, 600),
}

def num(c, key):
    try:
        return int(c.get("data", {}).get(key) or 0)
    except (TypeError, ValueError):
        return 0

def kind(c):
    return num(c, "type")

def level(c):
    return num(c, "level") & 0xff

def subtype(c, masks):
    return next((m for m in masks if kind(c) & m), 0)

def identity(c, cards):
    alias = num(c, "alias")
    card = cards.get(alias, c) if alias else c
    return str(card.get("name") or card.get("id") or "").casefold()

def qualify(run, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return set()
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected) or len(set(selected)) != len(selected):
        return set()
    deck = [cards.get(pool[i]) for i in selected]
    if not deck or any(not isinstance(c, dict) or not isinstance(c.get("data"), dict) for c in deck):
        return set()
    main = [c for c in deck if not kind(c) & EXTRA]
    extra = [c for c in deck if kind(c) & EXTRA]
    mons = [c for c in main if kind(c) & MONSTER]
    spells = [c for c in main if kind(c) & SPELL]
    traps = [c for c in main if kind(c) & TRAP]
    name = lambda c: identity(c, cards)
    attrs = Counter(num(c, "attribute") for c in mons)
    attrs.pop(0, None)
    types = {num(c,"race") for c in mons if kind(c)&NORMAL and level(c)>=5}
    types.discard(0)
    main_names = Counter(name(c) for c in main)
    selected_names = {name(c) for c in deck}
    unused = {}
    for cid in pool:
        c = cards.get(cid)
        if isinstance(c, dict) and isinstance(c.get("data"), dict) and name(c) not in selected_names:
            unused[name(c)] = c
    spell_types = Counter(subtype(c,SPELL_SUBTYPES) for c in spells)
    trap_types = Counter(subtype(c,TRAP_SUBTYPES) for c in traps)
    normal = {name(c) for c in mons if kind(c)&NORMAL and 1<=level(c)<=4}
    normal_st = {name(c) for c in spells if subtype(c,SPELL_SUBTYPES)==0} | {name(c) for c in traps if subtype(c,TRAP_SUBTYPES)==0}
    pend = [c for c in mons if kind(c)&PENDULUM]
    conditions = {
        "spectrum_ledger": sum(n>=2 for n in attrs.values()) >= 5,
        "level_manifest": set(range(1,7)) <= {level(c) for c in mons},
        "rank_manifest": len({level(c) for c in extra if kind(c)&XYZ and level(c)>0}) >= 4,
        "balanced_supplies": len(spells)==len(traps) and len(spells)>=5,
        "museum_curator": len(types)>=4,
        "spare_blueprints": len(extra)>=6 and len({name(c) for c in extra})==len(extra),
        "full_house": sum(n==3 for n in main_names.values())>=5,
        "paired_collection": sum(n==2 for n in main_names.values())>=8 and max(main_names.values(),default=0)<=2,
        "reserve_archive": len(unused)>=12 and all(any(kind(c)&bit for c in unused.values()) for bit in (MONSTER,SPELL,TRAP)),
        "spell_palette": len(spell_types)>=5,
        "trap_palette": all(trap_types[t]>=2 for t in (0,*TRAP_SUBTYPES)),
        "extra_quartet": all(sum(bool(kind(c)&bit) for c in extra)>=2 for bit in (FUSION,SYNCHRO,XYZ,LINK)),
        "vanilla_bridge": len(normal)>=6 and len(normal_st)>=3,
        "ritual_inventory": len({name(c) for c in mons if kind(c)&RITUAL})>=3 and len({name(c) for c in spells if kind(c)&RITUAL})>=3,
        "pendulum_compromise": len(pend)>=4 and len({name(c) for c in pend if 0<=num(c,"lscale")<=3})>=2 and len({name(c) for c in pend if num(c,"lscale")>=7})>=2,
        "bastion_blueprints": sum(num(c,"defense")>=2000 and 0<=num(c,"attack")<1500 for c in mons)>=8,
    }
    return {k for k,yes in conditions.items() if yes}

def apply(run, info):
    if info.get("when") != "duel_won" or not info.get("won") or run.get("challenge_level")==-1:
        return
    import campaign
    import content
    import approved_relics as ar
    import relic_fusions
    import relic_affinity
    owned = run.get("artifacts") or []
    active = {k for k in BOUNTIES if relic_fusions.have(owned,PREFIX+k)}
    sacred = relic_fusions.have(owned, PREFIX+"sacred_offering")
    if not active and not sacred:
        return
    # For cooperative games, only the host's wallet and LP are authoritative.
    decks = [run]
    if run.get("history_mode")=="tag":
        if run.get("tag_seat")!=0:
            return
        partner=getattr(relic_affinity,"TAG_PARTNER",None)
        if not isinstance(partner,dict) or partner.get("tag_seat")!=1 or partner.get("history_mode")!="tag":
            return
        decks.append(partner)
    eligible=set()
    for d in decks:
        eligible.update(qualify(d,campaign.BY_ID))
    earned=active&eligible
    blow = info.get("final_blow") or {}
    card = campaign.BY_ID.get(blow.get("card"), {}) if isinstance(blow, dict) else {}
    ra_finish = sacred and (num(card, "alias") or card.get("id")) == 10000010
    gold=min(GOLD_CAP,sum(BOUNTIES[k][0] for k in earned)+(50 if ra_finish else 0))
    heal=min(HEAL_CAP,sum(BOUNTIES[k][1] for k in earned))
    if gold:
        run["gold"]=min(int(getattr(content,"MAX_COINS",999999)),int(run.get("gold",0))+gold)
    if heal and run.get("lp",0)>0 and ar.can_heal(run,between=True) and not (ar.has(run,"sudden_death") or ar.has(run,"glass_shard")):
        from archetype_relics import healing_limit
        run["lp"]+=max(0,min(int(heal*ar.heal_scale(run)),healing_limit(run)-run["lp"]))
