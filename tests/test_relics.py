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
assert len(rows) == len(keys) == 237
assert len({r["name"].casefold() for r in rows}) == 237
bases = {r["key"] for r in rows if not r.get("fused_from")}
fused = [r for r in rows if r.get("fused_from")]
assert len(bases) == 158 and len(fused) == 79
assert all(len(r["fused_from"]) == (3 if r["key"] in {"relic_atlas_life_eternal","relic_atlas_grand_tactical_grimoire"} else 2) and set(r["fused_from"]) <= keys for r in fused)
assert len({p for r in fused for p in r["fused_from"]}) == 160
assert all(k.startswith(contracts.PREFIX) or k == "dimensional_vault" for k in keys)
assert {"relic_atlas_" + k for k in contracts.BOUNTIES} <= bases
weights = json.loads((ROOT / "weights.json").read_text(encoding="utf-8"))["relics"]
assert set(weights) == bases and all(w["weight"] > 0 for w in weights.values())
lua_keys = {p.stem for p in (ROOT / "relics").glob("*.lua")}
assert len(lua_keys) == 200 and lua_keys <= keys
assert len(lua_keys & bases) == 133
# Native 0.2.69 side-1 mirroring rewrites literal player comparisons. An
# absolute callback expression like ep~=1-tp must be parenthesized or computed
# in a local variable, or the native rewriter changes it to ep~=0-tp.
import re
unsafe_relative_compare = re.compile(r"(?:\b(?:ep|rp|tp)|:GetOwner\(\)|:GetOwnerPlayer\(\)|Duel.GetTurnPlayer\(\))\s*(?:==|~=)\s*[01]\s*[-+~^]")
for lua in (ROOT / "relics").glob("*.lua"):
    assert not unsafe_relative_compare.search(lua.read_text(encoding="utf-8")), lua.name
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

# UI-only provenance bridge copies metadata; authoritative attribution includes other mods and respects reloading.
native_info = {"ra": {"mod": True}, "other": {"mod": True}, "vanilla": {"effect": "x"}}
native_art = {"ra": [], "other": [], "vanilla": []}
mod_ui = SimpleNamespace(relic_ui=lambda: (native_art, native_info),
                         MOD_RELICS={"ra": "Relic Atlas", "other": "Other Mod"})
with patch.dict(sys.modules, {"mod_hooks": mod_ui}):
    capacity.install_relic_origins()
    wrapped = mod_ui.relic_ui
    capacity.install_relic_origins()
    assert mod_ui.relic_ui is wrapped
    art, info = mod_ui.relic_ui()
    assert art is native_art
    assert info["ra"]["relicAtlasSource"] == "Relic Atlas"
    assert info["other"]["relicAtlasSource"] == "Other Mod"
    assert "relicAtlasSource" not in info["vanilla"]
    assert "relicAtlasSource" not in native_info["ra"]
    mod_ui.MOD_RELICS["other"] = "Updated Mod"
    assert mod_ui.relic_ui()[1]["other"]["relicAtlasSource"] == "Updated Mod"
    mod_ui.MOD_RELICS = None
    assert mod_ui.relic_ui() == (native_art, native_info)
print("Native UI origin metadata bridge is scoped, reload-safe and idempotent")

# Every archetype gate receives the same relative priority; no other relic or fusion does.
priority = json.loads((ROOT / "weights.json").read_text(encoding="utf-8"))["categories"]["relic_atlas_archetype_priority"]
archetype_keys = set().union(*(v for k, v in vars(capacity).items() if k.endswith("_RELICS") and isinstance(v, set)))
assert set(priority["relics"]) == archetype_keys | {"relic_atlas_dark_metamorphosis"}
assert len(priority["relics"]) == 71 and priority["multiplier"] == 250
assert set(priority["relics"]) <= bases
assert weights["relic_atlas_heroic_rescue"]["weight"] < weights["relic_atlas_skyscraper_blueprint"]["weight"]
assert "relic_atlas_quick_attack" not in priority["relics"]
# Dark Metamorphosis requires a selected legal target and plausible material in one deck.
dark_cards = {86165817: {"id": 86165817, "data": {"type": 0x41}},
              1234: {"id": 1234, "data": {"type": 1, "level": 5}},
              1235: {"id": 1235, "data": {"type": 1, "level": 4}},
              13293158: {"id": 13293158, "data": {"type": 0x41}},
              21844576: {"id": 21844576, "data": {"type": 1, "level": 3}}}
def dark_deck(*ids):
    return {"pool": list(ids), "selected": list(range(len(ids)))}
