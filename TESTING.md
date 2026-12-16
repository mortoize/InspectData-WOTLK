## Optional live self native build (PerformanceS18)

`python -X utf8 -B Development/test_self_native_build.py` exercises the real provider Read/Commit/self worker and metric/consumer callback pipeline, using the reviewed pinned GRM SpecModel.ReadGroup as an independent native signature/rank oracle. Ten classes and both active groups, zero ranks, self alias vs foreign/inspect, immutable gear reuse, talent replacement, GUID/class/group invalidation, malformed optional metadata, native failure/recovery, legacy absence, codec/fingerprint/metric exclusion, archive/purge and weak graph lifetime are covered. INSPECTDATA_TEST_ARCHIVE selects exact installer runtime; INSPECTDATA_WITNESS_TEST_SOURCE selects an isolated Core.lua; GRM_NATIVE_ORACLE_ARCHIVE optionally selects a reviewed oracle installer. The default pinned GRM is the existing required interoperability peer in integration-lock, loaded from its verified cache; run publication.py ci to populate required peers. Native time/item/talent/frame hosts are controlled. No client/score formula or performance gain claimed: GRM consumer reuse is a separate follow-up, and native StabilityMonitor time/heap/latency remains pending.

# Testing

Python 3.13 and the Lupa Lua 5.1 backend are used for portable checks.

```text
python -m pip install -r requirements-ci.txt
python Development/publication.py dependencies
python Development/publication.py ci
```

CI checks explicit publication inputs, installer roots, original-client TOCs, XML closure, Lua 5.1 syntax, deterministic/immutable archives and the behavioral commands declared in release-manifest.json. Cross-addon inputs are pinned by commit. Dependencies are checked out beside this repository under their canonical addon names.

Historical/native suites may additionally need the original WotLK ElvUI/FrameXML, old archives or private external data; these inputs are not bundled. Native UI cursor/render, protected combat behavior, cold login and raid/FPS acceptance remain separate checks. The publication workflow does not claim these from mocks.

Local performance RC: `python -B -m unittest discover -s Development -p test_lazy_documentation.py` proves cold metadata-only help, ten-language content and package failure/combat states. Additional behavior suites are listed in release-manifest.json. No native render/FPS/taint/server acceptance is inferred.

## Required interoperability regressions and independent releases

`python Development/regression.py` runs affected installer-to-installer contracts first, then this product's declared regressions. `publication.py ci` uses the same runner before packaging. `--integration-only` runs only the affected integration baseline. Missing/failed/skipped/empty checks block; successful evidence is bound to the exact candidate addon/ZIP, selected peers and architecture. The publisher validates it before release-service access.

Compatibility depends on API/capability/data contracts, never equality of addon release labels. `integration-lock.json` hashes are reproducible test inputs, not runtime version requirements. Each release tests its own affected routes against the reviewed peer installers; unrelated addons are not fetched or required to pass their separate product regressions. Producers and consumers can be developed/released independently while incompatible protocol/schema changes still fail. The candidate's own root/dependency/SavedVariables scopes must match `integration-architecture.json`; historical peer TOCs need not equal a newer architecture snapshot.

`python Development/release_integration.py --all-contracts` audits the complete16-product reference cohort. `--cohort map.json` audits16 explicit local candidate ZIPs. Complete audits do not certify a single-addon release. External Cell changes are tested with the actual scoped source in their repair report; unrelated own releases do not depend on Cell release labels.

All16 own products and their internal modules/storage/communication/absence decisions are documented in the maintained `D:/WotLK/Addons/_Knowledge/ADDON_ARCHITECTURE.md` and the checked-in machine architecture. Changed contracts require updates to the affected product's contract snapshot, the canonical architecture and actual producer/consumer, partner absence and recovery tests. Explicit RUIS presentation adapters and MRC private paladin hand-back remain the only documented task takeovers; no implicit foreign SavedVariables writes.

Shared InspectData snapshots/metrics reach GRM without a second inspect or foreign native talent read. Fresh GUID/class/snapshot identity, complete/reliable active talents, inactive tuple preservation, stable gear, combat/native permissions/opt-in/note ACK still apply. Ready Check's response window is mandatory even with legacy settings. RaidFails packs use payload ABI1 plus full catalog validation, not matching RC numbers. Native raid/UI/font/caret/combat/taint/server ACK/FPS/Swatter acceptance remains separate from offline PASS.

Archive name-index regressions: `python -X utf8 -B Development/test_archive_name_index.py`. Actual Lua5.1 Core/Options exercise warm lookup work, resolution priority, Commit/Purge callbacks and scope/store lifecycle. `INSPECTDATA_TEST_ARCHIVE` selects exact installer bytes; `INSPECTDATA_TEST_SOURCE` selects an isolated runtime source directory. No native timing or user data is used.


Observation bundle: `python -X utf8 -B Development/test_observation_bundle.py`.
InspectData API3/metricPipeline1 adds optional observationBundleVersion1 / GetObservation(key, accept, context), returning record,state,scores from one native record acquisition. Existing GetScores two returns and field set remain. A static optional predicate rejects consumer-ineligible records before metric work; public GetScores overrides and missing-GetScores metric fallback remain honored. No new retained graph, inspect, score calculation, archive/wire field or SavedVariables owner.

GRM tests exercise actual named intake, GUID callback/private one-use scope/public ConsumeSharedRecord, native stability/note guards, malformed/absent/legacy capability and metric/identity/context/error/reentry/GC cases. A portable locked legacy provider models only the additive ABI using its actual GetCharacter/ReadMetric. Explicit actual new provider peers disable this model; OBSERVATION_PROVIDER_TEST_SOURCE selects actual Core.lua during source tests, GRM_SHARED_TEST_PEERS selects provider ZIPs, GRM_SHARED_TEST_ARCHIVE selects consumer ZIP. Producer tests use INSPECTDATA_TEST_ARCHIVE / INSPECTDATA_WITNESS_TEST_SOURCE through the existing actual-core fixture. Native item/talent/time/metric values are controlled hosts; native CPU/heap/latency/raid/combat/ACK remain separate.

Wrapping GetScores preserves that public hook and can restore the extra acquisition; wrapping ConsumeSharedRecord disables GUID request reuse while still using the named API. Measure StabilityMonitor at GetObservation / OnSharedObservation / ConsumeSharedGUID when observing the optimized path; compare profiler-free control and include predicate/context/pcall allocations.

## Raid repair regression (2026-12-12)

`python -X utf8 -B Development/test_capture_evidence.py`


## Tooltip repair (2026-12-12)

Request-bound inventory evidence in either event order, visible queue priority and bounded five-minute foreign RAM retention.

`python -X utf8 -B Development/test_tooltip_recovery.py`


Required compiler compatibility: the exact installer payload and inline XML scripts are checked by both pinned Lupa Lua 5.1 and LuaJIT 2.1 backends. Missing backends fail validation. Every LuaJIT function has a separate GC/numeric constant budget of 32768. Run `python -B -m unittest discover -s Development -p test_lua_compat.py` for the focused publisher regression. Native acceptance on both game clients remains separate.

## 0.4.16-RC1 development candidate

Bounded encoded-content fingerprint memo; Encode always executes, input mutations and custom encoders remain visible; no stale native observation promotion.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.
