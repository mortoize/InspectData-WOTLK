# Addon API und Callbacks

Verbraucher verwenden ElvUI[1].InspectData. GetCharacter gibt einen freigegebenen Snapshot und seinen Status zurück. Verwenden Sie Request für eine adressierbare Einheit und WatchUnit für den einen sichtbaren Player, während ein Tooltip ihn benötigt. Lassen Sie die Uhr frei, wenn diese Ansicht geschlossen wird. Lesen Sie GetGroup für die aktuelle Party oder Raid.

Behandeln Sie zurückgegebene Snapshots und Gruppentabellen als schreibgeschützt. Registrieren Sie einmal einen Callback, behandeln Sie die entsprechenden UPDATE-, ROSTER-, PROFESSIONS- und PURGED-Benachrichtigungen und melden Sie sich ab, wenn Sie fertig sind. Nach PURGED, drop-abgeleitete Display-Caches ohne sofort das gelöschte Archiv neu zu schreiben.

Ein metrischer Anbieter verwendet Fingerprint und SetMetric, und ein Berufsanbieter verwendet SetProfessions mit seiner Quelle. Ein Metrik-Write für einen ersetzten Snapshot wird abgelehnt. API.txt listet im Addon-Ordner Signaturen, Lebensdauern und Eingabebeschränkungen auf.