dark_key = "relic_atlas_dark_metamorphosis"
with patch.dict(sys.modules, {"campaign": SimpleNamespace(BY_ID=dark_cards),
                             "relic_affinity": SimpleNamespace(team=lambda r: [r])}):
    assert capacity.on_relic_allowed(dark_deck(86165817, 1234), dark_key)
    assert capacity.on_relic_allowed(dark_deck(13293158, 21844576), dark_key)
    assert not capacity.on_relic_allowed(dark_deck(86165817, 1235), dark_key)
    assert not capacity.on_relic_allowed(dark_deck(86165817), dark_key)
    assert not capacity.on_relic_allowed(dark_deck(1234), dark_key)
    assert not capacity.on_relic_allowed({"pool": [86165817, 1234], "selected": [1]}, dark_key)
with patch.dict(sys.modules, {"campaign": SimpleNamespace(BY_ID=dark_cards),
                             "relic_affinity": SimpleNamespace(team=lambda r: [r, dark_deck(86165817)])}):
    assert not capacity.on_relic_allowed(dark_deck(1234), dark_key)
with patch.dict(sys.modules, {"campaign": SimpleNamespace(BY_ID=dark_cards),
                             "relic_affinity": SimpleNamespace(team=lambda r: [r, dark_deck(86165817, 1234)])}):
    assert capacity.on_relic_allowed(dark_deck(1235), dark_key)
print("Archetype priority and Dark Metamorphosis deck gating passed")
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
    pair = '\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
    assert actual.startswith(pair+'\n\n'), recipe
    guard={'elemental_unity':'0x52414B0B','miracle_vanguard':'0x52414B0C','guardian_of_hero_city':'0x52414B0D'}[recipe]
    assert guard.casefold() in actual[len(pair):].casefold(), recipe
    assert [p.stem for p in (ROOT/'relics').glob('*.lua') if guard.casefold() in p.read_text(encoding='utf-8').casefold()] == [row['key']], recipe
print('HERO shop gating, Tag eligibility and three fusion-exclusive upgrade recipes passed')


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


# The Rose Dragon and RDA subsets are intentionally narrower than base Rose/Archfiend.
def archetype_card(cid, sets, kind, race=0, attr=0):
    return {'id':cid, 'data':{'setcodes':sets,'type':kind,'race':race,'attribute':attr}}
black_rose=archetype_card(73580471,[0x1123],0x2021,0x2000,4)
moonlight=archetype_card(33698022,[0x123],0x2021,0x2000,16)
plant=archetype_card(11747708,[],0x1021,0x400,8)
red_rose=archetype_card(26118970,[0x1123],0x1021,0x2000,32)
rda=archetype_card(70902743,[0x1045],0x2021,0x2000,32)
abyss=archetype_card(9753964,[0x1045,117],0x2021,0x2000,32)
resonator=archetype_card(97021916,[0x57],0x1021,8,32)
call=archetype_card(23008320,[0x57],2)
archfiend=archetype_card(5,[0x45],0x21,8,32)
cards={c['id']:c for c in [black_rose,moonlight,plant,red_rose,rda,abyss,resonator,call,archfiend]}
def themed_deck(*cs):
    return {'pool':list(cards),'selected':[list(cards).index(c['id']) for c in cs],'history_mode':'tag'}
akiza=themed_deck(black_rose,plant,red_rose)
jack=themed_deck(rda,abyss,resonator,call)
generic=themed_deck(moonlight,plant,archfiend)
assert capacity._is_set(black_rose,0x1123) and not capacity._is_set(moonlight,0x1123)
assert capacity._is_set(rda,0x1045) and not capacity._is_set(archfiend,0x1045)
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r])}):
    for key in capacity.ROSE_RELICS:
        assert capacity.on_relic_allowed(akiza,key),key
        assert not capacity.on_relic_allowed(jack,key),key
        assert not capacity.on_relic_allowed(generic,key),key
    for key in capacity.RESONATOR_RELICS:
        assert capacity.on_relic_allowed(jack,key),key
        assert not capacity.on_relic_allowed(akiza,key),key
        assert not capacity.on_relic_allowed(generic,key),key
    assert not capacity.on_relic_allowed(themed_deck(black_rose,red_rose),'relic_atlas_thorned_sanctuary')
    assert not capacity.on_relic_allowed(themed_deck(black_rose,red_rose),'relic_atlas_botanical_bridge')
    assert not capacity.on_relic_allowed(themed_deck(rda,abyss,resonator),'relic_atlas_crimson_resonance')
    assert not capacity.on_relic_allowed(themed_deck(rda,resonator,call),'relic_atlas_scarlet_reassembly')
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r,jack])}):
    assert all(capacity.on_relic_allowed(akiza,k) for k in capacity.ROSE_RELICS | capacity.RESONATOR_RELICS)
