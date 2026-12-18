# Testprotokoll

[← zurück zum README](../README.md)

## Testumgebung

| | |
|---|---|
| **Umgebung** | AWS Academy Learner-Lab, Region `us-east-1` |
| **Client** | Ubuntu 22.04.1 LTS (VM), AWS CLI 2.39.1, jq 1.7.1 |
| **Lambda-Runtime** | Node.js 22.x |
| **Vorgehen** | `./scripts/init.sh`, danach `./scripts/test.sh <Bild>` |

*Tabelle 1: Testumgebung.*

## Übersicht Testfälle

| ID | Testfall | Erwartetes Resultat | Verantwortlich | Ergebnis |
|---|---|---|---|---|
| T1 | Foto mit einer bekannten Person | Person erkannt, MatchConfidence > 90 % | Rostyslav Kulynych | ✅ |
| T2 | Foto mit mehreren bekannten Personen | Alle Personen erkannt und aufgelistet | Rostyslav Kulynych | ✅ |
| T3 | Foto ohne bekannte Person | `CelebrityFaces` leer, Gesicht unter `UnrecognizedFaces` | Deniz Kurt | ✅ |
| T4 | Init- und Test-Skript mehrfach ausführen | Keine Fehler, Komponenten werden aktualisiert | Rostyslav Kulynych | ✅ |

*Tabelle 2: Testfälle mit erwartetem Resultat.*

---

## T1 – Foto mit einer bekannten Person

| | |
|---|---|
| **Testperson** | Rostyslav Kulynych |
| **Testzeitpunkt** | 18.12.2026 18:18 |
| **Testbild** | `test/images/Dwayne_Johnson-1809_(cropped).jpg` (Quelle: Wikimedia Commons) |
| **Befehl** | `./scripts/test.sh "test/images/Dwayne_Johnson-1809_(cropped).jpg"` |

![T1 – Ausgabe des Test-Skripts](images/t1-test-output.webp)

*Abbildung 1: Ausgabe von test.sh. Dwayne Johnson wurde mit 99.99 % erkannt.*

**Fazit:** Die abgebildete Person wurde korrekt als Dwayne Johnson erkannt. Die MatchConfidence liegt bei 99.99 % und damit deutlich über 90 %. Upload, Auslösen der Lambda-Funktion, JSON-Ablage und Download funktionierten ohne Fehler. Der Test ist erfolgreich.

**Massnahmen/Empfehlungen:** Keine.

---

## T2 – Foto mit mehreren bekannten Personen

| | |
|---|---|
| **Testperson** | Rostyslav Kulynych |
| **Testzeitpunkt** | 18.12.2026 18:19 |
| **Testbild** | `test/images/GettyImages-2234412294.jpg` (Quelle: Getty Images, Nr. 2234412294, nur zu Testzwecken) |
| **Befehl** | `./scripts/test.sh test/images/GettyImages-2234412294.jpg` |

![T2 – Ausgabe des Test-Skripts](images/t2-test-output.webp)

*Abbildung 2: Ausgabe von test.sh mit 7 erkannten Personen.*

| Name | MatchConfidence |
|---|---|
| Bas Rutten | 99.96 % |
| Oleksandr Usyk | 99.98 % |
| Mark Kerr | 99.29 % |
| Ryan Bader | 99.98 % |
| Dwayne Johnson | 99.98 % |
| Kevin Drew | 76.00 % |
| Emily Blunt | 99.90 % |

*Tabelle 3: Erkannte Personen in T2.*

**Fazit:** Alle 7 Personen auf dem Gruppenfoto wurden erkannt, es gibt keine nicht erkannten Gesichter. Sechs Treffer haben eine MatchConfidence über 99 %. „Kevin Drew“ wurde nur mit 76 % erkannt und ist damit deutlich unsicherer, möglicherweise eine Fehlerkennung. Der Service verarbeitet mehrere Gesichter in einem Bild korrekt. Der Test ist erfolgreich.

**Massnahmen/Empfehlungen:** Treffer unter 90 % sollten in der Ausgabe als „unsicher“ markiert werden, damit Fehlerkennungen sofort auffallen.

---

## T3 – Foto ohne bekannte Person

| | |
|---|---|
| **Testperson** | Deniz Kurt |
| **Testzeitpunkt** | 18.12.2026 18:04 |
| **Testbild** | `test/images/Floyd-Morris-Remake-1024x879-1.jpg` |
| **Befehl** | `./scripts/test.sh test/images/Floyd-Morris-Remake-1024x879-1.jpg` |

![T3 – Ausgabe des Test-Skripts](images/t3-test-output.png)

*Abbildung 3: Ausgabe von test.sh. Keine bekannte Persönlichkeit erkannt, ein Gesicht unter „Nicht erkannte Gesichter“.*

| Prüfpunkt | Erwartet | Ergebnis |
|---|---|---|
| Upload in In-Bucket | Datei hochgeladen | ✅ |
| Lambda ausgelöst, JSON im Out-Bucket | JSON innerhalb von 100 s vorhanden | ✅ |
| `CelebrityFaces` | leer (0 erkannt) | ✅ |
| `UnrecognizedFaces` | mindestens 1 Gesicht | ✅ (1) |

*Tabelle 4: Prüfpunkte T3.*

