# Addon API és értesítések

A fogyasztók az ElvUI[1].InspectData felületet használják. A GetCharacter közös pillanatképet és állapotot ad. Elérhető egységhez használd a Request hívást, tooltipben az egy látható játékos ideiglenes figyelésére a WatchUnitot. A nézet bezárásakor engedd el a figyelést. A GetGroup az aktuális partyt vagy raidet adja.

A visszaadott pillanatképeket és csoporttáblát kezeld csak olvashatóként. Egyszer regisztrálj callbacket, kezeld a szükséges UPDATE, ROSTER, PROFESSIONS és PURGED értesítést, majd szükség esetén iratkozz le. PURGED után ürítsd a származtatott megjelenítési cache-t az archívum azonnali visszaírása nélkül.

A metrikaszolgáltató a Fingerprint és SetMetric hívást használja. A szakmaforrás SetProfessions hívással, forrásnévvel jelent. Lecserélt pillanatképre küldött score-írás elutasításra kerül. Az addonmappa API.txt fájlja felsorolja az argumentumokat, az élettartamot és a bemeneti feltételeket.