for recipe in ('eternal_rose','thorn_garden','crimson_sovereign','archfiend_ascension'):
    row=next(r for r in fused if r['key']=='relic_atlas_'+recipe)
    actual=(ROOT/'relics'/(row['key']+'.lua')).read_text(encoding='utf-8').strip()
    pair='\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
    if recipe in ('thorn_garden','archfiend_ascension'):
        assert actual.startswith(pair+'\n\n'),recipe
        guard={'thorn_garden':'0x52414A09','archfiend_ascension':'0x52414A0A'}[recipe]
        assert guard.casefold() in actual[len(pair):].casefold(),recipe
        assert [p.stem for p in (ROOT/'relics').glob('*.lua') if guard.casefold() in p.read_text(encoding='utf-8').casefold()] == [row['key']],recipe
    else:
        assert actual==pair,recipe
assert 'relic_atlas_rose_apocalypse' not in keys and 'relic_atlas_crimson_overdrive' not in keys
print('Rose and Resonator subset/shop gates and fusion-exclusive bonuses passed')


# GX card-family gates: actual Cyber Fusions without Cyber Dragon's subset and exact Crystal/Ultimate subsets.
def gx_card(cid, sets, kind, race=0, alias=0):
    return {'id':cid, 'data':{'setcodes':sets,'type':kind,'race':race,'alias':alias}}
cyber= gx_card(70095154,[0x1093],33,32)
end= gx_card(1546123,[0x93],97,32)
chimeratech= gx_card(64599569,[],97,32)
cyberdark= gx_card(20,[0x4093],97,32)
power= gx_card(37630732,[],2)
sapphire= gx_card(7093411,[0x1034],33,16384)
ruby= gx_card(32710364,[0x1034],33,4)
topaz= gx_card(95600067,[0x1034],33,16384)
sapphire_alt= gx_card(7093412,[0x1034],33,16384,7093411)
rainbow= gx_card(79856792,[0x2034],0x2000021,8192)
cards={c['id']:c for c in [cyber,end,chimeratech,cyberdark,power,sapphire,ruby,topaz,sapphire_alt,rainbow]}
def gx_deck(*cs):
    return {'pool':list(cards),'selected':[list(cards).index(c['id']) for c in cs],'history_mode':'tag'}
zane=gx_deck(cyber,end,chimeratech,power)
jesse=gx_deck(sapphire,ruby,topaz,rainbow)
assert capacity._cyber_fusion(end) and capacity._cyber_fusion(chimeratech)
assert not capacity._cyber_fusion(cyberdark)
assert capacity._is_set(sapphire,0x1034) and not capacity._is_set(rainbow,0x1034)
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r])}):
    for key in capacity.CYBER_RELICS:
        assert capacity.on_relic_allowed(zane,key)
        assert not capacity.on_relic_allowed(jesse,key)
    for key in capacity.CRYSTAL_RELICS:
        assert capacity.on_relic_allowed(jesse,key)
        assert not capacity.on_relic_allowed(zane,key)
    assert not capacity.on_relic_allowed(gx_deck(cyber,end),'relic_atlas_reactor_insulation')
    assert not capacity.on_relic_allowed(gx_deck(cyber,cyberdark,power),'relic_atlas_core_alignment')
    assert not capacity.on_relic_allowed(gx_deck(sapphire,ruby,sapphire_alt),'relic_atlas_prismatic_dividend')
    assert not capacity.on_relic_allowed(gx_deck(sapphire,ruby,topaz),'relic_atlas_rainbow_prism')
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r,jesse])}):
    assert all(capacity.on_relic_allowed(zane,k) for k in capacity.CRYSTAL_RELICS | capacity.CYBER_RELICS)
for recipe in ('cybernetic_core','cyber_overdrive','gemstone_treasury','rainbow_ascension'):
    row=next(r for r in fused if r['key']=='relic_atlas_'+recipe)
    actual=(ROOT/'relics'/(row['key']+'.lua')).read_text(encoding='utf-8').strip()
    pair='\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
    if recipe in ('cyber_overdrive','rainbow_ascension'):
        assert actual.startswith(pair+'\n\n'),recipe
        guard={'cyber_overdrive':'0x52414B09','rainbow_ascension':'0x52414B0A'}[recipe]
        assert guard.casefold() in actual[len(pair):].casefold(),recipe
        assert [p.stem for p in (ROOT/'relics').glob('*.lua') if guard.casefold() in p.read_text(encoding='utf-8').casefold()] == [row['key']],recipe
    else:
        assert actual==pair,recipe
print('Cyber and Crystal Beast shop gates and exclusive fusion bonuses passed')


# Classic family gates use exact original names and supporting cards, not broad Dragon/Spellcaster counts.
def classic_card(cid, sets, kind, attr=0,level=0,alias=0):
    return {'id':cid,'data':{'setcodes':sets,'type':kind,'attribute':attr,'level':level,'alias':alias}}
