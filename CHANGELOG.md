# Changelog

## 1.9 (code 10) – 2026-12-22

Durchsicht des ganzen Codes, vor allem Sprache und Daten.

- **Gesprochenes geht nicht mehr verloren:** Wer beim Diktat ■, im Fahrmodus „Weiter“ oder „Stopp“ tippt oder die Seite verlässt, behält das bis dahin Gesagte. Vorher fehlte das laufende Stück.
- Diktat und Vorlesen enden beim Seitenwechsel (vorher blieb das Mikrofon an). Bis zu 25 statt 8 Stücke je Antwort; nach einer Denkpause geht der Satz ohne Komma und Großbuchstaben weiter.
- **„Nicht fertig“** am Satzende beendet die Antwort nicht mehr und wird nicht abgeschnitten. **„Ich mache es nicht“** wird nicht mehr als „Ich mache es“ eingetragen. „Kein Problem“ zählt als Ja.
- Termine: „Montag Morgen“, „heute Morgen“, „nächste Woche Freitag“, „24. Dezember“, „am fünfzehnten“, „in einem Monat“, „am Wochenende“.
- Fahrmodus: „Weiter“ während der Erklärung überspringt nicht mehr die Frage danach. Im Gedankenprotokoll fragt er die Gefühlsstärke ab (vorher still 70 %). Nach drei Fragen ohne Antwort oder im Hintergrund hält er an, statt die Übung leer abzuschließen.
- Daten: Bearbeiten ändert das Abschlussdatum nicht mehr (die Übung tauchte sonst im heutigen STRESS-Export auf). Ein geänderter nächster Schritt ist wieder offen. Unlesbarer Speicher wird unter `sorgenkompass.v1.defekt` aufgehoben. Einspielen fragt nach. Leere, nur angetippte Übungen verschwinden.
- Die Meldung nach dem Kopieren der Sicherung riet, sie in den Health-OS-Chat einzufügen; korrigiert. Regler gelten auch beim Antippen ohne Bewegung. Verlauf: Neuestes zuerst, auch am selben Tag. Die Startseite frischt sich beim Zurückkommen auf.
- Brücke: Modell wird vor dem ersten Zuhören geladen, Stopp gilt auch für gerade erst angefordertes Zuhören, Mikrofonfehler führen nicht mehr in eine Endlosschleife.
- Selbsttest 40/40.

## 1.8 (code 9) – 2026-12-13

- **Eingebaute Spracherkennung ist jetzt Standard** (Kroko, offline), wie schon in Lichtblick 1.4 und Fundus 2.4. Grund: Daniels Gerätetest 1.5 lief gut, und sie hört ohne Neustart-Lücke zwischen den Stücken einer langen Antwort weiter (gegen verschluckte Wortanfänge). Wer in den Einstellungen ausdrücklich „Google“ gewählt hat, behält das. Fehlt das Modell in der APK, nimmt die Brücke weiter Google.
- Selbsttest 32/32 (neu: Standard der Spracherkennung).

## 1.7 (code 8) – 2026-12-07

- **Design 2026** an die gemeinsame Grundlage aus Breathe Well 2.9 angeglichen: eigene Farben auf Nachtblau, Karten ohne Rahmen, hervorgehobene Karten mit innerem Streifen, Pillen-Knöpfe, Dialoge mit Unschärfe dahinter. Akzent Blau und Petrol bleiben, Fahrmodus unverändert.
- `VERSION` in der App stand noch auf 1.1 und zeigt jetzt die richtige Version.
- `HealthOsBridge.history()` liest den HealthLog-Verlauf.

## 1.6 (code 7) – 2026-12-03

- Neu gebaut mit dem apk-builder-Template vom 2026-12-03: **gemeinsame Sicherung über HealthLog** (ab HealthLog 1.5). Die App schickt einmal am Tag beim Öffnen still ihren Datenstand an HealthLog und kann von dort wiederhergestellt werden (`AppBackup.java`). Am App-Code nichts geändert.

## 1.5 (code 6) – 2026-12-02

- **Eingebaute Spracherkennung (Test):** Kroko-Zipformer Deutsch, Streaming (Banafo, CC BY-SA 4.0) über sherpa-onnx 1.13.8, komplett offline. Einstellungen → Sprache → „Spracherkennung: Google (Standard) / Eingebaut, offline (Test)“. `android-src/KrokoListener.java` liefert dieselben Ereignisse wie der Google-Weg (ready, partial, heard/none); Endpunkte: 1,6 s Pause nach dem Sprechen, 6 s ohne Sprechen, höchstens 40 s. Hört ohne Anlaufzeit des Google-Dienstes zwischen den Stücken (gegen verschluckte Wortanfänge). Schreibt klein ohne Satzzeichen, Satzanfang wird großgeschrieben.
- Modell aus `../second-brain/android-tts/asr-de` (`node tools\fetch-voice.mjs` dort, SHA-256 geprüft). APK ~167 MB.

## 1.4 (code 5) – 2026-12-02

- **Health-OS-Tagesbericht:** Sorgenkompass legt den heutigen Export beim Speichern still in HealthLogs Briefkasten (`android-src/HealthOsBridge.java`, Kopie aus `../health-logger`, `window.HealthOS.send`), 1,5 s verzögert, auch einmal beim Start. Ohne HealthLog passiert nichts. Der Wrapper bindet die Klasse ein und macht HealthLog per `<queries>` sichtbar. Nur wenn „An Claude senden“ eingeschaltet ist (Standard aus); Titel nur mit „Stichworte mitschicken“.

## 1.3 (code 4) – 2026-12-01

- **Eingebaute Stimme „Thorsten“** (Piper, CC0) über sherpa-onnx 1.13.8, wie in
  Fundus 2.1: komplett offline, „Automatisch“ wählt Thorsten, die
  Android-Stimmen bleiben wählbar. `ThorstenVoice.java` meldet „spoken“ erst,
  wenn der Ton wirklich zu Ende ist (Abspielposition), damit der Fahrmodus das
  Mikrofon nicht zu früh öffnet. Vorladen beim Start.
- Stimmdateien aus `../second-brain/android-tts` (dort `node tools\fetch-voice.mjs`).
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
