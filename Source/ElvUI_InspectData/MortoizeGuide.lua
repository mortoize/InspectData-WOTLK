-- Generated help index. Body strings are in the optional documentation addon.
local L=_G["ElvUI_InspectData_DocumentationLocale"]
L.guide={order={"installation","start","sources","queue","records","lifetime","profession","metrics","storage","api","trouble","localization"},locales={}}
L.guideDataAddon="ElvUI_InspectData_Documentation"
L.guideState="not-ready"
function L:EnsureGuide()
 if self.guideDataReady then self.guideState="ready";return true end
 if self.guideState=="loading"or self.guideState=="error"then return false end
 if InCombatLockdown and InCombatLockdown()then return false end
 self.guideState="loading"
 local ok,reason
 if LoadAddOn then
  local success,value,err=pcall(LoadAddOn,self.guideDataAddon)
  ok=success and value;reason=success and err or value
 end
 if ok and self.guideDataReady then self.guideState="ready";self.guideError=nil;return true end
 self.guideState="error";self.guideError=tostring(reason or"MISSING");return false
end
local function page(code,id,title)
 return setmetatable({title=title},{__index=function(t,key)
  if key~="text"then return end
  if not L:EnsureGuide()then
   return (L.TextID and L:TextID("HELP")or"Help")..": "..L.guideDataAddon.." ("..tostring(L.guideError or"combat")..")"
  end
  local selected=L.guideBodies[code]or{}
  local value=selected[id]or(L.guideBodies.enUS or{})[id]or""
  rawset(t,"text",value);return value
 end})
