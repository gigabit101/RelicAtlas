"""Self-contained tests using only synthetic cards; no installed game or saves."""
from pathlib import Path
import importlib.util
import json
import sys
from types import SimpleNamespace
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("contracts", ROOT / "rules" / "contracts.py")
contracts = importlib.util.module_from_spec(spec)
spec.loader.exec_module(contracts)
rows = json.loads((ROOT / "relics.json").read_text(encoding="utf-8"))["add"]
keys = {r["key"] for r in rows}
assert len(rows) == len(keys) == 153
assert len({r["name"].casefold() for r in rows}) == 153
bases = {r["key"] for r in rows if not r.get("fused_from")}
fused = [r for r in rows if r.get("fused_from")]
assert len(bases) == 102 and len(fused) == 51
assert all(len(r["fused_from"]) == (3 if r["key"] in {"relic_atlas_life_eternal","relic_atlas_grand_tactical_grimoire"} else 2) and set(r["fused_from"]) <= keys for r in fused)
assert len({p for r in fused for p in r["fused_from"]}) == 104
assert all(k.startswith(contracts.PREFIX) or k == "dimensional_vault" for k in keys)
assert {"relic_atlas_" + k for k in contracts.BOUNTIES} <= bases
weights = json.loads((ROOT / "weights.json").read_text(encoding="utf-8"))["relics"]
assert set(weights) == bases and all(w["weight"] > 0 for w in weights.values())
lua_keys = {p.stem for p in (ROOT / "relics").glob("*.lua")}
assert len(lua_keys) == 116 and lua_keys <= keys
assert len(lua_keys & bases) == 77
assert bases - lua_keys == {"relic_atlas_" + key for key in contracts.BOUNTIES} | {"dimensional_vault","relic_atlas_pocket_dimension","relic_atlas_astral_repository","relic_atlas_void_codex","relic_atlas_fusion_foundry","relic_atlas_window_shopper","relic_atlas_vitality_crystal","relic_atlas_heart_reservoir","relic_atlas_eternal_heart"}
# Every new paired fusion contains exactly its two guarded base effects.
for recipe in ("sovereigns_guard", "arcane_engine", "last_bastion", "eternal_seal"):
    row = next(r for r in fused if r["key"] == "relic_atlas_" + recipe)
    scripts = [(ROOT / "relics" / (k + ".lua")).read_text(encoding="utf-8").strip() for k in row["fused_from"]]
    actual = (ROOT / "relics" / (row["key"] + ".lua")).read_text(encoding="utf-8").strip()
    assert actual == "\n\n".join(scripts), recipe
    for key, script in zip(row["fused_from"], scripts):
        assert "if not __relic_atlas_v5." + key.removeprefix("relic_atlas_") in script
for recipe in ("dimensional_indemnity", "distortion_matrix", "accord_of_arms"):
    row = next(r for r in fused if r["key"] == "relic_atlas_" + recipe)
    scripts = [(ROOT / "relics" / (k + ".lua")).read_text(encoding="utf-8").strip() for k in row["fused_from"]]
    actual = (ROOT / "relics" / (row["key"] + ".lua")).read_text(encoding="utf-8").strip()
    assert actual == "\n\n".join(scripts), recipe
    for key, script in zip(row["fused_from"], scripts):
        assert "if not __relic_atlas_v6." + key.removeprefix("relic_atlas_") in script
for recipe in ("recovery_pact", "unyielding_formation", "pendulum_detente"):
    row = next(r for r in fused if r["key"] == "relic_atlas_" + recipe)
    scripts = [(ROOT / "relics" / (k + ".lua")).read_text(encoding="utf-8").strip() for k in row["fused_from"]]
    actual = (ROOT / "relics" / (row["key"] + ".lua")).read_text(encoding="utf-8").strip()
    assert actual == "\n\n".join(scripts), recipe
    for key, script in zip(row["fused_from"], scripts):
        assert "if not __relic_atlas_v7." + key.removeprefix("relic_atlas_") in script
print("Catalogue and fusion recipe structure passed")
# Synthetic printed-card fixtures: each predicate independently true and false.
def fixture(specs, unused=()):
    cards={}
    for i,s in enumerate(list(specs)+list(unused),1):
        t,l,a,r,at,de,scale,n=s
        cards[i]={'id':i,'name':n or str(i),'data':{'type':t,'level':l,'attribute':a,'race':r,'attack':at,'defense':de,'lscale':scale}}
    return {'pool':list(cards),'selected':list(range(len(specs)))},cards
