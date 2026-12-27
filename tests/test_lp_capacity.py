"""Synthetic regression for the isolated LP cap hook; no game data required."""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
from types import ModuleType
from unittest.mock import patch
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = spec_from_file_location("atlas_lp", ROOT / "code" / "python" / "lp_capacity.py")
lp = module_from_spec(spec)
spec.loader.exec_module(lp)
V, H, E = tuple(lp.CAPACITY)
L = "relic_atlas_life_eternal"

ar = ModuleType("approved_relics")
def copies(run, key):
    return 0 if run.get("challenge_level") == -1 else run.get("artifacts", []).count(key)
ar.copies = copies
arch = ModuleType("archetype_relics")
arch.ar = ar
exec("""
def healing_limit(run):
    return (4000 if run.get('challenge_level', 0) >= 4 else 8000) + 2000 * ar.copies(run, 'ankh')
""", arch.__dict__)
ce = ModuleType("campaign_expansion")
ce.ar = ar
exec("""
def install(game=None):
    def finish_duel(run):
        return (4000 if run.get('challenge_level', 0) >= 4 else 8000) + 2000 * ar.copies(run, 'ankh')
    return finish_duel
""", ce.__dict__)
finish = ce.install()
fusions = ModuleType("relic_fusions")
fusions.have = lambda owned, key: key in owned or (L in owned and key in lp.CAPACITY)
modules = dict(campaign_expansion=ce, archetype_relics=arch, relic_fusions=fusions)
base = arch.healing_limit
with patch.dict(sys.modules, modules):
    assert lp.install()
    wrapped = arch.healing_limit
    assert lp.install() and wrapped is arch.healing_limit
    for owned, bonus in [([],0),([V],2000),([H],4000),([E],6000),
                         ([L],12000),([V,H,E],12000),([L,V,V],12000)]:
        for level, expected in [(-1,8000),(0,8000+bonus),(4,4000+bonus),(6,4000+bonus)]:
            run = {"artifacts": owned, "challenge_level": level, "lp": 5000}
            assert finish(run) == arch.healing_limit(run) == expected
            assert ce.ar.copies(run, "ankh") == ar.copies(run, "ankh") == 0
            assert run["lp"] == 5000
    run = {"artifacts": [L, "ankh"], "challenge_level": 0}
    assert finish(run) == arch.healing_limit(run) == 22000
    assert arch.healing_limit({"artifacts":[],"mirror_copy":L}) == 8000
    # Unrecognized future implementation fails closed without partial changes.
    ce.ar = ar
    arch.healing_limit = lambda run: 9000
    unknown = arch.healing_limit
    assert not lp.install()
    assert ce.ar is ar and arch.healing_limit is unknown
    arch.healing_limit = base

print("Extra LP cap, nested ownership, native Ankh isolation, CL4, easy suppression and fail-closed guard passed")
