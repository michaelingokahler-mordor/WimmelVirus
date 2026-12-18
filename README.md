# Wimmelvirus

**Ein Wimmelbild zum Spielen · Echtzeitstrategie auf dem Diorama-Tisch**

Zwei rote Strichmännchen warten auf den Bus. Drinnen sitzen lauter blaue Fahrgäste. Am Marktplatz stellen die ersten Cafés ihre Stühle raus. Greifst du jetzt ein oder wartest du, bis der Bus die nächste Haltestelle erreicht?

![Die ganze Stadt auf einem Holzsockel. Rechts stehen die Stadtwerte und sechs Maßnahmen, unten laufen die Weltnachrichten.](docs/bilder/diorama-tisch.png)

In **Wimmelvirus** leitest du das Gesundheitsministerium einer kleinen Stadt. Die Menschen gehen zur Arbeit, fahren Bus und treffen sich im Park. Du siehst, wie sich eine fiktive Krankheit ausbreitet. Deine Entscheidungen verändern den Alltag auf dem Bildschirm. Plötzlich tragen die Fahrgäste Masken, der Berufsverkehr lässt nach oder der Marktplatz leert sich.

Die ganze Stadt passt auf einen Tisch. Klickst du auf den gelben Bus, fährt die Kamera auf ihn zu. Im aufgeschnittenen Miniaturbus siehst du, wer gerade mitfährt. Mit **Zurück zur Stadt** hast du wieder den ganzen Tisch im Blick. Währenddessen läuft der Alltag aller 2.500 Einwohner der ersten Kleinstadt weiter.

Am unteren Bildrand laufen die Weltnachrichten. Wenn in der Stadt etwas Besonderes passiert, hält die Uhr an. Eine [Sonderausgabe des Stadtboten](docs/bilder/diorama-sonderausgabe.png) landet auf dem Tisch.

## Stand des Projekts

**M1 · Die erste Busfahrt** ist als 30 Sekunden langer Versuch spielbar. Auf dem Tisch sind sieben Personen unterwegs oder im Büro. Die Fahrt hat einen festen Ablauf. Der Stadtfunk meldet die Stationen. Die große Stadt, die Krankheitsverläufe, Maßnahmen und Zeitung aus dem Konzept folgen in späteren Etappen.

Als Nächstes folgt [M2 · Ein Tag mit 2.500 Einwohnern](docs/superpowers/plans/2026-12-18-stadttag.md). Der Plan beschreibt, wie aus der einzelnen Busfahrt ein Arbeitstag mit Schulwegen, vollen Bussen, Mittagspause und Heimwegen wird.

### Die Linie 1 ausprobieren

Öffne [game/project.godot](game/project.godot) in Godot 4.5.1 und drücke **F5**. Für den ersten Versuch genügt die Maus. Die Frage für den Spieltest lautet „Wo fährt die gelbe Tasche hin?“

<details>
<summary>Bedienung und Ablauf anzeigen</summary>

Klicke auf das Wartehäuschen am Marktplatz, den gelben Bus oder das Büro rechts. **Zurück zur Stadt** zeigt wieder den ganzen Tisch. **Pause** hält die Uhr an. Du kannst weiter die Ansicht wechseln. **1×** und **2×** setzen die Fahrt fort. **Neu starten** zeigt wieder den ganzen Tisch und setzt den Fahrplan auf Sekunde null zurück.

Bei Sekunde 5 hält die Linie 1. Bei 10 sitzt die Person mit der gelben Tasche im Bus. Bei 15 fährt er ab. Die Person steigt bei 25 aus und kommt bei 30 im Büro an.

</details>

### Test und Windows-Export

Im Stammordner des Repos mit der Godot-Konsole als `godot` im Suchpfad ausführen. Für den Export braucht Godot die passenden Windows-Vorlagen. Bei einer .NET-Installation mit Standardvorlagen lassen sich diese im Exportdialog als eigene Vorlagen auswählen. Das Spiel verwendet GDScript.

```powershell
godot --headless --path game --import
godot --headless --path game --script res://tests/run.gd
New-Item -ItemType Directory -Force -Path build
godot --headless --path game --export-release "Windows Desktop" "../build/Wimmelvirus-M1.exe"
```

Der Test meldet bei Erfolg `M1 OK`. Die eigenständige Windows-Datei liegt nach dem Export in `build/`. Die Hintergründe für Stadt, Marktplatz und Büro sind KI-generierte Entwürfe. Godot zeichnet die Figuren, die Haltestellen und den Bus zur Laufzeit.

## Projektunterlagen

| Dokument | Inhalt |
| --- | --- |
| [Entwicklungsplan](docs/entwicklungsplan.md) | Acht Etappen mit Aufgaben und Abnahmekriterien, von der ersten Busfahrt bis zur spielbaren Kleinstadt |
| [Arbeitsplan für M1](docs/superpowers/plans/2026-12-18-linie-1.md) | Prüffälle, technische Umsetzung und offener Spieltest der Linie 1 |
| [Arbeitsplan für M2](docs/superpowers/plans/2026-12-18-stadttag.md) | Haushalte, Tagespläne, Wege, Belegung der drei Detailansichten und Messung des Morgenverkehrs |
| [Spielkonzept](docs/spielkonzept.md) | Simulation, Tagesablauf, Maßnahmen, Nachrichten und Rundenauswertung |
| [Stadt und Gestaltung](docs/gestaltung.md) | Diorama-Tisch, inszenierter Zoom, Bedienung, frühere Entwürfe und weitere Szenarien |
| [Titel und Namensrecherche](docs/namensrecherche.md) | Warum Wimmelvirus auf der Shortlist vorne liegt, frühere Spiele namens Sick City und Registerquellen |

Im ersten Spieltest beobachten wir, welche Orte eine Testperson ohne Erklärung findet und ob sie die gelbe Tasche in der Stadt wiedererkennt.
