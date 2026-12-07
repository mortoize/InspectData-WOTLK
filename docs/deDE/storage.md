# Speicher, Speicherung und Löschung

Das langlebige Archiv verwendet kompakte Strings in ElvUI_InspectDataDB für Gilden-Snapshots, Berufsberichte und Metriken. Der Client lädt SavedVariables in den RAM und schreibt sie auf Logout oder /reload. Der Dienst hält aktuelle Gruppen- und Vordergrunddaten dekodiert. Ein nicht verwandtes Archiv-Lookup kann einen Datensatz bei Bedarf dekodieren, ohne ein zweites permanent dekodiertes Archiv zu führen.

Die /ec-Statistiken zählen gespeicherte Zeichen, Berufsberichte, Metriken und gepackte Nutzlastgröße. Ein 64-KiB-Nutzlastwert schließt beispielsweise die dekodierten Arbeitsdatensätze, Lua-Tabellen und UI-Objekte aus. Es handelt sich weder um eine vollständige Speichermessung noch um die genaue Dateigröße.

Klar gespeicherte Daten entfernen gespeicherte Gildengearz/talents, Berufsberichte und Punkte zusammen. Aktuelle Gruppen-Snapshots bleiben verfügbar. Eine spätere Erfassung kann das Archiv neu aufbauen. Verwenden Sie die Bereinigung, wenn Sie beabsichtigen, die gemeinsam gespeicherten Daten, die von den anderen Modulen verwendet werden, zu verwerfen.
