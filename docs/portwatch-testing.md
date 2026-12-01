# PortWatch testing preparation

This is an independent experimental derivative of
[VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA).
The new measurement launcher is our testing infrastructure, not a claim of
new rendering features, higher FPS, acceptance or certification by PortWatch.

## Reproducible measurement profile

The normal launcher uses Series S. It must not be used to claim compliance
with PortWatch's 1440p render / 4K output protocol.

Run the following from this source checkout with your own game and a compiled
port. Obtain NVIDIA's runtime from its official source separately.

```powershell
./scripts/test-portwatch.ps1 -Game 'D:/MyGame/game_scarlett_master.exe' -PortExe 'D:/MyPort/DimasGTA6.exe' -StreamlineDir 'D:/NVIDIA/Streamline/bin/x64' -RayTracing off -DryRun
```

Remove `-DryRun` to launch. The profile requests Series X, stock 4K output,
DLSS Quality and no frame generation, with a 1000 FPS limit (the CLI's
uncapped option). It creates a separate home, cache and data directory for
each run, so old menu settings do not silently change the profile. It does
not copy saves. Keep the run folder if warm/cold cache behaviour matters.

The launcher writes a local manifest identifying the port executable by
SHA256. No game content or game executable hashes are included in that
manifest. Paths, settings and logs remain local; review them before sharing.

## Before submitting a result

1. Verify the actual output is 3840x2160 and render resolution 2560x1440.
   Requested options alone are not proof. DLSS initialization or a shader
   failure can invalidate the intended profile.
2. Disable NVIDIA Smooth Motion, AFMF, Lossless Scaling and any other driver
   or external frame generation. This script cannot enforce driver settings.
3. Record the exact source commit and binary SHA256, CPU/GPU, driver, RAM,
   VRAM, scene/save, warm-up, measurement duration, native FPS, crashes and
   RT mode. Compare forks using the same scene, machine and settings.
4. Follow the Lab's current evidence instructions. Do not commit gameplay
   screenshots, logs containing game data, saves or dumps into this repository.
5. Only report observations from the current binary. The historical 16.36 FPS
   measurement is not evidence of this profile's performance.

## Remaining gates

- Gameplay under this measurement profile has not been verified.
- The inherited TESTED offset list still fails the asset-policy heuristic;
  see VALIDACAO.md. This preparation does not suppress that check.
- The Lab uses Fluxer membership and Trusted Tester nomination, followed by
  endorsement. A GitHub account or an issue alone does not qualify a user.
- A renamed derivative may not qualify for an independent listing. Upstream
  work must not be presented as new DimasGTA6 functionality.

Reference: https://portwatch-vi.xyz/lab/
