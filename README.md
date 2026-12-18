# Wimmelvirus

**Ein Wimmelbild zum Spielen · Echtzeitstrategie auf dem Diorama-Tisch**

Zwei rote Strichmännchen warten auf den Bus. Drinnen sitzen lauter blaue Fahrgäste. Am Marktplatz stellen die ersten Cafés ihre Stühle raus. Greifst du jetzt ein oder wartest du, bis der Bus die nächste Haltestelle erreicht?

![Die ganze Stadt auf einem Holzsockel. Rechts stehen die Stadtwerte und sechs Maßnahmen, unten laufen die Weltnachrichten.](docs/bilder/diorama-tisch.png)

In **Wimmelvirus** leitest du das Gesundheitsministerium einer kleinen Stadt. Die Menschen gehen zur Arbeit, fahren Bus und treffen sich im Park. Du siehst, wie sich eine fiktive Krankheit ausbreitet. Deine Entscheidungen verändern den Alltag auf dem Bildschirm. Plötzlich tragen die Fahrgäste Masken, der Berufsverkehr lässt nach oder der Marktplatz leert sich.

Die ganze Stadt passt auf einen Tisch. Klickst du auf den gelben Bus, fährt die Kamera auf ihn zu. Im aufgeschnittenen Miniaturbus siehst du, wer gerade mitfährt. Mit **Zurück zur Stadt** hast du wieder den ganzen Tisch im Blick. Währenddessen läuft der Alltag aller 2.500 Einwohner der ersten Kleinstadt weiter.

Am unteren Bildrand laufen die Weltnachrichten. Wenn in der Stadt etwas Besonderes passiert, hält die Uhr an. Eine [Sonderausgabe des Stadtboten](docs/bilder/diorama-sonderausgabe.png) landet auf dem Tisch.

## Stand des Projekts

**M2 · Ein Tag mit 2.500 Einwohnern** ist spielbar. Die Linie 1 fährt nach links, verlässt den Tisch und kommt rechts am Büro wieder ins Bild. Auf der oberen Straße fahren Autos zwischen zwei Tiefgaragen. Vor der Schule wird es morgens eng, mittags füllt sich der Park, nachts sind fast nur noch die Schichtarbeiter unterwegs.

Die Krankheitsverläufe, Maßnahmen und Zeitung aus dem Konzept folgen in späteren Etappen. Der aktuelle Stadtfunk berichtet über die Linie 1.

### Die Linie 1 ausprobieren

Öffne [game/project.godot](game/project.godot) in Godot 4.5.1 und drücke **F5**. Der Tag beginnt um 06:00 Uhr. Er dauert bei **1×** zwölf Minuten und bei **2×** sechs Minuten. Am nächsten Morgen hält die Uhr an. **Pause** lässt dich weiter zwischen den Ansichten wechseln. **Neu starten** lädt dieselbe Stadt wieder um 06:00 Uhr.

Klicke auf das Wartehäuschen am Marktplatz, den gelben Bus oder das Büro rechts. Die Wartenden rücken beim Einstieg vor. Während der Fahrt lesen einige Fahrgäste, andere schauen aufs Handy. Im Büro kannst du jemanden vom Regal zum Wasserspender begleiten. **Zurück zur Stadt** zeigt wieder den ganzen Tisch. Rechts siehst du die Zahlen für die gesamte Stadt. Die Ortsansicht nennt die tatsächliche Belegung und im Büro zusätzlich die Zahl der Menschen im Bild.

Mit **Pro Auto** kannst du zwei Verkehrssituationen vergleichen. **Bis 3** erlaubt Fahrgemeinschaften mit bis zu drei Personen einschließlich Fahrer. Schalte morgens auf **1** und beobachte die obere Straße. Autos, die schon unterwegs sind, fahren mit ihren Insassen weiter. Die nächsten fahren einzeln los. **Neu starten** setzt die Auswahl auf **Bis 3** zurück. Der Schalter dient dem Vergleich, die Einbindung in die Maßnahmen folgt später.

<details>
<summary>Wo steckt die gelbe Tasche?</summary>

