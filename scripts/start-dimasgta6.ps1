param([string]$Game)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$exe = Join-Path $root 'DimasGTA6.exe'
if (!(Test-Path -LiteralPath $exe)) {
    $exe = Join-Path $root 'target\release\dimasgta6.exe'
}
if (!(Test-Path -LiteralPath $exe)) { throw 'DimasGTA6.exe nao encontrado. Extraia a distribuicao completa ou compile o projeto.' }
if (!$Game) { $Game = Read-Host 'Caminho do executavel da sua copia do jogo' }
$Game = $Game.Trim().Trim('"')
if (!(Test-Path -LiteralPath $Game -PathType Leaf)) { throw 'Executavel do jogo nao encontrado.' }
$launch = @('play', $Game, '--series-s', '--dlss', 'quality', '--no-framegen-ready', '--fps', '30')
$settings = [ordered]@{
    DIMASGTA6_BVH_BUILDER=0; DIMASGTA6_FRAMEGEN=0; DIMASGTA6_FRAMEGEN_X=0; DIMASGTA6_FSR_FRAMEGEN=0
    DIMASGTA6_THIN=1; DIMASGTA6_JOIN_PARTS=8; DIMASGTA6_PIPELINE_WORKERS=2; DIMASGTA6_THIN_THREADS=8
    DIMASGTA6_UNDER_THREADS=6; DIMASGTA6_LAND_THREADS=6; DIMASGTA6_PLACED_ORDER=1; DIMASGTA6_SUBMIT_SPLIT=1
    DIMASGTA6_OFF_LINE=1; DIMASGTA6_READ_BACK_POOL=0; DIMASGTA6_SWEEP_AHEAD=1; DIMASGTA6_SUBMIT_FRAMES=1
    DIMASGTA6_WINDOWS_BAR_MB=2048; DIMASGTA6_UPLOAD_POOL_MB=256; DIMASGTA6_ALIAS_TARGETS=0
    DIMASGTA6_CARD_STEPS_JOIN=4096; DIMASGTA6_WIDE_CHUNK=16; DIMASGTA6_REFRESH_SNAPSHOT=1
    DIMASGTA6_WAVE_FOLDED=1
    DIMASGTA6_WAVE_FOLDED_ONLY='CS_TemporalResolve1_Alpha_68979fba_Wrapped,CS_TemporalResolve2_Opaque_FrameStatistics_357e0818_Wrapped,CS_CollectTriangles_Meshlets_cb481f38_Wrapped,CS_DefragHeap_ComputeRelocations_9e6def81_Wrapped'
    DIMASGTA6_LEAVE_OUT=''; DIMASGTA6_ASK_FIRST=1; DIMASGTA6_WIDE_THREADS=8; DIMASGTA6_FAST_CORES=2
    DIMASGTA6_SUBMIT_PRIORITY=2; DIMASGTA6_LIST_PRIORITY=1; DIMASGTA6_TEXTURE_TURN_SPREAD=1
    DIMASGTA6_RANGE_LOCK=1; DIMASGTA6_JOIN_LISTS=192; DIMASGTA6_REFRESH_PHASE_PROFILE=0
    DIMASGTA6_GUARD_BATCH=1; DIMASGTA6_GUARD_FRONT=1; DIMASGTA6_RETIRE_HELPER=1
    DIMASGTA6_RETIRE_COALESCE=0; DIMASGTA6_RETIRE_BATCH=0; DIMASGTA6_RELAY_TIMING=0
    DIMASGTA6_RT_FAULT_PROGRAM=0; DIMASGTA6_RT_FAULT_PROFILE=0
}
foreach ($entry in $settings.GetEnumerator()) { $launch += @('--set', "$($entry.Key)=$($entry.Value)") }
& $exe @launch
exit $LASTEXITCODE
