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
    if key in ROSTER_RELICS:
        required = ROSTER_GATES[key][4]
        if not required:
            return True
    elif key in BLACKWING_RELICS | SYNCHRON_RELICS | ROSE_RELICS | RESONATOR_RELICS | {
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

# Solomon Muto's Forbidden One and Old-School Army loadouts. Exact printed
# identities include alternate artwork, not temporary in-duel name changes.
EXODIA_PIECES = {33396948, 7902349, 70903634, 44519536, 8124921}
EXODIA_RELICS = {
    "relic_atlas_sealed_ward", "relic_atlas_lost_tablet",
    "relic_atlas_grandpas_apprentice", "relic_atlas_forbidden_knowledge",
}
OLD_SCHOOL_RELICS = {
    "relic_atlas_stonewall_veteran", "relic_atlas_veteran_company",
    "relic_atlas_grandpas_orders", "relic_atlas_underdogs_rally",
}


def _solomon_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    def printed(c):
        return _stat(c, "alias") or c.get("id")
    ids = {printed(c) for c in deck}
    if key in EXODIA_RELICS:
        if len(ids & EXODIA_PIECES) < 2:
            return False
        if key == "relic_atlas_grandpas_apprentice":
            return bool(ids & {26202165, 78010363})
        if key == "relic_atlas_forbidden_knowledge":
            return 70791313 in ids
        return True
    normals = [c for c in deck if _kind(c) & 1 and _kind(c) & 0x10
               and not _kind(c) & (EXTRA_MONSTER | 0x4000)
               and 1 <= (_stat(c, "level") & 0xff) <= 4
               and printed(c) not in EXODIA_PIECES]
    if len(normals) < 6 or len({printed(c) for c in normals}) < 3:
        return False
    if key == "relic_atlas_stonewall_veteran":
        return 13039848 in ids
    if key == "relic_atlas_grandpas_orders":
        return 78986941 in ids
    if key == "relic_atlas_underdogs_rally":
        return 35762283 in ids
    return True


BAKURA_BOARD_RELICS = {"relic_atlas_seance_shield", "relic_atlas_spirit_tribute", "relic_atlas_letter_from_beyond", "relic_atlas_countdown_toll"}
BAKURA_FIEND_RELICS = {"relic_atlas_necrofear_offering", "relic_atlas_possessed_host", "relic_atlas_infernal_requiem", "relic_atlas_puppet_strings"}
SPIRIT_MESSAGES = {31893528, 67287533, 94772232, 30170981}


def _bakura_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    def printed(c):
        return _stat(c, "alias") or c.get("id")
    ids = {printed(c) for c in deck}
    if key == "relic_atlas_countdown_toll":
        return 95308449 in ids
    if key in BAKURA_BOARD_RELICS:
        return 94212438 in ids and bool(ids & SPIRIT_MESSAGES)
    fiends = [c for c in deck if _kind(c) & 1 and _stat(c, "race") & 8]
    if len(fiends) < 3 or len({printed(c) for c in fiends}) < 3:
        return False
    required = {"relic_atlas_necrofear_offering": 31829185, "relic_atlas_possessed_host": 31829185,
                "relic_atlas_infernal_requiem": 4335645, "relic_atlas_puppet_strings": 41442341}
    return required.get(key) in ids


MARIK_RA_RELICS = {"relic_atlas_sun_gods_tribute", "relic_atlas_divine_resurgence", "relic_atlas_solar_fury", "relic_atlas_sacred_offering"}
MARIK_BURN_RELICS = {"relic_atlas_molten_revenge", "relic_atlas_shadow_toll", "relic_atlas_torturers_bargain", "relic_atlas_infernal_prison"}


def _marik_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    ids = {_stat(c, "alias") or c.get("id") for c in deck}
    if key in MARIK_RA_RELICS:
        if 10000010 not in ids:
            return False
        return key != "relic_atlas_divine_resurgence" or 83764718 in ids
    if key in {"relic_atlas_molten_revenge","relic_atlas_infernal_prison"}:
        return 102380 in ids
    return bool(ids & {54704216,56948373})


MAKO_UMI_RELICS = {"relic_atlas_oceans_favor", "relic_atlas_tidal_salvage", "relic_atlas_sunken_temple", "relic_atlas_tsunamis_wrath"}
MAKO_FISHERMAN_RELICS = {"relic_atlas_fishermans_catch", "relic_atlas_harpoon_mastery", "relic_atlas_storm_shelter", "relic_atlas_amphibious_assault"}


def _mako_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    def printed(c):
        return _stat(c, "alias") or c.get("id")
    ids = {printed(c) for c in deck}
    water = [c for c in deck if _kind(c) & 1 and _stat(c, "attribute") & 2]
    if len({printed(c) for c in water}) < 3 or 22702055 not in ids:
        return False
    if key == "relic_atlas_oceans_favor":
        return any(c.get("id")==295517 or c.get("name")=="A Legendary Ocean" for c in deck) and any((_stat(c, "level") & 0xff)==5 and not _kind(c) & EXTRA_MONSTER for c in water)
    if key in {"relic_atlas_tidal_salvage","relic_atlas_tsunamis_wrath"}:
        return bool(ids & {37721209,10485110})
    if key in {"relic_atlas_fishermans_catch","relic_atlas_harpoon_mastery"}:
        return 3643300 in ids
    if key == "relic_atlas_storm_shelter":
        return 18605135 in ids
    if key == "relic_atlas_amphibious_assault":
        return 64342551 in ids
    return True


# Roster family offers: source and supporting cards must be in one actual selected deck.
ROSTER_GATES = {
    "relic_atlas_r_machine_union_cannons_a": ([62651957,65622692,64500000], [62651957,65622692,64500000], [], [], []),
    "relic_atlas_r_machine_union_cannons_b": ([62651957,65622692,64500000], [91998119,2111707,99724761,25119460], [], [62651957,65622692,64500000], []),
    "relic_atlas_r_gearfried_armory_a": ([423705,57046845,75417459], [75417459], [], [], []),
    "relic_atlas_r_gearfried_armory_b": ([423705,57046845,75417459], [57046845], [], [57046845,423705], []),
    "relic_atlas_r_amazoness_village_a": ([94004268,47480070,712559,15951532,84539520,4591250,83407038], [712559,83407038], [], [], []),
    "relic_atlas_r_amazoness_village_b": ([94004268,47480070,712559,15951532,84539520,4591250,83407038], [47480070,15951532,4591250,84539520], [], [], []),
    "relic_atlas_r_coin_machine_gambler_a": ([81480460,86198326,3797883,25551951], [81480460,25551951], [], [], []),
    "relic_atlas_r_coin_machine_gambler_b": ([81480460,86198326,3797883,25551951], [86198326], [], [], []),
    "relic_atlas_r_machine_king_engine_a": ([18891691,82556058,46700124], [18891691,46700124,82556058], [], [], []),
    "relic_atlas_r_machine_king_engine_b": ([18891691,82556058,46700124], [18891691,46700124,82556058], [], [18891691,46700124,82556058], []),
    "relic_atlas_r_masked_des_gardius_a": ([48948935,13676474,86569121,22610082], [48948935], [], [48948935], []),
    "relic_atlas_r_masked_des_gardius_b": ([48948935,13676474,86569121,22610082], [22610082], [], [13676474,86569121], []),
    "relic_atlas_r_masked_ritual_guard_a": ([49064413,94377247], [49064413], [], [49064413], []),
    "relic_atlas_r_masked_ritual_guard_b": ([49064413,94377247], [95492061], [], [], []),
    "relic_atlas_r_relinquished_eyes_a": ([64631466,41426869,38247752,63519819], [64631466,63519819], [], [], []),
    "relic_atlas_r_relinquished_eyes_b": ([64631466,41426869,38247752,63519819], [64631466], [], [38247752], []),
    "relic_atlas_r_jurassic_stampede_a": ([94119974,51267887,65287621,85520851], [94119974,65287621,85520851], [], [], []),
    "relic_atlas_r_jurassic_stampede_b": ([94119974,51267887,65287621,85520851], [94119974,65287621], [], [94119974,51267887,65287621], []),
    "relic_atlas_r_gagagigo_evolution_a": ([22431243,8131171,49003308,43793530,39674352], [22431243], [], [], []),
    "relic_atlas_r_gagagigo_evolution_b": ([22431243,8131171,49003308,43793530,39674352], [43793530,39674352], [], [43793530,39674352], []),
    "relic_atlas_r_pumpking_undead_a": ([29155212,62121], [29155212], [], [29155212], []),
    "relic_atlas_r_pumpking_undead_b": ([29155212,62121], [62121], [], [], []),
    "relic_atlas_r_zombie_bone_tower_a": ([63012333,77044671,2204140,17259470,71200730,55696885,62782218,4861205,92826944,53839837,6021033,33420078,4064256], [63012333,77044671,17259470,71200730,55696885,62782218,92826944,53839837,6021033,33420078], [], [], []),
    "relic_atlas_r_zombie_bone_tower_b": ([63012333,77044671,2204140,17259470,71200730,55696885,62782218,4861205,92826944,53839837,6021033,33420078,4064256], [77044671,71200730,55696885,62782218,53839837,17259470,33420078], [], [2204140,63012333,92826944,17259470,4861205], []),
    "relic_atlas_r_insect_queen_hive_a": ([91512835,23615409,27911549,48579379], [91512835], [], [91512835], []),
    "relic_atlas_r_insect_queen_hive_b": ([91512835,23615409,27911549,48579379], [27911549], [], [], []),
    "relic_atlas_r_gigaplant_garden_a": ([48686504,53257892,20546916], [48686504], [], [], []),
    "relic_atlas_r_gigaplant_garden_b": ([48686504,53257892,20546916], [53257892,20546916], [], [48686504,53257892,20546916], []),
    "relic_atlas_r_solar_flare_inferno_a": ([45985838,41089128,26205777], [45985838,26205777], [], [], []),
    "relic_atlas_r_solar_flare_inferno_b": ([45985838,41089128,26205777], [26205777], [], [26205777], []),
    "relic_atlas_r_ninjitsu_hidden_blade_a": ([41006930,4041838,70861343,95027497,58911105,82944432], [41006930,4041838,95027497,58911105], [], [], []),
    "relic_atlas_r_ninjitsu_hidden_blade_b": ([41006930,4041838,70861343,95027497,58911105,82944432], [70861343], [], [41006930,4041838,95027497,58911105], []),
    "relic_atlas_r_buster_blader_oath_a": ([78193831,98502113,72302403,86240887], [78193831,98502113,86240887], [], [], []),
    "relic_atlas_r_buster_blader_oath_b": ([78193831,98502113,72302403,86240887], [98502113,86240887], [], [98502113,86240887], []),
    "relic_atlas_r_silent_swordsman_level_a": ([1995985,74388798,37267041,25290459], [74388798,37267041], [], [74388798,37267041], []),
    "relic_atlas_r_silent_swordsman_level_b": ([1995985,74388798,37267041,25290459], [25290459], [], [], []),
    "relic_atlas_r_ishizu_future_will_a": ([16268841,17484499,80441106,16135253,82108372], [16268841,80441106,16135253,82108372], [], [], []),
    "relic_atlas_r_ishizu_future_will_b": ([16268841,17484499,80441106,16135253,82108372], [17484499], [], [16268841,80441106,16135253,82108372], []),
    "relic_atlas_r_gravekeeper_necrovalley_a": ([24317029,25262697,62473983,47355498], [24317029,25262697], [], [], []),
    "relic_atlas_r_gravekeeper_necrovalley_b": ([24317029,25262697,62473983,47355498], [25262697,62473983], [47355498], [], []),
    "relic_atlas_r_serket_tomb_a": ([89194033,29762407,28649820], [89194033], [], [89194033], []),
    "relic_atlas_r_serket_tomb_b": ([89194033,29762407,28649820], [29762407], [], [], []),
    "relic_atlas_r_living_trap_guard_a": ([28649820,79852326,26905245], [28649820,79852326,26905245], [], [28649820,79852326,26905245], []),
    "relic_atlas_r_living_trap_guard_b": ([28649820,79852326,26905245], [28649820,79852326,26905245], [], [], []),
    "relic_atlas_r_jinzo_psychic_units_a": ([77585513,303660,2851070], [77585513], [], [], []),
    "relic_atlas_r_jinzo_psychic_units_b": ([77585513,303660,2851070], [2851070], [], [], []),
    "relic_atlas_r_batteryman_power_grid_a": ([63142001,19733961,61181383,55401221,75967082], [63142001,19733961,55401221], [], [63142001,19733961,55401221], []),
    "relic_atlas_r_batteryman_power_grid_b": ([63142001,19733961,61181383,55401221,75967082], [61181383], [], [63142001,19733961,55401221], []),
    "relic_atlas_r_arcane_counter_r_f6be0e_a": ([8034697,9156135,34029630,71413901], [8034697,71413901], [], [], []),
    "relic_atlas_r_arcane_counter_r_f6be0e_b": ([8034697,9156135,34029630,71413901], [34029630], [], [9156135,8034697,71413901], []),
    "relic_atlas_r_penguin_patrol_a": ([93920745,81306586,22702055,6836211,32623004,7392745,54652250], [93920745,81306586,6836211,32623004,7392745,54652250], [], [], []),
    "relic_atlas_r_penguin_patrol_b": ([93920745,81306586,22702055,6836211,32623004,7392745,54652250], [93920745,81306586,32623004,7392745,54652250], [], [93920745,81306586,32623004,7392745,54652250], []),
    "relic_atlas_r_dice_gambit_a": ([3549275,126218,46303688,74137509], [46303688], [], [], []),
    "relic_atlas_r_dice_gambit_b": ([3549275,126218,46303688,74137509], [3549275], [], [], []),
    "relic_atlas_r_scorpion_raiders_a": ([76922029,61587183,6967870,48768179,74153887,68191243], [76922029,61587183], [], [74153887,6967870], []),
    "relic_atlas_r_scorpion_raiders_b": ([76922029,61587183,6967870,48768179,74153887,68191243], [74153887,6967870,76922029,61587183], [], [], []),
    "relic_atlas_r_shinatos_ark_a": ([86327225,60365591,2134346], [86327225], [], [2134346,95492061], []),
    "relic_atlas_r_shinatos_ark_b": ([86327225,60365591,2134346], [86327225], [], [], []),
    "relic_atlas_r_spirit_ascension_a": ([76862289,75745607,40695128,2134346,77084837,3078576], [40695128], [], [75745607,76862289,2134346], []),
    "relic_atlas_r_spirit_ascension_b": ([76862289,75745607,40695128,2134346,77084837,3078576], [76862289,75745607,2134346,77084837], [], [], []),
    "relic_atlas_r_labyrinth_guardians_a": ([25833572,25955164,62340868,98434877], [25955164,62340868,98434877], [], [], []),
    "relic_atlas_r_labyrinth_guardians_b": ([25833572,25955164,62340868,98434877], [25955164,62340868,98434877,25833572], [], [25955164,62340868,98434877,25833572], []),
    "relic_atlas_r_magnetic_formation_a": ([99785935,39256679,11549357,75347539], [99785935,39256679,11549357], [], [], []),
    "relic_atlas_r_magnetic_formation_b": ([99785935,39256679,11549357,75347539], [75347539], [], [99785935,39256679,11549357], []),
    "relic_atlas_r_priestess_flame_a": ([64752646,35346968], [64752646], [35346968], [], []),
    "relic_atlas_r_priestess_flame_b": ([64752646,35346968], [64752646], [], [], []),
    "relic_atlas_r_little_lights_a": ([64734921,39552864,27288416,1965724,13803864,91123920,56433456], [39552864], [], [], []),
    "relic_atlas_r_little_lights_b": ([64734921,39552864,27288416,1965724,13803864,91123920,56433456], [27288416,39552864], [], [1965724,27288416,39552864], []),
    "relic_atlas_r_thunder_thief_a": ([31786629,54752875,20318029,56713174,83107873,29596581,95238394], [31786629,20318029,83107873], [], [], []),
    "relic_atlas_r_thunder_thief_b": ([31786629,54752875,20318029,56713174,83107873,29596581,95238394], [54752875,41685633], [], [], []),
    "relic_atlas_r_armed_dragon_ladder_a": ([980973,46384672,73879377,59464593,39191307], [980973,39191307], [], [980973,39191307], []),
    "relic_atlas_r_armed_dragon_ladder_b": ([980973,46384672,73879377,59464593,39191307], [46384672,73879377,59464593], [], [46384672,73879377,59464593], []),
    "relic_atlas_r_shadow_ghoul_crypt_a": ([30778711,78010363,26202165,85602018], [30778711], [], [30778711], []),
    "relic_atlas_r_shadow_ghoul_crypt_b": ([30778711,78010363,26202165,85602018], [78010363,26202165], [30778711], [], []),
    "relic_atlas_r_dragon_heiress_a": ([11091375,31553716,81385346,17658803], [81385346], [], [11091375,31553716], []),
    "relic_atlas_r_dragon_heiress_b": ([11091375,31553716,81385346,17658803], [31553716], [], [], []),
    "relic_atlas_r_saintly_fusion_a": ([21175632,57579381,84080938,53493204], [21175632], [], [], []),
    "relic_atlas_r_saintly_fusion_b": ([21175632,57579381,84080938,53493204], [84080938,57579381], [], [57579381,84080938], []),
    "relic_atlas_r_zeras_sanctuary_a": ([56433456,66073051,18378582,6133894], [66073051], [56433456], [], []),
    "relic_atlas_r_zeras_sanctuary_b": ([56433456,66073051,18378582,6133894], [18378582], [], [66073051], []),
    "relic_atlas_r_egyptian_gods_court_a": ([10000000,10000020,10000010], [10000000], [], [], []),
    "relic_atlas_r_egyptian_gods_court_b": ([10000000,10000020,10000010], [10000020], [], [], []),
    "relic_atlas_r_pyramid_sphinx_a": ([53569894,15013468,51402177,87997872], [15013468,51402177], [], [], []),
    "relic_atlas_r_pyramid_sphinx_b": ([53569894,15013468,51402177,87997872], [15013468,51402177,87997872], [], [], []),
    "relic_atlas_r_patient_sphinx_a": ([40659562,31812496,37083210,82260502,18654201], [40659562], [], [31812496,37083210], []),
    "relic_atlas_r_patient_sphinx_b": ([40659562,31812496,37083210,82260502,18654201], [31812496,40659562], [], [], []),
    "relic_atlas_r_millennium_defenders_a": ([76232340,47986555,32012841], [76232340,47986555,32012841], [], [], []),
    "relic_atlas_r_millennium_defenders_b": ([76232340,47986555,32012841], [32012841,47986555], [], [32012841,47986555], []),
    "relic_atlas_r_sands_of_memory_a": ([79106360,81843628,33508719,20228463,43434803], [81843628], [], [], []),
    "relic_atlas_r_sands_of_memory_b": ([79106360,81843628,33508719,20228463,43434803], [79106360,33508719], [], [81843628,38699854,20228463], []),
    "relic_atlas_r_panic_dark_illusions_a": ([62121,59197169,18161786,29155212,6840573], [62121], [], [], []),
    "relic_atlas_r_panic_dark_illusions_b": ([62121,59197169,18161786,29155212,6840573], [62121,29155212], [18161786,59197169], [62121,29155212], []),
    "relic_atlas_r_classic_archfiend_court_a": ([35975813,94585852,49881766,72192100,8581705,35798491], [8581705,35798491,72192100], [], [], []),
    "relic_atlas_r_classic_archfiend_court_b": ([35975813,94585852,49881766,72192100,8581705,35798491], [35975813,49881766], [], [72192100,8581705,94585852], []),
    "relic_atlas_r_orichalcos_fiend_a": ([53982768,48179391,16475472,7634581], [53982768,16475472], [48179391], [], []),
    "relic_atlas_r_orichalcos_fiend_b": ([53982768,48179391,16475472,7634581], [16475472,53982768], [], [48179391,16475472], []),
    "relic_atlas_r_banished_legion_a": ([36584821,40133511,5758500,27408609], [5758500], [], [], []),
    "relic_atlas_r_banished_legion_b": ([36584821,40133511,5758500,27408609], [40133511,36584821,27408609], [], [], []),
    "relic_atlas_r_guardian_equip_a": ([47150851,32022366,34022290,74367458,69243953], [32022366], [], [47150851], []),
    "relic_atlas_r_guardian_equip_b": ([47150851,32022366,34022290,74367458,69243953], [47150851,34022290,74367458], [], [32022366,69243953], []),
    "relic_atlas_r_master_of_arms_a": ([93013676,84430950,40619825,56747793,83746708], [40619825,56747793,83746708], [93013676,84430950], [], []),
    "relic_atlas_r_master_of_arms_b": ([93013676,84430950,40619825,56747793,83746708], [84430950,93013676], [], [40619825,56747793,83746708], []),
    "relic_atlas_r_twisted_fates_a": ([33508719,4031928,54652250,34124316,7392745,93920745], [54652250], [], [], []),
    "relic_atlas_r_twisted_fates_b": ([33508719,4031928,54652250,34124316,7392745,93920745], [4031928,14087893,38699854], [], [54652250,33508719,7392745,93920745], []),
    "relic_atlas_r_rock_guardian_a": ([94689206,47606319,82818645,13039848], [94689206,47606319,82818645], [], [], []),
    "relic_atlas_r_rock_guardian_b": ([94689206,47606319,82818645,13039848], [94689206,13039848], [], [94689206,13039848], []),
    "relic_atlas_r_aromage_garden_a": ([79656239,96789758,16759958,29189613,22174866,38148100,40663548,58569561,21200905,5050644], [96789758,16759958,40663548,58569561,22174866], [], [], []),
    "relic_atlas_r_aromage_garden_b": ([79656239,96789758,16759958,29189613,22174866,38148100,40663548,58569561,21200905,5050644], [79656239,38148100,21200905], [], [29189613,22174866,5050644], []),
    "relic_atlas_r_samurai_dojo_a": ([29981921,2511717,1498130,49721904,75116619], [2511717,49721904], [], [], []),
    "relic_atlas_r_samurai_dojo_b": ([29981921,2511717,1498130,49721904,75116619], [29981921], [], [1498130,2511717], ["synchro"]),
    "relic_atlas_r_gladiator_arena_a": ([48156348,41470137,78868776,92373006,5975022,25924653], [48156348,5975022], [], [], []),
    "relic_atlas_r_gladiator_arena_b": ([48156348,41470137,78868776,92373006,5975022,25924653], [78868776], [], [92373006,41470137], []),
    "relic_atlas_r_koaki_furnace_a": ([65026212,45041488,6320631,36623431,49680980], [65026212], [], [], []),
    "relic_atlas_r_koaki_furnace_b": ([65026212,45041488,6320631,36623431,49680980], [45041488,49680980], [], [], []),
    "relic_atlas_r_fur_hire_raiders_a": ([66023650,93850652,94073244,20345391,91405870], [94073244], [], [], []),
    "relic_atlas_r_fur_hire_raiders_b": ([66023650,93850652,94073244,20345391,91405870], [20345391], [], [91405870], []),
    "relic_atlas_r_dragonmaid_manor_a": ([24799107,41232647,32600024,42055234,40110009,76782778,13171876,16960120,88453933], [41232647,24799107], [], [], []),
    "relic_atlas_r_dragonmaid_manor_b": ([24799107,41232647,32600024,42055234,40110009,76782778,13171876,16960120,88453933], [40110009], [], [16960120,88453933,13171876], []),
    "relic_atlas_r_charmer_circle_a": ([48815792,4376658,62953041,62256492,25704359,759393,68881649,31887905,31764353], [759393,48815792], [], [25704359,62256492,4376658], []),
    "relic_atlas_r_charmer_circle_b": ([48815792,4376658,62953041,62256492,25704359,759393,68881649,31887905,31764353], [62953041], [], [], []),
    "relic_atlas_r_gishki_mirror_a": ([66729231,46159582,29888389,47106439,67111213,36227804,45222299,11877465], [66729231], [], [], []),
    "relic_atlas_r_gishki_mirror_b": ([66729231,46159582,29888389,47106439,67111213,36227804,45222299,11877465], [46159582], [], [], []),
    "relic_atlas_r_merlantean_tide_a": ([21954587,22446869,74311226,21565445,37104630,706925,69293721], [37104630,706925], [], [], []),
    "relic_atlas_r_merlantean_tide_b": ([21954587,22446869,74311226,21565445,37104630,706925,69293721], [21954587,22446869], [], [], []),
    "relic_atlas_r_masked_hero_a": ([58481572,50720316,21143940,29095552,59642500], [21143940,93600443], [], [], []),
    "relic_atlas_r_masked_hero_b": ([58481572,50720316,21143940,29095552,59642500], [58481572,59642500,29095552], [], [58481572,59642500,29095552], []),
    "relic_atlas_r_cyberdark_a": ([3019642,41230939,77625948,40418351,80033124], [3019642], [], [], []),
    "relic_atlas_r_cyberdark_b": ([3019642,41230939,77625948,40418351,80033124], [41230939,77625948,40418351], [], [41230939,77625948,40418351], []),
    "relic_atlas_r_cyber_ballet_a": ([10248389,97023549,11460577,2158562,49375719,76763417], [10248389], [], [10248389], []),
    "relic_atlas_r_cyber_ballet_b": ([10248389,97023549,11460577,2158562,49375719,76763417], [76763417,2158562], [], [], []),
    "relic_atlas_r_cyber_angel_a": ([3629090,77235086,39996157,39618799,99427357], [3629090,77235086,39618799,99427357], [], [], []),
    "relic_atlas_r_cyber_angel_b": ([3629090,77235086,39996157,39618799,99427357], [77235086,3629090], [], [77235086,3629090,39618799], []),
    "relic_atlas_r_ancient_gear_a": ([56094445,39303359,10509340,83104731,50933533,42878636,17663375,18486927,80045583,86445415,41172955,51788412], [83104731,10509340,50933533], [], [], []),
    "relic_atlas_r_ancient_gear_b": ([56094445,39303359,10509340,83104731,50933533,42878636,17663375,18486927,80045583,86445415,41172955,51788412], [80045583,42878636,87182127], [], [], []),
    "relic_atlas_r_yubel_a": ([78371393,4779091,31764700,28985331,27551], [78371393,4779091], [], [], []),
    "relic_atlas_r_yubel_b": ([78371393,4779091,31764700,28985331,27551], [78371393,4779091,31764700], [], [], []),
    "relic_atlas_r_sacred_beasts_a": ([69890967,32491822,6007213,80312545,27439792,12958919,50304345], [69890967,32491822,6007213], [], [69890967,32491822,6007213], []),
    "relic_atlas_r_sacred_beasts_b": ([69890967,32491822,6007213,80312545,27439792,12958919,50304345], [32491822,6007213], [], [], []),
    "relic_atlas_r_water_dragon_a": ([85066822,22587018,58071123,45898858,6022371], [22587018,58071123], [], [], []),
    "relic_atlas_r_water_dragon_b": ([85066822,22587018,58071123,45898858,6022371], [85066822,6022371], [], [85066822,6022371], []),
    "relic_atlas_r_cloudian_a": ([16197610,90135989,80825553,57610714,17810268,43318266,88210105], [17810268,43318266], [], [], []),
    "relic_atlas_r_cloudian_b": ([16197610,90135989,80825553,57610714,17810268,43318266,88210105], [16197610,57610714,79703905], [], [16197610,57610714,79703905], []),
    "relic_atlas_r_vehicroid_a": ([5368615,44729197,18325492,36378213,24311595,99861526,98927491,44139064,71340250,61538782], [99861526], [], [], []),
    "relic_atlas_r_vehicroid_b": ([5368615,44729197,18325492,36378213,24311595,99861526,98927491,44139064,71340250,61538782], [44729197,18325492,61538782,99861526,36378213], [], [44729197,18325492,61538782,99861526,36378213], []),
    "relic_atlas_r_lost_world_dinosaur_a": ([18940556,44335251,36042004,17228908,82946847], [36042004,82946847], [], [], []),
    "relic_atlas_r_lost_world_dinosaur_b": ([18940556,44335251,36042004,17228908,82946847], [18940556,44335251], [], [], []),
    "relic_atlas_r_arcana_force_a": ([62892347,8396952,36690018,5861892,73206827,34568403,61175706], [62892347,8396952], [], [], []),
    "relic_atlas_r_arcana_force_b": ([62892347,8396952,36690018,5861892,73206827,34568403,61175706], [34568403,5861892], [], [34568403,5861892], []),
    "relic_atlas_r_spellbook_a": ([97997309,86585274,89739383,25123082,88616795], [97997309,25123082], [], [], []),
    "relic_atlas_r_spellbook_b": ([97997309,86585274,89739383,25123082,88616795], [86585274], [], [], []),
    "relic_atlas_r_neo_spacian_a": ([55171412,89943723,17955766,35255456,42015635,16241441,89621922], [17955766,55171412], [], [], []),
    "relic_atlas_r_neo_spacian_b": ([55171412,89943723,17955766,35255456,42015635,16241441,89621922], [17955766,89621922,80344569], [], [17955766,89621922,80344569], []),
    "relic_atlas_r_kozmo_a": ([1274455,12408276,20849090,31061682,55885348], [31061682,1274455,12408276], [], [], []),
    "relic_atlas_r_kozmo_b": ([1274455,12408276,20849090,31061682,55885348], [55885348,12408276], [], [], []),
    "relic_atlas_r_lightsworn_a": ([96235275,21502796,95503687,57774843,58996430,7183277,59019082,21785144,30100551,22624373,44178886], [95503687,96235275,21502796], [], [95503687,96235275,21502796], []),
    "relic_atlas_r_lightsworn_b": ([96235275,21502796,95503687,57774843,58996430,7183277,59019082,21785144,30100551,22624373,44178886], [57774843,21502796,22624373], [], [], []),
    "relic_atlas_r_fossil_fusion_a": ([59419719,86520461,23147658,42009836,59531356], [86520461,59531356,96897184], [], [86520461,59531356,96897184], []),
    "relic_atlas_r_fossil_fusion_b": ([59419719,86520461,23147658,42009836,59531356], [86520461,59531356,12015000], [], [], []),
    "relic_atlas_r_megarock_a": ([71544954,82260502,2694423,97017120,25773409], [71544954], [], [71544954], []),
    "relic_atlas_r_megarock_b": ([71544954,82260502,2694423,97017120,25773409], [2694423], [], [], []),
    "relic_atlas_r_volcanic_a": ([69750546,76459806,69537999,32543380,21420702,17415895,66436257,54514594,33112041], [69750546,17415895,54514594,66436257], [], [], []),
    "relic_atlas_r_volcanic_b": ([69750546,76459806,69537999,32543380,21420702,17415895,66436257,54514594,33112041], [69537999,21420702,32543380], [], [], []),
    "relic_atlas_r_fire_king_a": ([23015896,22993208,69000994,66413481,96594609], [69000994,66413481,96594609], [], [], []),
    "relic_atlas_r_fire_king_b": ([23015896,22993208,69000994,66413481,96594609], [23015896], [], [23015896], []),
    "relic_atlas_r_evil_hero_a": ([22160245,94820406,50304345,58554959,95943058,86165817,13650422,45659520,12071500], [22160245,50282757,95943058,13650422,45659520], [], [], []),
    "relic_atlas_r_evil_hero_b": ([22160245,94820406,50304345,58554959,95943058,86165817,13650422,45659520,12071500], [58554959,22160245,86165817], [], [58554959,22160245,86165817], []),
    "relic_atlas_r_koala_beast_a": ([27134689,42129512,78613627,69579761,9817927,7243511,87685879,71759912,1371589], [69579761], [], [], []),
    "relic_atlas_r_koala_beast_b": ([27134689,42129512,78613627,69579761,9817927,7243511,87685879,71759912,1371589], [27134689,78613627,9817927,7243511], [], [27134689,78613627,9817927,7243511], []),
    "relic_atlas_r_venom_serpent_a": ([8062132,72677437,16067089,54306223,73899015,17189677,8400623], [73899015,36278828,9284723], [], [], []),
    "relic_atlas_r_venom_serpent_b": ([8062132,72677437,16067089,54306223,73899015,17189677,8400623], [8062132,72677437], [], [8062132,72677437], []),
    "relic_atlas_r_reptilianne_a": ([16886617,79491903,60634565,42303365,16909657], [79491903,16909657], [], [], []),
    "relic_atlas_r_reptilianne_b": ([16886617,79491903,60634565,42303365,16909657], [60634565,16886617], [], [], []),
    "relic_atlas_r_vampire_a": ([22056710,53839837,26495087,37129797,34250214,70645913,6039967], [53839837,26495087,34250214,70645913], [], [53839837,26495087,34250214,70645913], []),
    "relic_atlas_r_vampire_b": ([22056710,53839837,26495087,37129797,34250214,70645913,6039967], [22056710,53839837,26495087], [], [], []),
    "relic_atlas_r_herald_ritual_a": ([44665365,27383110,17266660,21074344,94689635,79306385,48546368,31447217,79514956], [44665365,48546368], [], [44665365,48546368], []),
    "relic_atlas_r_herald_ritual_b": ([44665365,27383110,17266660,21074344,94689635,79306385,48546368,31447217,79514956], [44665365,48546368,17266660,21074344,94689635], [], [], []),
    "relic_atlas_r_frog_a": ([9910360,84451804,10456559,44883830,12538374,56840658,90809975,9126351,46239604,1357146], [12538374,1357146,84451804], [], [12538374,1357146,84451804], []),
    "relic_atlas_r_frog_b": ([9910360,84451804,10456559,44883830,12538374,56840658,90809975,9126351,46239604,1357146], [9126351,84451804,90809975,9910360], [], [], []),
    "relic_atlas_r_pharaoh_sarcophagus_a": ([25343280,31076103,4081094,78697395,52550973,89959682], [31076103], [], [], []),
    "relic_atlas_r_pharaoh_sarcophagus_b": ([25343280,31076103,4081094,78697395,52550973,89959682], [52550973,89959682], [], [52550973,89959682], []),
    "relic_atlas_r_skull_servant_a": ([36021814,32274490,57473560,40991587,22339232], [36021814,32274490,22339232], [], [], []),
    "relic_atlas_r_skull_servant_b": ([36021814,32274490,57473560,40991587,22339232], [57473560,32274490,22339232], [], [36021814], []),
    "relic_atlas_r_morphtronic_workbench_a": ([10591919,92720564,93542102,2403771,63730624], [93542102,10591919], [], [], []),
    "relic_atlas_r_morphtronic_workbench_b": ([10591919,92720564,93542102,2403771,63730624], [10591919,92720564,93542102], [], [63730624], []),
    "relic_atlas_r_vylon_circuit_a": ([41431329,48370501,75779210], [41431329], [], [], []),
    "relic_atlas_r_vylon_circuit_b": ([41431329,48370501,75779210], [48370501,75779210], [], [48370501,75779210], ["synchro"]),
    "relic_atlas_r_deskbot_workshop_a": ([10117149,94693857,22227683,89544521], [94693857,22227683], [], [], []),
    "relic_atlas_r_deskbot_workshop_b": ([10117149,94693857,22227683,89544521], [89544521,10117149], [], [94693857,22227683], []),
    "relic_atlas_r_spirit_forest_a": ([25862681,20210570,10321588,78082039], [20210570,10321588], [], [], []),
    "relic_atlas_r_spirit_forest_b": ([25862681,20210570,10321588,78082039], [25862681], [], [25862681], ["synchro"]),
    "relic_atlas_r_naturia_sanctuary_a": ([2956282,25866285,11390349], [2956282], [], [], ["synchro"]),
    "relic_atlas_r_naturia_sanctuary_b": ([2956282,25866285,11390349], [25866285], [], [11390349], []),
    "relic_atlas_r_ritual_beast_haven_a": ([14513016,49885567,48063985], [48063985], [], [], []),
    "relic_atlas_r_ritual_beast_haven_b": ([14513016,49885567,48063985], [49885567], [], [14513016,49885567], []),
    "relic_atlas_r_goyo_pursuit_a": ([7391448,60410769,13521194,98637386,83370323,1184620], [7391448,98637386], [], [], ["synchro"]),
    "relic_atlas_r_goyo_pursuit_b": ([7391448,60410769,13521194,98637386,83370323,1184620], [60410769,83370323,1184620], [], [60410769,83370323], []),
    "relic_atlas_r_iron_chain_pursuit_a": ([19974580,53152590,80769747,53274132,26157485,33302407], [19974580,53152590,53274132], [], [], []),
    "relic_atlas_r_iron_chain_pursuit_b": ([19974580,53152590,80769747,53274132,26157485,33302407], [53274132,26157485,53152590,80769747], [], [80769747,53152590,33302407], []),
    "relic_atlas_r_infernity_void_a": ([99177923,56209279,85475641,72896720,13582837,49080532,9059700], [72896720,99177923,56209279,13582837,49080532,9059700], [], [], []),
    "relic_atlas_r_infernity_void_b": ([99177923,56209279,85475641,72896720,13582837,49080532,9059700], [99177923,85475641,49080532], [], [99177923,85475641,49080532], []),
    "relic_atlas_r_earthbound_altar_a": ([46263076,10875327,69931927,15187079,67987302,96907086,45836982,44710391,88671720,18161786,17021204,17243896,69408987], [46263076,10875327,69931927,15187079,45836982], [], [], []),
    "relic_atlas_r_earthbound_altar_b": ([46263076,10875327,69931927,15187079,67987302,96907086,45836982,44710391,88671720,18161786,17021204,17243896,69408987], [46263076,10875327,15187079,69931927], [], [96907086,67987302,44710391], []),
    "relic_atlas_r_archfiend_heiress_a": ([66540884,92039899,28423537,36407615,13708425,49881766], [66540884,36407615], [], [], []),
    "relic_atlas_r_archfiend_heiress_b": ([66540884,92039899,28423537,36407615,13708425,49881766], [66540884,92039899,49881766,36407615], [], [66540884,92039899,49881766,36407615], []),
    "relic_atlas_r_tech_genus_track_a": ([98558751,1315120,293542,36687247,24943456,37300735,64898834,99937842,11234702,48633301], [37300735,1315120,11234702], [], [], []),
    "relic_atlas_r_tech_genus_track_b": ([98558751,1315120,293542,36687247,24943456,37300735,64898834,99937842,11234702,48633301], [24943456,36687247,11234702,293542], [], [24943456,36687247,11234702,293542], []),
    "relic_atlas_r_fortune_lady_cycle_a": ([34471458,71870152,29088922,70252926,57869175,27895597,82971335], [71870152,82971335], [], [], []),
    "relic_atlas_r_fortune_lady_cycle_b": ([34471458,71870152,29088922,70252926,57869175,27895597,82971335], [29088922,57869175], [], [34471458,27895597,71870152], []),
    "relic_atlas_r_inti_quilla_eclipse_a": ([66818682,42280216,78552773,39823987,78275321], [42280216,78552773,78275321], [], [78552773,78275321], []),
    "relic_atlas_r_inti_quilla_eclipse_b": ([66818682,42280216,78552773,39823987,78275321], [66818682,39823987], [], [66818682,39823987], ["synchro"]),
    "relic_atlas_r_dream_mirror_eclipse_a": ([98570539,35187185,49389190,75888208], [49389190,75888208], [], [], []),
    "relic_atlas_r_dream_mirror_eclipse_b": ([98570539,35187185,49389190,75888208], [35187185], [], [98570539,49389190,75888208], []),
    "relic_atlas_r_fortune_fairy_draw_a": ([6311717,5298175,79890560,31461282,67955331], [6311717,79890560], [], [], []),
    "relic_atlas_r_fortune_fairy_draw_b": ([6311717,5298175,79890560,31461282,67955331], [31461282,5298175,79890560], [], [6311717,5298175,79890560], []),
    "relic_atlas_r_endymion_citadel_a": ([39910367,75014062,40732515,73853830], [75014062], [39910367], [], []),
    "relic_atlas_r_endymion_citadel_b": ([39910367,75014062,40732515,73853830], [73853830], [], [75014062], []),
    "relic_atlas_r_fleur_cavalier_a": ([45037489,19642774,66362965], [19642774], [], [], []),
    "relic_atlas_r_fleur_cavalier_b": ([45037489,19642774,66362965], [45037489], [], [45037489,19642774,66362965], ["synchro"]),
    "relic_atlas_r_gaia_champion_a": ([66889139,28279543,6368038], [28279543,6368038], [], [], []),
    "relic_atlas_r_gaia_champion_b": ([66889139,28279543,6368038], [66889139], [], [28279543,6368038,24094653], []),
    "relic_atlas_r_noble_arms_gallop_a": ([7452945,10736540,92125819,83519853], [10736540,92125819], [], [], []),
    "relic_atlas_r_noble_arms_gallop_b": ([7452945,10736540,92125819,83519853], [83519853,92125819], [], [83519853,92125819], []),
    "relic_atlas_r_meklord_emperor_a": ([67328336,39648965,4545683,68140974,75733063,2137678,38522377,31930787,63468625], [68140974,31930787,4545683,38522377,63468625], [], [], []),
    "relic_atlas_r_meklord_emperor_b": ([67328336,39648965,4545683,68140974,75733063,2137678,38522377,31930787,63468625], [38522377,63468625,68140974,31930787,4545683], [], [39648965,75733063,2137678], []),
    "relic_atlas_r_crystron_interception_a": ([76359406,20050865,29838323], [29838323], [], [], []),
    "relic_atlas_r_crystron_interception_b": ([76359406,20050865,29838323], [20050865], [], [29838323,20050865], []),
    "relic_atlas_r_machina_assembly_a": ([5556499,42940404,78349103,87074380,86852702,50863093,23469398,23782705], [5556499,87074380], [], [], []),
    "relic_atlas_r_machina_assembly_b": ([5556499,42940404,78349103,87074380,86852702,50863093,23469398,23782705], [42940404,78349103,86852702,50863093,23469398], [], [23782705,86852702], []),
    "relic_atlas_r_malefic_paradox_a": ([36521459,27564031,8310162,74509280,9433350], [36521459,9433350,8310162], [], [], []),
    "relic_atlas_r_malefic_paradox_b": ([36521459,27564031,8310162,74509280,9433350], [36521459,9433350,8310162], [], [74509280,27564031], []),
    "relic_atlas_r_timelord_machine_a": ([27107590,74530899,7733560,34137269,9409625], [27107590,9409625,7733560,34137269], [], [], []),
    "relic_atlas_r_timelord_machine_b": ([27107590,74530899,7733560,34137269,9409625], [74530899,7733560,34137269], [], [27107590,9409625], []),
    "relic_atlas_r_timeater_stolen__e6a758_a": ([44913552,2460565,1184620], [44913552], [], [], []),
    "relic_atlas_r_timeater_stolen__e6a758_b": ([44913552,2460565,1184620], [44913552], [], [44913552,2460565,1184620], []),
    "relic_atlas_r_nordic_aesir_a": ([93483212,40844552,61777313,14464864,30604579,41788781,15394083,14677495,90207654,27024795], [93483212,30604579], [], [], ["synchro"]),
    "relic_atlas_r_nordic_aesir_b": ([93483212,40844552,61777313,14464864,30604579,41788781,15394083,14677495,90207654,27024795], [40844552,61777313,41788781], [], [14464864,15394083,14677495], []),
    "relic_atlas_r_sky_fire_reactor_a": ([16898077,89493368,52286175,15175429], [89493368,52286175,15175429,16898077], [], [], []),
    "relic_atlas_r_sky_fire_reactor_b": ([16898077,89493368,52286175,15175429], [16898077], [], [89493368,52286175,15175429], []),
    "relic_atlas_r_geargia_workshop_a": ([28912357,923596,47030842,73428497], [923596,73428497], [], [], []),
    "relic_atlas_r_geargia_workshop_b": ([28912357,923596,47030842,73428497], [28912357], [], [923596,47030842,73428497], ["xyz"]),
    "relic_atlas_r_spider_web_a": ([17021204,17243896,69408987], [17243896,69408987], [], [], []),
    "relic_atlas_r_spider_web_b": ([17021204,17243896,69408987], [17021204], [], [17243896,69408987], []),
    "relic_atlas_r_jester_troupe_a": ([72992744,8487449,3136426,85742772,44436472,45452224], [8487449,72992744], [], [], []),
    "relic_atlas_r_jester_troupe_b": ([72992744,8487449,3136426,85742772,44436472,45452224], [8487449], [], [72992744,85742772,3136426], []),
    "relic_atlas_r_psychic_research_a": ([70780151,59575539,21454943,67723438,58453942,45379225,11232355,32180819,3233859,30227494,7582066], [59575539,21454943,58453942], [], [], []),
    "relic_atlas_r_psychic_research_b": ([70780151,59575539,21454943,67723438,58453942,45379225,11232355,32180819,3233859,30227494,7582066], [59575539,21454943,3233859,30227494], [], [32180819,3891471], []),
    "relic_atlas_r_shark_reef_a": ([5014629,51254277,20838380,56223084,65676461,50449881,7500772,70101178,49930315,7150545,48739166,43138260,17643265,70655556,31320433,23672629], [65676461,50449881,48739166,23672629], [], [65676461,50449881,48739166,23672629], ["xyz"]),
    "relic_atlas_r_shark_reef_b": ([5014629,51254277,20838380,56223084,65676461,50449881,7500772,70101178,49930315,7150545,48739166,43138260,17643265,70655556,31320433,23672629], [56223084,7500772,70101178,7150545,17643265,70655556,43138260], [], [], []),
    "relic_atlas_r_ice_wings_a": ([86848580,70089580,43694481,94380860], [70089580,43694481], [], [], []),
    "relic_atlas_r_ice_wings_b": ([86848580,70089580,43694481,94380860], [86848580,94380860], [], [86848580,94380860,70089580,43694481], ["xyz"]),
    "relic_atlas_r_glacial_beast_a": ([43175027,6568731,79169622,24435369], [79169622,43175027], [], [79169622,43175027], []),
    "relic_atlas_r_glacial_beast_b": ([43175027,6568731,79169622,24435369], [6568731], [], [], ["synchro"]),
    "relic_atlas_r_geargia_a": ([66506689,18063928,47030842,923596,73428497,1045143,71786742], [71786742,1045143,47030842], [], [], []),
    "relic_atlas_r_geargia_b": ([66506689,18063928,47030842,923596,73428497,1045143,71786742], [18063928,923596,73428497], [], [71786742,1045143], []),
    "relic_atlas_r_dinomist_a": ([368382,1580833,5067884], [368382,1580833,5067884], [], [368382,1580833,5067884], ["pendulum"]),
    "relic_atlas_r_dinomist_b": ([368382,1580833,5067884], [5067884,368382], [], [], ["pendulum"]),
    "relic_atlas_r_little_fairy_a": ([51960178,45939611,82085619,95956346], [45939611], [], [], []),
    "relic_atlas_r_little_fairy_b": ([51960178,45939611,82085619,95956346], [82085619,95956346], [], [82085619,95956346], []),
    "relic_atlas_r_madolche_a": ([11868731,14001430,12980373,96150936,52404456,34680482,26016357,48439321], [11868731,12980373], [], [], []),
    "relic_atlas_r_madolche_b": ([11868731,14001430,12980373,96150936,52404456,34680482,26016357,48439321], [14001430,48439321], [], [], []),
    "relic_atlas_r_cipher_a": ([18963306,81974607,21999001,58383100,39030163], [81974607,21999001], [], [81974607,21999001,18963306,58383100,39030163], []),
    "relic_atlas_r_cipher_b": ([18963306,81974607,21999001,58383100,39030163], [18963306,39030163], [], [], ["xyz"]),
    "relic_atlas_r_chronomaly_a": ([93730230,15941690,51435705,72837335,9161357,39139935,88552992,87430304], [15941690,87430304], [], [], []),
    "relic_atlas_r_chronomaly_b": ([93730230,15941690,51435705,72837335,9161357,39139935,88552992,87430304], [51435705,72837335,88552992], [], [51435705,72837335,88552992,93730230,15941690,9161357,39139935,87430304], []),
    "relic_atlas_r_megalith_a": ([25726386,63233638,99628747], [25726386,63233638,99628747], [], [25726386,63233638,99628747], []),
    "relic_atlas_r_megalith_b": ([25726386,63233638,99628747], [99628747], [], [], []),
    "relic_atlas_r_gimmick_puppet_a": ([75433814,56427559,39806198,88120966,29216967,34620088,92821268,97520532,8226374,20032555,43598843], [39806198,8226374,34620088], [], [39806198,8226374,34620088], []),
    "relic_atlas_r_gimmick_puppet_b": ([75433814,56427559,39806198,88120966,29216967,34620088,92821268,97520532,8226374,20032555,43598843], [88120966,20032555], [], [], []),
    "relic_atlas_r_dyson_sphere_a": ([1992816,33911264,1586457,35322812,71071546,9831539], [33911264,1586457], [], [], []),
    "relic_atlas_r_dyson_sphere_b": ([1992816,33911264,1586457,35322812,71071546,9831539], [9831539], [1992816,33911264,35322812], [1992816,33911264,1586457,35322812,71071546], []),
    "relic_atlas_r_super_quant_a": ([57031794,59975920,58753372,10424147,12369277], [59975920,12369277,58753372], [], [], []),
    "relic_atlas_r_super_quant_b": ([57031794,59975920,58753372,10424147,12369277], [10424147], [59975920,12369277,57031794], [57031794,59975920,58753372,12369277], []),
    "relic_atlas_r_railway_a": ([56910167,79850798,51126152,34475451,7080743,18063928,28912357,26096328,52481437,3814632,88875132,13647631], [52481437,13647631,34475451], [], [], []),
    "relic_atlas_r_railway_b": ([56910167,79850798,51126152,34475451,7080743,18063928,28912357,26096328,52481437,3814632,88875132,13647631], [7080743,18063928,51126152,88875132], [], [34475451,7080743], []),
    "relic_atlas_r_fire_ice_hands_a": ([63746411,68535320,95929069], [68535320,95929069], [], [], []),
    "relic_atlas_r_fire_ice_hands_b": ([63746411,68535320,95929069], [63746411], [], [63746411,68535320,95929069], ["xyz"]),
    "relic_atlas_r_rock_bombardment_a": ([72580321,14289852,13039848,31812496], [13039848,31812496], [], [13039848,31812496], []),
    "relic_atlas_r_rock_bombardment_b": ([72580321,14289852,13039848,31812496], [72580321], [], [], []),
    "relic_atlas_r_adamancipator_a": ([9464441,10286023,11302671], [9464441], [], [], ["synchro"]),
    "relic_atlas_r_adamancipator_b": ([9464441,10286023,11302671], [11302671], [], [11302671,9464441,10286023], []),
    "relic_atlas_r_battlin_boxer_a": ([23232295,68144350,5361647,59627393,13313278,79867938,32750341,4549095], [23232295,59627393,13313278], [], [], []),
    "relic_atlas_r_battlin_boxer_b": ([23232295,68144350,5361647,59627393,13313278,79867938,32750341,4549095], [32750341,68144350,13313278], [], [32750341,68144350,13313278], []),
    "relic_atlas_r_tachyon_dragon_a": ([88177324,32872833,6930746], [6930746], [], [], []),
    "relic_atlas_r_tachyon_dragon_b": ([88177324,32872833,6930746], [88177324], [], [88177324,32872833,6930746], ["xyz"]),
    "relic_atlas_r_mythic_dragluon_a": ([2978414,92841002,50457953,89631139], [92841002], [50457953], [], []),
    "relic_atlas_r_mythic_dragluon_b": ([2978414,92841002,50457953,89631139], [2978414], [], [2978414], ["xyz"]),
    "relic_atlas_r_star_seraph_a": ([49678559,8875971,44273680,70668285,35848254], [8875971,44273680], [], [8875971,44273680], []),
    "relic_atlas_r_star_seraph_b": ([49678559,8875971,44273680,70668285,35848254], [49678559], [], [], ["xyz"]),
    "relic_atlas_r_tellarknight_a": ([1050186,2273734,38667773,56638325], [2273734,38667773], [], [], []),
    "relic_atlas_r_tellarknight_b": ([1050186,2273734,38667773,56638325], [56638325], [], [], ["xyz"]),
    "relic_atlas_r_umbral_horror_a": ([76067258,33551032,7152333,18161786,2061963], [76067258], [], [76067258,33551032,7152333,2061963], ["xyz"]),
    "relic_atlas_r_umbral_horror_b": ([76067258,33551032,7152333,18161786,2061963], [33551032,7152333], [], [], []),
    "relic_atlas_r_malicevorous_a": ([55727845,77205367,35307484,61791132,98780137,71384012], [35307484,61791132,98780137], [], [], []),
    "relic_atlas_r_malicevorous_b": ([55727845,77205367,35307484,61791132,98780137,71384012], [55727845,77205367], [], [], ["xyz"]),
    "relic_atlas_r_lair_darkness_a": ([59160188,85555787,86377375], [86377375], [], [], []),
    "relic_atlas_r_lair_darkness_b": ([59160188,85555787,86377375], [85555787], [], [], []),
    "relic_atlas_r_zereort_ambush_a": ([13183454,41039846,47319141,30914564,10202894], [30914564], [], [30914564], []),
    "relic_atlas_r_zereort_ambush_b": ([13183454,41039846,47319141,30914564,10202894], [47319141,10202894,13183454], [], [], []),
    "relic_atlas_r_ice_barrier_a": ([52687916,23950192,20700531,18482591], [23950192,18482591], [], [], []),
    "relic_atlas_r_ice_barrier_b": ([52687916,23950192,20700531,18482591], [20700531,18482591], [], [20700531,18482591], []),
    "relic_atlas_r_heraldic_beast_a": ([2407234,82293134,60316373,61314842,47387961,82315772,84220251], [61314842,84220251], [], [], []),
    "relic_atlas_r_heraldic_beast_b": ([2407234,82293134,60316373,61314842,47387961,82315772,84220251], [82293134,82315772,60316373], [], [], []),
    "relic_atlas_r_time_thief_a": ([55285840,19891131,56308388,82496097], [56308388,82496097], [], [], []),
    "relic_atlas_r_time_thief_b": ([55285840,19891131,56308388,82496097], [55285840], [], [55285840,19891131,56308388,82496097], ["xyz"]),
    "relic_atlas_r_heroic_a": ([60645181,34143852,50491121,53466826,65848811,1833916], [60645181], [], [60645181], ["xyz"]),
    "relic_atlas_r_heroic_b": ([60645181,34143852,50491121,53466826,65848811,1833916], [65848811,1833916,53466826], [], [], []),
    "relic_atlas_r_bounzer_a": ([92661479,44790889,70194827,17189532], [70194827,44790889], [], [70194827,44790889], []),
    "relic_atlas_r_bounzer_b": ([92661479,44790889,70194827,17189532], [17189532,70194827], [], [], []),
    "relic_atlas_r_butterspy_a": ([75797046,54582424,79972330,43573231,28150174], [54582424], [], [], []),
    "relic_atlas_r_butterspy_b": ([75797046,54582424,79972330,43573231,28150174], [43573231,79972330], [], [43573231,79972330,75797046,54582424,28150174], []),
    "relic_atlas_r_galaxy_queen_a": ([48928529,80208158,16796157,79185500,15574615], [80208158,15574615], [], [], []),
    "relic_atlas_r_galaxy_queen_b": ([48928529,80208158,16796157,79185500,15574615], [16796157,79185500], [], [16796157,79185500], []),
    "relic_atlas_r_beast_cattery_a": ([54191698,14878871,97317530,25716180,96501677,84224627,68353324,88686573], [25716180,96501677,88686573,68353324], [], [], []),
    "relic_atlas_r_beast_cattery_b": ([54191698,14878871,97317530,25716180,96501677,84224627,68353324,88686573], [97317530], [], [], []),
    "relic_atlas_r_baby_raccoon_a": ([39972129,92729410,28118128,97317530,72537897], [28118128], [], [], []),
    "relic_atlas_r_baby_raccoon_b": ([39972129,92729410,28118128,97317530,72537897], [72537897], [92729410,28118128,39972129], [39972129,92729410,28118128,97317530], []),
    "relic_atlas_r_subterror_a": ([16428514,5697558,74762582,74640994], [5697558], [], [], []),
    "relic_atlas_r_subterror_b": ([16428514,5697558,74762582,74640994], [16428514], [], [16428514], []),
    "relic_atlas_r_heart_earth_a": ([23998625,97403510,47017574,44682448,18698739,14604710,63633694,1586457,48770333], [44682448,63633694,1586457], [], [], []),
    "relic_atlas_r_heart_earth_b": ([23998625,97403510,47017574,44682448,18698739,14604710,63633694,1586457,48770333], [23998625,97403510,47017574], [], [23998625,97403510,47017574], ["xyz"]),
    "relic_atlas_r_performapal_big_top_a": ([40318957,47075569,15452043,26270847,18027138,72378329,53025096,16178681], [40318957,15452043,26270847], [], [], []),
    "relic_atlas_r_performapal_big_top_b": ([40318957,47075569,15452043,26270847,18027138,72378329,53025096,16178681], [47075569,15452043,26270847,16178681], [], [47075569,15452043,26270847,16178681], ["pendulum"]),
    "relic_atlas_r_gravity_ritual_a": ([14105623,23851033,16494704], [16494704], [], [], []),
    "relic_atlas_r_gravity_ritual_b": ([14105623,23851033,16494704], [23851033], [], [23851033], []),
    "relic_atlas_r_predaplant_venom_a": ([25586143,96622984,89181134,41209827,22011689,52792430,79864860,26308721,69105797,53819028], [25586143,41209827,79864860], [], [], []),
    "relic_atlas_r_predaplant_venom_b": ([25586143,96622984,89181134,41209827,22011689,52792430,79864860,26308721,69105797,53819028], [96622984,22011689,52792430,26308721,89181134,53819028,69105797], [], [96622984,89181134,69105797,53819028], []),
    "relic_atlas_r_phantom_knights_requiem_a": ([62709239,90432163,36426778,16195942,1621413,3298689,36704180,99315585,12219047,36247316,63821877,25542642], [62709239,1621413], [], [], ["xyz"]),
    "relic_atlas_r_phantom_knights_requiem_b": ([62709239,90432163,36426778,16195942,1621413,3298689,36704180,99315585,12219047,36247316,63821877,25542642], [36247316,25542642,90432163,36426778,63821877,3298689], [], [90432163,36426778,63821877,36704180,36247316], []),
    "relic_atlas_r_speedroid_turbo_a": ([42110604,16725505,53054833,82044279,50954680,70939418,59640711,17328157,5772618,27660735,8284390,81275020], [42110604,82044279,50954680,5772618], [], [42110604,82044279,50954680,5772618], ["synchro"]),
    "relic_atlas_r_speedroid_turbo_b": ([42110604,16725505,53054833,82044279,50954680,70939418,59640711,17328157,5772618,27660735,8284390,81275020], [16725505,53054833,70939418,59640711,17328157,27660735], [], [], []),
    "relic_atlas_r_melodious_recital_a": ([57594700,3395226,76990617,84988419,62895219,5908650,42029847,79514956], [57594700,84988419], [], [], []),
    "relic_atlas_r_melodious_recital_b": ([57594700,3395226,76990617,84988419,62895219,5908650,42029847,79514956], [76990617,62895219,42029847], [3395226,5908650], [76990617,62895219,42029847], []),
    "relic_atlas_r_lunalight_moon_a": ([51777272,11317977,11439455,47705572,83190280,84812868,48427163,88753594,14152693,50546208,87931906,94919024], [51777272,88753594,84812868,11439455,14152693], [], [], []),
    "relic_atlas_r_lunalight_moon_b": ([51777272,11317977,11439455,47705572,83190280,84812868,48427163,88753594,14152693,50546208,87931906,94919024], [51777272,88753594,11439455,47705572], [], [], []),
    "relic_atlas_r_lyrilusc_flight_a": ([48608796,34550857,60954556,76815942,97949165,18210764], [48608796,76815942], [], [], []),
    "relic_atlas_r_lyrilusc_flight_b": ([48608796,34550857,60954556,76815942,97949165,18210764], [34550857,60954556,97949165], [], [34550857,60954556,97949165], []),
    "relic_atlas_r_sylvan_seed_a": ([33909817,20579538,10753491,82016179,70222318,99641328,36046926], [33909817], [], [], ["xyz"]),
    "relic_atlas_r_sylvan_seed_b": ([33909817,20579538,10753491,82016179,70222318,99641328,36046926], [20579538,10753491,99641328,36046926], [], [20579538,10753491,99641328,36046926], []),
    "relic_atlas_r_windwitch_chimes_a": ([14577226,43722862,71007216,25793414,70117860], [43722862,71007216,70117860], [], [], []),
    "relic_atlas_r_windwitch_chimes_b": ([14577226,43722862,71007216,25793414,70117860], [25793414,14577226], [], [25793414,14577226], []),
    "relic_atlas_r_mist_wurm_winds_a": ([27315304,64034255,81275020,2460565], [27315304], [], [], ["synchro"]),
    "relic_atlas_r_mist_wurm_winds_b": ([27315304,64034255,81275020,2460565], [64034255,81275020,2460565], [], [64034255,81275020,2460565], []),
    "relic_atlas_r_superheavy_samurai_wall_a": ([3117804,27978707,41628550,494922,64373401,90361010,78391364,75988594,87535691,89091772,14624296,3064425], [3117804,494922,75988594], [], [3117804,494922,75988594], []),
    "relic_atlas_r_superheavy_samurai_wall_b": ([3117804,27978707,41628550,494922,64373401,90361010,78391364,75988594,87535691,89091772,14624296,3064425], [3117804,41628550,494922,75988594,89091772], [], [], []),
    "relic_atlas_r_yosenju_troupe_a": ([93368494,65247798,92246806,28630501,65025250,91420254,69838592], [65247798,92246806,28630501], [], [], []),
    "relic_atlas_r_yosenju_troupe_b": ([93368494,65247798,92246806,28630501,65025250,91420254,69838592], [93368494], [], [93368494], ["pendulum"]),
    "relic_atlas_r_abyss_actor_stage_a": ([24907044,44179224,13662809,2368215,51391183,25629622,87390798], [24907044,44179224,51391183,25629622], [], [], ["pendulum"]),
    "relic_atlas_r_abyss_actor_stage_b": ([24907044,44179224,13662809,2368215,51391183,25629622,87390798], [24907044,51391183,25629622], [], [24907044,51391183,25629622], ["pendulum"]),
    "relic_atlas_r_dd_contract_kings_a": ([74583607,12822541,45206713,987311,48210156,39153655,3758046,11609969,19808608,46372010], [74583607,12822541,48210156,11609969], [], [], []),
    "relic_atlas_r_dd_contract_kings_b": ([74583607,12822541,45206713,987311,48210156,39153655,3758046,11609969,19808608,46372010], [987311,3758046], [], [987311,3758046], []),
    "relic_atlas_r_frightfur_patchwork_a": ([85545073,65331686,30068120,3841833,10383554,34688023,66457138,6077601,40636712,61173621,39246582], [85545073,10383554,40636712], [], [85545073,10383554,40636712], []),
    "relic_atlas_r_frightfur_patchwork_b": ([85545073,65331686,30068120,3841833,10383554,34688023,66457138,6077601,40636712,61173621,39246582], [65331686,30068120,3841833,34688023,66457138,61173621,39246582], [], [], []),
    "relic_atlas_r_raidraptor_wing_a": ([73347079,53251824,5929801,31314549,45533023,86221741,23603403,97219708,58988903,36429703,10194329,6552938,60950180], [53251824,45533023,86221741,23603403], [], [], []),
    "relic_atlas_r_raidraptor_wing_b": ([73347079,53251824,5929801,31314549,45533023,86221741,23603403,97219708,58988903,36429703,10194329,6552938,60950180], [73347079,45533023,86221741,23603403,36429703], [], [], []),
    "relic_atlas_r_performage_trapeze_a": ([17016362,68819554,31292357,4807253,71578874,7563579,67696066], [17016362,71578874,31292357], [], [17016362,71578874,31292357], []),
    "relic_atlas_r_performage_trapeze_b": ([17016362,68819554,31292357,4807253,71578874,7563579,67696066], [67696066,4807253,31292357], [], [], []),
    "relic_atlas_r_feral_imps_chameleon_a": ([94656263,11398059,53573406,49003308], [11398059], [], [], ["xyz"]),
    "relic_atlas_r_feral_imps_chameleon_b": ([94656263,11398059,53573406,49003308], [94656263,53573406,49003308], [], [94656263,53573406,49003308,11398059], []),
    "relic_atlas_r_gem_knight_lapidary_a": ([19355597,1264319,99645428,81846636,91731841,7394770,47611119,34086406,71594310,90019393], [47611119,81846636,1264319,7394770,34086406], [], [], []),
    "relic_atlas_r_gem_knight_lapidary_b": ([19355597,1264319,99645428,81846636,91731841,7394770,47611119,34086406,71594310,90019393], [19355597,47611119,71594310], [], [19355597,47611119,71594310], []),
    "relic_atlas_r_x_saber_battalion_a": ([63612442,5998840,90508760,87292536,61948106,78422252,52352005,51808422,31383545], [63612442,52352005], [], [63612442,52352005], ["synchro"]),
    "relic_atlas_r_x_saber_battalion_b": ([63612442,5998840,90508760,87292536,61948106,78422252,52352005,51808422,31383545], [90508760,87292536,78422252,51808422], [], [], []),
    "relic_atlas_r_constellar_const_ea20d1_a": ([73964868,70908596,78364470,41269771,9272381,26329679,2091298,47579719], [73964868,9272381,26329679,2091298,47579719], [], [], ["xyz"]),
    "relic_atlas_r_constellar_const_ea20d1_b": ([73964868,70908596,78364470,41269771,9272381,26329679,2091298,47579719], [70908596,2091298,9272381], [], [70908596,2091298,9272381,73964868,78364470,41269771,26329679,47579719], []),
    "relic_atlas_r_flower_cardian_hanafuda_a": ([42291297,81752019,89818984,78785392,87460579,57261568,30786387,74997493,33541430,30382214], [81752019,89818984,57261568,30382214], [], [], []),
    "relic_atlas_r_flower_cardian_hanafuda_b": ([42291297,81752019,89818984,78785392,87460579,57261568,30786387,74997493,33541430,30382214], [42291297,87460579,33541430], [], [42291297,87460579,33541430], ["synchro"]),
    "relic_atlas_r_twilight_ninja_clan_a": ([76930964,14541657,40945356,6830480,79441381,41006930], [76930964,40945356], [], [], []),
    "relic_atlas_r_twilight_ninja_clan_b": ([76930964,14541657,40945356,6830480,79441381,41006930], [14541657,6830480,79441381], [], [14541657,6830480,79441381,41006930], []),
    "relic_atlas_r_battlewasp_archer_a": ([80949182,28388927,54772065,65899613,27565379,26443791,90161770,53950487,52838896], [80949182,26443791,53950487], [], [], ["synchro"]),
    "relic_atlas_r_battlewasp_archer_b": ([80949182,28388927,54772065,65899613,27565379,26443791,90161770,53950487,52838896], [28388927,54772065,65899613,90161770], [], [], []),
    "relic_atlas_r_inzektor_gear_a": ([68184115,69207766,21790410,2461031,94573223], [69207766], [], [], []),
    "relic_atlas_r_inzektor_gear_b": ([68184115,69207766,21790410,2461031,94573223], [68184115,21790410,2461031,94573223], [], [68184115,21790410,2461031,94573223], []),
    "relic_atlas_r_prediction_princ_88075c_a": ([94997874,30392583,32231618,31118030,67503139,68625727,5010422,91501248,62587693], [94997874], [], [], []),
    "relic_atlas_r_prediction_princ_88075c_b": ([94997874,30392583,32231618,31118030,67503139,68625727,5010422,91501248,62587693], [32231618,31118030,67503139,68625727,5010422,91501248,62587693], [], [32231618,31118030,67503139,68625727,5010422,91501248,62587693], []),
    "relic_atlas_r_supreme_king_dominion_a": ([13331639,76794549,69610326,96227613,43387895,16178681,22211622], [76794549,69610326], [], [], ["pendulum"]),
    "relic_atlas_r_supreme_king_dominion_b": ([13331639,76794549,69610326,96227613,43387895,16178681,22211622], [13331639,43387895], [], [13331639,43387895], []),
    "relic_atlas_r_conqueror_star_legion_a": ([96220350,7443908,33837653,60822251,32615065,59934749], [7443908,33837653,60822251], [], [7443908,33837653,60822251], []),
    "relic_atlas_r_conqueror_star_legion_b": ([96220350,7443908,33837653,60822251,32615065,59934749], [96220350,32615065,59934749], [], [96220350,32615065,59934749], []),
    "relic_atlas_r_battleguard_brotherhood_a": ([39389320,40453765,20394040,55416843,42233477,78621186,90876561,403847,29669359,77334267], [39389320,40453765,20394040,90876561], [], [39389320,40453765,20394040,90876561], []),
    "relic_atlas_r_battleguard_brotherhood_b": ([39389320,40453765,20394040,55416843,42233477,78621186,90876561,403847,29669359,77334267], [42233477,78621186,55416843,29669359,77334267], [], [], []),
    "relic_atlas_r_cyberse_network_a": ([1861629,63528891,16188701,2347477,34767865,24731391,645087,10705656,5043010,52698008,18789533,89238128,36033786,39732186,99111753,42461852,84121193,8662794,65100616,98978921,36211150,62706865], [1861629,5043010,52698008,89238128,98978921,99111753], [], [63528891,16188701,645087,10705656,2347477,36033786,39732186,36211150,62706865], ["link"]),
    "relic_atlas_r_cyberse_network_b": ([1861629,63528891,16188701,2347477,34767865,24731391,645087,10705656,5043010,52698008,18789533,89238128,36033786,39732186,99111753,42461852,84121193,8662794,65100616,98978921,36211150,62706865], [18789533,645087,10705656,63528891,36033786,36211150,62706865], [], [], []),
    "relic_atlas_r_at_ignister_a": ([97383507,15808381,16020923,59054773,24842059], [15808381,16020923], [], [15808381,16020923,97383507], []),
    "relic_atlas_r_at_ignister_b": ([97383507,15808381,16020923,59054773,24842059], [59054773], [], [15808381,16020923], []),
    "relic_atlas_r_salamangreat_a": ([14812471,94620082,1295111,41463181,87871125,87327776,52277807,49094491,56003780,69000994,18621798,89662401,22993208], [14812471,41463181,87871125], [], [94620082,52277807,56003780,89662401], ["link"]),
    "relic_atlas_r_salamangreat_b": ([14812471,94620082,1295111,41463181,87871125,87327776,52277807,49094491,56003780,69000994,18621798,89662401,22993208], [87327776], [], [], ["xyz"]),
    "relic_atlas_r_gouki_a": ([78437364,59644128,24073068,97688360,62376646,60461077,71555408,7540107,98642179,86188410,85008676], [24073068,60461077,71555408,7540107], [], [24073068,60461077,71555408,7540107], []),
    "relic_atlas_r_gouki_b": ([78437364,59644128,24073068,97688360,62376646,60461077,71555408,7540107,98642179,86188410,85008676], [24073068,97688360,85008676,7540107], [], [], []),
    "relic_atlas_r_trickstar_a": ([32448765,98700941,61283655,35199656,14365823,86825114,22219822,21076084], [35199656,32448765,14365823], [], [], []),
    "relic_atlas_r_trickstar_b": ([32448765,98700941,61283655,35199656,14365823,86825114,22219822,21076084], [98700941,86825114,22219822], [], [98700941,86825114,22219822], []),
    "relic_atlas_r_marincess_a": ([79130389,91953000,36492575], [79130389], [], [], ["link"]),
    "relic_atlas_r_marincess_b": ([79130389,91953000,36492575], [36492575,91953000], [], [36492575,91953000], []),
    "relic_atlas_r_rokket_borrel_a": ([12023931,80250185,26655293,53266486,31833038,27548199,68464358,73539069,5969957,32476603], [80250185,26655293,53266486,32476603,68464358], [], [5969957,68464358,80250185], []),
    "relic_atlas_r_rokket_borrel_b": ([12023931,80250185,26655293,53266486,31833038,27548199,68464358,73539069,5969957,32476603], [27548199], [], [27548199], ["synchro"]),
    "relic_atlas_r_dragunity_a": ([59755122,28183605,21249921], [21249921], [], [21249921], ["synchro"]),
    "relic_atlas_r_dragunity_b": ([59755122,28183605,21249921], [59755122], [], [], []),
    "relic_atlas_r_sunavalon_a": ([27520594,93896655,91557476,92770064,62706865], [27520594], [], [], []),
    "relic_atlas_r_sunavalon_b": ([27520594,93896655,91557476,92770064,62706865], [91557476], [], [91557476], ["link"]),
    "relic_atlas_r_altergeist_a": ([25533642,53143898,27541563,1508649,42790071,89538537], [27541563], [], [], []),
    "relic_atlas_r_altergeist_b": ([25533642,53143898,27541563,1508649,42790071,89538537], [25533642,42790071,89538537], [], [53143898,42790071,89538537], []),
    "relic_atlas_r_traptrix_a": ([91812341,73639099,45803070,29616929], [29616929], [], [], []),
    "relic_atlas_r_traptrix_b": ([91812341,73639099,45803070,29616929], [45803070,91812341], [], [45803070,91812341], []),
    "relic_atlas_r_tindangle_a": ([75119040,94365540,31759689,68860936,67744384,94142993,11375683], [94142993,68860936,11375683], [], [], []),
    "relic_atlas_r_tindangle_b": ([75119040,94365540,31759689,68860936,67744384,94142993,11375683], [67744384,31759689,68860936], [], [67744384,31759689,68860936], []),
    "relic_atlas_r_appliancer_a": ([77102944,78447174,41830887,3875465,3507053,78225596], [78447174,41830887], [], [], []),
    "relic_atlas_r_appliancer_b": ([77102944,78447174,41830887,3875465,3507053,78225596], [77102944,3507053], [], [77102944,3507053], ["link"]),
    "relic_atlas_r_karakuri_a": ([23874409,3846170,70271583,66625883], [3846170,70271583,66625883], [], [], []),
    "relic_atlas_r_karakuri_b": ([23874409,3846170,70271583,66625883], [23874409], [], [23874409], ["synchro"]),
    "relic_atlas_r_mecha_phantom_a": ([44097050,72291078,44026393,31533704,98864751], [31533704,44026393], [], [31533704,44026393], []),
    "relic_atlas_r_mecha_phantom_b": ([44097050,72291078,44026393,31533704,98864751], [72291078], [], [44026393,31533704], []),
    "relic_atlas_r_sky_striker_a": ([63288573,26077387,63166095,52340444], [52340444], [], [], []),
    "relic_atlas_r_sky_striker_b": ([63288573,26077387,63166095,52340444], [63288573], [], [63288573], ["link"]),
    "relic_atlas_r_g_golem_a": ([24151924,25273572,98875863,61668670,97053215], [25273572,98875863], [], [25273572,98875863], []),
    "relic_atlas_r_g_golem_b": ([24151924,25273572,98875863,61668670,97053215], [61668670], [], [25273572,98875863], ["link"]),
    "relic_atlas_r_mekk_knight_a": ([20537097,28692962,72006609,92204263,84754430], [20537097,92204263], [], [], []),
    "relic_atlas_r_mekk_knight_b": ([20537097,28692962,72006609,92204263,84754430], [28692962], [], [20537097,92204263,84754430], []),
    "relic_atlas_r_hydradrive_a": ([13203964,53309998,21830679,80794697,59859086], [53309998,80794697,21830679], [], [], []),
    "relic_atlas_r_hydradrive_b": ([13203964,53309998,21830679,80794697,59859086], [13203964,59859086], [], [13203964,59859086], ["link"]),
    "relic_atlas_r_crusadia_a": ([45002991,81524756,91646304,54525057], [91646304,54525057,81524756], [], [], []),
    "relic_atlas_r_crusadia_b": ([45002991,81524756,91646304,54525057], [45002991], [], [45002991], ["link"]),
    "relic_atlas_r_kaiju_a": ([55063751,29726552,93332803,99330325,53309998], [99330325], [], [], []),
    "relic_atlas_r_kaiju_b": ([55063751,29726552,93332803,99330325,53309998], [55063751,29726552,93332803], [], [55063751,29726552,93332803], []),
    "relic_atlas_r_codebreaker_a": ([84121193,8662794,48736598,99674361,77058170,59934749,65848811], [8662794], [], [], []),
    "relic_atlas_r_codebreaker_b": ([84121193,8662794,48736598,99674361,77058170,59934749,65848811], [84121193], [], [84121193], ["link"]),
    "relic_atlas_r_forest_baboons_a": ([46668237,65303664,97000273,61166988,3987233], [46668237,65303664], [], [46668237,65303664], []),
    "relic_atlas_r_forest_baboons_b": ([46668237,65303664,97000273,61166988,3987233], [97000273], [], [], []),
    "relic_atlas_r_scrap_a": ([76774528,19139516,56746202,97000273,46668237], [56746202,97000273], [], [56746202,97000273], []),
    "relic_atlas_r_scrap_b": ([76774528,19139516,56746202,97000273,46668237], [76774528], [], [19139516,56746202,97000273], ["synchro"]),
    "relic_atlas_r_steelswarm_a": ([94092230,85505315,54338958,90727556,62729173,58494728,53116300,26722601,22009013], [90727556], [], [], []),
    "relic_atlas_r_steelswarm_b": ([94092230,85505315,54338958,90727556,62729173,58494728,53116300,26722601,22009013], [94092230,58494728,22009013], [], [94092230,58494728,22009013], []),
    "relic_atlas_r_evilswarm_a": ([37926346,79785958,78663366,77542832,27541267], [79785958,78663366,77542832], [], [79785958,78663366,77542832], []),
    "relic_atlas_r_evilswarm_b": ([37926346,79785958,78663366,77542832,27541267], [37926346], [], [], ["xyz"]),
}
ROSTER_RELICS = set(ROSTER_GATES)


def _roster_deck_allows(run, key, cards):
    pool, selected = run.get("pool"), run.get("selected")
    if not isinstance(pool, list) or not isinstance(selected, list):
        return False
    if any(type(i) is not int or not 0 <= i < len(pool) for i in selected):
        return False
    sig, src, field, targets, _ = ROSTER_GATES[key]
    deck = [c for i in set(selected) if isinstance(c := cards.get(pool[i]), dict)]
    names = {_stat(c, "alias") or c.get("id") for c in deck}
    return (len(names.intersection(sig)) >= 2 and bool(names.intersection(src))
            and (not field or bool(names.intersection(field)))
            and (not targets or bool(names.intersection(targets))))


def on_relic_allowed(run, key):
    if not _generation_allows(key):
        return False
    # Apply each gate independently to the two Tag decks.
    if key == "relic_atlas_dark_metamorphosis":
        import campaign
        import relic_affinity
        return any(_dark_metamorphosis_deck_allows(member, campaign.BY_ID)
                   for member in relic_affinity.team(run))
    if key not in HERO_RELICS | BLACKWING_RELICS | SYNCHRON_RELICS | ROSE_RELICS | RESONATOR_RELICS | CYBER_RELICS | CRYSTAL_RELICS | BLUE_EYES_RELICS | DARK_MAGICIAN_RELICS | OJAMA_RELICS | DESTINY_RELICS | UTOPIA_RELICS | GALAXY_RELICS | RED_EYES_RELICS | HARPIE_RELICS | TOON_RELICS | ODD_EYES_RELICS | EXODIA_RELICS | OLD_SCHOOL_RELICS | BAKURA_BOARD_RELICS | BAKURA_FIEND_RELICS | MARIK_RA_RELICS | MARIK_BURN_RELICS | MAKO_UMI_RELICS | MAKO_FISHERMAN_RELICS | ROSTER_RELICS:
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
    elif key in EXODIA_RELICS | OLD_SCHOOL_RELICS:
        gate = _solomon_deck_allows
    elif key in BAKURA_BOARD_RELICS | BAKURA_FIEND_RELICS:
        gate = _bakura_deck_allows
    elif key in MARIK_RA_RELICS | MARIK_BURN_RELICS:
        gate = _marik_deck_allows
    elif key in MAKO_UMI_RELICS | MAKO_FISHERMAN_RELICS:
        gate = _mako_deck_allows
    elif key in ROSTER_RELICS:
        gate = _roster_deck_allows
    else:
        gate = _zexal_deck_allows
    return any(gate(member, key, campaign.BY_ID)
               for member in relic_affinity.team(run))
