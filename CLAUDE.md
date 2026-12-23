# Sorgenkompass

Offline-Android-App zum Stress- und Sorgenmanagement: Fear Setting (Tim
Ferriss), Sorgen-Formel und Werkzeuge von Dale Carnegie, Kontrollkreis
(Stoa), Gedankenprotokoll (KVT), Sorgenzeit und ein Rückblick, der zählt,
wie oft Befürchtungen wirklich eintreten. Alles per Sprache bedienbar
(Diktat, Vorlesen, Fahrmodus). Reine Web-App in einer Datei, die per
[apk-builder](../apk-builder) zur APK wird. Ablauf und Datenmodell stehen in
[README.md](README.md), Versionen in [CHANGELOG.md](CHANGELOG.md).

## Build & Test

Kein Bundler, kein Build-Step. Testserver `node tools/serve.mjs` (Port
8230), dann `http://localhost:8230/web/`. `?debug=1` führt den Selbsttest
aus (Konsole und Zeile auf der Startseite, auch per `skTests()`). Er muss
komplett `OK` zeigen. `await skDriveTest()` spielt eine Sorgen-Formel
komplett im Fahrmodus mit simulierten Antworten durch (legt einen echten
Eintrag an, danach `localStorage` leeren).

APK bauen über den Wrapper (hängt die Sprach-Brücke an, keine
Internet-Berechtigung):

```powershell
cd "D:\claude code projects\sorgen-kompass"
.\build.ps1 -Release   # signiert -> dist\sorgenkompass-<v>.apk
```

### Gerätetest am Pixel (seit 2026-12-23)

Immer mit `..\apk-builder\tools\pixel.mjs`, keine eigenen adb- oder uiautomator-Skripte.

1. Logik am PC prüfen (Selbsttest, Browser).
2. Testversion bauen (`.\build.ps1` ohne `-Release`) und aus `..\apk-builder` testen:
   `node tools\pixel.mjs test out\Sorgenkompass-debug-<Stempel>.apk ..\sorgen-kompass\tools\geraetetest.mjs --shots <Ordner>`.
   Nur prüfen, was der PC nicht kann. Sie liegt mit eigenen, leeren Daten neben der echten App und wird danach gelöscht.
3. Echte App: `node tools\pixel.mjs update <release.apk>` (Update, Start, Absturz-Log).

Auch Kurz- und Nachtests laufen so: neue Prüfpunkte als Schritte in `geraetetest.mjs`, nicht als einzelne
adb-Taps mit Screenshots. In der echten App nur prüfen, was deren Daten oder Signatur braucht. Wer einen
Test beauftragt (Koordinator), schreibt das in den Auftrag.

Fehlt `tools/geraetetest.mjs`, beim ersten Gerätetest anlegen (Muster: `..\zirkus\tools\geraetetest.mjs`)
und vorher mit `pixel.mjs pc` ohne Handy proben. Vor jedem Lauf Daniel fragen, App und Umfang nennen;
ein Ja gilt für genau diesen Lauf. Cloud-Sitzungen erreichen das Handy nicht: Ablauf schreiben, Lauf offen melden.
HealthLog-Übergabe, Sicherung und Datenumzug nur an der Release-App prüfen. Details: `..\apk-builder\CLAUDE.md`.

## Konventionen

- Alles in `web/index.html`, kein Framework, kein Netzwerk.
- **Keine Buchzitate.** Alle Erklärungen zu Ferriss, Carnegie usw. sind
  eigene Zusammenfassungen; in "Über die Übungen" stehen nur Quellenhinweise.
- Übungen sind Daten in `TYPES` (Schritte mit Feldern); ein Formular-Motor
  (`fieldHtml`, `bindForm`) und der Fahrmodus (`askField`) lesen sie. Neue
  Felder brauchen für den Fahrmodus ggf. `vk`/`vorder` (Stichworte) oder
  `vlabel`; Listen brauchen `more` (Selbsttest prüft das).
- Feldschlüssel nie umbenennen (`s0`, `s1`, `prob`, `next`, `nextDate`,
  `title` liest auch die Auswertung), sonst passen gespeicherte Einträge
  nicht mehr.
- Health-OS-Export ist **standardmäßig aus** (Daniels Wunsch) und schickt
  Freitext nur, wenn "Stichworte mitschicken" angekreuzt ist.
- Spracheingabe: `window.SkAndroid` aus `android-src/VoiceBridge.java`
  (SpeechRecognizer ohne Dialog, Rückfall RecognizerIntent; TextToSpeech mit
  Stimmwahl), im Browser Web Speech API. Ein `listen` = ein Stück bis zur
  Pause; lange Antworten setzt `longAnswer`/`dictate` zusammen. Tests mit
  `SK_FAKE_VOICE` hören nur mit `SK_FAKE_CONT` weiter (`skDriveLongTest`).
- Jeder Schritt mit Erklärung braucht `vi` (ein Satz fürs Auto), Selbsttest
  prüft das. Im WebView
  gibt es weder `speechSynthesis` noch `webkitSpeechRecognition`.
- Alles Eingetippte durch `esc()`. Kein `confirm()`/`alert()`: eigene
  Dialoge über `openModal`.

## Aktueller Stand

v1.1 (code 2, 2026-11-29): Feinschliff nach Daniels erstem Test im Auto
(v1.0 "ok", aber Sprache schwergängig: schnitt ab, verstand Befehle
schlecht, Stimme unnatürlich; Optik). Zuhören ohne Google-Dialog mit
Denkpausen, robustere Befehle, Stimmwahl/Tempo, kurze Erklärungen im
Fahrmodus, neue Optik. Selbsttest 31/31, `skDriveTest` und
`skDriveLongTest` grün; Release-APK in `dist/`, am 2026-11-29 per adb auf den Pixel installiert. **Am Gerät ungetestet**:
Mikrofon-Abfrage, Weiterhören nach Pausen (wie lang die Stille bis zum
Ende wirklich ist, entscheidet der Google-Dienst), Stimmenliste.

