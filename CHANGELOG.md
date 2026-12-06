# Changelog

## 0.4.10-RC2 — 2026-12-06

Publication packaging release: documented source, explicit installer manifest, component notices, portable regression checks and automatic prereleases. Existing gameplay behavior and saved-data ownership are preserved.

# Changelog

## 0.4.9-RC2 — 2026-12-03

RC2 release coordination; runtime behavior remains the validated predecessor behavior. Package: `ElvUI_InspectData_v0.4.9_RC2.zip`. Validation and release proof: `_Knowledge/RC2Repairs_20261203/REPORT_HU.md` in the canonical collection. This RC2 package is not automatically deployed. Earlier dated reports below retain their original scope.

## 0.4.8-RC1 — 2026-11-30

RC1 promotion after the user reported successful client testing of 0.4.7-beta4. New patch version and package; runtime behavior unchanged. Version identifiers and current release documentation updated. No live deployment; previous versioned archives preserved.

## 2026-11-30 — 0.4.7-beta3

A külön közös súgóablak helyett natív ElvUI konfigurációs súgófa: a szülő és minden fejezet ugyanazon az oldalon mutat nyelvet, keresőt és olvasót. Címes arany szakaszok, saját natív inputpool, tartós kék fókusz/natív kurzor és teljes RGBA-visszaállítás. A slash parancs nem csukja be a már nyitott konfigurációt, combat után a kért fejezet nyílik. Az inspect/API/metrika/SV változatlan.

## 2026-11-30 — 0.4.7-beta2

Fresh manual/foreground inspections now update already captured group snapshots, so readers retain the new gear/talent input after another character is inspected. Automatic group scan-once scheduling remains unchanged. Metric writes validate against the actual fingerprint even if another addon defines a global `snapshotKey`; malformed empty archive item payloads return no record instead of raising an error. Runtime guide arrows use ASCII. No schema, API version, dependency or inspect queue change.

Verification: `python Development/test_general_audit.py` reproduces all four old outcomes from the unchanged beta1 ZIP and checks current producer/listener ordering, GS/GLS input, manual/automatic requests and archive preservation. Collection evidence: `_Knowledge/GeneralAudit_20261130`. Offline only; no deployment.

## 2026-11-27 — 0.4.7-beta1

Added a separate, strictly bounded local guild self-report API and SavedVariables store for GRM. `REPORTED` changes do not synthesize raw inspect records, alter `U/C/M` state or invoke metric producers. Native inspect/metrics behavior remains unchanged. See `Source/ElvUI_InspectData/REPORTED-PROFILES.md`.

## 2026-11-24 — Development source migration

- Established the GitHub-ready source repository from the current `0.4.6-RC1` working tree.
- Added repository documentation, Git ignore/attribute rules and editor defaults.
- Preserved runtime source bytes, assets, original release notes and existing attribution.
- No addon release or runtime change was made by this migration.

Earlier release history remains in the original documentation under `Source/`.

## 0.4.7-beta4 — 2026-11-30

Collection audit repairs and install-only runtime packaging. Data ownership and prior archives preserved; see the collection repair report for exact behavior and verification.
