/**
 * FaceRecognition-Service – Lambda-Funktion
 * -----------------------------------------------------------------------------
 * Modul:   M346 – Cloudlösungen konzipieren und realisieren (GBS St.Gallen)
 * Autor:   Deniz Kurt (mit KI-Unterstützung erstellt, siehe docs/ki-nutzung.md)
 * Datum:   03.12.2026, überarbeitet 17.12.2026
 *
 * Ablauf:
 *   1. Wird durch ein S3-Event (ObjectCreated) im In-Bucket ausgelöst.
 *   2. Ruft Amazon Rekognition "RecognizeCelebrities" für das hochgeladene Foto auf.
 *   3. Gibt die erkannten Personen inkl. MatchConfidence auf der Konsole aus
 *      (sichtbar in CloudWatch Logs).
 *   4. Speichert die vollständige Analyse als JSON-Datei im Out-Bucket
 *      (gleicher Dateiname wie das Foto, Endung .json).
 *
 * Quellen:
 *   - Amazon Rekognition, Recognizing celebrities:
 *     https://docs.aws.amazon.com/rekognition/latest/dg/celebrities.html
 *   - RecognizeCelebrities API-Referenz:
 *     https://docs.aws.amazon.com/rekognition/latest/APIReference/API_RecognizeCelebrities.html
 *   - AWS SDK for JavaScript v3 (Rekognition, S3):
 *     https://docs.aws.amazon.com/AWSJavaScriptSDK/v3/latest/
 *   - Using AWS Lambda with Amazon S3:
 *     https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html
 */

import { RekognitionClient, RecognizeCelebritiesCommand } from "@aws-sdk/client-rekognition";
import { S3Client, PutObjectCommand } from "@aws-sdk/client-s3";

// Clients ausserhalb des Handlers erstellen, damit sie bei "warmen" Aufrufen wiederverwendet werden.
const rekognition = new RekognitionClient({});
const s3 = new S3Client({});

// Name des Out-Buckets wird vom Init-Skript als Umgebungsvariable gesetzt.
const OUT_BUCKET = process.env.OUT_BUCKET;

// Rekognition unterstützt nur JPEG und PNG.
const SUPPORTED_EXTENSIONS = [".jpg", ".jpeg", ".png"];

export const handler = async (event) => {
  if (!OUT_BUCKET) {
    throw new Error("Umgebungsvariable OUT_BUCKET ist nicht gesetzt.");
  }

  const processed = [];

  // Ein S3-Event kann mehrere Records enthalten -> alle nacheinander verarbeiten.
  for (const record of event.Records ?? []) {
    const inBucket = record.s3.bucket.name;
    // Objekt-Keys sind im Event URL-codiert (Leerzeichen als "+").
    const key = decodeURIComponent(record.s3.object.key.replace(/\+/g, " "));

    if (!SUPPORTED_EXTENSIONS.some((ext) => key.toLowerCase().endsWith(ext))) {
      console.warn(`Übersprungen: "${key}" ist kein unterstütztes Bildformat (jpg, jpeg, png).`);
      continue;
    }

    // Rekognition liest das Bild direkt aus dem In-Bucket (kein Download nötig).
    const response = await rekognition.send(
      new RecognizeCelebritiesCommand({
        Image: { S3Object: { Bucket: inBucket, Name: key } },
      })
    );

    // $metadata (HTTP-Infos des SDK) gehört nicht zum Analyse-Resultat.
    const { $metadata, ...analysis } = response;
    const celebrities = analysis.CelebrityFaces ?? [];

    // Übersichtliche Konsolenausgabe (CloudWatch Logs).
    console.log(`Analyse von "${key}": ${celebrities.length} bekannte Person(en) erkannt.`);
    for (const celebrity of celebrities) {
      console.log(`  - ${celebrity.Name}: ${celebrity.MatchConfidence.toFixed(2)} %`);
    }
    console.log(`  Nicht erkannte Gesichter: ${(analysis.UnrecognizedFaces ?? []).length}`);

    // Ergebnis-Datei: "ordner/foto.jpg" -> "ordner/foto.json"
    const resultKey = key.replace(/\.[^./]+$/, "") + ".json";
    const result = {
      sourceBucket: inBucket,
      sourceKey: key,
      analyzedAt: new Date().toISOString(),
      ...analysis,
    };

    await s3.send(
      new PutObjectCommand({
        Bucket: OUT_BUCKET,
        Key: resultKey,
        Body: JSON.stringify(result, null, 2),
        ContentType: "application/json",
      })
    );

    console.log(`Resultat gespeichert: s3://${OUT_BUCKET}/${resultKey}`);
    processed.push(resultKey);
  }

  return { statusCode: 200, processed };
};