def m(l=4,a=1,r=1,at=1600,de=1500,t=33,scale=0,n=None):return t,l,a,r,at,de,scale,n
def st(t=2,n=None):return t,0,0,0,0,0,0,n
checks={
'spectrum_ledger':[m(a=a) for a in (1,2,4,8,16) for _ in range(2)],
'level_manifest':[m(l=n) for n in range(1,7)],
'rank_manifest':[m(l=n,t=1|0x800000) for n in range(2,6)],
'balanced_supplies':[st(2) for _ in range(5)]+[st(4) for _ in range(5)],
'museum_curator':[m(l=5,r=r,t=17) for r in (1,2,4,8)],
'spare_blueprints':[m(t=65) for _ in range(6)],
'full_house':[m(n=str(n)) for n in range(5) for _ in range(3)],
'paired_collection':[m(n=str(n)) for n in range(8) for _ in range(2)],
'spell_palette':[st(2|b) for b in (0,0x10000,0x20000,0x40000,0x80000)],
'trap_palette':[st(4|b) for b in (0,0x20000,0x100000) for _ in range(2)],
'extra_quartet':[m(t=1|b) for b in (0x40,0x2000,0x800000,0x4000000) for _ in range(2)],
'vanilla_bridge':[m(t=17) for _ in range(6)]+[st(2) for _ in range(3)],
'ritual_inventory':[m(t=1|0x80) for _ in range(3)]+[st(2|0x80) for _ in range(3)],
'pendulum_compromise':[m(t=33|0x1000000,scale=s) for s in (1,2,7,8)],
'bastion_blueprints':[m(at=1000,de=2100) for _ in range(8)]}
for k,specs in checks.items():
    r,c=fixture(specs)
    assert k in contracts.qualify(r,c),(k,contracts.qualify(r,c))
    r['selected'].pop()
    assert k not in contracts.qualify(r,c),(k,contracts.qualify(r,c))
r,c=fixture([m()], [m() for _ in range(10)]+[st(2),st(4)])
assert 'reserve_archive' in contracts.qualify(r,c)
r['selected'].append(1)
assert 'reserve_archive' not in contracts.qualify(r,c)
print('All 16 contract predicates pass positive and boundary-negative tests')

# Mock only campaign adapter modules to test authoritative, bounded payouts.
r,c=fixture([st(2) for _ in range(5)]+[st(4) for _ in range(5)])
r.update(gold=100,lp=5000,artifacts=["relic_atlas_balanced_supplies"],challenge_level=0)
modules={
    "campaign": SimpleNamespace(BY_ID=c),
    "content": SimpleNamespace(MAX_COINS=999999),
    "approved_relics": SimpleNamespace(can_heal=lambda run,between: True,has=lambda run,key: False,heal_scale=lambda run:1),
    "relic_fusions": SimpleNamespace(have=lambda owned,key: key in owned),
    "relic_affinity": SimpleNamespace(TAG_PARTNER=None),
    "archetype_relics": SimpleNamespace(healing_limit=lambda run:8000),
}
with patch.dict(sys.modules,modules):
    contracts.apply(r,{"when":"duel_won","won":False})
    assert r["gold"]==100
    contracts.apply(r,{"when":"duel_won","won":True})
    assert r["gold"]==135
    partner=dict(r,history_mode="tag",tag_seat=1,gold=135)
    r.update(history_mode="tag",tag_seat=0)
    modules["relic_affinity"].TAG_PARTNER=partner
    contracts.apply(partner,{"when":"duel_won","won":True})
    assert partner["gold"]==135
    contracts.apply(r,{"when":"duel_won","won":True})
    assert r["gold"]==170, r
    r["challenge_level"]=-1
    contracts.apply(r,{"when":"duel_won","won":True})
    assert r["gold"]==170

print("Solo, Tag host-only and disabled-reward cases passed")

# Synthetic capacity and fusion checks, including the old standalone wrapper order.
spec = importlib.util.spec_from_file_location("capacity", ROOT / "code" / "python" / "hooks.py")
capacity = importlib.util.module_from_spec(spec)
spec.loader.exec_module(capacity)
recipes = {r["key"]: r["fused_from"] for r in fused}
def have(owned,key):
    return key in owned or any(key in pieces and have(owned, f) for f,pieces in recipes.items())
V, P, A, C = ("dimensional_vault", "relic_atlas_pocket_dimension",
               "relic_atlas_astral_repository", "relic_atlas_void_codex")