blue_white=classic_card(89631139,[0xdd],17,16,8)
white_alt=classic_card(89631140,[0xdd],17,16,8,89631139)
stone=classic_card(79814787,[],0x1021,16,1)
spirit=classic_card(59822133,[0xdd],0x2021,16,9)
dm=classic_card(46986414,[0x10a2],17,32,7)
dmg=classic_card(38033121,[0x30a2],33,32,6)
circle=classic_card(47222536,[0x6e],0x20002)
soul=classic_card(48680970,[],0x20004)
generic=classic_card(123,[],33,16,4)
cards={c['id']:c for c in [blue_white,white_alt,stone,spirit,dm,dmg,circle,soul,generic]}
def classic_deck(*cs):
    return {'pool':list(cards),'selected':[list(cards).index(c['id']) for c in cs],'history_mode':'tag'}
kaiba=classic_deck(blue_white,stone,spirit)
yugi=classic_deck(dm,dmg,circle,soul)
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r])}):
    for key in capacity.BLUE_EYES_RELICS:
        assert capacity.on_relic_allowed(kaiba,key),key
        assert not capacity.on_relic_allowed(yugi,key),key
    for key in capacity.DARK_MAGICIAN_RELICS:
        assert capacity.on_relic_allowed(yugi,key),key
        assert not capacity.on_relic_allowed(kaiba,key),key
    assert capacity.on_relic_allowed(classic_deck(white_alt),'relic_atlas_ivory_restoration')
    assert not capacity.on_relic_allowed(classic_deck(stone,spirit),'relic_atlas_white_bolt_seal')
    assert not capacity.on_relic_allowed(classic_deck(blue_white,spirit),'relic_atlas_ascendant_stone')
    assert not capacity.on_relic_allowed(classic_deck(blue_white,generic),'relic_atlas_ancient_stone_guard')
    assert not capacity.on_relic_allowed(classic_deck(dm,dmg,soul),'relic_atlas_circle_of_dusk')
    assert not capacity.on_relic_allowed(classic_deck(dm,dmg,circle),'relic_atlas_eternal_guard')
    assert not capacity.on_relic_allowed(classic_deck(dm,dmg,circle),'relic_atlas_arcane_relay')
    assert not capacity.on_relic_allowed(classic_deck(dm,circle,soul),'relic_atlas_magicians_counterseal')
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r,yugi])}):
    assert all(capacity.on_relic_allowed(kaiba,k) for k in capacity.BLUE_EYES_RELICS | capacity.DARK_MAGICIAN_RELICS)
for recipe in ('ivory_ascendant','ultimate_white_lightning','eternal_grimoire','master_illusion'):
    row=next(r for r in fused if r['key']=='relic_atlas_'+recipe)
    actual=(ROOT/'relics'/(row['key']+'.lua')).read_text(encoding='utf-8').strip()
    pair='\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
    if recipe in ('ultimate_white_lightning','master_illusion'):
        assert actual.startswith(pair+'\n\n'),recipe
        guard={'ultimate_white_lightning':'0x52414C09','master_illusion':'0x52414C0A'}[recipe]
        assert guard.casefold() in actual[len(pair):].casefold(),recipe
        assert [p.stem for p in (ROOT/'relics').glob('*.lua') if guard.casefold() in p.read_text(encoding='utf-8').casefold()] == [row['key']],recipe
    else:
        assert actual==pair,recipe
print('Blue-Eyes and Dark Magician gates and exclusive alternative Fusion procedures passed')


# Ojama and Destiny HERO exact selected deck support.
def ojama_card(cid,sets,kind,level=0):
    return {'id':cid,'data':{'setcodes':sets,'type':kind,'level':level}}
green=ojama_card(12482652,[0xf],17,2)
yellow=ojama_card(42941100,[0xf],17,2)
black=ojama_card(79335209,[0xf],17,2)
king=ojama_card(90140980,[0xf],97,6)
knight=ojama_card(40391316,[0xf],97,5)
magic=ojama_card(24643836,[0xf],2)
plasma=ojama_card(83965310,[0xc008],33,8)
malicious=ojama_card(9411399,[0xc008],33,6)
dogma=ojama_card(17132130,[0xc008],33,8)
clock=ojama_card(75041269,[],0x80002)
destiny_draw=ojama_card(45809008,[],2)
hero=ojama_card(21844576,[0x3008],17,3)
evil=ojama_card(13293158,[0x6008],97,8)
cards={c['id']:c for c in [green,yellow,black,king,knight,magic,plasma,malicious,dogma,clock,destiny_draw,hero,evil]}
def gx2_deck(*cs):
    return {'pool':list(cards),'selected':[list(cards).index(c['id']) for c in cs],'history_mode':'tag'}
