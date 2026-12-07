# Snapshot contents and U/C/M

A validated snapshot contains identity, class, race, level, equipped slots, item links with enchant and gem fields, known gem IDs, active talent group and talent ranks. Foreign talent ranks are checked against the three native tree totals. A real zero-point build can be valid. An incomplete talent reply does not become a valid build by guessing the missing ranks.

U means a validated read in this session. C means cached with its original timestamp. M means no usable gear/talent snapshot. For example, a guild member joining your party can start at C and change to U after a successful read. Opening a tooltip does not turn C into U.

U records what was seen at the scan time. Gear changed after that time can differ. The snapshot describes the active build and currently equipped gear. Inactive build gear, bag contents, glyphs and live combat buffs are outside this record.
