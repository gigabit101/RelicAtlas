"""Run-specific Extra Deck capacity. Preserve the existing Dimensional Vault ID."""
from functools import wraps

VAULT = "dimensional_vault"
ADDITIONS = {
    "relic_atlas_pocket_dimension": 10,
    "relic_atlas_astral_repository": 20,
    "relic_atlas_void_codex": 30,
}


def install_relic_origins():
    """Expose the native loader's actual mod names in UI metadata only."""
    try:
        import mod_hooks
    except ImportError:
        return
    original = getattr(mod_hooks, "relic_ui", None)
    if not callable(original) or getattr(original, "_relic_atlas_origins", False):
        return

    @wraps(original)
    def relic_ui():
        result = original()
        # Fail closed if the game changes its serialization interface.
        origins = getattr(mod_hooks, "MOD_RELICS", None)
        if (not isinstance(result, tuple) or len(result) != 2
                or not isinstance(result[1], dict) or not isinstance(origins, dict)):
            return result
        artifacts, info = result
        enriched = dict(info)
        for key, row in info.items():
            source = origins.get(key)
            if isinstance(row, dict) and isinstance(source, str) and source.strip():
                enriched[key] = dict(row, relicAtlasSource=source)
        return artifacts, enriched

    relic_ui._relic_atlas_origins = True
    mod_hooks.relic_ui = relic_ui


def on_content_loaded(content):
    install_relic_origins()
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
    global _catalogue_cache
    _catalogue_cache = (None, -1, frozenset())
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



# Rose Dragon and Red Dragon Archfiend are subsets of broader archetypes.
ROSE_DRAGON, RESONATOR, RED_DRAGON_ARCHFIEND = 0x1123, 0x57, 0x1045
RACE_PLANT, RACE_DRAGON, ATTRIBUTE_DARK = 0x400, 0x2000, 0x20
BLACK_ROSE_DRAGON = 73580471
RESONATOR_SPELLS = {15576074, 23008320, 8559524}
ROSE_RELICS = {
    "relic_atlas_thorned_sanctuary", "relic_atlas_petal_reclamation",
    "relic_atlas_botanical_bridge", "relic_atlas_thorn_requital",
}
RESONATOR_RELICS = {
    "relic_atlas_crimson_resonance", "relic_atlas_kings_challenge",
    "relic_atlas_royal_reckoning", "relic_atlas_scarlet_reassembly",
}


def _stat(c, name):
    try:
        return int(c.get("data", {}).get(name, 0) or 0)
    except (TypeError, ValueError, AttributeError):
        return 0


def _rose_resonator_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    ids = {c.get("id") for c in deck}
    main = [c for c in deck if _kind(c) & 1 and not _kind(c) & EXTRA_MONSTER]
    synchros = [c for c in deck if _kind(c) & SYNCHRO]
    if key in ROSE_RELICS:
        plant = any(_stat(c, "race") & RACE_PLANT for c in main)
        rose_synchro = any(_is_set(c, ROSE_DRAGON) for c in synchros)
        if key == "relic_atlas_thorned_sanctuary":
            return plant and BLACK_ROSE_DRAGON in ids
        if key == "relic_atlas_thorn_requital":
            return rose_synchro
        return rose_synchro and plant
    rda = any(_is_set(c, RED_DRAGON_ARCHFIEND) for c in deck)
    resonator = any(_is_set(c, RESONATOR) and _kind(c) & TUNER for c in main)
    dark_synchros = [c for c in synchros if _stat(c, "race") & RACE_DRAGON
                     and _stat(c, "attribute") & ATTRIBUTE_DARK]
    if key == "relic_atlas_royal_reckoning":
        return rda
    if key == "relic_atlas_crimson_resonance":
        return bool(resonator and dark_synchros and ids & RESONATOR_SPELLS)
    if key == "relic_atlas_scarlet_reassembly":
        return len(dark_synchros) >= 2 and (resonator or rda)
    return bool(dark_synchros and (resonator or rda))