Davor:

v1.0 (code 1, 2026-11-25): vier Übungen, Sorgenzeit, Rückblick mit Quote und
Kalibrierung (geschätzt vs. eingetreten), Verlauf, Auswertung, Sicherung,
optionaler Export, Diktat an jedem Textfeld, Vorlesen, Fahrmodus.
Selbsttest 26/26, Fahrmodus-Durchläufe (Sorgen-Formel, Kontrollkreis) mit
simulierten Antworten grün. Release-APK gebaut und am 2026-11-25 auf den Pixel installiert, **am
Gerät nichts getestet**. Gepusht nach GitHub (guushansen-pixel/sorgenkompass).

Offen: ob die Spracheingabe des Pixel (Google-Dialog) im Fahrmodus flüssig
genug ist, ob sie Pausen beim Nachdenken toleriert (die Stille-Extras
beachtet nicht jeder Dienst), ob die Stimme deutsch spricht, Icon ansehen.

v1.2 (code 3, 2026-11-30): Daniels Gerätetest: Sprache läuft gut, nur
manchmal werden kleine Wortteile verschluckt. Vermutete Ursachen: Sprechen,
bevor das Mikrofon offen ist (behoben: `ready`-Ereignis aus
`onReadyForSpeech`, Ton per `listenWith(…, cue)`, Anzeige „Jetzt sprechen“),
und die Lücke beim Neustart zwischen zwei Stücken einer langen Antwort
(nicht behoben; nächster Schritt wäre ein durchgehender Erkenner, z. B.
segmentierte Sitzung ab Android 13). Die Brücke gibt es als Kopie auch in
`../lichtblick/android-src/VoiceBridge.java`: Änderungen dort nachziehen.
Selbsttest 31/31, `skDriveLongTest` grün (`skDriveTest` scheitert nur im
data:-Browser-Snapshot an `location.hash`, auch ohne diese Änderung).

v1.3 (code 4, 2026-12-01): Stimme Thorsten eingebaut (`android-src/ThorstenVoice.java`,
Build holt AAR + Stimme aus `../second-brain/android-tts`). sherpa-onnx nicht
auf 2.x heben (dort fehlt espeak-ng). Lichtblick hat die alte Brücke ohne
Thorsten. Am Gerät ungetestet.

Geraetetest 1.3 (2026-12-01): Thorsten im Sorgenkompass laeuft („geht“).

Health-OS-Tagesbericht (2026-12-02): `android-src/HealthOsBridge.java` (Kopie aus
`../health-logger`, dort das Original) liefert den heutigen Export beim
Speichern still an HealthLog (`healthOsToday()` am Ende der Web-App). Format
des Exports nicht aendern, ohne den Debrief-Skill mitzuziehen. Am Geraet
ungetestet.

v1.5 (code 6, 2026-12-02): Eingebaute Spracherkennung als Test (`KrokoListener.java`, Wahl per `setRecognizer`, cfg `recognizer`, Standard google). Pilot für Lichtblick und Fundus, erst nach Daniels Gerätetest übertragen. Am Gerät ungetestet.

Geraetetest 1.5 (2026-12-02): eingebaute Erkennung laeuft gut („klappt gut“); deshalb in Lichtblick 1.4 und Fundus 2.4 als Standard uebernommen. Im Sorgenkompass bleibt Google Standard, bis Daniel anderes sagt.

v1.7 (code 8, 2026-12-07): Design 2026 an die gemeinsame Grundlage aus Breathe Well 2.9 angeglichen: eigene Tokens auf Nachtblau, Karten ohne Rahmen, `.card.acc`/`.card.hi` mit innerem Streifen, Pillen-Knöpfe, Modal mit Unschärfe. Akzent Blau #86AEEC und Petrol bleiben, Fahrmodus unverändert. `VERSION` auf 1.7 (stand noch auf 1.1). (1.6, code 7, war der Neubau mit AppBackup.)

v1.8 (code 9, 2026-12-13): eingebaute Erkennung (Kroko) jetzt Standard (`recognizerOf(cfg)`, ausdrücklich gewähltes „google“ bleibt). CHANGELOG 1.7 nachgetragen, README zu Erkennung, Thorsten, HealthLog-Sicherung ergänzt. Selbsttest 32/32, `skDriveTest`/`skDriveLongTest` grün. Release-APK gebaut, am 2026-12-13 per adb installiert (startet ohne Absturz, Bildschirm war gesperrt), GitHub-Release v1.8. Gerätetest der Erkennung offen.

v1.9 (code 10, 2026-12-22): Durchsicht des ganzen Codes, Fehler in Sprache, Fahrmodus und Daten behoben (Liste im CHANGELOG).
`Voice.stop()` liefert jetzt `kind: 'stopped'` mit dem bis dahin Verstandenen; wer `listen` nutzt, muss den Text übernehmen. Werte über `setField`
setzen, nicht `setPath`. Selbsttest 40/40, `skDriveTest`/`skDriveLongTest` grün. Release-APK gebaut und am 2026-12-23 per adb als Update auf den Pixel installiert (Version bestätigt, App dabei nicht gestartet). Gerätetest 2026-12-23: Einträge da, Diktat mit sofortigem ■ behält den Satz („klappt“). Fahrmodus und übrige Punkte am Gerät noch offen, kein GitHub-Release.
`VoiceBridge.java`/`KrokoListener.java`: Änderungen in Lichtblick und Fundus nachziehen, falls dort gleich.
