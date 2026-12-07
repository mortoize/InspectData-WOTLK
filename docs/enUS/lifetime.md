# Group, guild and visitors

In a party or raid, the first successful foreign snapshot is normally reused for the group session. Roster changes can add new members to the queue. There is no continuous polling of each player's equipment. A new group starts fresh reads, and cached guild data can be used while waiting.

A character known to belong to your current guild can have a persistent record keyed by GUID. Non-guild group members are temporary. A non-group visitor can be retained for the foreground inspection or visible tooltip. Replacing or closing that view releases unrelated temporary data.

The archive is scoped to realm and guild. A guild change can replace the old scope with a new one. Guild storage grows with observed guild characters. A saved record can still be useful while that character is offline, with the original timestamp and C state.
