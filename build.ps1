# Package only the explicit runtime allowlist; never include local saves,
# downloaded game files, fixture scripts or credentials.
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root = $PSScriptRoot
$manifest = Get-Content -Raw -LiteralPath (Join-Path $root "mod.json") | ConvertFrom-Json
if ($manifest.version -notmatch '^\d+\.\d+\.\d+(?:[-+][A-Za-z0-9.-]+)?$') {
    throw "Invalid mod version"
}
$files = @(
    "mod.json",
    "relics.json",
    "weights.json",
    "run.json",
    "README.md",
    "rules/contracts.py",
    "code/main.js",
    "code/python/hooks.py",
    "code/python/foundry.py",
    "code/python/window_shopper.py",
    "code/python/lp_capacity.py",
    "relics/relic_atlas_elemental_convergence.lua",
    "relics/relic_atlas_miracle_recycler.lua",
    "relics/relic_atlas_heroic_rescue.lua",
    "relics/relic_atlas_united_elements.lua",
    "relics/relic_atlas_skyscraper_blueprint.lua",
    "relics/relic_atlas_heroic_intervention.lua",
    "relics/relic_atlas_elemental_unity.lua",
    "relics/relic_atlas_miracle_vanguard.lua",
    "relics/relic_atlas_guardian_of_hero_city.lua",
    "relics/relic_atlas_midnight_formation.lua",
    "relics/relic_atlas_feather_recovery.lua",
    "relics/relic_atlas_whirlwind_resurgence.lua",
    "relics/relic_atlas_night_patrol.lua",
    "relics/relic_atlas_scrap_workshop.lua",
    "relics/relic_atlas_overclocked_tuner.lua",
    "relics/relic_atlas_stardust_sanctuary.lua",
    "relics/relic_atlas_junkyard_armour.lua",
    "relics/relic_atlas_midnight_squadron.lua",
    "relics/relic_atlas_storm_patrol.lua",
    "relics/relic_atlas_turbo_workshop.lua",
    "relics/relic_atlas_stardust_mechanism.lua",
    "relics/relic_atlas_dark_metamorphosis.lua",
    "relics/relic_atlas_artificers_guarantee.lua",
    "relics/relic_atlas_backrow_audit.lua",
    "relics/relic_atlas_backrow_bunker.lua",
    "relics/relic_atlas_battle_intelligence.lua",
    "relics/relic_atlas_broken_link.lua",
    "relics/relic_atlas_central_anchor.lua",
    "relics/relic_atlas_chain_registry.lua",
    "relics/relic_atlas_chainwright.lua",
    "relics/relic_atlas_citadel_network.lua",
    "relics/relic_atlas_column_fortress.lua",
    "relics/relic_atlas_contingency_cache.lua",
    "relics/relic_atlas_crisis_auditor.lua",
    "relics/relic_atlas_cross_type_exchange.lua",
    "relics/relic_atlas_deck_safeguard.lua",
    "relics/relic_atlas_dimensional_formation.lua",
    "relics/relic_atlas_dimensional_retrieval.lua",
    "relics/relic_atlas_dimensional_salvager.lua",
    "relics/relic_atlas_displacement_policy.lua",
    "relics/relic_atlas_draw_toll.lua",
    "relics/relic_atlas_equilibrium_stone.lua",
    "relics/relic_atlas_equipment_warranty.lua",
    "relics/relic_atlas_exile_insurance.lua",
    "relics/relic_atlas_extra_deck_offering.lua",
    "relics/relic_atlas_false_alarm.lua",
    "relics/relic_atlas_field_treaty.lua",
    "relics/relic_atlas_final_ledger.lua",
    "relics/relic_atlas_flip_accelerator.lua",
    "relics/relic_atlas_grand_tactical_grimoire.lua",
    "relics/relic_atlas_hand_of_opportunity.lua",
    "relics/relic_atlas_hostile_column.lua",
    "relics/relic_atlas_instant_arsenal.lua",
    "relics/relic_atlas_last_page.lua",
    "relics/relic_atlas_level_ladder.lua",
    "relics/relic_atlas_material_exchange.lua",
    "relics/relic_atlas_mutual_ruin.lua",
    "relics/relic_atlas_numerical_architect.lua",
    "relics/relic_atlas_outer_outposts.lua",
    "relics/relic_atlas_overdraw_tariff.lua",
    "relics/relic_atlas_position_exchange.lua",
    "relics/relic_atlas_quick_attack.lua",
    "relics/relic_atlas_rank_bridge.lua",
    "relics/relic_atlas_rear_guard_drill.lua",
    "relics/relic_atlas_rebound_notice.lua",
    "relics/relic_atlas_recall_insurance.lua",
    "relics/relic_atlas_repeat_offender.lua",
    "relics/relic_atlas_reserve_battlement.lua",
    "relics/relic_atlas_reserve_draw.lua",
    "relics/relic_atlas_retreat_order.lua",
    "relics/relic_atlas_retribution_ledger.lua",
    "relics/relic_atlas_reverse_armor.lua",
    "relics/relic_atlas_ritual_concord.lua",
    "relics/relic_atlas_ritual_surplus.lua",
    "relics/relic_atlas_scouts_lantern.lua",
    "relics/relic_atlas_second_life_cache.lua",
    "relics/relic_atlas_second_opening.lua",
    "relics/relic_atlas_second_opinion.lua",
    "relics/relic_atlas_silent_spell.lua",
    "relics/relic_atlas_stolen_property.lua",
    "relics/relic_atlas_summon_rebate.lua",
    "relics/relic_atlas_symmetry_engine.lua",
    "relics/relic_atlas_tiebreaker.lua",
    "relics/relic_atlas_trap_spark.lua",
    "relics/relic_atlas_unbroken_formation.lua",
    "relics/relic_atlas_uninterrupted_initiative.lua",
    "relics/relic_atlas_tribute_tax.lua",
    "relics/relic_atlas_pendulum_echo.lua",
    "relics/relic_atlas_unbreakable_seal.lua",
    "relics/relic_atlas_graveyard_locksmith.lua",
    "relics/relic_atlas_counter_battery.lua",
    "relics/relic_atlas_empty_throne.lua",
    "relics/relic_atlas_final_material.lua",
    "relics/relic_atlas_temporal_anchor.lua",
    "relics/relic_atlas_sovereigns_guard.lua",
    "relics/relic_atlas_arcane_engine.lua",
    "relics/relic_atlas_last_bastion.lua",
    "relics/relic_atlas_eternal_seal.lua",
    "relics/relic_atlas_fusion_ransom.lua",
    "relics/relic_atlas_overlay_insurance.lua",
    "relics/relic_atlas_link_defiance.lua",
    "relics/relic_atlas_level_distortion.lua",
    "relics/relic_atlas_stalemate_breaker.lua",
    "relics/relic_atlas_arcane_accord.lua",
    "relics/relic_atlas_dimensional_indemnity.lua",
    "relics/relic_atlas_distortion_matrix.lua",
    "relics/relic_atlas_accord_of_arms.lua",
    "relics/relic_atlas_grave_robbery_tax.lua",
    "relics/relic_atlas_forced_march.lua",
    "relics/relic_atlas_restored_courage.lua",
    "relics/relic_atlas_collateral_refund.lua",
    "relics/relic_atlas_reinforced_scales.lua",
    "relics/relic_atlas_mutual_deterrence.lua",
    "relics/relic_atlas_recovery_pact.lua",
    "relics/relic_atlas_unyielding_formation.lua",
    "relics/relic_atlas_pendulum_detente.lua"
)
foreach ($name in $files) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $name) -PathType Leaf)) {
        throw "Missing package file: $name"
    }
}
$dist = Join-Path $root "dist"
New-Item -Path $dist -ItemType Directory -Force | Out-Null
$output = Join-Path $dist ("RelicAtlas-" + $manifest.version + ".zip")
$temporary = $output + "." + [Guid]::NewGuid().ToString("N") + ".tmp"
$archive = [System.IO.Compression.ZipFile]::Open($temporary, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($name in $files) {
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive, (Join-Path $root $name), $name,
            [System.IO.Compression.CompressionLevel]::Optimal
        ) | Out-Null
    }
} finally {
    $archive.Dispose()
}
Move-Item -LiteralPath $temporary -Destination $output -Force
Write-Host "Created $output"