chazz=gx2_deck(green,yellow,black,king,knight,magic)
aster=gx2_deck(plasma,malicious,dogma,clock,destiny_draw)
assert capacity._is_set(plasma,0xc008)
assert not capacity._is_set(hero,0xc008) and not capacity._is_set(evil,0xc008)
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r])}):
    for key in capacity.OJAMA_RELICS:
        assert capacity.on_relic_allowed(chazz,key),key
        assert not capacity.on_relic_allowed(aster,key),key
    for key in capacity.DESTINY_RELICS:
        assert capacity.on_relic_allowed(aster,key),key
        assert not capacity.on_relic_allowed(chazz,key),key
        assert not capacity.on_relic_allowed(gx2_deck(hero,evil,clock,destiny_draw),key),key
    assert not capacity.on_relic_allowed(gx2_deck(green,yellow,king,magic),'relic_atlas_ojamagic_recycling')
    assert not capacity.on_relic_allowed(gx2_deck(green,yellow,black,magic),'relic_atlas_eviction_notice')
    assert not capacity.on_relic_allowed(gx2_deck(plasma,malicious,dogma),'relic_atlas_clockwork_fate')
    assert not capacity.on_relic_allowed(gx2_deck(plasma,malicious,dogma,clock),'relic_atlas_destiny_ledger')
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r,aster])}):
    assert all(capacity.on_relic_allowed(chazz,k) for k in capacity.OJAMA_RELICS | capacity.DESTINY_RELICS)
for recipe in ('ojama_neighborhood','ojama_royal_decree','clockwork_covenant','destiny_overlord'):
    row=next(r for r in fused if r['key']=='relic_atlas_'+recipe)
    actual=(ROOT/'relics'/(row['key']+'.lua')).read_text(encoding='utf-8').strip()
    pair='\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
    if recipe!='clockwork_covenant':
        assert actual.startswith(pair+'\n\n'),recipe
        guard={'ojama_neighborhood':'0x52414D0A','ojama_royal_decree':'0x52414D09','destiny_overlord':'0x52414D0B'}[recipe]
        assert guard.casefold() in actual[len(pair):].casefold(),recipe
        assert [p.stem for p in (ROOT/'relics').glob('*.lua') if guard.casefold() in p.read_text(encoding='utf-8').casefold()] == [row['key']],recipe
    else:
        assert actual==pair,recipe
# Locks are registered during EVENT_ADJUST, after the native disabled-field
# refresh. Readjust immediately before CHAIN_END so the client sees the
# complete disabled mask rather than waiting on the next board action.
for name, expected in (('eviction_notice',1),('ojama_neighborhood',2)):
    lua=(ROOT/'relics'/('relic_atlas_'+name+'.lua')).read_text(encoding='utf-8')
    assert lua.count('if D.Readjust then D.Readjust() end')==expected,name
    assert lua.count('D.RegisterEffect(lock,tp)')==expected,name
    for part in lua.split('D.RegisterEffect(lock,tp)')[1:]:
        assert 'if D.Readjust then D.Readjust() end' in part.split('Relic.Flash()',1)[0],name
print('Ojama and Destiny HERO gates and exclusive lock/summon bonuses passed')


# Xyz-specific deck gates: Utopia and Galaxy are not generic Xyz/Number cards.
def xyz_card(cid,sets,kind,level=0):
    return {'id':cid,'data':{'setcodes':sets,'type':kind,'level':level}}
gagaga=xyz_card(26082117,[0x54],33,4)
gogogo=xyz_card(62476815,[0x59],33,4)
zw=xyz_card(76080032,[0x107e],33,4)
utopia=xyz_card(84013237,[0x107f,0x48],0x800021,4)
beyond=xyz_card(21521304,[0x7f,0x48],0x800021,6)
photon=xyz_card(93717133,[0x107b,0x55],33,8)
galaxy=xyz_card(98555327,[0x7b],33,4)
prime=xyz_card(31801517,[0x107b,0x48,0x55],0x800021,8)
generic=xyz_card(123,[0x48],0x800021,4)
cards={c['id']:c for c in [gagaga,gogogo,zw,utopia,beyond,photon,galaxy,prime,generic]}
def xyz_deck(*cs):
    return {'pool':list(cards),'selected':[list(cards).index(c['id']) for c in cs],'history_mode':'tag'}
yuma=xyz_deck(gagaga,gogogo,zw,utopia)
kite=xyz_deck(photon,galaxy,prime)
assert capacity._utopia(utopia) and capacity._utopia(beyond)
assert not capacity._utopia(generic) and not capacity._photon_galaxy(generic)
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r])}):
    for key in capacity.UTOPIA_RELICS:
        assert capacity.on_relic_allowed(yuma,key),key
        assert not capacity.on_relic_allowed(kite,key),key
    for key in capacity.GALAXY_RELICS:
        assert capacity.on_relic_allowed(kite,key),key
        assert not capacity.on_relic_allowed(yuma,key),key
    assert not capacity.on_relic_allowed(xyz_deck(beyond),'relic_atlas_hopes_last_stand')
    assert not capacity.on_relic_allowed(xyz_deck(utopia,gogogo),'relic_atlas_zw_repair_kit')
    assert not capacity.on_relic_allowed(xyz_deck(utopia,zw),'relic_atlas_onomat_spare')
    assert not capacity.on_relic_allowed(xyz_deck(galaxy,prime),'relic_atlas_galaxy_reentry')
    assert not capacity.on_relic_allowed(xyz_deck(photon,generic),'relic_atlas_photon_railgun')
