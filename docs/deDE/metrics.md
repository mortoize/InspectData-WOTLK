# Abgeleitete Punkte und Gültigkeit

InspectData kann kompakte Metriken speichern, die von anderen Addons berechnet werden. GearLensScore wird von GearLens produziert und mit seiner Spezifikation, Formelversion, Eingabe-Fingerabdruck und Rechenzeit gespeichert. Der Snapshot behält seine ursprüngliche Lesezeit. PlayerAlias kann das gespeicherte Ergebnis anzeigen und GRM kann es neben seinen eigenen Profilinformationen verwenden.

Zum Beispiel kann ein neuer Ausrüstungs-Snapshot oder ein geänderter Berufsbericht eine zwischengespeicherte Punktzahl ungültig machen, selbst wenn der Spielername unverändert ist. Das alte Ergebnis wird ausgeblendet, wenn sein Fingerabdruck nicht mehr übereinstimmt. Das Scoring-Addon kann dann ein Ergebnis für die neuen Eingaben veröffentlichen. Ein Anbieter überprüft auch seine eigene Formelversion.

Dieser Service hat keine Gang-Scoring-Formel. Das Löschen oder Lesen einer Metrik führt hier nicht zu einer neuen Gangberechnung. Wenn ein Verbraucher keine gültige Metrik hat, kann er ein leeres Feld anzeigen, bis das Scoring-Modul genügend Informationen hat.