# Cyber Dragon Fusion cards frequently have only the broader Cyber set or no
# setcode at all; these actual Cyber Dragon-related Fusion IDs are deliberate.
CYBER_DRAGON, CRYSTAL_BEAST, ULTIMATE_CRYSTAL = 0x1093, 0x1034, 0x2034
RACE_MACHINE, POWER_BOND = 0x20, 37630732
CYBER_FUSIONS = {1546123,74157028,82315403,30275298,30275299,
                 64599569,79229522,84058253,87116928}
CYBER_RELICS = {
    "relic_atlas_reactor_insulation", "relic_atlas_cybernetic_salvage",
    "relic_atlas_twin_drive", "relic_atlas_core_alignment",
}
CRYSTAL_RELICS = {
    "relic_atlas_prismatic_dividend", "relic_atlas_sapphire_reserve",
    "relic_atlas_crystal_reconstruction", "relic_atlas_rainbow_prism",
}


def _cyber_fusion(c):
    return bool(_kind(c) & 0x40 and _stat(c,"race") & RACE_MACHINE
                and (_is_set(c,CYBER_DRAGON) or c.get("id") in CYBER_FUSIONS
                     or _stat(c,"alias") in CYBER_FUSIONS))


def _gx_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    ids = {c.get("id") for c in deck}
    main = [c for c in deck if _kind(c) & 1 and not _kind(c) & EXTRA_MONSTER]
    if key in CYBER_RELICS:
        if not any(_is_set(c,CYBER_DRAGON) for c in main) or not any(_cyber_fusion(c) for c in deck):
            return False
        return key != "relic_atlas_reactor_insulation" or POWER_BOND in ids
    crystal = [c for c in main if _is_set(c,CRYSTAL_BEAST)]
    if not crystal:
        return False
    if key == "relic_atlas_prismatic_dividend":
        return len({_stat(c,"alias") or c.get("id") for c in crystal}) >= 3
    if key == "relic_atlas_rainbow_prism":
        return any(_is_set(c,ULTIMATE_CRYSTAL) for c in deck)
    return True



BLUE_EYES, LIGHT = 0xdd, 0x10
BLUE_EYES_WHITE_DRAGON = 89631139
WHITE_STONES = {79814787,71039903}
DARK_MAGICIAN, DARK_MAGICIAN_GIRL = 46986414,38033121
DARK_MAGICAL_CIRCLE, ETERNAL_SOUL = 47222536,48680970
BLUE_EYES_RELICS = {
    "relic_atlas_ivory_restoration", "relic_atlas_ascendant_stone",
    "relic_atlas_ancient_stone_guard", "relic_atlas_white_bolt_seal",
}
DARK_MAGICIAN_RELICS = {
    "relic_atlas_circle_of_dusk", "relic_atlas_eternal_guard",
    "relic_atlas_arcane_relay", "relic_atlas_magicians_counterseal",
}


def _classic_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    ids = {cid for c in deck for cid in (c.get("id"),_stat(c,"alias")) if cid}
    if key in BLUE_EYES_RELICS:
        if key in ("relic_atlas_ivory_restoration","relic_atlas_white_bolt_seal"):
            return BLUE_EYES_WHITE_DRAGON in ids
        if key == "relic_atlas_ascendant_stone":
            return bool(ids & WHITE_STONES and any(_is_set(c,BLUE_EYES) and _kind(c) & SYNCHRO for c in deck))
        return any(_is_set(c,BLUE_EYES) and not _kind(c) & EXTRA_MONSTER for c in deck) and any(
            _kind(c) & TUNER and _stat(c,"attribute") & LIGHT
            and (int(c.get("data",{}).get("level",c.get("level",0)) or 0)&0xff)==1 for c in deck)
    has_dm,has_girl = DARK_MAGICIAN in ids,DARK_MAGICIAN_GIRL in ids
    if key == "relic_atlas_circle_of_dusk":
        return has_dm and DARK_MAGICAL_CIRCLE in ids
    if key == "relic_atlas_eternal_guard":
        return (has_dm or has_girl) and ETERNAL_SOUL in ids
    if key == "relic_atlas_magicians_counterseal":
        return has_dm and has_girl
    return (has_dm or has_girl) and any(_kind(c) & 4 for c in deck)



