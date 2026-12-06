ElvUI_InspectData 0.4.9-RC2 — 2026-12-03

RC2 release coordination; runtime behavior remains the validated predecessor behavior.
RC2 package; native client verification is separate. Previous dated notes follow.

ElvUI_InspectData 0.4.7-beta3 — 2026-11-30

A külön közös súgóablak helyett natív ElvUI konfigurációs súgófa: a szülő és minden fejezet ugyanazon az oldalon mutat nyelvet, keresőt és olvasót. Címes arany szakaszok, saját natív inputpool, tartós kék fókusz/natív kurzor és teljes RGBA-visszaállítás. A slash parancs nem csukja be a már nyitott konfigurációt, combat után a kért fejezet nyílik. Az inspect/API/metrika/SV változatlan.
Részletek: AUDIT-CONTINUATION-HU.md. Korábbi kiadási leírások alább történetiek.

Current release: **0.4.7-beta2** (2026-11-30). Fresh inspections replace captured group inputs; metric validation ignores unrelated globals; empty corrupt archive items fail safely. API3, persistence and automatic scan-once policy are unchanged. Runtime guide arrows are ASCII. See GENERAL-AUDIT-HU.md and GENERAL_AUDIT_RESULTS.json. Offline only; not deployed.

Current release: **0.4.7-beta1** (2026-11-27). Added separate bounded guild self-report storage; see REPORTED-PROFILES.md. Current offline evidence: REPORTED-PROFILES-RESULTS.json. Historical integration notes follow. Live client not tested or deployed.

ElvUI_InspectData 0.4.5-RC1 – ökoszisztéma-integrációs kiadás, 2026-11-09

A közös kiadás: InspectData 0.4.5-RC1, GearLens 0.10.1-RC1, GRM 2.1.1-RC1, GuildDKP 0.2.1.
A részletes aktuális ellenőrzés az INTEGRATION-RESULTS.json fájlban van. Korábbi leírások az alábbiakban történeti információt is tartalmaznak.
Frissítéskor a meglévő mappanevek és SavedVariables fájlok maradjanak meg; a kliens legyen bezárva.
Élő WoW renderelési/raidkommunikációs teszt nem történt; RC/beta csomagok, külön játékbeli ellenőrzés szükséges.

A GS (GearScore) és GLS (GearLensScore) külön, pillanatképhez kötött scalar provider. Az új GetScores ugyanahhoz a megfigyeléshez olvassa ki a párt. A scoreprovider az UPDATE/PROFESSIONS fogyasztók előtt fut, METRIC jelzi az önálló újraszámítást. API3 visszafelé kompatibilis bővítés, metricPipelineVersion=1. A tárolási formátum és a mentésnevek változatlanok.

