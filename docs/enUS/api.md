# Addon API and callbacks

Consumers use ElvUI[1].InspectData. GetCharacter returns a shared snapshot and its state. Use Request for an addressable unit, and WatchUnit for the one visible player while a tooltip needs it. Release the watch when that view closes. Read GetGroup for the current party or raid.

Treat returned snapshots and group tables as read-only. Register a callback once, handle the relevant UPDATE, ROSTER, PROFESSIONS and PURGED notifications, and unsubscribe when finished. After PURGED, drop derived display caches without immediately rewriting the cleared archive.

A metric provider uses Fingerprint and SetMetric, and a profession provider uses SetProfessions with its source. A metric write for a replaced snapshot is rejected. API.txt in the addon folder lists signatures, lifetimes and input constraints.
