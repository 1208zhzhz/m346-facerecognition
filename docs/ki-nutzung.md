# Deklaration der KI-Nutzung

[← zurück zum README](../README.md)

Für unser Projekt nutzten wir Claude (Anthropic, Chat-Assistent) als Hilfsmittel. Claude unterstützte uns beim Programmieren und beim Schreiben der Dokumentation. Wir übernahmen die Vorschläge nicht einfach unverändert. Wir passten sie an unser Projekt an.

| Bereich | Wobei Claude half | Was wir selbst machten |
|---|---|---|
| Lambda-Funktion | Claude erstellte den Code für die Bildanalyse mit Amazon Rekognition und das Speichern der Resultate als JSON. | Wir ergänzten den Code mit projektbezogenen Angaben und prüften den Ablauf. |
| Skripte | Claude erstellte die ersten Fassungen für Installation, Test und Aufräumen. | Wir passten die Skripte an unsere AWS-Ressourcen an. Wir ergänzten Kommentare und Funktionen. |
| Konfiguration | Claude erstellte eine erste Fassung der Konfigurationsdatei. | Wir trugen die Einstellungen für unser Projekt ein und ergänzten Kommentare. |
| Dokumentation | Claude half mit der Struktur und den ersten Texten für README, Planung und Testprotokoll. | Wir ergänzten die Angaben zu unserem Team, unserem Projekt und unseren Aufgaben. |
| Erweiterungen `test.sh` / `cleanup.sh` | Claude erstellte den Code für die Zeitmessung (7a) und die Option `-y` (7b). | Rostik übernahm den Code, prüfte ihn und testete die Zeitmessung in der VM. |
| Tests | Claude erstellte eine Vorlage für das Testprotokoll und formulierte die Fazits auf Basis unserer Testausgaben. | Wir wählten die Testfälle und Bilder aus, führten alle Tests selbst durch, machten die Screenshots und prüften die Fazits. |
| Fehlersuche | Claude half bei Problemen mit den AWS-Credentials und der Installation von `jq`. | Wir setzten die Lösungen in unserer VM selbst um. |
| Testbilder | Keine KI verwendet. | Wir suchten die Bilder selbst aus. |

## Vorgehen

Zuerst nutzten wir Claude für erste Fassungen von Code und Texten. Danach passten wir die Inhalte an unser Projekt an. Wir prüften die Resultate und führten die Tests selbst durch. Claude entschied nicht über die Testergebnisse.
