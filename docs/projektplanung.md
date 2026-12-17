# Projektplanung und Aufgabenverteilung

[← zurück zum README](../README.md)

## Team

| Kürzel | Name | GitHub-Benutzer | Hauptverantwortung | Anteil |
|---|---|---|---|---|
| P1 | Deniz Kurt | `1208zhzhz` | Repository, Infrastruktur (Init-, Cleanup-Skript, Konfiguration, Trigger), Lambda-Funktion, README, Testfälle T3–T4, KI-Deklaration | ca. 70 % |
| P2 | Rostyslav Kulynych | `Rostik919` | Erweiterungen in `test.sh` und `cleanup.sh`, Testfälle T1–T2, Gesamtfazit, Schlusskontrolle auf frischem Lab | ca. 30 % |

*Tabelle 1: Teammitglieder und Hauptverantwortung.*

## Aufgaben

| # | Aufgabe | Verantwortlich | Geplant bis | Status |
|---|---|---|---|---|
| 1 | Repository erstellen, Struktur, `.gitignore`, Rostik und Lehrperson einladen | P1 | 03.12. | Repo erledigt, Einladungen offen |
| 2 | Technischer Durchstich: Init-Skript mit Buckets und Lambda | P1 | 05.12. | erledigt (17.12.) |
| 3 | Lambda: Rekognition-Aufruf, Konsolenausgabe und JSON-Ablage | P1 | 08.12. | erledigt (17.12.) |
| 4 | S3-Trigger und Berechtigung im Init-Skript | P1 | 08.12. | erledigt (17.12.) |
| 5 | Kommentare, Autor, Datum und Quellen in allen Code-Dateien | P1 | 10.12. | erledigt (17.12.) |
| 6 | Test-Skript (Upload, Warten, Download, Ausgabe) | P1 | 10.12. | erledigt (17.12.) |
| 7 | Test-Skript lesen und prüfen | P2 | 17.12. | offen |
| 7a | `test.sh`: Dauer vom Upload bis zum Resultat messen und ausgeben | P2 | 17.12. | offen |
| 7b | `cleanup.sh`: Option `-y` zum Löschen ohne Rückfrage | P2 | 17.12. | offen |
| 8 | Cleanup-Skript, Idempotenz beider Skripte | P1 | 12.12. | erledigt (17.12.) |
| 9 | README mit Architektur, Inbetriebnahme, Verwendung | P1 | 15.12. | erledigt (17.12.) |
| 10 | Testfälle T3–T4 durchführen und protokollieren | P1 | 17.12. | offen |
| 11 | Testfälle T1–T2 durchführen und protokollieren | P2 | 17.12. | offen |
| 12 | KI-Deklaration und Probleme nachführen | P1 | 17.12. | offen |
| 13 | Gesamtfazit Testprotokoll | P2 | 18.12. | offen |
| 14 | Schlusskontrolle: Inbetriebnahme gemäss README auf frischem Lab | P2 | 18.12. | offen |
| 15 | Abgabe (Link per Teams an Lehrperson) | P1 | 18.12.2026 | offen |

*Tabelle 2: Aufgaben, Verantwortliche und Termine. «Geplant bis» ist die ursprüngliche Planung, in «Status» steht das tatsächliche Datum.*

## Zeitplan

```mermaid
gantt
    title Projekt M346 FaceRecognition (Planung)
    dateFormat YYYY-MM-DD
    axisFormat %d.%m.
    section Durchstich
    Repo + Init-Skript + Lambda      :a1, 2026-12-03, 3d
    section Entwicklung
    Lambda Rekognition + JSON        :a2, after a1, 4d
    Trigger + Test-Skript            :a3, after a1, 6d
    section Abschluss
    Tests + Protokoll                :a4, 2026-12-15, 3d
    Dokumentation                    :a5, 2026-12-12, 6d
    Abgabe                           :milestone, 2026-12-18, 0d
```

*Abbildung 1: Geplanter Zeitplan bis zur Abgabe am 18.12.2026.*

## Probleme und Kontakt mit Lehrperson

| Datum | Problem | Lösung / Rückmeldung Lehrperson |
|---|---|---|
| TODO | TODO | TODO |

*Tabelle 3: Aufgetretene Probleme.*
