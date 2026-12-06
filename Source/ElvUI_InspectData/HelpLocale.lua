local A = ElvUI[1].InspectData
if not A then return end
local E = ElvUI[1]
local topics = {
    {id="start", en="Purpose and first use", hu="Cél és első használat", enText=[=[
InspectData is the shared character-data service for the original WoW 3.3.5a ElvUI addon suite. Install ElvUI_InspectData beside ElvUI in Interface/AddOns and enable both at character selection. It can run on its own. GearLens, GRM and PlayerAlias use it when installed.

Open /ec -> Mortoize’s InspectData to control automatic capture, check archive statistics or clear saved records. Use /inspectdatahelp to open this guide in the ElvUI configuration. English and Magyar select the module language.

For a first test, inspect a reachable guild member normally. A successful read can populate the guild archive and supply a snapshot to other modules. With GearLens, look for the status and score on the inspected character. InspectData itself provides the input and leaves scoring and presentation to its consumers.
]=], huText=[=[
Az InspectData az eredeti WoW 3.3.5a ElvUI-kiegészítőinek közös karakteradat-szolgáltatása. Az ElvUI_InspectData az ElvUI mellett külön mappába kerüljön az Interface/AddOns alatt. Engedélyezd mindkettőt a karakterválasztón. Önállóan is fut. A GearLens, a GRM és a PlayerAlias telepítés esetén használja.

Az /ec -> Mortoize’s InspectData alatt szabályozhatod az automatikus gyűjtést, megnézheted az archívum statisztikáit és ürítheted a mentést. A /inspectdatahelp ezt az ElvUI konfigurációba épített útmutatót nyitja meg. A Nyelv választó az English és Magyar nyelv között vált.

Első próbához inspectelj kézzel egy elérhető guildtagot. A sikeres beolvasás bekerülhet a guildarchívumba, és pillanatképet adhat a többi modulnak. GearLens mellett keresd az állapotjelzést és a pontszámot az inspectelt karakteren. Az InspectData a bemenetet biztosítja, a pontozást és a megjelenítést a fogyasztók végzik.
]=]},
    {id="sources", en="Capture sources and switches", hu="Adatforrások és kapcsolók", enText=[=[
In /ec, Party and raid members controls background capture for the current group. On guild target and On guild mouseover control the corresponding guild-member events. All three automatic sources are enabled by default. Choose them independently. For example, turn off guild mouseover and leave group capture on if you want fewer background requests while moving the mouse over players.

These switches govern the named automatic sources. A normal manual Inspect and explicit consumer requests have their own paths. A tooltip may temporarily ask for the particular player it displays, even outside the guild. The service never walks through the whole guild roster or looks for nearby strangers.

A request needs an addressable unit the client can inspect. An offline name in a roster can refer to cached data, but a name alone cannot start a fresh inspect.
]=], huText=[=[
Az /ec-ben a Party és raid tagok kapcsoló az aktuális csoport háttérgyűjtését kezeli. A Guildtag kijelölésekor és a Guildtag egér alá kerülésekor az adott guildesemények gyűjtését kapcsolja. Alapból mindhárom forrás aktív. Külön állíthatók. Ha például a játékosok fölé mozgatott egér miatt kevesebb háttérkérést szeretnél, kapcsold ki a guild mouseovert, a csoportgyűjtést pedig hagyd bekapcsolva.

A kapcsolók a megnevezett automatikus forrásokra vonatkoznak. A kézi Inspect és a fogyasztók kifejezett kérései külön úton futnak. Egy tooltip átmenetileg lekérheti a konkrét játékost, akit éppen mutat, akár guilden kívülről is. A szolgáltatás nem járja végig a teljes guildlistát, és nem keres környékbeli idegeneket.

A kéréshez elérhető, a kliens által inspectelhető egység szükséges. Egy offline rosternévhez tartozhat mentett adat, de a név önmagában nem indít új inspectet.
]=]},
    {id="queue", en="One queue and priorities", hu="Közös sor és elsőbbség", enText=[=[
The service schedules automatic reads through one native NotifyInspect queue. Requests for the same character share one queue entry. A normal Inspect gets priority. An eligible foreground request or the active tooltip can be served ahead of background work. Automatic work waits in combat and uses the game's inspectability checks.

The scheduler spaces requests at least three seconds apart. A pending request can time out after seven seconds, and background work can retry later. An unreachable group member does not prevent the service from moving on to reachable members. The worker stops when it has no pending work.

Responses are tied to the original GUID and validated before publication. For example, hovering Alice and then Bob cannot attach Alice's late reply to Bob. A changed target, incomplete item data or mismatched talent totals can require a later read.
]=], huText=[=[
A szolgáltatás az automatikus olvasásokat egy közös natív NotifyInspect soron ütemezi. Azonos karakterhez a kérések egy sorbejegyzést használnak. A kézi Inspect elsőbbséget kap. A kifejezetten megnyitott inspect vagy aktív tooltip adata a háttérmunkát megelőzheti. Az automatikus olvasás harcban vár, és a játék inspectelhetőségi ellenőrzését használja.

A kérések között legalább három másodperc telik el. A függő kérés hét másodperc után lejárhat, a háttérmunka később újrapróbálkozhat. Egy elérhetetlen csoporttag mellett a szolgáltatás a többi elérhető taggal folytathatja. Ha elfogy a függő munka, az ütemező leáll.

A választ az eredeti GUID-hoz köti, és közzététel előtt ellenőrzi. Ha például Alice után Bob fölé viszed az egeret, Alice késő válaszát nem rendeli Bobhoz. Célpontváltás, hiányos itemadat vagy eltérő talentösszeg újabb olvasást igényelhet.
]=]},
    {id="records", en="Snapshot contents and U/C/M", hu="Pillanatkép és U/C/M", enText=[=[
A validated snapshot contains identity, class, race, level, equipped slots, item links with enchant and gem fields, known gem IDs, active talent group and talent ranks. Foreign talent ranks are checked against the three native tree totals. A real zero-point build can be valid. An incomplete talent reply does not become a valid build by guessing the missing ranks.

U means a validated read in this session. C means cached with its original timestamp. M means no usable gear/talent snapshot. For example, a guild member joining your party can start at C and change to U after a successful read. Opening a tooltip does not turn C into U.

U records what was seen at the scan time. Gear changed after that time can differ. The snapshot describes the active build and currently equipped gear. Inactive build gear, bag contents, glyphs and live combat buffs are outside this record.
]=], huText=[=[
Az ellenőrzött pillanatkép tartalmazza a karakterazonosítót, kasztot, fajt, szintet, viselt slotokat, enchant- és gemmezős item linkeket, ismert gemazonosítókat, az aktív talentcsoportot és a talentrangokat. Más karakter talentrangjait a három natív talentfa összpontjával veti össze. A valóban nulla pontos build érvényes lehet. Hiányos válasznál nem egészíti ki találgatással a rangokat.

Az U a munkamenetben ellenőrzött olvasás. A C az eredeti időponttal mentett adat. Az M azt jelzi, hogy nincs használható gear- és talentpillanatkép. Egy partyba belépő guildtag például indulhat C állapotban, amely sikeres beolvasás után U-ra vált. A tooltip megnyitásától a C nem lesz U.

Az U a beolvasáskor látott állapotot jelenti. Az azóta lecserélt gear eltérhet. A pillanatkép az aktív buildet és a viselt felszerelést írja le. Az inaktív build gearje, a táska tartalma, a glyphek és a harci buffok nem részei a rekordnak.
]=]},
    {id="lifetime", en="Group, guild and visitors", hu="Csoport, guild és vendégek", enText=[=[
In a party or raid, the first successful foreign snapshot is normally reused for the group session. Roster changes can add new members to the queue. There is no continuous polling of each player's equipment. A new group starts fresh reads, and cached guild data can be used while waiting.

A character known to belong to your current guild can have a persistent record keyed by GUID. Non-guild group members are temporary. A non-group visitor can be retained for the foreground inspection or visible tooltip. Replacing or closing that view releases unrelated temporary data.

The archive is scoped to realm and guild. A guild change can replace the old scope with a new one. Guild storage grows with observed guild characters. A saved record can still be useful while that character is offline, with the original timestamp and C state.
]=], huText=[=[
Partyban vagy raidben a másik karakter első sikeres pillanatképét általában a csoport munkamenetében újrahasználja. A roster változásakor az új tagok sorba kerülhetnek. A tagok felszerelését nem figyeli folyamatosan. Új csoportnál új olvasás indulhat, közben elérhető lehet a mentett guildadat.

Az aktuális guildhez tartozó karakter GUID alapján tartós rekordot kaphat. A guilden kívüli csoporttag adata átmeneti. A csoporton kívüli vendég adata a megnyitott inspecthez vagy látható tooltiphez kötődhet. A nézet cseréje vagy bezárása felszabadítja a hozzá már nem tartozó ideiglenes adatokat.

Az archívum realmhez és guildhez kötött. Guildváltáskor az új hatókör átveheti a régi helyét. A mentés az észlelt guildkarakterek számával nő. Offline karakternél is használható a korábbi adat az eredeti időponttal és C állapottal.
]=]},
    {id="profession", en="Profession evidence", hu="Szakmaadat és forrás", enText=[=[
A foreign inspect does not return profession ranks. A consumer can submit known ranks with a source and timestamp. GRM can report the logged-in character's known skills. For example, a confirmed Jewelcrafting 450 report can support applicable GearLens perks. A Guild Note saying JC is useful display information, but it does not establish rank 450.

Each report is a complete map from its source at the reported time. An explicit empty map means the provider reported no applicable skills. A missing report is unknown. The profession timestamp is separate from the inspect timestamp and does not advance the snapshot to U.

A consumer can use gear evidence as a hint, such as a profession-only enhancement. A GearLens estimate from this evidence does not become an InspectData profession report. Read the profession field in the consuming module to see how that module presents its sources.
]=], huText=[=[
Másik karakter inspectje nem ad szakmarangot. A fogyasztó forrással és időponttal átadhat ismert rangokat. A GRM jelentheti a bejelentkezett karakter ismert szakmáit. Az igazolt Jewelcrafting 450 például alapot adhat a GearLens megfelelő szakmabónuszához. A Guild Note-ban szereplő JC használható felirat, de nem igazol 450-es rangot.

Egy jelentés a forrás teljes ranglistája a jelentés időpontjában. A kifejezetten üres jelentés szerint a forrás nem jelentett alkalmazható szakmát. A hiányzó jelentés ismeretlent jelent. A szakma időpontja külön áll az inspectétől, és nem változtatja U-ra a pillanatképet.

A fogyasztó használhat felszerelésből származó támpontot, például szakmához kötött fejlesztést. A GearLens ebből származó becslése nem lesz InspectData szakmajelentés. A megjelenítő modul szakmamezője mutatja, hogyan jeleníti meg a saját forrásait.
]=]},
    {id="metrics", en="Derived scores and validity", hu="Számított pontok érvényessége", enText=[=[
InspectData can store compact metrics calculated by other addons. GearLensScore is produced by GearLens and stored with its spec, formula version, input fingerprint and computation time. The snapshot keeps its original read time. PlayerAlias can show the stored result and GRM can use it alongside its own profile information.

For example, a new equipment snapshot or changed profession report can invalidate a cached score even when the player name is unchanged. The old result is hidden when its fingerprint no longer matches. The scoring addon can then publish a result for the new inputs. A provider also checks its own formula version.

This service has no gear scoring formula. Clearing or reading a metric does not cause a new gear calculation here. If a consumer has no valid metric, it can show an empty field until the scoring module has enough information.
]=], huText=[=[
Az InspectData tárolhat más addon által kiszámolt tömör metrikát. A GearLensScore-t a GearLens készíti. A score a speccel, képletverzióval, a bemenet lenyomatával és a számítás idejével együtt kerül a tárba. A pillanatkép megtartja az eredeti olvasási idejét. A PlayerAlias megjelenítheti a mentett eredményt, a GRM pedig a saját profiladatai mellett használhatja.

Egy új felszerelési pillanatkép vagy változó szakmajelentés érvénytelenítheti a mentett score-t akkor is, ha a játékos neve azonos. Eltérő lenyomatnál a régi eredmény elrejtődik. A pontozó addon ezután az új bemenethez adhat eredményt. A szolgáltató a saját képletverzióját is ellenőrzi.

A szolgáltatásnak nincs saját pontozási képlete. Metrika olvasása vagy törlése itt nem indít új pontszámítást. A fogyasztó üresen hagyhatja a mezőt, amíg a pontozó modulnak nincs elég adata érvényes eredményhez.
]=]},
    {id="storage", en="Memory, storage and clearing", hu="Memória, mentés és törlés", enText=[=[
The durable archive uses compact strings in ElvUI_InspectDataDB for guild snapshots, profession reports and metrics. The client loads SavedVariables into RAM and writes them on logout or /reload. The service keeps current group and foreground data decoded. An unrelated archive lookup can decode one record on demand without keeping a second permanent decoded archive.

The /ec statistics count saved characters, profession reports, metrics and packed payload size. For example, a 64 KiB payload figure excludes the decoded working records, Lua tables and UI objects. It is neither a full memory measurement nor the exact file size.

Clear saved data removes saved guild gear/talents, profession reports and scores together. Current group snapshots remain available. A later capture can rebuild the archive. Use the purge when you intend to discard the shared saved data used by the other modules.
]=], huText=[=[
A tartós archívum az ElvUI_InspectDataDB-ben tömör szövegként tárolja a guildpillanatképeket, szakmajelentéseket és metrikákat. A kliens a SavedVariables adatokat memóriába tölti, és kilépéskor vagy /reload alatt írja ki. Az aktuális csoport és az előtér adatai kibontva maradnak. Más mentett karakter lekérésénél egy rekordot bont ki szükség szerint, külön tartós, kibontott archívum nélkül.

Az /ec statisztikája mutatja a mentett karakterek, szakmajelentések és score-ok számát, valamint a tömör adattartalom méretét. A 64 KiB például nem tartalmazza a kibontott munkarekordokat, Lua táblákat és felületi elemeket. Az érték a tömör adatot méri. A teljes memóriaigény és a mentésfájl mérete ettől eltérhet.

A Mentett adatok törlése együtt üríti a mentett guild geart, talentet, szakmajelentést és pontszámot. Az aktuális csoport pillanatképei elérhetők maradnak. Későbbi beolvasás újra feltöltheti az archívumot. Akkor töröld, ha a többi modul által is használt közös mentést szeretnéd eldobni.
]=]},
    {id="api", en="Addon API and callbacks", hu="Addon API és értesítések", enText=[=[
Consumers use ElvUI[1].InspectData. GetCharacter returns a shared snapshot and its state. Use Request for an addressable unit, and WatchUnit for the one visible player while a tooltip needs it. Release the watch when that view closes. Read GetGroup for the current party or raid.

Treat returned snapshots and group tables as read-only. Register a callback once, handle the relevant UPDATE, ROSTER, PROFESSIONS and PURGED notifications, and unsubscribe when finished. After PURGED, drop derived display caches without immediately rewriting the cleared archive.

A metric provider uses Fingerprint and SetMetric, and a profession provider uses SetProfessions with its source. A metric write for a replaced snapshot is rejected. API.txt in the addon folder lists signatures, lifetimes and input constraints.
]=], huText=[=[
A fogyasztók az ElvUI[1].InspectData felületet használják. A GetCharacter közös pillanatképet és állapotot ad. Elérhető egységhez használd a Request hívást, tooltipben az egy látható játékos ideiglenes figyelésére a WatchUnitot. A nézet bezárásakor engedd el a figyelést. A GetGroup az aktuális partyt vagy raidet adja.

A visszaadott pillanatképeket és csoporttáblát kezeld csak olvashatóként. Egyszer regisztrálj callbacket, kezeld a szükséges UPDATE, ROSTER, PROFESSIONS és PURGED értesítést, majd szükség esetén iratkozz le. PURGED után ürítsd a származtatott megjelenítési cache-t az archívum azonnali visszaírása nélkül.

A metrikaszolgáltató a Fingerprint és SetMetric hívást használja. A szakmaforrás SetProfessions hívással, forrásnévvel jelent. Lecserélt pillanatképre küldött score-írás elutasításra kerül. Az addonmappa API.txt fájlja felsorolja az argumentumokat, az élettartamot és a bemeneti feltételeket.
]=]},
    {id="trouble", en="Troubleshooting checklist", hu="Hibaelhárítás", enText=[=[
A group member stays C or M. Check the party/raid capture switch, native inspect range, visibility, combat and whether another manual Inspect is open. Try a normal Inspect when the player is reachable. M can mean incomplete talent or equipment data. It does not mean a missing gem.

A stored score is absent. Verify that GearLens is enabled and has a validated snapshot and a usable profile. New gear or profession evidence can invalidate the old result. A missing profession report is expected unless a consumer supplied it.

The saved count did not grow. Check whether the inspected character belongs to your current guild. Guests use temporary storage, and another read of the same guild character updates that record. Clearing storage may leave a live group result visible, because the purge clears the archive.
]=], huText=[=[
Egy csoporttag C vagy M marad. Ellenőrizd a party/raid gyűjtést, a natív inspecttávolságot, a láthatóságot, a harcot és azt, hogy nyitva van-e másik kézi Inspect. Elérhető játékosnál próbálj kézi inspectet. Az M hiányos talent- vagy gearadatot is jelezhet. Ez az állapot a pillanatképre vonatkozik, nem egy gemre.

Hiányzik a mentett score. Ellenőrizd, hogy a GearLens aktív, van ellenőrzött pillanatkép és használható profil. Új gear vagy szakmaadat érvénytelenítheti a régi eredményt. Szakmajelentés csak akkor lesz, ha egy fogyasztó küldött ilyet.

A mentett darabszám nem nőtt. Nézd meg, hogy az inspectelt karakter az aktuális guildhez tartozik-e. A vendégek átmeneti tárat használnak, ugyanazon guildtag új olvasása pedig a meglévő rekordot frissíti. Törlés után élő csoportadat továbbra is látszhat, mert a művelet az archívumot üríti.
]=]},
}

