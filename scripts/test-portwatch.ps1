param(
    [Parameter(Mandatory=$true)][string]$Game,
    [Parameter(Mandatory=$true)][string]$PortExe,
    [Parameter(Mandatory=$true)][string]$StreamlineDir,
    [ValidateSet('off','on')][string]$RayTracing = 'off',
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
# A separate home prevents saved F1 choices from overriding the measurement profile.
# Each run is new; saves are not copied automatically. Nothing is stored in the repo.
$runHome = Join-Path $env:LOCALAPPDATA ('DimasGTA6-PortWatch\' + [Guid]::NewGuid().ToString('N'))
foreach ($path in @($Game, $PortExe)) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "File not found: $path" }
}
foreach ($dll in @('sl.interposer.dll','sl.dlss.dll','nvngx_dlss.dll')) {
    if (!(Test-Path -LiteralPath (Join-Path $StreamlineDir $dll) -PathType Leaf)) {
        throw "Missing NVIDIA runtime: $dll. Install NVIDIA's runtime separately."
    }
}
$arguments = @('play', (Resolve-Path -LiteralPath $Game).Path, '--res', '4k', '--dlss', 'quality', '--no-framegen-ready', '--fg-type', 'dlss', '--fps', '1000')
$settings = [ordered]@{
    DIMASGTA6_FRAMEGEN='0'; DIMASGTA6_FRAMEGEN_X='0'; DIMASGTA6_FSR_FRAMEGEN='0'
    DIMASGTA6_MFG_UNLOCKER='0'; DIMASGTA6_FORCE_MFG_RTX40='0'
    DIMASGTA6_NATIVE_1440P='0'; DIMASGTA6_RENDER_1080P='0'
    DIMASGTA6_BVH_BUILDER= $(if ($RayTracing -eq 'on') { '1' } else { '0' })
}
foreach ($entry in $settings.GetEnumerator()) { $arguments += @('--set', "$($entry.Key)=$($entry.Value)") }
$manifest = [ordered]@{
    schema=1; createdUtc=[DateTime]::UtcNow.ToString('o')
    executableSha256=(Get-FileHash -LiteralPath $PortExe -Algorithm SHA256).Hash.ToLowerInvariant()
    requestedProfile='Series X / DLSS Quality / 2560x1440 to 3840x2160'
    rayTracing=$RayTracing; frameGeneration='off'; fpsLimit=1000
    actualResolutionVerified=$false; gameplayVerified=$false
    note='Requested settings only. Verify actual render/output dimensions and disable driver/external frame generation before reporting.'
}
if ($DryRun) {
    [pscustomobject]@{ Arguments=$arguments; Manifest=$manifest; RunHome=$runHome } | ConvertTo-Json -Depth 5
    return
}
Write-Host 'PortWatch profile: verify actual 1440p -> 4K, DLSS Quality, no driver/external FG.'
Write-Host 'Do not change F1 settings during the measured run. This is not a certified result.'
$names = @('DIMASGTA6_HOME','DIMASGTA6_CONFIG','DIMASGTA6_CACHE_DIR','DIMASGTA6_DATA_DIR','DIMASGTA6_STREAMLINE_DIR')
$previous = @{}
foreach ($name in $names) { $previous[$name] = [Environment]::GetEnvironmentVariable($name,'Process') }
try {
    New-Item -ItemType Directory -Path $runHome | Out-Null
    $env:DIMASGTA6_HOME = $runHome
    $env:DIMASGTA6_CACHE_DIR = Join-Path $runHome 'cache'
    $env:DIMASGTA6_DATA_DIR = Join-Path $runHome 'data'
    $env:DIMASGTA6_CONFIG = Join-Path $runHome 'profile.toml'
    [IO.File]::WriteAllText($env:DIMASGTA6_CONFIG, "[paths]`n")
    $env:DIMASGTA6_STREAMLINE_DIR = (Resolve-Path -LiteralPath $StreamlineDir).Path
    $manifest | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 -LiteralPath (Join-Path $runHome 'measurement.json')
    & $PortExe @arguments
    if ($LASTEXITCODE -ne 0) { throw "Port exited with code $LASTEXITCODE. Evidence directory: $runHome" }
} finally {
    foreach ($name in $names) { [Environment]::SetEnvironmentVariable($name,$previous[$name],'Process') }
    Write-Host "Run data: $runHome"
}
