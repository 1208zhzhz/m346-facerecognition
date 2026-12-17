# Testprotokoll

[← zurück zum README](../README.md)

## Testumgebung

| | |
|---|---|
| **Umgebung** | AWS Academy Learner-Lab, Region `us-east-1` |
| **Client** | `<z. B. Ubuntu 24.04 (WSL)>`, AWS CLI `<Version>` |
| **Lambda-Runtime** | Node.js 22.x |
| **Vorgehen** | `./scripts/init.sh`, danach `./scripts/test.sh <Bild>` |

*Tabelle 1: Testumgebung.*

## Übersicht Testfälle

| ID | Testfall | Erwartetes Resultat | Verantwortlich | Ergebnis |
|---|---|---|---|---|
| T1 | Foto mit einer bekannten Person | Person erkannt, MatchConfidence > 90 % | Rostik | `<✅ / ❌>` |
| T2 | Foto mit mehreren bekannten Personen | Alle Personen erkannt und aufgelistet | Rostik | `<✅ / ❌>` |
| T3 | Foto ohne bekannte Person | `CelebrityFaces` leer, Gesicht unter `UnrecognizedFaces` | Deniz | `<✅ / ❌>` |
| T4 | Init- und Test-Skript mehrfach ausführen | Keine Fehler, Komponenten werden aktualisiert | Deniz | `<✅ / ❌>` |

*Tabelle 2: Testfälle mit erwartetem Resultat.*

---

## T1 – Foto mit einer bekannten Person

| | |
|---|---|
| **Testperson** | Rostik |
| **Testzeitpunkt** | `<TT.MM.2026 HH:MM>` |
| **Testbild** | `test/images/<datei>.jpg` (Quelle: `<Link Wikimedia Commons>`) |
| **Befehl** | `./scripts/test.sh test/images/<datei>.jpg` |

![T1 – Ausgabe des Test-Skripts](images/t1-test-output.png)

*Abbildung 1: Ausgabe von test.sh. Die Person `<Name>` wurde mit `<xx.xx>` % erkannt.*

**Fazit:** `<Wurde die Person korrekt erkannt? Wie hoch ist die MatchConfidence? Erfüllt / nicht erfüllt?>`

**Massnahmen/Empfehlungen:** `<z. B. keine / Bild mit höherer Auflösung verwenden>`

---

## T2 – Foto mit mehreren bekannten Personen

| | |
|---|---|
| **Testperson** | Rostik |
| **Testzeitpunkt** | `<TT.MM.2026 HH:MM>` |
| **Testbild** | `test/images/<datei>.jpg` (Quelle: `<Link>`) |
| **Befehl** | `./scripts/test.sh test/images/<datei>.jpg` |

![T2 – Ausgabe des Test-Skripts](images/t2-test-output.png)

*Abbildung 2: Ausgabe von test.sh mit mehreren erkannten Personen.*

**Fazit:** `<…>`

**Massnahmen/Empfehlungen:** `<…>`

---

## T3 – Foto ohne bekannte Person

| | |
|---|---|
| **Testperson** | Deniz Kurt |
| **Testzeitpunkt** | `<TT.MM.2026 HH:MM>` |
| **Testbild** | `test/images/<datei>.jpg` (z. B. eigenes Foto mit Einverständnis) |
| **Befehl** | `./scripts/test.sh test/images/<datei>.jpg` |

![T3 – Ausgabe des Test-Skripts](images/t3-test-output.png)

*Abbildung 3: Keine bekannte Persönlichkeit erkannt, ein Gesicht unter „Nicht erkannte Gesichter“.*

**Fazit:** `<…>`

**Massnahmen/Empfehlungen:** `<…>`

---

## T4 – Mehrfache Ausführung der Skripte

| | |
|---|---|
| **Testperson** | Deniz Kurt |
| **Testzeitpunkt** | `<TT.MM.2026 HH:MM>` |
| **Befehl** | `./scripts/init.sh` 2× nacheinander, danach `./scripts/test.sh` 2× |

![T4 – Zweite Ausführung von init.sh](images/t4-init-rerun.png)

*Abbildung 4: Zweiter Lauf von init.sh – Buckets „existiert bereits“, Lambda „aktualisiert“.*

**Fazit:** `<…>`

**Massnahmen/Empfehlungen:** `<…>`

---

## Gesamtfazit

`<2–4 Sätze: Funktioniert der Service wie gefordert? Was ist aufgefallen (z. B. Dauer bis zum Resultat, Erkennungsqualität bei kleinen Gesichtern)? Was könnte verbessert werden?>`