E, B, I = ("relic_atlas_expanded_vault", "relic_atlas_boundless_archive",
           "relic_atlas_infinite_vault")
def original(run):
    return {"extra":run.get("cap",15),"copies":2}
def old(run):
    result=original(run)
    if V in run.get("artifacts",[]):
        result["extra"]*=2
    return result
old._dimensional_vault=True
for previous in (original,old):
    rules = SimpleNamespace(current=previous,EXTRA_MAX=15,extra_max=lambda r:None,client=lambda r:None)
    with patch.dict(sys.modules,{"mod_deck_rules":rules,"relic_fusions":SimpleNamespace(have=have)}):
        capacity.on_content_loaded(None)
        wrapper=rules.current
        capacity.on_content_loaded(None)
        assert rules.current is wrapper
        assert wrapper._dimensional_vault
        for owned,limit in [([],15),([V],30),([P],25),([A],35),([C],45),
                            ([V,P,A,C],90),([E],40),([B],65),([I],90),
                            ([E,B,I,V,V],90)]:
            assert wrapper({"artifacts":owned})=={"extra":limit,"copies":2},(previous,owned,wrapper({"artifacts":owned}))
        assert wrapper({"artifacts":[I],"cap":10})=={"extra":80,"copies":2}
        assert wrapper({"artifacts":[],"cap":10})=={"extra":10,"copies":2}
print("Extra Deck capacity, nested fusions, old wrapper order and lower base cap passed")


# Dark Metamorphosis exposes exactly the seven known Dark Fusion recipes.
# Native engine tests additionally use each real card script.
import re
dark = (ROOT / "relics" / "relic_atlas_dark_metamorphosis.lua").read_text(encoding="utf-8")
expected_dark = {13293158, 21947653, 22160245, 50282757, 58332301, 86676862, 86165817}
assert {int(code) for code in re.findall(r"\[(\d+)\]=function", dark)} == expected_dark
assert "se==proc" in dark and "original(e,se,sp,st,...)" in dark
assert "used==D.GetTurnCount()" in dark and "c:SetMaterial(materials)" in dark
print("Dark Metamorphosis recipe and scoped summon-condition coverage passed")


# HERO shop eligibility uses selected cards, the real archetype subset, and same-deck support.
hero_main = {'id': 21844576, 'data': {'type': 17, 'level': 3, 'setcodes': [0x3008]}}
hero_fusion = {'id': 35809262, 'data': {'type': 65, 'level': 6, 'setcodes': [0x3008, 389]}}
evil = {'id': 13293158, 'data': {'type': 65, 'level': 8, 'setcodes': [0x6008]}}
hero_spell = {'id': 45906428, 'data': {'type': 2, 'setcodes': [70]}}
city = {'id': 63035430, 'data': {'type': 0x80002, 'setcodes': [246]}}
blue = {'id': 89631139, 'data': {'type': 17, 'level': 8, 'setcodes': [0xdd]}}
hero_cards = {c['id']: c for c in [hero_main, hero_fusion, evil, hero_spell, city, blue]}
all_hero = {'pool': list(hero_cards), 'selected': [0, 1, 3, 4], 'history_mode': 'tag'}
no_hero = {'pool': list(hero_cards), 'selected': [2, 5], 'history_mode': 'tag'}
assert capacity._hero(hero_main) and capacity._hero(hero_fusion)
assert not capacity._hero(evil) and not capacity._hero(blue)
with patch.dict(sys.modules, {'campaign': SimpleNamespace(BY_ID=hero_cards),
                             'relic_affinity': SimpleNamespace(team=lambda r: [r])}):
    for key in capacity.HERO_RELICS:
        assert capacity.on_relic_allowed(all_hero, key), key
        assert not capacity.on_relic_allowed(no_hero, key), key
    assert not capacity.on_relic_allowed(dict(all_hero, selected=[0,1]), 'relic_atlas_miracle_recycler')
    assert not capacity.on_relic_allowed(dict(all_hero, selected=[0,1]), 'relic_atlas_skyscraper_blueprint')
    assert not capacity.on_relic_allowed(dict(all_hero, selected=[0,2,3,4]), 'relic_atlas_elemental_convergence')
    assert not capacity.on_relic_allowed(dict(all_hero, selected=[0,1,50]), 'relic_atlas_elemental_convergence')
