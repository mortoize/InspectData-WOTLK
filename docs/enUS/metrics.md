# Derived scores and validity

InspectData can store compact metrics calculated by other addons. GearLensScore is produced by GearLens and stored with its spec, formula version, input fingerprint and computation time. The snapshot keeps its original read time. PlayerAlias can show the stored result and GRM can use it alongside its own profile information.

For example, a new equipment snapshot or changed profession report can invalidate a cached score even when the player name is unchanged. The old result is hidden when its fingerprint no longer matches. The scoring addon can then publish a result for the new inputs. A provider also checks its own formula version.

This service has no gear scoring formula. Clearing or reading a metric does not cause a new gear calculation here. If a consumer has no valid metric, it can show an empty field until the scoring module has enough information.