end
L.guide.locales["enUS"]={
 ["installation"]=page("enUS","installation","Installation and updates"),
 ["start"]=page("enUS","start","Purpose and first use"),
 ["sources"]=page("enUS","sources","Capture sources and switches"),
 ["queue"]=page("enUS","queue","One queue and priorities"),
 ["records"]=page("enUS","records","Snapshot contents and U/C/M"),
 ["lifetime"]=page("enUS","lifetime","Group, guild and visitors"),
 ["profession"]=page("enUS","profession","Profession evidence"),
 ["metrics"]=page("enUS","metrics","Derived scores and validity"),
 ["storage"]=page("enUS","storage","Memory, storage and clearing"),
 ["api"]=page("enUS","api","Addon API and callbacks"),
 ["trouble"]=page("enUS","trouble","Troubleshooting checklist"),
 ["localization"]=page("enUS","localization","Languages and the EC guide"),
}
L.guide.locales["huHU"]={
 ["installation"]=page("huHU","installation","Telepítés és frissítés"),
 ["start"]=page("huHU","start","Cél és első használat"),
 ["sources"]=page("huHU","sources","Adatforrások és kapcsolók"),
 ["queue"]=page("huHU","queue","Közös sor és elsőbbség"),
 ["records"]=page("huHU","records","Pillanatkép és U/C/M"),
 ["lifetime"]=page("huHU","lifetime","Csoport, guild és vendégek"),
 ["profession"]=page("huHU","profession","Szakmaadat és forrás"),
 ["metrics"]=page("huHU","metrics","Számított pontok érvényessége"),
 ["storage"]=page("huHU","storage","Memória, mentés és törlés"),
 ["api"]=page("huHU","api","Addon API és értesítések"),
 ["trouble"]=page("huHU","trouble","Hibaelhárítás"),
 ["localization"]=page("huHU","localization","Nyelvek és az EC súgó"),
}
L.guide.locales["deDE"]={
 ["installation"]=page("deDE","installation","Installation und Aktualisierungen"),
 ["start"]=page("deDE","start","Zweck und erste Verwendung"),
 ["sources"]=page("deDE","sources","Quellen und Switches erfassen"),
 ["queue"]=page("deDE","queue","Eine Warteschlange und Prioritäten"),
 ["records"]=page("deDE","records","Snapshot-Inhalte und U/C/M"),
 ["lifetime"]=page("deDE","lifetime","Gruppe, Gilde und Besucher"),
 ["profession"]=page("deDE","profession","Berufsnachweise"),
 ["metrics"]=page("deDE","metrics","Abgeleitete Punkte und Gültigkeit"),
 ["storage"]=page("deDE","storage","Speicher, Speicherung und Löschung"),
 ["api"]=page("deDE","api","Addon API und Callbacks"),
 ["trouble"]=page("deDE","trouble","Checkliste zur Fehlerbehebung"),
 ["localization"]=page("deDE","localization","Sprachen und der EG-Leitfaden"),
}
L.guide.locales["frFR"]={
 ["installation"]=page("frFR","installation","Installation et mises à jour"),
 ["start"]=page("frFR","start","Objet et première utilisation"),
 ["sources"]=page("frFR","sources","Sources de capture et interrupteurs"),
 ["queue"]=page("frFR","queue","Une file d'attente et des priorités"),
 ["records"]=page("frFR","records","Contenus de l'image et U/C/M"),
 ["lifetime"]=page("frFR","lifetime","Groupe, guilde et visiteurs"),
 ["profession"]=page("frFR","profession","Preuves professionnelles"),
 ["metrics"]=page("frFR","metrics","Résultats dérivés et validité"),
 ["storage"]=page("frFR","storage","Mémoire, stockage et nettoyage"),
 ["api"]=page("frFR","api","Ajout de l'API et des callbacks"),
 ["trouble"]=page("frFR","trouble","Liste de contrôle pour le dépannage"),
 ["localization"]=page("frFR","localization","Les langues et le guide de la CE"),
}
L.guide.locales["esES"]={
 ["installation"]=page("esES","installation","Instalación y actualizaciones"),
 ["start"]=page("esES","start","Propósito y primer uso"),
 ["sources"]=page("esES","sources","Fuentes y interruptores de captura"),
 ["queue"]=page("esES","queue","Una cola y prioridades"),
 ["records"]=page("esES","records","Contenidos de instantánea y U/C/M"),
 ["lifetime"]=page("esES","lifetime","Grupo, gremio y visitantes"),
 ["profession"]=page("esES","profession","Pruebas de Profesión"),
 ["metrics"]=page("esES","metrics","Partituras y validez derivadas"),
 ["storage"]=page("esES","storage","Memoria, almacenamiento y limpieza"),
 ["api"]=page("esES","api","Addon API y callbacks"),
 ["trouble"]=page("esES","trouble","Lista de verificación para la solución de problemas"),
 ["localization"]=page("esES","localization","Idiomas y guía de la CE"),
}
L.guide.locales["esMX"]={
 ["installation"]=page("esMX","installation","Instalación y actualizaciones"),
 ["start"]=page("esMX","start","Propósito y primer uso"),
 ["sources"]=page("esMX","sources","Fuentes y interruptores de captura"),
 ["queue"]=page("esMX","queue","Una cola y prioridades"),
 ["records"]=page("esMX","records","Contenidos de instantánea y U/C/M"),
 ["lifetime"]=page("esMX","lifetime","Grupo, gremio y visitantes"),
 ["profession"]=page("esMX","profession","Pruebas de Profesión"),
 ["metrics"]=page("esMX","metrics","Partituras y validez derivadas"),
 ["storage"]=page("esMX","storage","Memoria, almacenamiento y limpieza"),
 ["api"]=page("esMX","api","Addon API y callbacks"),
 ["trouble"]=page("esMX","trouble","Lista de verificación para la solución de problemas"),
 ["localization"]=page("esMX","localization","Idiomas y guía de la CE"),
}
L.guide.locales["ruRU"]={
 ["installation"]=page("ruRU","installation","Установка и обновления"),
 ["start"]=page("ruRU","start","Цель и первое использование"),
 ["sources"]=page("ruRU","sources","Захват источников и переключателей"),
 ["queue"]=page("ruRU","queue","Одна очередь и приоритеты"),
 ["records"]=page("ruRU","records","Содержимое Snapshot и U/C/M"),
 ["lifetime"]=page("ruRU","lifetime","Группа, гильдия и посетители"),
 ["profession"]=page("ruRU","profession","Доказательства профессии"),
 ["metrics"]=page("ruRU","metrics","Полученные баллы и валидность"),
 ["storage"]=page("ruRU","storage","Память, хранение и очистка"),
 ["api"]=page("ruRU","api","Addon API и обратные вызовы"),
 ["trouble"]=page("ruRU","trouble","Устранение неполадок контрольный список"),
 ["localization"]=page("ruRU","localization","Языки и руководство ЕС"),
}
L.guide.locales["koKR"]={
 ["installation"]=page("koKR","installation","설치 및 업데이트"),
 ["start"]=page("koKR","start","목적과 첫번째 사용"),
 ["sources"]=page("koKR","sources","캡처 소스 및 스위치"),
 ["queue"]=page("koKR","queue","1개의 큐 및 우선 순위"),
 ["records"]=page("koKR","records","스냅 샷 내용 및 U/C/M"),
 ["lifetime"]=page("koKR","lifetime","그룹, 길드 및 방문자"),
 ["profession"]=page("koKR","profession","직업 증거"),
 ["metrics"]=page("koKR","metrics","점수 및 유효성 평가"),
 ["storage"]=page("koKR","storage","기억, 저장 및 맑게 하기"),
 ["api"]=page("koKR","api","Addon API 및 콜백"),
 ["trouble"]=page("koKR","trouble","문제 해결 체크리스트"),
 ["localization"]=page("koKR","localization","언어 및 EC 가이드"),
}
L.guide.locales["zhCN"]={
 ["installation"]=page("zhCN","installation","安装和更新"),
 ["start"]=page("zhCN","start","目的和首次使用"),
 ["sources"]=page("zhCN","sources","捕获源和开关"),
 ["queue"]=page("zhCN","queue","队列和优先级"),
 ["records"]=page("zhCN","records","快照内容和 U/C/M"),
 ["lifetime"]=page("zhCN","lifetime","团体、盾和访客"),
 ["profession"]=page("zhCN","profession","职业证据"),
 ["metrics"]=page("zhCN","metrics","衍生分数和有效性"),
 ["storage"]=page("zhCN","storage","内存、储存和清除"),
 ["api"]=page("zhCN","api","添加 API 和回调"),
 ["trouble"]=page("zhCN","trouble","解决问题清单"),
 ["localization"]=page("zhCN","localization","语文和欧共体指南"),
}
L.guide.locales["zhTW"]={
 ["installation"]=page("zhTW","installation","安裝和更新"),
 ["start"]=page("zhTW","start","目的和首次使用"),
 ["sources"]=page("zhTW","sources","捕獲源和開關"),
 ["queue"]=page("zhTW","queue","佇列和優先順序"),
 ["records"]=page("zhTW","records","快照內容和 U/C/M"),
 ["lifetime"]=page("zhTW","lifetime","團體、盾和訪客"),
 ["profession"]=page("zhTW","profession","職業證據"),
 ["metrics"]=page("zhTW","metrics","衍生分數和有效性"),
 ["storage"]=page("zhTW","storage","記憶體、儲存和清除"),
 ["api"]=page("zhTW","api","新增 API 和回撥"),
 ["trouble"]=page("zhTW","trouble","解決問題清單"),
 ["localization"]=page("zhTW","localization","語文和歐共體指南"),
}
