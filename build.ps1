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
    "code/python/hooks.py",
    "code/python/foundry.py",
    "code/python/lp_capacity.py",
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
    "relics/relic_atlas_deck_safeguard.lua",
    "relics/relic_atlas_dimensional_retrieval.lua",
    "relics/relic_atlas_dimensional_salvager.lua",
    "relics/relic_atlas_displacement_policy.lua",
    "relics/relic_atlas_equilibrium_stone.lua",
    "relics/relic_atlas_equipment_warranty.lua",
    "relics/relic_atlas_exile_insurance.lua",
    "relics/relic_atlas_false_alarm.lua",
    "relics/relic_atlas_field_treaty.lua",
    "relics/relic_atlas_hostile_column.lua",
    "relics/relic_atlas_level_ladder.lua",
    "relics/relic_atlas_mutual_ruin.lua",
    "relics/relic_atlas_numerical_architect.lua",
    "relics/relic_atlas_outer_outposts.lua",
    "relics/relic_atlas_overdraw_tariff.lua",
    "relics/relic_atlas_rank_bridge.lua",
    "relics/relic_atlas_rear_guard_drill.lua",
    "relics/relic_atlas_rebound_notice.lua",
    "relics/relic_atlas_recall_insurance.lua",
    "relics/relic_atlas_repeat_offender.lua",
    "relics/relic_atlas_reserve_battlement.lua",
    "relics/relic_atlas_retribution_ledger.lua",
    "relics/relic_atlas_reverse_armor.lua",
    "relics/relic_atlas_ritual_concord.lua",
    "relics/relic_atlas_ritual_surplus.lua",
    "relics/relic_atlas_scouts_lantern.lua",
    "relics/relic_atlas_second_opinion.lua",
    "relics/relic_atlas_stolen_property.lua",
    "relics/relic_atlas_symmetry_engine.lua"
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
