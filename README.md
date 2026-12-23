# Sorgenkompass

Offline-App für Android gegen Stress und Grübeln. Sie führt durch bewährte
Übungen, merkt sich, wie es ausgegangen ist, und lässt sich komplett per
Sprache bedienen, auch beim Autofahren.

## Übungen

| Übung | Wofür | Schritte |
|---|---|---|
| Fear Setting (Tim Ferriss) | Entscheidung, die man aus Angst aufschiebt | Worum geht es · Befürchten/Vorbeugen/Reparieren (Liste, Schwere 1–10) · Nutzen eines Versuchs · Kosten des Nichtstuns in 6/12/36 Monaten · Entscheidung, Wahrscheinlichkeit, nächster Schritt |
| Sorgen-Formel (Dale Carnegie nach Willis Carrier) | Konkrete Sorge | Sorge · Fakten vs. Vermutungen + Wahrscheinlichkeit · schlimmster Fall annehmen · besser machen · Grenze setzen (Stop-Loss, Tagesabschnitt, Vergangenes) · nächster Schritt |
| Kontrollkreis (Stoa) | Alles zu viel | Belastung · Punkte einordnen (liegt bei mir / teilweise / nicht) · einen Punkt für heute, Rest loslassen · nächster Schritt |
| Gedankenprotokoll (KVT) | Gedanke zieht runter | Situation · Gedanke, Gefühl in % · dafür/dagegen/was würdest du einem Freund sagen · Denkfallen · ausgewogener Gedanke, Gefühl danach |

Jede Übung fragt Stress vorher und nachher (0–10) und einen nächsten Schritt
mit Termin ab. Die nächsten Schritte stehen auf der Startseite zum Abhaken.

**Sorgenzeit:** Notizen tagsüber ablegen (auch per Diktat), ab der
eingestellten Uhrzeit hebt die Startseite sie hervor. In der Sorgenzeit wird
jede Notiz erledigt, gelöscht oder in eine Übung überführt.

**Rückblick:** Fear Setting und Sorgen-Formel bekommen ein Prüfdatum
(Standard 14 Tage). Dann fragt die App: eingetreten (nein/teilweise/ja), und
wenn ja, milder/gleich/schlimmer. Die Auswertung zeigt die Quote und
vergleicht die geschätzte Wahrscheinlichkeit mit dem, was eingetreten ist.

## Sprache

- 🎤 neben jedem Textfeld: diktieren, wird angehängt. Hört über Pausen
  hinweg weiter, bis es einige Sekunden still bleibt, "fertig" kommt oder ■
  getippt wird.