OJAMA, DESTINY_HERO = 0xf, 0xc008
OJAMA_KING_KNIGHT = {90140980,40391316}
OJAMA_NORMAL_NAMES = {79335209,12482652,42941100}
OJAMAGIC, CLOCK_TOWER_PRISON, DESTINY_DRAW = 24643836,75041269,45809008
OJAMA_RELICS = {
    "relic_atlas_eviction_notice", "relic_atlas_squatters_tax",
    "relic_atlas_ojamagic_recycling", "relic_atlas_neighborhood_recycling",
}
DESTINY_RELICS = {
    "relic_atlas_clockwork_fate", "relic_atlas_malicious_loop",
    "relic_atlas_blood_pact", "relic_atlas_destiny_ledger",
}


def _ojama_destiny_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    ids = {cid for c in deck for cid in (c.get("id"),_stat(c,"alias")) if cid}
    main = [c for c in deck if _kind(c) & 1 and not _kind(c) & EXTRA_MONSTER]
    if key in OJAMA_RELICS:
        if not any(_is_set(c,OJAMA) for c in main):
            return False
        if key == "relic_atlas_ojamagic_recycling":
            return OJAMAGIC in ids and OJAMA_NORMAL_NAMES <= ids
        if key == "relic_atlas_neighborhood_recycling":
            return any(_is_set(c,OJAMA) and _kind(c) & 0x40 for c in deck) and any(
                _is_set(c,OJAMA) and _kind(c) & 0x10 for c in main)
        return bool(ids & OJAMA_KING_KNIGHT)
    destiny = [c for c in main if _is_set(c,DESTINY_HERO)]
    if not destiny:
        return False
    if key == "relic_atlas_clockwork_fate":
        return CLOCK_TOWER_PRISON in ids
    if key == "relic_atlas_destiny_ledger":
        return DESTINY_DRAW in ids
    if key == "relic_atlas_blood_pact":
        return any((int(c.get("data",{}).get("level",c.get("level",0)) or 0)&0xff)>=5 for c in destiny)
    return True



# Xyz families; Utopia Beyond uses the related Utopic subset without Utopia's bit.
UTOPIA, ZW, PHOTON, GALAXY = 0x107f, 0x107e, 0x55, 0x7b
ONOMAT_SETS = (0x54,0x59,0x82,0x8f,0x139)
UTOPIA_XYZ_ID, UTOPIA_BEYOND, GALAXY_EYES_PHOTON = 84013237,21521304,93717133
XYZ = 0x800000
UTOPIA_RELICS = {
    "relic_atlas_hopes_toll", "relic_atlas_onomat_spare",
    "relic_atlas_hopes_last_stand", "relic_atlas_zw_repair_kit",
}
GALAXY_RELICS = {
    "relic_atlas_galaxy_reentry", "relic_atlas_galaxy_mass_driver",
    "relic_atlas_photon_railgun", "relic_atlas_stellar_supply",
}


def _onomat(c):
    return any(_is_set(c,code) for code in ONOMAT_SETS)


def _utopia(c):
    return bool(_kind(c)&XYZ and (_is_set(c,UTOPIA) or
                c.get("id")==UTOPIA_BEYOND or _stat(c,"alias")==UTOPIA_BEYOND))


def _photon_galaxy(c):
    return _is_set(c,PHOTON) or _is_set(c,GALAXY)


