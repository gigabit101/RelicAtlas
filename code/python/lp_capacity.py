"""Relic Atlas healing-limit extensions for 0.2.69.

Only the run's owned relics affect this additive limit, not Magic Mirror.
Native play may carry more LP out of a duel; we do not clamp a duel result,
change starting LP, or create LP when a relic is acquired.
"""
from functools import wraps
from types import CodeType
import sys

CAPACITY = {
    "relic_atlas_vitality_crystal": 2000,
    "relic_atlas_heart_reservoir": 4000,
    "relic_atlas_eternal_heart": 6000,
}

def capacity_bonus(run):
    if not isinstance(run, dict) or run.get("challenge_level") == -1:
        return 0
    from relic_fusions import have
    owned = run.get("artifacts") or []
    if not isinstance(owned, (list, tuple)):
        return 0
    return sum(value for key, value in CAPACITY.items() if have(owned, key))

def _known_cap(code):
    """Known native cap arithmetic uses 4000/8000 plus 2000 per Ankh."""
    return (isinstance(code, CodeType) and
            {"ankh", 4000, 8000, 2000}.issubset(
                item for item in code.co_consts if type(item) in (str, int)) and
            "copies" in code.co_names)

class _CampaignHealingProxy:
    """Forward the module-local ar binding unchanged except the single cap site."""
    def __init__(self, original, finish_code):
        self.original = original
        self.finish_code = finish_code

    def __getattr__(self, name):
        return getattr(self.original, name)

    def copies(self, run, key):
        count = self.original.copies(run, key)
        if key == "ankh" and sys._getframe(1).f_code is self.finish_code:
            # Native arithmetic is base + 2000 * copies; each tier is an
            # exact multiple of 2000. Never expose phantom Ankh ownership.
            return count + capacity_bonus(run) // 2000
        return count

def install(game=None):
    """Called from on_cards_installed, while campaign_expansion.install runs.

    Patch only a recognized 0.2.69 cap implementation. A future game changing
    this shape keeps its stock rules instead of silently changing unrelated
    behavior. Both patches succeed together or neither is installed.
    """
    import archetype_relics
    import campaign_expansion
    base = getattr(archetype_relics, "healing_limit", None)
    ar = getattr(campaign_expansion, "ar", None)
    if getattr(base, "_relic_atlas_lp_capacity", False):
        return isinstance(ar, _CampaignHealingProxy)
    code = getattr(getattr(campaign_expansion, "install", None), "__code__", None)
    if not isinstance(code, CodeType) or not callable(base) or not callable(getattr(ar, "copies", None)):
        return False
    matches = [c for c in code.co_consts if isinstance(c, CodeType) and c.co_name == "finish_duel"]
    if len(matches) != 1 or not _known_cap(matches[0]):
        return False
    if not _known_cap(getattr(base, "__code__", None)):
        return False

    @wraps(base)
    def healing_limit(run):
        return base(run) + capacity_bonus(run)

    healing_limit._relic_atlas_lp_capacity = True
    campaign_expansion.ar = _CampaignHealingProxy(ar, matches[0])
    archetype_relics.healing_limit = healing_limit
    return True
