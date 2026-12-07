# Memory, storage and clearing

The durable archive uses compact strings in ElvUI_InspectDataDB for guild snapshots, profession reports and metrics. The client loads SavedVariables into RAM and writes them on logout or /reload. The service keeps current group and foreground data decoded. An unrelated archive lookup can decode one record on demand without keeping a second permanent decoded archive.

The /ec statistics count saved characters, profession reports, metrics and packed payload size. For example, a 64 KiB payload figure excludes the decoded working records, Lua tables and UI objects. It is neither a full memory measurement nor the exact file size.

Clear saved data removes saved guild gear/talents, profession reports and scores together. Current group snapshots remain available. A later capture can rebuild the archive. Use the purge when you intend to discard the shared saved data used by the other modules.
