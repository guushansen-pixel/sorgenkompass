# Changelog

## 1.6 (code 7) – 2026-12-03

- Neu gebaut mit dem apk-builder-Template vom 2026-12-03: **gemeinsame Sicherung über HealthLog** (ab HealthLog 1.5). Die App schickt einmal am Tag beim Öffnen still ihren Datenstand an HealthLog und kann von dort wiederhergestellt werden (`AppBackup.java`). Am App-Code nichts geändert.

## 1.5 (code 6) – 2026-12-02

- **Eingebaute Spracherkennung (Test):** Kroko-Zipformer Deutsch, Streaming (Banafo, CC BY-SA 4.0) über sherpa-onnx 1.13.8, komplett offline. Einstellungen → Sprache → „Spracherkennung: Google (Standard) / Eingebaut, offline (Test)“. `android-src/KrokoListener.java` liefert dieselben Ereignisse wie der Google-Weg (ready, partial, heard/none); Endpunkte: 1,6 s Pause nach dem Sprechen, 6 s ohne Sprechen, höchstens 40 s. Hört ohne Anlaufzeit des Google-Dienstes zwischen den Stücken (gegen verschluckte Wortanfänge). Schreibt klein ohne Satzzeichen, Satzanfang wird großgeschrieben.
- Modell aus `../second-brain/android-tts/asr-de` (`node toolsetch-voice.mjs` dort, SHA-256 geprüft). APK ~167 MB.

## 1.4 (code 5) – 2026-12-02

- **Health-OS-Tagesbericht:** Sorgenkompass legt den heutigen Export beim Speichern still in HealthLogs Briefkasten (`android-src/HealthOsBridge.java`, Kopie aus `../health-logger`, `window.HealthOS.send`), 1,5 s verzögert, auch einmal beim Start. Ohne HealthLog passiert nichts. Der Wrapper bindet die Klasse ein und macht HealthLog per `<queries>` sichtbar. Nur wenn „An Claude senden“ eingeschaltet ist (Standard aus); Titel nur mit „Stichworte mitschicken“.

## 1.3 (code 4) – 2026-12-01

- **Eingebaute Stimme „Thorsten“** (Piper, CC0) über sherpa-onnx 1.13.8, wie in
  Fundus 2.1: komplett offline, „Automatisch“ wählt Thorsten, die
  Android-Stimmen bleiben wählbar. `ThorstenVoice.java` meldet „spoken“ erst,
  wenn der Ton wirklich zu Ende ist (Abspielposition), damit der Fahrmodus das
  Mikrofon nicht zu früh öffnet. Vorladen beim Start.
- Stimmdateien aus `../second-brain/android-tts` (dort `node toolsetch-voice.mjs`).
  APK ~96 MB, nur arm64. APKs liegen ab jetzt nicht mehr im Repo (`dist/*.apk`
  gitignored).

## v1.2 (code 3) – 2026-11-30

Nach dem Test im Auto: Sprache läuft, aber manchmal fehlen kleine Wortteile.

- Die App sagt erst „Einen Moment …“ und dann „Jetzt sprechen …“ mit einem
  kurzen Ton, sobald das Mikrofon wirklich offen ist. Vorher Gesagtes ging
  bisher verloren. Gilt im Fahrmodus und beim Diktat (Anfang einer Antwort;
  beim Weiterhören nach einer Pause kommt kein Ton).
- Brücke: `listenWith(id, prompt, cue)` und das Ereignis `ready`.

## v1.1 (code 2) – 2026-11-29

Feinschliff nach dem ersten Test im Auto (Sprache "schwergängig": schneidet
ab, versteht Befehle schlecht, Stimme unnatürlich; Optik).

- Zuhören ohne Google-Dialog (SpeechRecognizer, Mikrofon-Berechtigung).
  Lange Antworten über Denkpausen hinweg: Stücke werden zusammengesetzt bis
  "fertig" oder Stille. Live-Anzeige des Gehörten. Gilt auch fürs Diktat.
- Befehle robuster: Füllwörter egal, mehr Varianten, Alternativ-Erkennungen
  werden geprüft (auch für Zahlen, Ja/Nein, Optionen, Themenwahl).
- Stimme: beste installierte deutsche Stimme automatisch, Auswahl, Tempo
  und Probe in den Einstellungen. Fahrmodus liest standardmäßig nur einen
  kurzen Satz je Schritt.
- Neue Optik: Startseite mit Sprach-Knopf oben, Symbolen und Kacheln,
  ruhigere Karten, Fahrmodus mit Zuhör-Anzeige, Diktat-Knopf pulsiert.

## v1.0 (code 1) – 2026-11-25

- Fear Setting, Sorgen-Formel, Kontrollkreis, Gedankenprotokoll als
  geführte Schritte, alles sofort gespeichert.
- Sorgenzeit mit Schnellnotiz, Rückblick mit Quote und Kalibrierung,
  Verlauf, Auswertung, nächste Schritte zum Abhaken.
- Sprache: Diktat an jedem Textfeld, Vorlesen, Fahrmodus (komplett per
  Sprache, auch der Einstieg von der Startseite). Native Sprach-Brücke.
- Optionaler Health-OS-Export (standardmäßig aus), Sicherung als Text.
