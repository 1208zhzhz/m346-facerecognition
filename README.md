# FaceRecognition-Service – M346 Projekt

Cloud-Service zur Erkennung bekannter Persönlichkeiten auf Fotos mit **AWS S3**, **AWS Lambda (Node.js)** und **Amazon Rekognition**.

| | |
|---|---|
| **Modul** | M346 – Cloudlösungen konzipieren und realisieren |
| **Schule** | GBS St.Gallen |
| **Team** | Deniz Kurt ([@1208zhzhz](https://github.com/1208zhzhz)), Rostyslav Kulynych ([@Rostik919](https://github.com/Rostik919)) |
| **Stand** | Abgeschlossen, Service getestet (siehe [Testprotokoll](docs/testprotokoll.md)) |
| **Abgabe** | 18.12.2026 |

## Inhaltsverzeichnis

1. [Ausgangslage](#1-ausgangslage)
2. [Architektur](#2-architektur)
3. [Repository-Struktur](#3-repository-struktur)
4. [Voraussetzungen](#4-voraussetzungen)
5. [Inbetriebnahme](#5-inbetriebnahme)
6. [Verwendung](#6-verwendung)
7. [Aufräumen](#7-aufräumen)
8. [Weitere Dokumentation](#8-weitere-dokumentation)
9. [Quellen](#9-quellen)

## 1. Ausgangslage

Im Projekt des Moduls 346 soll ein Cloud-Service gebaut werden, der auf Fotos automatisch bekannte Persönlichkeiten erkennt. Wird ein Foto in einen S3-Bucket hochgeladen, analysiert eine Lambda-Funktion das Bild mit der Rekognition-Funktion `RecognizeCelebrities` und legt das Resultat als JSON-Datei in einem zweiten Bucket ab.

Der ganze Service lässt sich mit einem Init-Skript (Infrastructure as Code) im **AWS Learner-Lab** installieren und mit einem Test-Skript prüfen.

## 2. Architektur

```mermaid
flowchart LR
    U["Linux-Client<br/>test.sh"] -- "1. Foto hochladen" --> IN[("S3 In-Bucket")]
    IN -- "2. Trigger<br/>ObjectCreated" --> L["Lambda-Funktion<br/>Node.js"]
    L -- "3. RecognizeCelebrities" --> R["Amazon Rekognition"]
    R -- "4. Namen + MatchConfidence" --> L
    L -- "5. Resultat als JSON" --> OUT[("S3 Out-Bucket")]
    L -. "Konsolenausgabe" .-> CW["CloudWatch Logs"]
    OUT -- "6. JSON herunterladen" --> U
```

*Abbildung 1: Ablauf einer Analyse. Durchgezogene Pfeile = Datenfluss, gestrichelt = Logging.*

| Komponente | AWS-Dienst | Aufgabe |
|---|---|---|
| In-Bucket | Amazon S3 | Nimmt die Fotos entgegen (`.jpg`, `.jpeg`, `.png`) und löst die Lambda-Funktion aus |
| Lambda-Funktion | AWS Lambda (Node.js 22) | Ruft Rekognition auf, gibt Resultat auf Konsole aus, speichert JSON |
| Rekognition | Amazon Rekognition | Erkennt bekannte Persönlichkeiten (`RecognizeCelebrities`) |
| Out-Bucket | Amazon S3 | Speichert die vollständigen Analyse-Resultate als JSON |
| LabRole | AWS IAM | Vorgegebene Rolle im Learner-Lab, gibt Lambda Zugriff auf S3, Rekognition und CloudWatch |

*Tabelle 1: Verwendete AWS-Komponenten.*

**Namensgebung:** Bucket-Namen müssen weltweit eindeutig sein. Darum wird die AWS-Account-ID angehängt, z. B. `m346-facerec-in-123456789012`. Alle Namen sind in [`config/config.env`](config/config.env) einstellbar.

## 3. Repository-Struktur

```text
.
├── README.md               Einstiegspunkt der Dokumentation
├── .gitignore              Dateien, die nicht ins Repository gehören
├── .gitattributes          Zeilenenden (LF) für Linux-Skripte
├── config/
│   └── config.env          Namen und Einstellungen aller Komponenten
├── lambda/
│   └── index.mjs           Code der Lambda-Funktion
├── scripts/
│   ├── common.sh           Gemeinsame Funktionen der Skripte
│   ├── init.sh             Installiert alle Komponenten (IaC)
│   ├── test.sh             Lädt ein Foto hoch und zeigt das Resultat
│   └── cleanup.sh          Löscht alle Komponenten
├── test/
│   ├── images/             Testbilder
│   └── results/            Heruntergeladene JSON-Resultate
└── docs/
    ├── images/             Screenshots für die Dokumentation
    ├── testprotokoll.md    Testfälle und Testprotokolle
    ├── projektplanung.md   Aufgabenverteilung und Zeitplan
    └── ki-nutzung.md       Deklaration der KI-Nutzung
```

## 4. Voraussetzungen

| Was | Prüfen mit | Installation (Ubuntu/Debian) |
|---|---|---|
| AWS CLI v2 | `aws --version` | [Anleitung AWS](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) |
| zip | `zip -v` | `sudo apt install zip` |
| jq | `jq --version` | `sudo apt install jq` |
| git | `git --version` | `sudo apt install git` |

*Tabelle 2: Benötigte Programme auf dem Linux-Client.*

### AWS Learner-Lab verbinden

1. Im AWS Academy Learner-Lab auf **Start Lab** klicken und warten, bis der Punkt grün ist.
2. **AWS Details** → **AWS CLI: Show** → den ganzen Block kopieren.
3. Inhalt in `~/.aws/credentials` einfügen (Datei ersetzen):
   ```bash
   mkdir -p ~/.aws
   nano ~/.aws/credentials
   ```
4. Verbindung prüfen:
   ```bash
   aws sts get-caller-identity
   ```

> **Hinweis:** Die Credentials laufen nach Ablauf der Lab-Session ab (ca. 4 Stunden) und müssen dann neu kopiert werden.

## 5. Inbetriebnahme

```bash
git clone https://github.com/1208zhzhz/m346-facerecognition.git
cd m346-facerecognition
chmod +x scripts/*.sh
./scripts/init.sh
```

Das Init-Skript
1. erstellt In-Bucket und Out-Bucket (falls nicht vorhanden),
2. packt `lambda/index.mjs` und erstellt bzw. aktualisiert die Lambda-Funktion,
3. erlaubt S3 den Aufruf der Lambda-Funktion und richtet den Trigger ein,
4. gibt am Schluss die Namen aller Komponenten aus.

Das Skript kann **beliebig oft** ausgeführt werden. Bereits vorhandene Komponenten werden übernommen bzw. aktualisiert.

> **Hinweis:** Wer keinen eigenen Linux-Client hat, kann alles in der **AWS CloudShell** ausführen (in der AWS-Konsole oben auf das Terminal-Symbol). Dort sind AWS CLI, git, zip und jq bereits installiert und die Zugangsdaten gesetzt.

**Andere Namen verwenden** (ohne Datei-Anpassung):

```bash
PROJECT_PREFIX=team7 ./scripts/init.sh
PROJECT_PREFIX=team7 ./scripts/test.sh
```

## 6. Verwendung

### Mit dem Test-Skript

```bash
./scripts/test.sh test/images/<foto>.jpg
```

Ohne Parameter wird das erste Bild aus `test/images/` verwendet. Das Skript lädt das Foto hoch, wartet auf die Analyse, speichert das JSON in `test/results/` und gibt die erkannten Personen sowie die Dauer bis zum Resultat aus (Beispiel):

```text
==================== Erkannte Persönlichkeiten ====================
  Name                                MatchConfidence
  ----------------------------------- ---------------
  Dwayne Johnson                       99.99 %
-------------------------------------------------------------------
  Erkannt: 1   |   Nicht erkannte Gesichter: 0
  Dauer vom Upload bis zum Resultat: 3 Sekunden
===================================================================
```

### Manuell

```bash
aws s3 cp foto.jpg s3://<In-Bucket>/
aws s3 cp s3://<Out-Bucket>/foto.json .
```

Die Konsolenausgabe der Lambda-Funktion ist in CloudWatch sichtbar:

```bash
aws logs tail /aws/lambda/m346-facerec-lambda --since 10m
```

### Aufbau der JSON-Datei

| Feld | Bedeutung |
|---|---|
| `sourceBucket`, `sourceKey` | Herkunft des analysierten Fotos |
| `analyzedAt` | Zeitpunkt der Analyse (UTC) |
| `CelebrityFaces[].Name` | Name der erkannten Person |
| `CelebrityFaces[].MatchConfidence` | Erkennungssicherheit in Prozent |
| `CelebrityFaces[].Urls` | Weiterführende Links (z. B. Wikidata) |
| `CelebrityFaces[].Face` | Position des Gesichts im Bild (BoundingBox) |
| `UnrecognizedFaces` | Gesichter, die keiner bekannten Person zugeordnet wurden |

*Tabelle 3: Wichtigste Felder der Resultat-Datei.*

## 7. Aufräumen

```bash
./scripts/cleanup.sh       # mit Rückfrage
./scripts/cleanup.sh -y    # ohne Rückfrage
```

Löscht beide Buckets inkl. Inhalt, die Lambda-Funktion und die Log-Gruppe.

## 8. Weitere Dokumentation

- [Testprotokoll](docs/testprotokoll.md)
- [Projektplanung und Aufgabenverteilung](docs/projektplanung.md) (Deniz Kurt ca. 70 %, Rostik ca. 30 %)
- [Deklaration KI-Nutzung](docs/ki-nutzung.md)

## 9. Quellen

- [Amazon Rekognition – Recognizing celebrities](https://docs.aws.amazon.com/rekognition/latest/dg/celebrities.html)
- [RecognizeCelebrities API-Referenz](https://docs.aws.amazon.com/rekognition/latest/APIReference/API_RecognizeCelebrities.html)
- [Using AWS Lambda with Amazon S3](https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html)
- [AWS CLI Command Reference](https://docs.aws.amazon.com/cli/latest/reference/)
- [AWS SDK for JavaScript v3](https://docs.aws.amazon.com/AWSJavaScriptSDK/v3/latest/)
- [Mermaid – Flowchart-Syntax](https://mermaid.js.org/syntax/flowchart.html)
- [Amazon S3 – Regeln für Bucket-Namen](https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucketnamingrules.html)
- Projektauftrag M346 2026, GBS St.Gallen