with patch.dict(sys.modules,{'campaign':SimpleNamespace(BY_ID=cards),
                            'relic_affinity':SimpleNamespace(team=lambda r:[r,kite])}):
    assert all(capacity.on_relic_allowed(yuma,k) for k in capacity.UTOPIA_RELICS | capacity.GALAXY_RELICS)
for recipe in ('utopic_alliance','utopic_ascension','photon_arsenal','galaxy_overdrive'):
    row=next(r for r in fused if r['key']=='relic_atlas_'+recipe)
    actual=(ROOT/'relics'/(row['key']+'.lua')).read_text(encoding='utf-8').strip()
    pair='\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
    if recipe in ('utopic_ascension','galaxy_overdrive'):
        assert actual.startswith(pair+'\n\n'),recipe
        guard={'utopic_ascension':'0x52414E09','galaxy_overdrive':'0x52414E0A'}[recipe]
        assert guard.casefold() in actual[len(pair):].casefold(),recipe
        assert [p.stem for p in (ROOT/'relics').glob('*.lua') if guard.casefold() in p.read_text(encoding='utf-8').casefold()] == [row['key']],recipe
    else:
        assert actual==pair,recipe
print('Utopia and Photon/Galaxy selected-deck gates and Xyz bonus exclusivity passed')

# Joey and Mai: stock omitted Red-Eyes setcodes, exact Fusion IDs, printed Harpie set and field/equip requirements.
red_original = {'id':74677422,'data':{'type':17,'setcodes':[]}}
red_alt = {'id':74677430,'data':{'type':17,'setcodes':[],'alias':74677422}}
red_wyvern = {'id':67300516,'data':{'type':33,'setcodes':[59]}}
meteor = {'id':90660762,'data':{'type':65,'setcodes':[]}}
equip = {'id':1435851,'data':{'type':0x40002}}
harpie = {'id':76812113,'data':{'type':17,'setcodes':[100]}}
hunting = {'id':75782277,'data':{'type':0x80002,'setcodes':[100]}}
phantasmal = {'id':85909450,'data':{'type':0x800021,'setcodes':[100]}}
generic = {'id':1,'data':{'type':33,'setcodes':[]}}
joey_mai_cards={c['id']:c for c in [red_original,red_alt,red_wyvern,meteor,equip,harpie,hunting,phantasmal,generic]}
def jm_deck(*selected):
    return {'pool':[c['id'] for c in selected],'selected':list(range(len(selected)))}
joey=jm_deck(red_original,red_wyvern,meteor,equip)
mai=jm_deck(harpie,hunting,phantasmal)
with patch.dict(sys.modules, {'campaign':SimpleNamespace(BY_ID=joey_mai_cards),
                             'relic_affinity':SimpleNamespace(team=lambda r:[r])}):
    for k in capacity.RED_EYES_RELICS:
        assert capacity.on_relic_allowed(joey,k),k
        assert not capacity.on_relic_allowed(mai,k),k
        assert not capacity.on_relic_allowed(jm_deck(generic,meteor,equip),k),k
    for k in capacity.HARPIE_RELICS:
        assert capacity.on_relic_allowed(mai,k),k
        assert not capacity.on_relic_allowed(joey,k),k
    assert capacity.on_relic_allowed(jm_deck(red_alt,meteor,equip),'relic_atlas_meteor_rebirth')
    assert not capacity.on_relic_allowed(jm_deck(red_original,meteor),'relic_atlas_black_metal_cache')
    assert not capacity.on_relic_allowed(jm_deck(red_original,equip),'relic_atlas_meteor_rebirth')
    assert not capacity.on_relic_allowed(jm_deck(harpie,phantasmal),'relic_atlas_hunting_season')
    assert not capacity.on_relic_allowed({'pool':[76812113,75782277],'selected':[1]},'relic_atlas_hunting_season')
with patch.dict(sys.modules, {'campaign':SimpleNamespace(BY_ID=joey_mai_cards),
                             'relic_affinity':SimpleNamespace(team=lambda r:[r,mai])}):
    assert all(capacity.on_relic_allowed(joey,k) for k in capacity.RED_EYES_RELICS | capacity.HARPIE_RELICS)
