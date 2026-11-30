# PortWatch Lab nomination draft

Repository: `skrtt777/DimasGTA6`

## Why should it be tested?

DimasGTA6 is an experimental Windows fork based directly on
[VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA), by
trustno1-coder and contributors. Full upstream credits and the GPL license
are retained in CREDITS.md and LICENSE.

This snapshot renames the CLI, crates, configuration and environment variables,
and includes a launcher with ray tracing and frame generation disabled.
These packaging/configuration changes are not evidence of improved rendering
or performance over upstream. Please assess whether they warrant a separate
listing under PortWatch's duplicate-project criteria.

The existing validation record reports a successful Windows release build and
107 application/core tests. Gameplay has not been revalidated after the rename.
A prior test recorded 16.36 native FPS during seconds 180–240 on an RTX 4090
and i9-14900K; it is not a benchmark of this release or a PortWatch-standard
test. Stable 30 FPS has not been achieved.

Known validation limitation: the asset-policy checker flags the inherited
TESTED offset list in frame_users.rs (2022 hex digits). This check is failing;
it has not been disabled. See VALIDACAO.md and docs/asset-policy.md, including
the inherited BCPack format-table exception.

We request review as an experimental derivative, without claiming any new
gameplay milestone or ranking score. The nomination links to source only.

## Submission status

This document is a draft, not proof of nomination or acceptance.
PortWatch Lab requires Fluxer membership/login and Trusted Tester eligibility
to nominate; the site then applies its endorsement and moderation process.