def _zexal_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    ids = {cid for c in deck for cid in (c.get("id"),_stat(c,"alias")) if cid}
    main = [c for c in deck if _kind(c)&1 and not _kind(c)&EXTRA_MONSTER]
    if key in UTOPIA_RELICS:
        if not any(_utopia(c) for c in deck):
            return False
        if key == "relic_atlas_hopes_last_stand":
            return UTOPIA_XYZ_ID in ids
        if key == "relic_atlas_onomat_spare":
            return any(_onomat(c) for c in main)
        if key == "relic_atlas_zw_repair_kit":
            return any(_is_set(c,ZW) for c in main)
        return True
    if key in ("relic_atlas_galaxy_reentry","relic_atlas_galaxy_mass_driver"):
        return GALAXY_EYES_PHOTON in ids
    if not any(_photon_galaxy(c) and _kind(c)&XYZ for c in deck):
        return False
    return key != "relic_atlas_stellar_supply" or any(_photon_galaxy(c) for c in main)


def _dark_metamorphosis_deck_allows(run, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    fusions = {cid for c in deck if _kind(c) & 0x40
               for cid in (c.get("id"), _stat(c, "alias"))} & DARK_FUSIONS
    main = [c for c in deck if _kind(c) & 1 and not _kind(c) & EXTRA_MONSTER]
    named = {
        13293158: {21844576, 86188410},
        21947653: {20721928, 84327329},
        22160245: {58932615, 21844576},
        50282757: {84327329, 58932615},
    }
    for c in main:
        ids = {c.get("id"), _stat(c, "alias")}
        level = (_stat(c, "level") or int(c.get("level", 0) or 0)) & 0xff
        if any(ids & materials for target, materials in named.items() if target in fusions):
            return True
        if 58332301 in fusions and _stat(c, "race") & (0x8 | 0x100):
            return True
        if 86676862 in fusions and (58554959 in ids or
                                    (_stat(c, "race") & 0x8 and level >= 6)):
            return True
        if 86165817 in fusions and (_is_set(c, 0x6008) or level >= 5):
            return True
    return False


# A few stock Red-Eyes-related cards have omitted printed setcodes in content.json.
RED_EYES, HARPIE = 0x3b, 0x64
RED_EYES_ORIGINALS = {74677422, 64335804}
RED_EYES_FUSION_IDS = {90660762, 11901678, 30086349, 45349196, 21140872, 19747827}
HUNTING_GROUND = 75782277
RED_EYES_RELICS = {
    "relic_atlas_infernal_embers", "relic_atlas_red_eyes_legacy",
    "relic_atlas_black_metal_cache", "relic_atlas_meteor_rebirth",
}
HARPIE_RELICS = {
    "relic_atlas_winged_formation", "relic_atlas_hunting_season",
    "relic_atlas_feather_reclamation", "relic_atlas_storm_warning",
}


def _red_eyes(c):
    return bool(_kind(c) & 1 and (_is_set(c, RED_EYES)
                or c.get("id") in RED_EYES_ORIGINALS or _stat(c, "alias") in RED_EYES_ORIGINALS))


def _red_eyes_fusion(c):
    return bool(_kind(c) & 0x40 and (_is_set(c, RED_EYES)
                or c.get("id") in RED_EYES_FUSION_IDS or _stat(c, "alias") in RED_EYES_FUSION_IDS))


def _joey_mai_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    ids = {cid for c in deck for cid in (c.get("id"), _stat(c, "alias")) if cid}
    main = [c for c in deck if _kind(c) & 1 and not _kind(c) & EXTRA_MONSTER]
    if key in RED_EYES_RELICS:
        if not any(_red_eyes(c) for c in main):
            return False
        if key == "relic_atlas_black_metal_cache":
            return any((_kind(c) & 0x40002) == 0x40002 for c in deck)
        if key == "relic_atlas_meteor_rebirth":
            return any(_red_eyes_fusion(c) for c in deck)
        return True
    if not any(_is_set(c, HARPIE) for c in main):
        return False
    return key != "relic_atlas_hunting_season" or HUNTING_GROUND in ids


# Toon Alligator is a Toon archetype monster, but not a Toon-type monster.
# The duel effects require actual Toon monsters and real Toon World/Kingdom.
TOON, ODD_EYES = 0x62, 0x99
TOON_TYPE, PENDULUM = 0x400000, 0x1000000
TOON_WORLD, TOON_KINGDOM = 15259703, 43175858
ODD_EYES_PENDULUM_DRAGON = 16178681
TOON_RELICS = {
    "relic_atlas_ink_reserve", "relic_atlas_cartoon_encore",
    "relic_atlas_torn_page", "relic_atlas_animated_arsenal",
}
ODD_EYES_RELICS = {
    "relic_atlas_scale_resonance", "relic_atlas_pendulum_parallax",
    "relic_atlas_spiral_reversal", "relic_atlas_shattered_pendulum",
}


def _toon_odd_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    ids = {cid for c in deck for cid in (c.get("id"), _stat(c, "alias")) if cid}
    main = [c for c in deck if _kind(c) & 1 and not _kind(c) & EXTRA_MONSTER]
    if key in TOON_RELICS:
        toons = [c for c in main if _kind(c) & TOON_TYPE and _is_set(c, TOON)]
        if not toons:
            return False
        if key == "relic_atlas_ink_reserve":
            return TOON_KINGDOM in ids
        if key == "relic_atlas_torn_page":
            return bool(ids & {TOON_WORLD, TOON_KINGDOM})
        if key == "relic_atlas_animated_arsenal":
            return len({_stat(c, "alias") or c.get("id") for c in toons}) >= 2
        return True
    odd = [c for c in main if _is_set(c, ODD_EYES)]
    if not odd:
        return False
    pend = [c for c in main if _kind(c) & PENDULUM]
    if key == "relic_atlas_shattered_pendulum":
        return any(_kind(c) & PENDULUM for c in odd)
    if key == "relic_atlas_spiral_reversal":
        return ODD_EYES_PENDULUM_DRAGON in ids and len(pend) >= 2
    if key == "relic_atlas_pendulum_parallax":
        return len(odd) >= 2 and len(pend) >= 2
    return len(pend) >= 2


# Complete Collection 3.0.38/3.0.39 publishes these exact native option IDs.
# Its later eras independently include the older summon methods. A disabled
# VRAINS module does not disable Fusion/Synchro/Xyz/Pendulum support.
_COLLECTION_ID = "rd-complete-collection"
_ERA_IDS = frozenset(("gx", "5ds", "zexal", "arcv", "vrains"))
_METHOD_ERAS = {
    "synchro": frozenset(("5ds", "zexal", "arcv", "vrains")),
    "xyz": frozenset(("zexal", "arcv", "vrains")),
    "pendulum": frozenset(("arcv", "vrains")),
    "link": frozenset(("vrains",)),
}
_METHOD_BITS = {"synchro": 0x2000, "xyz": 0x800000,
                "pendulum": 0x1000000, "link": 0x4000000}
_catalogue_cache = (None, -1, frozenset())


def _complete_collection_eras():
    """Read the active profile, not another mod's preferences or saved run."""
    try:
        import sys
        import mod_hooks
        import mod_events
        entry = next((m for m in mod_hooks.enabled() if isinstance(m, dict)
                      and m.get('id') == _COLLECTION_ID), None)
        if entry is None:
            return None
        # AIO regenerates installed_eras.py when applying modules. Its loaded
        # ACTIVE is authoritative for this session; options may await restart.
        package = entry.get('package')
        active = getattr(sys.modules.get('mods.' + package + '.installed_eras'), 'ACTIVE', None) if isinstance(package, str) else None
        if isinstance(active, (list, tuple)) and all(isinstance(x, str) for x in active):
            return _ERA_IDS.intersection(active)
        options = mod_events.options().get(_COLLECTION_ID, {})
        if not isinstance(options, dict) or not any(type(options.get(k)) is bool for k in _ERA_IDS):
            return None
        # Official manifest defaults are true, but only explicit booleans
        # may disable a module. Unknown settings fail open.
        return frozenset(k for k in _ERA_IDS if options.get(k) is not False)
    except (ImportError, AttributeError, TypeError, ValueError):
        return None


def _catalogue_methods():
    """One scan per loaded card catalogue, never once per relic candidate."""
    global _catalogue_cache
    import campaign
    cards = getattr(campaign, 'BY_ID', None)
    if not isinstance(cards, dict) or not cards:
        return None
    previous, size, methods = _catalogue_cache
    if cards is previous and len(cards) == size:
        return methods
    mask = 0
    for card in cards.values():
        kind = _kind(card)
        if kind & 1:
            mask |= kind
    methods = frozenset(k for k, bit in _METHOD_BITS.items() if mask & bit)
    _catalogue_cache = (cards, len(cards), methods)
    return methods


def _generation_allows(key):
    """Only veto new offers for mechanics disabled or absent in active AIO."""
    if key in BLACKWING_RELICS | SYNCHRON_RELICS | ROSE_RELICS | RESONATOR_RELICS | {
            'relic_atlas_ascendant_stone', 'relic_atlas_ancient_stone_guard'}:
        required = ('synchro',)
    elif key in UTOPIA_RELICS | GALAXY_RELICS | {
            'relic_atlas_rank_bridge', 'relic_atlas_rank_manifest',
            'relic_atlas_material_exchange', 'relic_atlas_final_material',
            'relic_atlas_overlay_insurance'}:
        required = ('xyz',)
    elif key in ODD_EYES_RELICS | {
            'relic_atlas_pendulum_compromise', 'relic_atlas_pendulum_echo',
            'relic_atlas_reinforced_scales'}:
        required = ('pendulum',)
    elif key == 'relic_atlas_link_defiance':
        required = ('link',)
    elif key == 'relic_atlas_extra_quartet':
        required = ('synchro', 'xyz', 'link')
    else:
        return True
    eras = _complete_collection_eras()
    if eras is None:
        return True
    if any(not (_METHOD_ERAS[k] & eras) for k in required):
        return False
    # Each selected module must actually provide compatible cards. Other
    # mods can supply cards from an enabled method; never infer from names.
    try:
        methods = _catalogue_methods()
    except (ImportError, AttributeError, TypeError, ValueError):
        methods = None
    return methods is None or all(k in methods for k in required)

def on_relic_allowed(run, key):
    if not _generation_allows(key):
        return False
    # Apply each gate independently to the two Tag decks.
    if key == "relic_atlas_dark_metamorphosis":
        import campaign
        import relic_affinity
        return any(_dark_metamorphosis_deck_allows(member, campaign.BY_ID)
                   for member in relic_affinity.team(run))
    if key not in HERO_RELICS | BLACKWING_RELICS | SYNCHRON_RELICS | ROSE_RELICS | RESONATOR_RELICS | CYBER_RELICS | CRYSTAL_RELICS | BLUE_EYES_RELICS | DARK_MAGICIAN_RELICS | OJAMA_RELICS | DESTINY_RELICS | UTOPIA_RELICS | GALAXY_RELICS | RED_EYES_RELICS | HARPIE_RELICS | TOON_RELICS | ODD_EYES_RELICS:
        return True
    import campaign
    import relic_affinity
    if key in HERO_RELICS:
        gate = _hero_deck_allows
    elif key in BLACKWING_RELICS | SYNCHRON_RELICS:
        gate = _synchro_deck_allows
    elif key in ROSE_RELICS | RESONATOR_RELICS:
        gate = _rose_resonator_deck_allows
    elif key in CYBER_RELICS | CRYSTAL_RELICS:
        gate = _gx_deck_allows
    elif key in BLUE_EYES_RELICS | DARK_MAGICIAN_RELICS:
        gate = _classic_deck_allows
    elif key in OJAMA_RELICS | DESTINY_RELICS:
        gate = _ojama_destiny_deck_allows
    elif key in RED_EYES_RELICS | HARPIE_RELICS:
        gate = _joey_mai_deck_allows
    elif key in TOON_RELICS | ODD_EYES_RELICS:
        gate = _toon_odd_deck_allows
    else:
        gate = _zexal_deck_allows
    return any(gate(member, key, campaign.BY_ID)
               for member in relic_affinity.team(run))