with patch.dict(sys.modules, {'campaign':SimpleNamespace(BY_ID=joey_mai_cards),
                             'relic_affinity':SimpleNamespace(team=lambda r:[r,jm_deck(meteor,equip)])}):
    assert not capacity.on_relic_allowed(jm_deck(red_original),'relic_atlas_meteor_rebirth')
for recipe in ('crimson_legacy','meteor_emperor','aerial_dominion','phantasmal_matriarch'):
    row=next(r for r in fused if r['key']=='relic_atlas_'+recipe)
    actual=(ROOT/'relics'/(row['key']+'.lua')).read_text(encoding='utf-8').strip()
    pair='\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
    if recipe in ('meteor_emperor','phantasmal_matriarch'):
        assert actual.startswith(pair+'\n\n'),recipe
        guard={'meteor_emperor':'0x52414F09','phantasmal_matriarch':'0x52414F0A'}[recipe]
        assert guard.lower() in actual.lower() and guard.lower() not in pair.lower()
        assert 'Fusion-exclusive bonus:' in row['description']
    else:
        assert actual==pair,recipe
print('Red-Eyes/Harpie native card subsets, selected-deck gates, Tag and fusion-exclusive recipes passed')

# Pegasus and Yuya: Toon type is not just the Toon set, and spell/scale gates use selected cards.
toon_a={'id':16392422,'data':{'type':0x400021,'setcodes':[98]}}
toon_b={'id':53183600,'data':{'type':0x2400021,'setcodes':[98,221]}}
toon_alt={'id':16392423,'data':{'type':0x400021,'setcodes':[98],'alias':16392422}}
alligator={'id':59383041,'data':{'type':17,'setcodes':[98]}}
world={'id':15259703,'data':{'type':0x20002,'setcodes':[98]}}
kingdom={'id':43175858,'data':{'type':0x80002,'setcodes':[98]}}
opd={'id':16178681,'data':{'type':0x1000021,'setcodes':[153]}}
mirage={'id':67754901,'data':{'type':0x1000021,'setcodes':[153]}}
odd_dragon={'id':53025096,'data':{'type':33,'setcodes':[153]}}
vortex={'id':53262004,'data':{'type':97,'setcodes':[153]}}
toonodd_cards={c['id']:c for c in [toon_a,toon_b,toon_alt,alligator,world,kingdom,opd,mirage,odd_dragon,vortex]}
def to_deck(*selected):
    return {'pool':[c['id'] for c in selected],'selected':list(range(len(selected)))}
pegasus=to_deck(toon_a,toon_b,world,kingdom)
yuya=to_deck(opd,mirage,odd_dragon,vortex)
with patch.dict(sys.modules, {'campaign':SimpleNamespace(BY_ID=toonodd_cards),
                             'relic_affinity':SimpleNamespace(team=lambda r:[r])}):
    for k in capacity.TOON_RELICS:
        assert capacity.on_relic_allowed(pegasus,k),k
        assert not capacity.on_relic_allowed(yuya,k),k
        assert not capacity.on_relic_allowed(to_deck(alligator,world,kingdom),k),k
    for k in capacity.ODD_EYES_RELICS:
        assert capacity.on_relic_allowed(yuya,k),k
        assert not capacity.on_relic_allowed(pegasus,k),k
    assert not capacity.on_relic_allowed(to_deck(toon_a,toon_b,world),'relic_atlas_ink_reserve')
    assert not capacity.on_relic_allowed(to_deck(toon_a,toon_alt,kingdom),'relic_atlas_animated_arsenal')
    assert not capacity.on_relic_allowed(to_deck(toon_a,toon_b),'relic_atlas_torn_page')
    assert not capacity.on_relic_allowed(to_deck(opd,odd_dragon),'relic_atlas_scale_resonance')
    assert not capacity.on_relic_allowed(to_deck(mirage,mirage),'relic_atlas_spiral_reversal')
    assert not capacity.on_relic_allowed(to_deck(odd_dragon,vortex),'relic_atlas_shattered_pendulum')
    assert not capacity.on_relic_allowed({'pool':[16178681,67754901],'selected':[0]},'relic_atlas_pendulum_parallax')
with patch.dict(sys.modules, {'campaign':SimpleNamespace(BY_ID=toonodd_cards),
                             'relic_affinity':SimpleNamespace(team=lambda r:[r,yuya])}):
    assert all(capacity.on_relic_allowed(pegasus,k) for k in capacity.TOON_RELICS | capacity.ODD_EYES_RELICS)
with patch.dict(sys.modules, {'campaign':SimpleNamespace(BY_ID=toonodd_cards),
                             'relic_affinity':SimpleNamespace(team=lambda r:[r,to_deck(kingdom)])}):
    assert not capacity.on_relic_allowed(to_deck(toon_a),'relic_atlas_ink_reserve')
