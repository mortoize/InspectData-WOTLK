## 0.4.18-RC1 - 2026-12-17

- Adapt EC navigation and topic pages to ElvUI 7; retain setting owners and operational controls.
- Reviewed core: 2026.12.17-Mortoize-RC4; capability-based fallback. Native acceptance pending.

## 0.4.17-RC1

ElvUI7 cohort adapters and compatibility documentation. Ingame acceptance pending.

## 0.4.15-RC4 - 2026-12-14

Adds mandatory Lua 5.1 and LuaJIT 2.1 compiler checks for installer Lua and inline XML scripts, with separate per-function constant budgets and required compiler backends. Existing gameplay behavior, data ownership and runtime compatibility contracts are preserved. This release carries the accepted compatibility task's build safeguards; no new native raid/server or quantitative performance acceptance is claimed.

## 0.4.15-RC3 - 2026-12-12

Fixes native capture confirmation and stale foreground aliases that could expose transmog or incomplete equipment as real gear. Request-bound inventory evidence works before or after talent-ready; repeated replies preserve the stability window. Visible tooltip requests can replace an answered background request after the native throttle, while manual and unanswered requests remain protected. Retains up to 32 confirmed outsider snapshots for a fixed five minutes in RAM only; reads do not extend expiry or persist foreign observations. Unchanged inventory notices keep verified metrics; real gear changes revoke them. Expired visible tooltips wake the queue. RC of the installed 2026-12-12 repairs. Portable Lua 5.1 product and actual-installer integration checks are required; native mouseover/server/FPS/raid/combat/taint acceptance remains pending. No new native performance claim.

## 0.4.15-RC2 (2026-12-12, local candidate)

Expired input under an unchanged visible tooltip wakes the sleeping native queue; bounded quality checks avoid per-render polling work.

## 0.4.15-RC1 (2026-12-12, local candidate)

Request-bound inventory evidence in either event order, visible queue priority and bounded five-minute foreign RAM retention.

## 0.4.14-RC2 (2026-12-12, local candidate)

Revoked recent observations no longer suppress tooltip/hover recovery with automatic group capture disabled.

## 0.4.14-RC1 (2026-12-12, local candidate)

Confirmed native capture evidence, stale foreground alias repair and persistent revocation on inventory change.

## 0.4.13-RC1 - 2026-12-11

Indexes archived names and reuses validated self-native talent and observation data without extra inspect requests or changes to API3, metric ownership and snapshot freshness. RC release of the previously installed performance candidate PerformanceS21_20261210_1. The user reports a game test without errors. Quantitative native performance and full raid/combat/server acceptance are separate; no blanket FPS or CPU improvement is claimed.

## 0.4.12 - 2026-12-09

Stable release of the latest maintained 0.4.11-RC8 candidate, with audited documentation and installer metadata. Original-WotLK APIs, storage ownership, protocols and optional capability contracts are preserved; addon release labels may differ. Required interoperability and product regressions are rerun for this release. Native server/raid/render acceptance is documented separately.

## 0.4.11-RC8 (local candidate)

Unified product display colors in configuration, runtime headings and addon labels; preserve original names, locales and profile fonts.

Validation: portable Lua 5.1 and product CI; native-client rendering remains separate.

## 0.4.11-RC7 — 2026-12-09 (local RC)

Hungarian terminology and help corrections; preserve English WoW terms and multilingual aliases. Bound addon-owned button captions without changing the profile font. Existing gameplay/data/protocol contracts remain unchanged. Offline checks and native-client acceptance are separate.

## 0.4.11-RC6 - 2026-12-07 (local, unpublished)

Optional ElvUI Shift-tooltip lease shares the single native inspect queue with manual priority and GUID validation. Fresh observed records are reused; GearLens hover ownership remains separate.

Cold startup retains help chapter metadata; complete help bodies load on first read from an optional addon. All ten languages, saved choices, search and EC help remain supported. Message tables instantiate only on first access per locale. Keep all installer folders together.

## 0.4.11-RC3 — local locale display fix

## 0.4.11-RC5 — 2026-12-07

README and visual identity RC for original WoW 3.3.5a.

- Product-specific gold/blue logo and wordmark, with light/dark artwork and local PNG/SVG assets.
- Centered README header with live CI, prerelease version, client, language, issue and support badges.
- Short features and quick start, direct installer links, ten-language manual navigation and collapsible folder/developer details.
- Existing original screenshots, accepted emblems and upstream credits are retained. The complete logo assets accompany the installable documentation.

This is an RC prerelease. This revision changes documentation, artwork and release-version metadata; gameplay behavior, saved-data schemas and integration ownership are unchanged. Existing localization and searchable EC help are retained. No additional native-client acceptance or live installation is claimed.


## 0.4.11-RC4 — 2026-12-07

Documentation and localization RC for original WoW 3.3.5a.

- Ten selectable UI/help languages: enUS, deDE, frFR, esES, esMX, ruRU, koKR, zhCN, zhTW and huHU; enGB uses enUS. New installations follow the client language and manual choices persist.
- Complete Markdown manuals and chapter-based help inside the native ElvUI /ec tree, with a language selector and cross-chapter search.
- Language names follow the selected UI language and include stable locale codes. This avoids foreign-script-only labels in the selector.
- Addon identities remain unchanged in every language. Hungarian retains English WoW names and established game terminology.
- Buy Me a Coffee support link in the documentation and generated in-game guide: https://buymeacoffee.com/mortoize.
- Existing character/guild data, native client locale, user font settings and integration ownership are preserved. No new automatic financial action is introduced.

This remains an RC prerelease. Additional language catalogs contain machine translation and welcome native-speaker review. Asian-language content requires appropriate font coverage; readable language labels alone do not provide CJK/Hangul glyphs. Native renderer/combat/server acceptance is separate from offline CI. Close WoW, back up your own SavedVariables, install every addon folder from the ZIP, and restart the entire client. Do not copy someone else's WTF files.


Language names follow the selected UI language and include ASCII locale IDs. Addon names and colored version headers retain their original English identity in every locale. No font/profile, GetLocale, protocol or SavedVariables change.

## 0.4.11-RC2 — local documentation packaging

Bundle all public root Markdown referenced by the manual. Repository source/license links remain usable from the installer. Previous unpublished candidate archives are retained. Runtime behavior is unchanged.

# Changelog

## 0.4.11-RC1 — local, unpublished

- Added all original WotLK client locales plus Hungarian, automatic client matching and manual selection.
- Added complete multilingual Markdown guides and EC chapter/search readers.
- Kept native data, player text, original dependencies and English WoW terminology in Hungarian.
- Offline verification and local packages only; no GitHub publication or live deployment.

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

## 0.4.16-RC1 development candidate

Bounded encoded-content fingerprint memo; Encode always executes, input mutations and custom encoders remain visible; no stale native observation promotion.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.


## 0.4.16-RC2

Accepted first-pass Lua 5.1/LuaJIT behavior is unchanged. Refresh installer download links and accepted-state release metadata; previous immutable RC package is retained.
