# Package only the explicit runtime allowlist; never include local saves,
# downloaded game files, fixture scripts or credentials.
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root = $PSScriptRoot
$manifest = Get-Content -Raw -LiteralPath (Join-Path $root "mod.json") | ConvertFrom-Json
if ($manifest.version -notmatch '^\d+\.\d+\.\d+(?:[-+][A-Za-z0-9.-]+)?$') {
    throw "Invalid mod version"
}
$files = @(Get-Content -LiteralPath (Join-Path $root "package-files.txt") | Where-Object { $_ -ne "" })
if ($files.Count -ne ($files | Sort-Object -Unique).Count -or ($files | Where-Object { $_ -notmatch '^(?:mod\.json|relics\.json|weights\.json|run\.json|README\.md|rules/contracts\.py|code/main\.js|code/python/[a-z_]+\.py|relics/[a-z0-9_]{2,40}\.lua)$' })) {
    throw "Invalid or duplicate package path"
}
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