- 🔊 Vorlesen: liest Schritt, Erklärung und Fragen vor.
- **Fahrmodus** (Startseite "Per Sprache" oder 🎙 im Schritt): liest jede
  Frage vor, hört zu, trägt ein und geht selbst weiter. Freie Antworten
  dürfen Denkpausen haben: Nach jeder Pause hört er weiter zu und setzt die
  Stücke zusammen, bis "fertig" ("das war's"), ein paar Sekunden Stille oder
  "weiter" kommt. Versteht Zahlen ("sieben", "siebzig Prozent",
  "fünfundsiebzig"), Ja/Nein, Termine ("morgen", "Freitag", "in drei
  Tagen"), Optionen per Stichwort und Auswahl per Nummer; dabei probiert er
  auch die Alternativ-Erkennungen des Sprachdienstes. Befehle als kurze
  ganze Antwort, Füllwörter egal: "weiter"/"überspringen", "nochmal",
  "stopp". Schon Ausgefülltes wird übersprungen; Stress vorher und nachher
  fragt er immer. Ohne Antwort fragt er einmal nach, dann geht er weiter; nach
  drei Fragen ohne Antwort oder im Hintergrund hält er an.
- Erklärungen im Fahrmodus: "Kurz" (Standard, je Schritt ein Satz fürs
  Auto, Feld `vi` in `TYPES`), "Ausführlich" (ganze Erklärung) oder "Nur
  Überschrift".
- Einstellungen → Sprache: Stimme (installierte deutsche Stimmen, Standard
  "Automatisch" = beste Qualität, offline bevorzugt), Tempo, Probe hören.
- Einstellungen → Sprache → Spracherkennung: „Eingebaut, offline“
  (Standard ab 1.8, Kroko-Modell in der App, schickt nichts an Google, hört
  ohne Lücke zwischen den Stücken weiter, schreibt ohne Satzzeichen) oder
  „Google“ (Google-Sprachdienst, versteht etwas sicherer).
- Stimme „Thorsten“ ist eingebaut (Piper, offline) und bei „Automatisch“
  gewählt.
- Von der Startseite aus fragt er zuerst, worum es geht (Sorge,
  Entscheidung, Gedanke, zu viel, Notiz) und startet die passende Übung.

Technik: Auf dem Handy `window.SkAndroid` (`android-src/VoiceBridge.java`):
`speak/stopSpeaking/voices/setVoice` über TextToSpeech (Deutsch, Audio als
Assistent). `listen/stopListening` seit v1.1 über `SpeechRecognizer` ohne
Google-Dialog (braucht `RECORD_AUDIO`, fragt beim ersten Zuhören). Ein
`listen` hört ein Stück bis zur nächsten Pause; Zwischenstände kommen als
`skVoice(id, 'partial', text)`, das Ende als `skVoice(id, kind, text, alts)`.
Wird das Mikrofon verweigert oder fehlt der Dienst, nimmt die Brücke den
alten Google-Dialog (`RecognizerIntent`). `build.ps1` trägt Berechtigung und
`<queries>` (TTS_SERVICE, RECOGNIZE_SPEECH, RecognitionService) ein.

## Export für den Health-OS-Chat

Standardmäßig aus, Schalter in den Einstellungen. Dann erscheint "An Claude
senden" (Startseite, Verlauf) mit einem Textblock für heute oder die letzten
7 Tage:

```
STRESS 25.11.2026
Übungen: 2
- Sorgen-Formel: Stress 8 → 4, geschätzt 20 %
- Kontrollkreis: Stress 6 → 3
Rückblick: 1 geprüft (1× nicht eingetreten)
Bisher eingetreten: 0 von 1 Befürchtungen
```

Titel nur mit Häkchen "Stichworte mitschicken". Mit HealthLog auf dem Handy
geht der heutige Block beim Speichern zusätzlich still in HealthLogs
Briefkasten (`android-src/HealthOsBridge.java`). Der Debrief-Skill wertet den `STRESS`-Block
aus; Format nicht ändern, ohne den Skill mitzuziehen.

## Datenmodell

Ein `localStorage`-Schlüssel `sorgenkompass.v1`:

```
{ schema, cfg: { reviewDays, worryTime, exportOn, exportTitles, driveIntros },
  entries: [{ id, type: fs|wf|cc|tr, created, finished, done,
              data: { title, s0, s1, prob, next, nextDate, …je Übung },
              reviewAt, review: { happened: nein|teils|ja, sev, note, at }, stepDone }],
  inbox: [{ id, text, created, done }] }
```

Ist der gespeicherte Stand unlesbar, hebt die App den Rohtext unter
`sorgenkompass.v1.defekt` auf.

Sicherung als JSON-Text (`{ app: 'sorgenkompass', version: 1, data }`) zum
Kopieren und Einspielen.
Zusätzlich (ab 1.6) schickt die App einmal am Tag beim Öffnen ihren
Datenstand still an HealthLog (`AppBackup`, ab HealthLog 1.5) und lässt sich
von dort wiederherstellen.

## Grenzen

Selbsthilfe, keine Therapie. Die App nennt die Telefonseelsorge (0800 111 0
111 / 0800 111 0 222) und 112.
