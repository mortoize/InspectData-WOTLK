# Memória, mentés és törlés

A tartós archívum az ElvUI_InspectDataDB-ben tömör szövegként tárolja a guildpillanatképeket, szakmajelentéseket és metrikákat. A kliens a SavedVariables adatokat memóriába tölti, és kilépéskor vagy /reload alatt írja ki. Az aktuális csoport és az előtér adatai kibontva maradnak. Más mentett karakter lekérésénél egy rekordot bont ki szükség szerint, külön tartós, kibontott archívum nélkül.

Az /ec statisztikája mutatja a mentett karakterek, szakmajelentések és score-ok számát, valamint a tömör adattartalom méretét. A 64 KiB például nem tartalmazza a kibontott munkarekordokat, Lua táblákat és felületi elemeket. Az érték a tömör adatot méri. A teljes memóriaigény és a mentésfájl mérete ettől eltérhet.

A Mentett adatok törlése együtt üríti a mentett guild geart, talentet, szakmajelentést és pontszámot. Az aktuális csoport pillanatképei elérhetők maradnak. Későbbi beolvasás újra feltöltheti az archívumot. Akkor töröld, ha a többi modul által is használt közös mentést szeretnéd eldobni.
