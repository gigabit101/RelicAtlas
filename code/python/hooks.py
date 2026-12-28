"""Run-specific Extra Deck capacity. Preserve the existing Dimensional Vault ID."""
from functools import wraps

VAULT = "dimensional_vault"
ADDITIONS = {
    "relic_atlas_pocket_dimension": 10,
    "relic_atlas_astral_repository": 20,
    "relic_atlas_void_codex": 30,
}


def on_content_loaded(content):
    import mod_deck_rules as rules
    import relic_fusions

    original = getattr(rules, "current", None)
    default = getattr(rules, "EXTRA_MAX", None)
    have = getattr(relic_fusions, "have", None)
    # Keep future game versions playable if the required interfaces change.
    if not callable(original) or type(default) is not int or not callable(have):
        return
    if not callable(getattr(rules, "extra_max", None)) or not callable(getattr(rules, "client", None)):
        return
    if getattr(original, "_relic_atlas_capacity", False):
        return

    # If the original standalone hook was installed first, its direct vault
    # doubles the result already. If ours loads first the marker below stops
    # the old hook wrapping it again. The standalone mod should be disabled
    # to avoid registering its duplicate catalogue entry.
    previous_vault = bool(getattr(original, "_dimensional_vault", False))

    @wraps(original)
    def current(run):
        result = original(run)
        if not isinstance(run, dict) or not isinstance(result, dict):
            return result
        owned = run.get("artifacts") or ()
        if not isinstance(owned, (list, tuple)) or not owned:
            return result
        doubles = have(owned, VAULT)
        bonus = sum(n for k, n in ADDITIONS.items() if have(owned, k))
        if not doubles and not bonus:
            return result
        base = result.get("extra", default)
        if type(base) is not int or base < 0:
            return result
        if doubles and not (previous_vault and VAULT in owned):
            base *= 2
        merged = dict(result)
        merged["extra"] = base + bonus
        return merged

    current._relic_atlas_capacity = True
    current._dimensional_vault = True
    rules.current = current

def on_cards_installed(game):
    from . import foundry, lp_capacity, window_shopper
    foundry.install(game)
    lp_capacity.install(game)
    window_shopper.defer_install(game)


DARK_FUSIONS = {13293158, 21947653, 22160245, 50282757, 58332301, 86676862, 86165817}


# Elemental HERO is the 0x3008 subset of HERO, not all HERO families.
HERO_RELICS = {
    "relic_atlas_elemental_convergence", "relic_atlas_miracle_recycler",
    "relic_atlas_heroic_rescue", "relic_atlas_united_elements",
    "relic_atlas_skyscraper_blueprint", "relic_atlas_heroic_intervention",
}
EXTRA_MONSTER = 0x40 | 0x2000 | 0x800000 | 0x4000000
FIELD_SPELLS = {63035430, 47596607}
MIRACLE_FUSION = 45906428


def _hero(c):
    if not isinstance(c, dict) or not isinstance(c.get("data"), dict):
        return False
    d = c["data"]
    try:
        return bool(int(d.get("type", 0)) & 1) and any(
            (int(code) & 0xfff) == 8 and (int(code) & 0x3008) == 0x3008
            for code in (d.get("setcodes") or ())
        )
    except (TypeError, ValueError):
        return False


def _hero_deck_allows(run, key, cards):
    """Use only selected deck indices, not unselected collection or card marks."""
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [cards.get(pool[i], {}) for i in set(selected)]
    heroes = [c for c in deck if _hero(c)]
    main = [c for c in heroes if not int(c["data"]["type"]) & EXTRA_MONSTER]
    fusions = [c for c in heroes if int(c["data"]["type"]) & 0x40]
    ids = {c.get("id") for c in deck if isinstance(c, dict)}
    if not main:
        return False
    if key == "relic_atlas_skyscraper_blueprint":
        return bool(ids & FIELD_SPELLS)
    if not fusions:
        return False
    if key == "relic_atlas_miracle_recycler":
        return MIRACLE_FUSION in ids
    if key == "relic_atlas_heroic_rescue":
        return any(1 <= (int(c["data"].get("level", c.get("level", 0)) or 0) & 0xff) <= 4 for c in main)
    return True



# These are printed archetype subsets, not card-name substring matches.
BLACKWING, SYNCHRON, JUNK = 0x33, 0x1017, 0x43
SYNCHRO, TUNER = 0x2000, 0x1000
BLACK_WHIRLWIND, STARDUST_DRAGON = 91351370, 44508094
BLACKWING_RELICS = {
    "relic_atlas_midnight_formation", "relic_atlas_feather_recovery",
    "relic_atlas_whirlwind_resurgence", "relic_atlas_night_patrol",
}
SYNCHRON_RELICS = {
    "relic_atlas_scrap_workshop", "relic_atlas_overclocked_tuner",
    "relic_atlas_stardust_sanctuary", "relic_atlas_junkyard_armour",
}


def _is_set(c, archetype):
    if not isinstance(c, dict) or not isinstance(c.get("data"), dict):
        return False
    try:
        return bool(int(c["data"].get("type", 0)) & 1) and any(
            (int(code) & 0xfff) == (archetype & 0xfff)
            and (int(code) & archetype) == archetype
            for code in (c["data"].get("setcodes") or ())
        )
    except (TypeError, ValueError):
        return False


def _kind(c):
    try:
        return int(c.get("data", {}).get("type", 0))
    except (TypeError, ValueError, AttributeError):
        return 0


def _synchro_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    ids = {c.get("id") for c in deck}
    synchros = [c for c in deck if _kind(c) & SYNCHRO]
    main = [c for c in deck if _kind(c) & 1 and not _kind(c) & EXTRA_MONSTER]
    if key in BLACKWING_RELICS:
        if not any(_is_set(c, BLACKWING) for c in main):
            return False
        if key == "relic_atlas_feather_recovery":
            return True
        if key == "relic_atlas_whirlwind_resurgence":
            return BLACK_WHIRLWIND in ids
        return any(_is_set(c, BLACKWING) for c in synchros)
    if key == "relic_atlas_stardust_sanctuary":
        return STARDUST_DRAGON in ids
    if key == "relic_atlas_junkyard_armour":
        return bool(synchros) and any(_is_set(c, JUNK) for c in main)
    synchron_tuners = any(_is_set(c, SYNCHRON) and _kind(c) & TUNER for c in main)
    if key == "relic_atlas_overclocked_tuner":
        return synchron_tuners
    return bool(synchros and synchron_tuners)


def on_relic_allowed(run, key):
    # Keep optional card-pack relics out of shops where they cannot be used.
    if key == "relic_atlas_dark_metamorphosis":
        import campaign
        return any(cid in campaign.BY_ID for cid in DARK_FUSIONS)
    if key not in HERO_RELICS | BLACKWING_RELICS | SYNCHRON_RELICS:
        return True
    import campaign
    import relic_affinity
    gate = _hero_deck_allows if key in HERO_RELICS else _synchro_deck_allows
    return any(gate(member, key, campaign.BY_ID)
               for member in relic_affinity.team(run))