for recipe in ('everlasting_pages','living_storybook','dual_scale_symphony','vortex_sovereign'):
    row=next(r for r in fused if r['key']=='relic_atlas_'+recipe)
    actual=(ROOT/'relics'/(row['key']+'.lua')).read_text(encoding='utf-8').strip()
    pair='\n\n'.join((ROOT/'relics'/(k+'.lua')).read_text(encoding='utf-8').strip() for k in row['fused_from'])
    if recipe in ('living_storybook','vortex_sovereign'):
        assert actual.startswith(pair+'\n\n'),recipe
        guard={'living_storybook':'0x52415009','vortex_sovereign':'0x5241500A'}[recipe]
        assert guard.lower() in actual.lower() and guard.lower() not in pair.lower()
        assert 'Fusion-exclusive bonus:' in row['description']
    else:
        assert actual==pair,recipe
print('Toon actual type, Odd-Eyes selected-deck gates, Tag partners and fusion-exclusive recipes passed')

# Complete Collection options affect only new Atlas offers and never recipes.
from itertools import product
era_ids = ('gx', '5ds', 'zexal', 'arcv', 'vrains')
all_methods = {i: {'id': i, 'data': {'type': 1 | bit}}
               for i, bit in enumerate(capacity._METHOD_BITS.values(), 1)}
entry = {'id': 'rd-complete-collection', 'package': 'rd_complete_collection', 'trusted': True}
native_eras = 'mods.rd_complete_collection.installed_eras'
opts = {k: True for k in era_ids}
fake = {
    'mod_hooks': SimpleNamespace(enabled=lambda: [entry]),
    'mod_events': SimpleNamespace(options=lambda: {'rd-complete-collection': opts}),
    'campaign': SimpleNamespace(BY_ID=all_methods),
}
synchro = capacity.BLACKWING_RELICS | capacity.SYNCHRON_RELICS | capacity.ROSE_RELICS | capacity.RESONATOR_RELICS | {'relic_atlas_ascendant_stone','relic_atlas_ancient_stone_guard'}
xyz = capacity.UTOPIA_RELICS | capacity.GALAXY_RELICS | {'relic_atlas_rank_bridge','relic_atlas_rank_manifest','relic_atlas_material_exchange','relic_atlas_final_material','relic_atlas_overlay_insurance'}
pendulum = capacity.ODD_EYES_RELICS | {'relic_atlas_pendulum_compromise','relic_atlas_pendulum_echo','relic_atlas_reinforced_scales'}
link = {'relic_atlas_link_defiance','relic_atlas_extra_quartet'}
assert (synchro | xyz | pendulum | link) <= bases
with patch.dict(sys.modules, fake):
    for values in product((False, True), repeat=len(era_ids)):
        opts.update(zip(era_ids, values))
        disabled = set()
        if not any(opts[k] for k in era_ids[1:]): disabled |= synchro
        if not any(opts[k] for k in era_ids[2:]): disabled |= xyz
        if not any(opts[k] for k in era_ids[3:]): disabled |= pendulum
        if not opts['vrains']: disabled |= link
        assert {k for k in bases if not capacity._generation_allows(k)} == disabled
    # Effective installed profile is authoritative over a pending option change.
    opts.update(dict.fromkeys(era_ids, True))
    with patch.dict(sys.modules, {native_eras: SimpleNamespace(ACTIVE=['gx','5ds','expansion','atk'])}):
        assert {k for k in bases if not capacity._generation_allows(k)} == xyz | pendulum | link
        assert not capacity.on_relic_allowed({}, 'relic_atlas_link_defiance')
        assert capacity.on_relic_allowed({}, 'relic_atlas_level_distortion')
        assert capacity.on_relic_allowed({}, 'relic_atlas_equilibrium_stone')
        assert capacity.on_relic_allowed({}, 'relic_atlas_broken_link')
    # If the module is enabled but contains no Link monsters, the contract
    # and Link Defiance are still excluded; this does not ban arbitrary cards.
    fake['campaign'].BY_ID={i:c for i,c in all_methods.items() if not c['data']['type'] & 0x4000000}
    assert all(not capacity._generation_allows(k) for k in link)
    assert capacity._generation_allows('relic_atlas_rank_bridge')
    fake['campaign'].BY_ID=all_methods
    opts.update(dict.fromkeys(era_ids, False))
    with patch.dict(sys.modules, {'mod_hooks': SimpleNamespace(enabled=lambda: [{'id': 'some-other-mod'}])}):
        assert all(capacity._generation_allows(k) for k in bases)
    with patch.dict(sys.modules, {'mod_events': SimpleNamespace(options=lambda: {})}):
        assert all(capacity._generation_allows(k) for k in bases)
print('Complete Collection era options: 32 combinations, installed-profile priority, missing-card/no-mod/no-option cases passed')
