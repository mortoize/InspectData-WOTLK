# One queue and priorities

The service schedules automatic reads through one native NotifyInspect queue. Requests for the same character share one queue entry. A normal Inspect gets priority. An eligible foreground request or the active tooltip can be served ahead of background work. Automatic work waits in combat and uses the game's inspectability checks.

The scheduler spaces requests at least three seconds apart. A pending request can time out after seven seconds, and background work can retry later. An unreachable group member does not prevent the service from moving on to reachable members. The worker stops when it has no pending work.

Responses are tied to the original GUID and validated before publication. For example, hovering Alice and then Bob cannot attach Alice's late reply to Bob. A changed target, incomplete item data or mismatched talent totals can require a later read.