**Fazit:** Auf dem Foto wurde keine bekannte Persönlichkeit erkannt. Das Gesicht wurde korrekt unter „Nicht erkannte Gesichter“ aufgeführt. Der Service liefert auch ohne Treffer eine gültige JSON-Datei, und das Test-Skript gibt das Ergebnis verständlich aus. Der Test ist erfolgreich.

**Massnahmen/Empfehlungen:** Keine. Rekognition erkennt nur Personen aus der eigenen Prominenten-Datenbank. Unbekannte Personen werden darum bewusst nicht benannt.

---

## T4 – Mehrfache Ausführung der Skripte

| | |
|---|---|
| **Testperson** | Rostyslav Kulynych |
| **Testzeitpunkt** | 18.12.2026 18:20 |
| **Befehl** | `./scripts/init.sh` erneut ausgeführt, danach `./scripts/test.sh` mit demselben Bild wie in T1 |
| **Ziel** | Nachweis, dass beide Skripte mehrfach fehlerfrei laufen (Kriterium A4) |

![T4 – Erneute Ausführung von init.sh](images/t4-init-rerun.png)

*Abbildung 4: Erneuter Lauf von init.sh. Buckets „existiert bereits“, Lambda-Funktion „aktualisiert“.*

![T4 – Erneute Ausführung von test.sh](images/t4-test-rerun.png)

*Abbildung 5: Erneuter Lauf von test.sh mit demselben Bild. Das alte Resultat wird ersetzt, Ergebnis identisch mit T1.*

| Prüfpunkt | Erwartet | Ergebnis |
|---|---|---|
| Buckets | „Bucket existiert bereits“, kein Fehler | ✅ |
| Lambda | „Lambda-Funktion aktualisiert“ | ✅ |
| Trigger | Berechtigung und Trigger neu gesetzt, kein Konflikt | ✅ |
| test.sh | Neues Resultat, gleiche Person mit 99.99 % | ✅ |

*Tabelle 5: Prüfpunkte für die mehrfache Ausführung.*

**Fazit:** Beide Skripte laufen auch bei mehrfacher Ausführung fehlerfrei. Vorhandene Komponenten werden erkannt und aktualisiert statt doppelt erstellt. Beim ersten Wiederholungslauf von test.sh brach der Upload einmal mit `AWS_IO_SOCKET_TIMEOUT` ab. Das war ein kurzes Netzwerkproblem der VM, der direkt folgende Lauf war erfolgreich. Die Anforderung an die Idempotenz ist erfüllt.

**Massnahmen/Empfehlungen:**
- Die AWS CLI gab beim Prüfen der Buckets einen überflüssigen JSON-Block aus (`"AccessPointAlias": false`, siehe Abbildung 4). **Umgesetzt am 18.12.2026:** Diese Ausgabe wird in `init.sh` und `cleanup.sh` jetzt unterdrückt (Nachweis: Abbildung 6 in der Schlusskontrolle).
- Bei Netzwerkfehlern könnte `test.sh` den Upload automatisch wiederholen.

---

## Schlusskontrolle – frische Installation gemäss README

| | |
|---|---|
| **Testperson** | Deniz Kurt |
| **Testzeitpunkt** | 18.12.2026 18:55 |
| **Vorgehen** | `./scripts/cleanup.sh -y` (alle AWS-Komponenten gelöscht), Repository frisch geklont, danach nur die Befehle aus dem README ausgeführt |
| **Ziel** | Nachweis, dass der Service ohne zusätzliche Schritte gemäss README in Betrieb genommen werden kann (Kriterium A1) |

![Schlusskontrolle – init.sh auf leerem Lab](images/schlusskontrolle-init.png)

*Abbildung 6: init.sh nach dem Löschen aller Komponenten. Buckets und Lambda-Funktion werden neu erstellt, ohne überflüssige JSON-Ausgabe.*

![Schlusskontrolle – test.sh nach frischer Installation](images/schlusskontrolle-test.png)

*Abbildung 7: test.sh nach der frischen Installation. Dwayne Johnson wird mit 99.99 % erkannt, die Dauer bis zum Resultat betrug 11 Sekunden.*

**Fazit:** Nach dem vollständigen Löschen liess sich der Service allein mit den Befehlen aus dem README wieder in Betrieb nehmen. `cleanup.sh -y`, `init.sh` und `test.sh` liefen fehlerfrei. Die Zeitmessung in `test.sh` (Aufgabe 7a) funktioniert. Die Schlusskontrolle ist erfolgreich.

**Massnahmen/Empfehlungen:** Keine.

---

## Gesamtfazit

Der FaceRecognition-Service funktioniert wie gefordert. Alle vier Testfälle waren erfolgreich: Einzelne und mehrere bekannte Personen werden zuverlässig erkannt, unbekannte Gesichter werden korrekt ausgewiesen, und beide Skripte lassen sich mehrfach ausführen. Vom Upload bis zum Resultat vergingen jeweils nur wenige Sekunden; seit dem 18.12.2026 gibt `test.sh` diese Dauer zusätzlich aus (bei der Schlusskontrolle 11 Sekunden). Auch eine frische Installation gemäss README funktionierte ohne zusätzliche Schritte. Verbesserungspotenzial gibt es bei der Ausgabe von unsicheren Treffern (unter 90 %) und bei der automatischen Wiederholung nach Netzwerkfehlern.