with patch.dict(sys.modules, {'campaign': SimpleNamespace(BY_ID=hero_cards),
                             'relic_affinity': SimpleNamespace(team=lambda r: [r, all_hero])}):
    assert all(capacity.on_relic_allowed(no_hero, k) for k in capacity.HERO_RELICS)
for recipe in ('elemental_unity', 'miracle_vanguard', 'guardian_of_hero_city'):
    row = next(r for r in fused if r['key']=='relic_atlas_'+recipe)
    actual = (ROOT/'relics'/(row['key']+'.lua')).read_text(encoding='utf-8').strip()
    assert actual == '\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
print('HERO shop gating, Tag eligibility and three fusion recipes passed')


# Printed Blackwing, Synchron, Junk set codes; no unrelated HERO/Warrior/Dragon match.
def synchro_card(cid, code, kind):
    return {'id': cid, 'data': {'setcodes': code, 'type': kind, 'level': 4}}
gale = synchro_card(2009101, [0x33], 0x1021)
nothung = synchro_card(95040215, [0x33], 0x2021)
whirlwind = synchro_card(91351370, [], 0x20002)
junk = synchro_card(63977008, [0x1017, 0x43], 0x1021)
stardust = synchro_card(44508094, [0xa3], 0x2021)
junk_warrior = synchro_card(60800381, [0x43, 0x2066], 0x2021)
generic_tuner = synchro_card(100, [0x17], 0x1021) # not Synchron subset
generic_synchro = synchro_card(101, [], 0x2021)
cards = {c['id']:c for c in [gale,nothung,whirlwind,junk,stardust,junk_warrior,generic_tuner,generic_synchro]}
def deck(*cs):
    return {'pool': list(cards), 'selected': [list(cards).index(c['id']) for c in cs], 'history_mode':'tag'}
crow = deck(gale,nothung,whirlwind)
yusei = deck(junk,stardust,junk_warrior)
generic = deck(generic_tuner,generic_synchro)
assert capacity._is_set(junk,0x1017) and capacity._is_set(junk,0x43)
assert not capacity._is_set(generic_tuner,0x1017)
with patch.dict(sys.modules, {'campaign':SimpleNamespace(BY_ID=cards),
                             'relic_affinity':SimpleNamespace(team=lambda r:[r])}):
    for key in capacity.BLACKWING_RELICS:
        assert capacity.on_relic_allowed(crow,key)
        assert not capacity.on_relic_allowed(yusei,key)
        assert not capacity.on_relic_allowed(generic,key)
    for key in capacity.SYNCHRON_RELICS:
        assert capacity.on_relic_allowed(yusei,key)
        assert not capacity.on_relic_allowed(crow,key)
        assert not capacity.on_relic_allowed(generic,key)
    assert not capacity.on_relic_allowed(deck(gale,whirlwind),'relic_atlas_midnight_formation')
    assert not capacity.on_relic_allowed(deck(gale,nothung),'relic_atlas_whirlwind_resurgence')
    assert not capacity.on_relic_allowed(deck(junk),'relic_atlas_scrap_workshop')
    assert capacity.on_relic_allowed(deck(junk),'relic_atlas_overclocked_tuner')
    assert not capacity.on_relic_allowed(deck(junk,generic_synchro),'relic_atlas_stardust_sanctuary')
    assert not capacity.on_relic_allowed(deck(stardust),'relic_atlas_junkyard_armour')
with patch.dict(sys.modules, {'campaign':SimpleNamespace(BY_ID=cards),
                             'relic_affinity':SimpleNamespace(team=lambda r:[r,yusei])}):
    assert all(capacity.on_relic_allowed(crow,k) for k in capacity.BLACKWING_RELICS | capacity.SYNCHRON_RELICS)
with patch.dict(sys.modules, {'campaign':SimpleNamespace(BY_ID=cards),
                             'relic_affinity':SimpleNamespace(team=lambda r:[r,deck(nothung)])}):
    # Deck halves across players cannot masquerade as one viable archetype deck.
    assert not capacity.on_relic_allowed(deck(gale),'relic_atlas_midnight_formation')
for recipe in ('midnight_squadron','storm_patrol','turbo_workshop','stardust_mechanism'):
    row = next(r for r in fused if r['key']=='relic_atlas_'+recipe)
    actual = (ROOT/'relics'/(row['key']+'.lua')).read_text(encoding='utf-8').strip()
    assert actual == '\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
print('Blackwing and Synchron/Junk selected-deck, subset, Tag and four fusion tests passed')
