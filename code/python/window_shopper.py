"""Window Shopper: capped refunds for paid, unpurchased shop stock."""
from functools import wraps
from inspect import signature

KEY = "relic_atlas_window_shopper"
MARK = "_relic_atlas_window_shopper"
CAP = 25


def owns(run):
    import relic_fusions
    return run.get("challenge_level") != -1 and relic_fusions.have(run.get("artifacts") or (), KEY)


def visit(run):
    import approved_relics
    return approved_relics.encounter_key(run)


def state(run):
    old = run.get(MARK)
    if (isinstance(old, dict) and old.get("visit") == visit(run)
            and type(old.get("paid")) is int and 0 <= old["paid"] <= CAP
            and type(old.get("pending")) is int and 0 <= old["pending"] <= CAP):
        return dict(old)
    return {"visit": visit(run), "paid": 0, "pending": 0}


def settle(run):
    """Consume a pending refund exactly once; keep the cap across rerolls/saves."""
    import content
    if MARK not in run:
        return 0
    s = state(run)
    amount = 0
    if owns(run) and type(run.get("gold")) is int:
        amount = max(0, min(s["pending"], CAP - s["paid"], content.MAX_COINS - run["gold"]))
        run["gold"] += amount
    s["paid"] += amount
    s["pending"] = 0
    run[MARK] = s
    return amount


def after_roll(run, before, coin_price, eligible):
    """The previous stock is gone. Settle it, then record the new net cost."""
    after = run.get("gold")
    net = max(0, min(coin_price, before - after)) if (
        eligible and type(before) is int and type(after) is int and type(coin_price) is int
    ) else 0
    settle(run)
    if owns(run) and (net or MARK in run):
        s = state(run)
        s["pending"] = min(net // 2, CAP - s["paid"])
        run[MARK] = s


def purchased(run):
    """Any actual purchase, including a zero-price item, forfeits this stock's refund."""
    if MARK in run:
        s = state(run)
        s["pending"] = 0
        run[MARK] = s


def leaving(run, action):
    """Settle before native departure so forward-looking coin effects see the refund.
    Roll back only our accounting if the departure is rejected.
    """
    if MARK not in run:
        return action()
    old = run[MARK]
    amount = settle(run)
    try:
        return action()
    except Exception:
        if amount and type(run.get("gold")) is int:
            run["gold"] -= amount
        run[MARK] = old
        raise


def install(game):
    import mod_hooks
    import payment
    from tag_campaign import TagCampaign

    specs = [
        (game, "reroll_shop", ("run", "rng")),
        (game, "prepare_duel", ("run", "rng")),
        (mod_hooks, "item_bought", ("run", "item", "rng")),
        (TagCampaign, "reroll_together", ("self",)),
        (TagCampaign, "buy_carts", ("self",)),
        (TagCampaign, "leave_shop", ("self",)),
    ]
    try:
        funcs = [getattr(obj, name) for obj, name, _ in specs]
        if all(getattr(f, "_relic_atlas_window_shopper", False) for f in funcs):
            return True
        if any(getattr(f, "_relic_atlas_window_shopper", False) for f in funcs):
            return False
        if any(tuple(signature(f).parameters) != args for f, (_, _, args) in zip(funcs, specs)):
            return
    except (AttributeError, TypeError, ValueError):
        return
    reroll, prepare, item_bought, tag_reroll, tag_buy, tag_leave = funcs

    @wraps(reroll)
    def solo_roll(run, *args, **kwargs):
        if run.get("history_mode") == "tag":
            return reroll(run, *args, **kwargs)
        before = run.get("gold")
        eligible = owns(run) and not payment.in_lp(run)
        price = reroll(run, *args, **kwargs)
        after_roll(run, before, price, eligible)
        return price

    @wraps(prepare)
    def solo_leave(run, *args, **kwargs):
        action = lambda: prepare(run, *args, **kwargs)
        if run.get("history_mode") != "tag" and run.get("stage") == "shop":
            return leaving(run, action)
        return action()

    @wraps(item_bought)
    def solo_buy(run, item, *args, **kwargs):
        if run.get("history_mode") != "tag":
            purchased(run)
        return item_bought(run, item, *args, **kwargs)

    @wraps(tag_reroll)
    def team_roll(self):
        before = self.shared.get("gold")
        eligible = owns(self.shared) and not payment.in_lp(self.players[0])
        result = tag_reroll(self)
        if isinstance(result, dict):
            after_roll(self.shared, before, result.get("price"), eligible)
            if MARK in self.shared:
                self.sync()
        return result

    @wraps(tag_buy)
    def team_buy(self):
        result = tag_buy(self)
        if isinstance(result, dict) and any(result.get("items") or ()):
            purchased(self.shared)
            if MARK in self.shared:
                self.sync()
        return result

    @wraps(tag_leave)
    def team_leave(self):
        if self.phase != "shop" or MARK not in self.shared:
            return tag_leave(self)
        def action():
            self.sync()
            return tag_leave(self)
        try:
            return leaving(self.shared, action)
        except Exception:
            self.sync()
            raise

    for (obj, name, _), function in zip(specs, (solo_roll, solo_leave, solo_buy, team_roll, team_buy, team_leave)):
        function._relic_atlas_window_shopper = True
        setattr(obj, name, function)
    return True


def defer_install(game):
    """cards_installed fires before campaign_expansion exports the shop functions.
    Retry from native profile access; it occurs before any interactive shop use.
    """
    if install(game):
        return
    import storage
    base = getattr(storage, "profile", None)
    if not callable(base) or getattr(base, "_window_shopper_deferred", False):
        return
    try:
        if tuple(signature(base).parameters):
            return
    except (TypeError, ValueError):
        return

    @wraps(base)
    def profile():
        if install(game) and storage.profile is profile:
            storage.profile = base
        return base()

    profile._window_shopper_deferred = True
    storage.profile = profile
