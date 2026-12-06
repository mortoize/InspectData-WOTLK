# Compact reported profiles — 0.4.7-beta1

Additive local storage API for GRM's minimal guild self-reports. InspectData does not send or relay these records. Existing native inspect, metric, equipment and `U/C/M` APIs retain their meaning.

`I.reportedProfilesVersion = 1`

- `I:SetReportedProfile(characterKey, report, sender)` validates a bounded whitelist, stores a defensive copy in the current native realm/guild and returns boolean. The caller authenticates guild membership, subject identity, class/spec, model metadata and ordering before this call. This API is not a network handler.
- `I:GetReportedProfile(characterKey)` returns a defensive copy `{data=report, source=sender, receivedAt=epoch}` or nil, scoped to the current native realm/guild.
- `I:RemoveReportedProfile(characterKey)` removes only that reported profile.
- `I:ClearReportedGuild(realm, guildName)` removes that exact local reported guild cache; used by GRM's explicit local purge.
- Changes emit `REPORTED`, distinct from `UPDATE`, `PROFESSIONS` and `METRIC`. They never invoke metric producers or fabricate raw gear.

SavedVariables: `ElvUI_InspectDataReports = {version=1,guilds={ [realm..":"..guild]={ [characterKey]={data=...,source=...,receivedAt=...} } }}`.

Report schema 1, exact allowed keys:

| Key | Meaning |
| --- | --- |
| v | 1 |
| c | Claimed character GUID, at most 40 bytes |
| r | Positive integer revision, bounded to 2^31-1 |
| a | Active build 1 or 2 |
| s | Two class-valid spec tokens; empty string means unknown |
| g | Two legacy GS integers, or false for unknown |
| l | GLS1, metadata1, GLS2, metadata2; values may be false, metadata at most 96 bytes |
| o | Four observation epochs: spec1, spec2, GS1, GS2; zero means unknown |
| p | At most two `{skillLineID, rank, specializationSpellID}` entries; false means specialization unknown, zero means no known specialization |
| t | Report publication epoch; not a replacement for component observation times |

Nested arrays reject non-index keys and extra members, preventing hidden inventory/recipe/talent data from being persisted. No profession links, raw equipment, item list, reputation, quest or other personal payload belongs in this store. The native profession link request is entirely transient in GRM.

Verification: GRM `Development/tests/test_personal_ui.py` covers both storage and two isolated Lua 5.1 network endpoints. Collection `EcosystemAudit` exercises existing native inspect/metric consumers. Live-client verification remains separate.
