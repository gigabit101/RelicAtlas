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


def on_relic_allowed(run, key):
    # Keep this optional card-pack relic out of shops if none of its
    # supported Fusion Monsters exist in the installed card catalogue.
    if key != "relic_atlas_dark_metamorphosis":
        return True
    import campaign
    return any(cid in campaign.BY_ID for cid in DARK_FUSIONS)
