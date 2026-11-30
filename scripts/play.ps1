# Starts the title with the settings this fork is played with (README.md, "How to run it").
# It runs as the Series S, at 1280x720.
#   scripts\play.ps1 -Exe <path of your own copy's executable>
# -Safe         without the newer, faster ways (the first thing to try when something is wrong)
# -RayTracing   the title's own ray-traced indirect light: lit interiors, about a third slower
# -Build        target\diag (the default, the build all measurements are of) or target\release
# -More         other settings: -More @{DIMASGTA6_PANEL='1'}
# Device-removed data keeps page faults only (DIMASGTA6_D3D12_DRED=faults): the runtime's breadcrumbs
# after every command (=light) cost an RTX 2080 Ti about 37 ms of card time a frame. For a device
# loss: -More @{DIMASGTA6_D3D12_DRED='light'}
# Run it from a normal window, not as administrator: the driver then keeps its shader cache elsewhere.
# These are the settings docs\findings.md was measured with. scripts\play-foxhound.ps1 and dimasgta6.exe play set
# more since (the heaps' records at the submit, write-combined copies left on the card, the texture pool's): to
# compare with those, pass them with -More.
param(
    [Parameter(Mandatory)][string]$Exe,
    [switch]$Safe,
    [switch]$RayTracing,
    [ValidateSet('diag', 'release')][string]$Build = 'diag',
    [hashtable]$More = @{}
)
$settings = @{
    DIMASGTA6_TEXTURE_NO_WAIT = '1'; DIMASGTA6_RELAY = '2'; DIMASGTA6_WIDE_BACK = '1'; DIMASGTA6_CARD_REHASH_RUNS = '1'
    DIMASGTA6_JOIN_COPIES = '1'; DIMASGTA6_INDIRECT_WINDOW = '1'; DIMASGTA6_RELAY_COPY = '1'; DIMASGTA6_CARD_STEPS = '2'
    DIMASGTA6_INDIRECT_BATCH = '2'; DIMASGTA6_MAP_THREADS = '1'; DIMASGTA6_TITLE_PRIORITIES = '0'; DIMASGTA6_CARD_AWAKE = '0'
    DIMASGTA6_SHOW_AFTER = '1'; DIMASGTA6_AMBIENT = '0.8'; DIMASGTA6_D3D12_DRED = 'faults'; DIMASGTA6_SKIP_PIPELINES = 'none'
    DIMASGTA6_DISPLAY_MODE = '1280x720'
}
if ($Safe) {
    $settings.DIMASGTA6_UNDER_WIDE = '0'; $settings.DIMASGTA6_LAND_ECHO = '0'
} else {
    $settings.DIMASGTA6_THIN = '1'; $settings.DIMASGTA6_JOIN_PARTS = '8'; $settings.DIMASGTA6_UPLOAD_AHEAD = '1'
}
if ($RayTracing) { $settings.DIMASGTA6_BVH_BUILDER = '1' }
foreach ($k in $More.Keys) { $settings[$k] = $More[$k] }

$dimasgta6 = Join-Path $PSScriptRoot "..\target\$Build\dimasgta6.exe"
if (-not (Test-Path $dimasgta6)) { Write-Host "No $dimasgta6. Build it first (README.md)."; exit 1 }
if (-not (Test-Path $Exe)) { Write-Host "No $Exe."; exit 1 }
# (Other settings left over in this window go; where your files are, and which card, stay: the launcher's KEPT,
# apps\dimasgta6\src\play.rs. Without DIMASGTA6_HOME here the files went to %LOCALAPPDATA%, #751.)
$paths = 'DIMASGTA6_MENU_PAD', 'DIMASGTA6_HOME', 'DIMASGTA6_ADAPTER', 'DIMASGTA6_CONFIG', 'DIMASGTA6_GAME_DIR', 'DIMASGTA6_CACHE_DIR', 'DIMASGTA6_DATA_DIR', 'DIMASGTA6_STREAMLINE_DIR', 'DIMASGTA6_FIDELITYFX_DIR', 'DIMASGTA6_LOG'
Get-ChildItem Env:DIMASGTA6_* | Where-Object { $_.Name -notin $paths } | ForEach-Object { Remove-Item "Env:$($_.Name)" }
foreach ($k in $settings.Keys) { Set-Item "Env:$k" $settings[$k] }
$Exe = (Resolve-Path $Exe).Path
Push-Location (Join-Path $PSScriptRoot '..')   # dimasgta6.toml is looked for here
try { & $dimasgta6 run $Exe --console series-s --execute } finally { Pop-Location }
exit $LASTEXITCODE