| Uhrzeit | Was du beobachten kannst |
| --- | --- |
| 06:59 | Sechs Personen stehen am Markt. Fünf passen in den Bus. |
| 07:05 | Die erste Gruppe fährt ab. Die Person mit der Tasche wartet noch. |
| 07:10 | Der Bus ist kurz außerhalb des Tischs. Die Anzeige zählt weiter fünf Fahrgäste. |
| 07:30 | Sie bekommt einen Platz im nächsten Bus. |
| 07:45 | Sie steigt am zweiten Halt aus und geht zum Büro. |
| 07:50 | Sie ist im Büro angekommen. |
| 12:30 | Sie macht Mittagspause am Café. |
| 23:00 | Sie ist wieder zu Hause. |

</details>

Die 30-sekündige [erste Busfahrt aus M1](https://github.com/michaelingokahler-mordor/WimmelVirus/tree/e422f75108fcbc0793c09876171c2dd872a05628) bleibt über den früheren Projektstand erreichbar.

### Test und Windows-Export

Im Stammordner des Repos mit der Godot-Konsole als `godot` im Suchpfad ausführen. Für den Export braucht Godot die passenden Windows-Vorlagen. Bei einer .NET-Installation mit Standardvorlagen lassen sich diese im Exportdialog als eigene Vorlagen auswählen. Das Spiel verwendet GDScript.

```powershell
godot --headless --path game --import
godot --headless --path game --script res://tests/run.gd
godot --path game --resolution 1920x1080 --script res://tests/morning.gd
New-Item -ItemType Directory -Force -Path build
godot --headless --path game --export-release "Windows Desktop" "../build/Wimmelvirus-M2.exe"
```

Der zweite Befehl erzeugt `build/m2-tag.csv` und meldet bei Erfolg `M2-Tests OK`. Der dritte startet den [Morgenvergleich](docs/messungen/m2-morgen.md) im Spielfenster. Er dauert rund vier Minuten und schreibt die Messungen nach `build/`. Die eigenständige Windows-Datei liegt nach dem Export ebenfalls dort.

Die Hintergründe für Stadt, Marktplatz und Büro sind KI-generierte Entwürfe. Godot zeichnet die Figuren, die Haltestellen, das Licht und den Bus zur Laufzeit.

## Projektunterlagen

| Dokument | Inhalt |
| --- | --- |
| [Entwicklungsplan](docs/entwicklungsplan.md) | Acht Etappen mit Aufgaben und Abnahmekriterien, von der ersten Busfahrt bis zur spielbaren Kleinstadt |
| [Arbeitsplan für M1](docs/superpowers/plans/2026-12-18-linie-1.md) | Prüffälle, technische Umsetzung und offener Spieltest der Linie 1 |
| [Arbeitsplan für M2](docs/superpowers/plans/2026-12-18-stadttag.md) | Haushalte, Tagespläne, Wege, Belegung der drei Detailansichten und Messung des Morgenverkehrs |
| [M2 mit Straßenverkehr](docs/messungen/m2-verkehr.md) | Kreisfahrt der Linie 1, Fahrgemeinschaften, animierte Details und getrennte Zählung für die ganze Stadt und den sichtbaren Ausschnitt |
| [Arbeitsplan für M3](docs/superpowers/plans/2026-12-18-erster-fall.md) | Der erste Fall in der Linie 1, Erkrankte vor Ort, vier Stadtzähler und die rote Verlaufskurve |
| [Spielkonzept](docs/spielkonzept.md) | Simulation, Tagesablauf, Maßnahmen, Nachrichten und Rundenauswertung |
| [Stadt und Gestaltung](docs/gestaltung.md) | Diorama-Tisch, inszenierter Zoom, Bedienung, frühere Entwürfe und weitere Szenarien |
| [Titel und Namensrecherche](docs/namensrecherche.md) | Warum Wimmelvirus auf der Shortlist vorne liegt, frühere Spiele namens Sick City und Registerquellen |

Für den Spieltest ohne Einweisung beobachten wir, ob sich Bus und Wartehäuschen getrennt auswählen lassen und an welchen Orten die Testperson die gelbe Tasche wiedererkennt.
