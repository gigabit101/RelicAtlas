"""Fusion Foundry: an actual fusion during an encounter's shop pays once."""
from functools import wraps
from inspect import signature

FOUNDRY = "relic_atlas_fusion_foundry"
MARK = "_relic_atlas_foundry_shop"
_tag_purchases = []


def pay(run):
    import approved_relics
    import content
    encounter = approved_relics.encounter_key(run)
    if run.get(MARK) == encounter or type(run.get("gold")) is not int:
        return
    run[MARK] = encounter
    run["gold"] = min(content.MAX_COINS, run["gold"] + 25)


def install(game):
    import relic_fusions
    from tag_campaign import TagCampaign

    fuse = getattr(relic_fusions, "fuse", None)
    carts = getattr(TagCampaign, "buy_carts", None)
    if not callable(fuse) or not callable(carts):
        return
    if getattr(fuse, "_relic_atlas_foundry", False) or getattr(carts, "_relic_atlas_foundry", False):
        return
    try:
        if tuple(signature(fuse).parameters) != ("run",) or tuple(signature(carts).parameters) != ("self",):
            return
    except (TypeError, ValueError):
        return

    @wraps(fuse)
    def patched_fuse(run):
        made = fuse(run)
        if not made or run.get("stage") != "shop" or run.get("challenge_level") == -1:
            return made
        if not relic_fusions.have(run.get("artifacts") or (), FOUNDRY):
            return made
        if run.get("history_mode") == "tag":
            if _tag_purchases:
                ctx = _tag_purchases[-1]
                if any(run is seat for seat in ctx["players"]):
                    ctx["qualified"] = True
        else:
            pay(run)
        return made

    @wraps(carts)
    def patched_carts(self):
        ctx = {"players": self.players, "qualified": False}
        _tag_purchases.append(ctx)
        try:
            result = carts(self)
            if ctx["qualified"]:
                pay(self.shared)
                self.sync()
            return result
        finally:
            _tag_purchases.pop()

    patched_fuse._relic_atlas_foundry = True
    patched_carts._relic_atlas_foundry = True
    relic_fusions.fuse = patched_fuse
    TagCampaign.buy_carts = patched_carts
