# Changelog

## 2.2.1 - 2026-12-01

- Generalized campaign-derived percentages, distribution examples and API rate assumptions into environment-specific rules.
- Replaced source-specific recipe labels with sanitized placeholders while retaining public project and mechanism references.
- Clarified that upstream evidence must link public URLs and that private sources cannot be presented as public provenance.
- Expanded release checks for credentials, private network addresses, user paths, email addresses and known internal labels.
- Excluded local metadata and Python cache files from installation and release archives.
- Aligned the release version and README reference index with the installed skill contents.

## 2.2.0 - 2026-12-01

- Added a default task-intake interaction: background, goals, environment, rules and the current agent role are confirmed (or marked `unknown`) before any search or experiment; existing evidence is requested to avoid duplicate proposals.
- Added the researcher role protocol (`references/researcher-role.md`): four-level ecosystem search map (target repo / sibling frameworks / academic / blogs), scripted multi-round keyword method with term back-fill, hotspot-to-keyword semantic decomposition with a black-hole attribution guard, SIDE-FIX exemption for supporting fixes, and deliverable contracts (candidate table + minimal-granularity provenance archive).
- Linked the researcher protocol from the skill body and completion checklist.

## 2.1.0 - 2026-11-27

- Added a machine-readable campaign contract for constrained automated tuning.
- Separated candidate proposal, deterministic execution, semantic verdict and independent promotion.
- Added PASS/FAIL/INCONCLUSIVE verdicts so infrastructure failures do not become candidate failures.
- Added multi-start, multi-fidelity, paired baseline confirmation and explicit stop rules.
- Added conditional experience records with verified write-back and negative-transfer guards.
- Added a sanitized cross-campaign judgment registry with evidence, reopening and promotion rules.
- Preserved failures, OOM boundaries and inconclusive runs as reusable evidence.

## 2.0.0 - 2026-11-19

- Reframed the skill around Capture, Curate, Benchmark, Tune, Diagnose and Review modes.
- Added five evidence identities and staged correctness/SLO/keep-up acceptance gates.
- Added engineering workflow, rapid iteration, tuning, recipe design and sanitization references.
- Replaced project-derived thresholds and performance claims with environment-specific measurement rules.
- Added immutable run IDs, explicit flush/warmup exceptions and non-mutating dry-run behavior.
- Hardened metadata quoting and command construction; removed environment-specific defaults.
- Replaced examples and templates with explicitly synthetic, sanitized content.

## 1.2.0

- Added project initialization, run ledger guidance and reusable templates.
- Added benchmark metric extraction and single-point runner scripts.

## 1.0.0

- Initial release.
