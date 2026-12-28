"""Shop state, wrapper integration and refund boundaries without game files."""
from pathlib import Path
from importlib.util import spec_from_file_location, module_from_spec
from types import SimpleNamespace
from unittest.mock import patch
import sys
import copy

root = Path(__file__).resolve().parents[1]
spec = spec_from_file_location("window_shopper", root / "code/python/window_shopper.py")
w = module_from_spec(spec)
spec.loader.exec_module(w)

def run(**extra):
    return dict({"artifacts": [w.KEY], "gold": 200, "stage": "shop", "round": 1}, **extra)

def native_roll(run, rng=None):
    r = run
    price = r.get("price", 10)
    if r.get("fail"):
        raise ValueError("roll rejected")
    if not r.get("lp_payment"):
        r["gold"] -= price - r.get("native_refund", 0)
    return price

def native_prepare(run, rng=None):
    r = run
    if r.get("fail"):
        raise ValueError("invalid deck")
    r["gold_leaving_shop"] = r["gold"]
    r["stage"] = "duel"

def native_buy(run, item, rng=None):
    return None

class Tag:
    def __init__(self):
        self.shared = run()
        self.players = [run(history_mode="tag"), run(history_mode="tag")]
        self.phase = "shop"
        self.items = [[], []]
        self.sync()
    def sync(self):
        for p in self.players:
            p.update(copy.deepcopy(self.shared))
    def reroll_together(self):
        price = game.reroll_shop(self.players[0])
        self.shared["gold"] = self.players[0]["gold"]
        return {"price": price}
    def buy_carts(self):
        for seat, items in enumerate(self.items):
            for i in items:
                hooks.item_bought(self.players[seat], {"id": i})
        return {"items": self.items}
    def leave_shop(self):
        if self.shared.get("fail"):
            raise ValueError("reject")
        self.phase = "draft"
        for p in self.players:
            p["gold_leaving_shop"] = self.shared["gold"]

game = SimpleNamespace()
storage = SimpleNamespace(profile=lambda: {"unlocked": []})
hooks = SimpleNamespace(item_bought=native_buy)
modules = {
    "content": SimpleNamespace(MAX_COINS=999),
    "approved_relics": SimpleNamespace(encounter_key=lambda r: f"{r.get('loop',0)}:{r.get('round',0)}"),
    "relic_fusions": SimpleNamespace(have=lambda owned, key: key in owned),
    "payment": SimpleNamespace(in_lp=lambda r: r.get("lp_payment", False)),
    "mod_hooks": hooks,
    "storage": storage,
    "tag_campaign": SimpleNamespace(TagCampaign=Tag),
}
with patch.dict(sys.modules, modules):
    w.defer_install(game)
    assert storage.profile() == {"unlocked": []}
    assert getattr(storage.profile, "_window_shopper_deferred", False)
    game.reroll_shop, game.prepare_duel = native_roll, native_prepare
    storage.profile()
    assert not getattr(storage.profile, "_window_shopper_deferred", False)
    assert w.install(game)
    r = run()
    assert game.reroll_shop(r) == 10 and r["gold"] == 190 and r[w.MARK]["pending"] == 5
    r["price"] = 20
    game.reroll_shop(r)
    assert r["gold"] == 175 and r[w.MARK]["paid"] == 5 and r[w.MARK]["pending"] == 10
    r["price"] = 40
    game.reroll_shop(r)
    assert r["gold"] == 145 and r[w.MARK]["pending"] == 10
    game.prepare_duel(r)
    assert r["gold"] == r["gold_leaving_shop"] == 155 and r[w.MARK]["paid"] == 25
    assert w.settle(r) == 0
    r.update(stage="shop", round=2, price=10)
    game.reroll_shop(r); game.prepare_duel(r)
    assert r["gold"] == 150 and r[w.MARK]["paid"] == 5

    # Purchase, including a zero-price item, invalidates the current stock.
    r = run()
    game.reroll_shop(r); hooks.item_bought(r, {"price": 0}); game.prepare_duel(r)
    assert r["gold"] == 190
    for props in ({"price":0}, {"lp_payment":True}, {"artifacts":[]}, {"native_refund":10}):
        r = run(**props)
        before = r["gold"]
        game.reroll_shop(r); after = r["gold"]; game.prepare_duel(r)
        assert r["gold"] == after and after <= before
    r = run(price=20, native_refund=14)
    game.reroll_shop(r); game.prepare_duel(r)
    assert r["gold"] == 197

    # A rejected action does not consume a refund or award one early.
    r = run()
    game.reroll_shop(r); r["fail"] = True
    for f in (game.reroll_shop, game.prepare_duel):
        snapshot = copy.deepcopy(r)
        try: f(r)
        except ValueError: pass
        else: raise AssertionError("expected rejected action")
        assert r == snapshot
    r["fail"] = False; game.prepare_duel(r); assert r["gold"] == 195

    # Removing the relic forfeits the pending refund; no acquisition retroactivity.
    r = run()
    game.reroll_shop(r); r["artifacts"] = []; game.prepare_duel(r); assert r["gold"] == 190
    r = run(artifacts=[])
    game.reroll_shop(r); r["artifacts"] = [w.KEY]; game.prepare_duel(r); assert r["gold"] == 190

    # Tag bank is authoritative, shared, and a guest purchase cancels the refund.
    t = Tag(); t.reroll_together(); assert t.shared["gold"] == 190
    t.items = [[], ["guest purchase"]]; t.buy_carts();t.leave_shop()
    assert t.shared["gold"] == 190 and all(p["gold_leaving_shop"] == 190 for p in t.players)
    t = Tag(); t.reroll_together(); t.shared["price"] = 20;t.sync();t.reroll_together()
    assert t.shared["gold"] == 175 and all(p["gold"] == 175 for p in t.players)
    t.shared["fail"] = True; t.sync()
    snapshot = copy.deepcopy(t.shared)
    try: t.leave_shop()
    except ValueError: pass
    else: raise AssertionError("expected rejected Tag leave")
    assert t.shared == snapshot
    t.shared["fail"] = False;t.sync();t.leave_shop()
    assert t.shared["gold"] == 185 and all(p["gold_leaving_shop"] == 185 for p in t.players)
print("PASS: Window Shopper paid rerolls, purchase cancellation, refunds, cap, visit reset, failed actions, LP/free and shared Tag")
