# Eine Warteschlange und Prioritäten

Die Service-Zeitpläne lesen automatisch durch eine native NotifyInspect-Warteschlange. Anfragen für dasselbe Zeichen teilen sich einen Warteschlangeneintrag. Eine normale Inspektion hat Priorität. Eine berechtigte Vordergrundanfrage oder der aktive Tooltip können vor Hintergrundarbeiten bereitgestellt werden. Automatische Arbeit wartet im Kampf und nutzt die Überprüfungen der Inspektionsfähigkeit des Spiels.

Der Scheduler fordert einen Abstand von mindestens drei Sekunden. Eine ausstehende Anfrage kann nach sieben Sekunden ausfallen, und Hintergrundarbeiten können später wiederholt werden. Ein unerreichbares Gruppenmitglied verhindert nicht, dass der Dienst zu erreichbaren Mitgliedern weitergeht. Der Arbeiter stoppt, wenn er keine anstehende Arbeit hat.

Die Antworten sind an die ursprüngliche GUID gebunden und vor der Veröffentlichung validiert. Zum Beispiel kann das Schweben von Alice und dann Bob die späte Antwort von Alice nicht an Bob anhängen. Ein geändertes Ziel, unvollständige Item-Daten oder nicht übereinstimmende Talentsummen können eine spätere Lektüre erfordern.