function A.GetLanguage()
    local language = ElvUI_InspectDataLanguage
    if language == "hu" or language == "en" then return language end
    return "hu"
end

function A.Translate(english, hungarian)
    if A.GetLanguage() == "hu" then return hungarian end
    return english
end

A.HelpTitle = "Mortoize's InspectData"

function A.SetLanguage(value)
    if value ~= "en" and value ~= "hu" then return end
    ElvUI_InspectDataLanguage = value
    local registry=E.Libs and E.Libs.AceConfigRegistry
    if registry then registry:NotifyChange("ElvUI") end
end

function A.HelpPages()
    local pages = {}
    for index,topic in ipairs(topics) do
        pages[index] = {id=topic.id or index, title=A.Translate(topic.en,topic.hu),
            text=A.Translate(topic.enText,topic.huText)}
    end
    return pages
end

SlashCmdList = SlashCmdList or {}
SLASH_ELVUI_INSPECTDATAHELP1 = "/inspectdatahelp"
SlashCmdList.ELVUI_INSPECTDATAHELP = function() A.OpenHelp() end

local english = {
    ["Automatikus inspect"] = "Automatic inspection",
    ["Party és raid tagok"] = "Party and raid members",
    ["Guildtag kijelölésekor"] = "Guild member as target",
    ["Guildtag egér alá kerülésekor"] = "Guild member under mouse",
    ["Mentett adatok törlése"] = "Clear saved data",
    ["Mentett guildkarakterek: "] = "Saved guild characters: ",
    ["Szakmaadatok: "] = "Profession reports: ",
    ["Mentett pontszámok: "] = "Saved scores: ",
    ["Tömör adatok: "] = "Packed data: ",
    ["A tartós tár statisztikája. A méret a tömör adatoké, nem a teljes RAM-használat. A party/raid és az aktuális inspect átmeneti pillanatképei nem részei ennek a mentésnek."] = "Size of packed saved records. Temporary party, raid and current inspect snapshots are stored separately.",
    ["Törli a mentett guild gear/talent adatokat, szakmákat és pontszámokat. Az aktuális csoport pillanatképei megmaradnak; új beolvasásból ismét készülhet mentés."] = "Clear saved guild gear, talents, professions and scores. Current group snapshots remain available.",
}

function A.L(text)
    return A.Translate(english[text] or text, text)
end

function A.LocalizeOptions(node)
    for _, key in ipairs({"name","desc"}) do
        local label = node[key]
        if type(label) == "string" and english[label] then
            node[key] = function() return A.L(label) end
        end
    end
    if node.args then
        for _, child in pairs(node.args) do A.LocalizeOptions(child) end
    end
end
