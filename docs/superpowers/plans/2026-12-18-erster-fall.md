# Wimmelvirus – Arbeitsplan M3 · Der erste Fall

> **Für die Umsetzung mit Superpowers** · Die Aufgaben 3.1 bis 3.4 mit `superpowers:executing-plans` oder `superpowers:subagent-driven-development` Schritt für Schritt bearbeiten. Nach jedem Abschnitt testen und den geprüften Stand committen.

**Ziel** · Du entdeckst den ersten roten Fahrgast in der Linie 1. Später wird im Büro eine vertraute Figur rot. Die Stadtstatistik zeigt dir, wie viele Menschen zur selben Zeit in der ganzen Stadt krank sind.

**Aufbau** · [CityDay](../../../game/city/city_day.gd) steuert weiterhin die einzige Uhr. Der Gesundheitszustand gehört zur dauerhaften Personen-ID. [CityFrame](../../../game/views/city_frame.gd) bereitet aus dem abgeschlossenen Minutenstand die Farben, die Ortszahlen und die Stadtwerte auf.

**Technik** · Godot 4.5.1, GDScript, 2D, Windows und Maus. Ausgangspunkt ist [M2 mit Straßenverkehr](../../messungen/m2-verkehr.md) im Commit `450e70e`.

**Vorlagen** · [Etappenziel und Abnahme](../../entwicklungsplan.md#m3--der-erste-fall) · [Fünf Zustände](../../spielkonzept.md#fünf-zustände-pro-einwohner) · [Vier Zähler](../../spielkonzept.md#was-die-vier-zähler-verraten) · [Bilanz](../../spielkonzept.md#vom-ersten-fall-zur-bilanz) · [Figuren und Farben](../../gestaltung.md#wie-sich-die-stadt-lebendig-anfühlt)

## Rahmen für alle Aufgaben

- Die 2.500 Einwohner behalten ihre IDs, Haushalte und Tagespläne aus M2. Die [tatsächliche Belegung](../../spielkonzept.md#wie-viel-verkehr-auf-den-tisch-passt) entscheidet, wer sich begegnen kann. Zeichnen, Zoomen und Weglassen verdeckter Figuren haben keinen Einfluss darauf.
- Startwert `42`, 06:00 Uhr, 1.440 Stadtminuten. Bei 1× vergehen zwei Stadtminuten pro Sekunde, bei 2× vier. Pause hält die Stadt an. Anschauen und Zurückkehren bleiben möglich.
- Die Krankheit ist fiktiv. Die [wissenschaftlichen Vorlagen](../../spielkonzept.md#wissenschaftliche-grundlagen-und-quellen) liefern die Zustände. Startfall, Zeitabstände und Zufallsentscheidungen sind Spielwerte für den ersten Versuch.
- Die rote Kurve zeigt in jeder Ansicht die aktuell Kranken der ganzen Stadt. E bleibt während des Spiels verborgen. Nur Tests und der spätere Rückblick bekommen die getrennten Zahlen für E.
- M3 endet wie M2 am nächsten Morgen. M4 bringt Maßnahmen, Rundenende und den sichtbaren Rückblick. Die Zeitung folgt in M6. Die drei anklickbaren Dioramen und der Schalter **Pro Auto** bleiben erhalten.

## Fünf Prüffälle

| Situation | Erwartung | Aufgabe |
| --- | --- | --- |
| Der Bus ist vollständig hinter dem Tischrand verschwunden. | Alle fünf Fahrgäste sitzen weiter im Bus. Eine Begegnung zählt auch bei geöffnetem Büro. | 3.1 |
| Zwei Fahrgemeinschaften sind gleichzeitig auf der oberen Straße. | Die Personen teilen nur mit den Insassen ihres eigenen Wagens eine Fahrt. | 3.1 |
| Die Person am Steuer fällt während der Fahrt aus. | Die übrigen kommen zur vorgesehenen Zeit an. Die ausgefallene Person bleibt einmal in der Bilanz. | 3.2 |
| Im Büro ist eine kranke Person außerhalb des sichtbaren Ausschnitts. | Der Ortszähler schließt sie ein. Der Stadtwert bleibt beim Hineinzoomen gleich. | 3.3 |
| Die rote Kurve erreicht null, während eine blaue Figur in E ist. | Der Ausbruch bleibt aktiv. Später kann die Kurve wieder steigen. | 3.4 |

---

## Die zweite Busfahrt als Prüffall

Wir nehmen die zweite Fahrt der Linie 1. Im [M2-Fahrplan](../../../game/city/population.gd) steigt die Person mit der gelben Tasche (ID 7) zuerst ein, direkt danach folgt ID 6. Im **festen Prüflauf** ist ID 6 zu Beginn krank. Nur die Begegnung dieser beiden im Bus um 07:40 Uhr führt im Test zu einer Ansteckung. Im normalen Spiel entscheidet bei jeder passenden Begegnung der Zufall mit. Die Fahrzeiten und Belegungen stammen aus M2. Die Farbwechsel und Krankenzahlen sind Erwartungen für M3.

| Zeit | Was im Prüflauf passiert | Was die Anzeige zeigen soll |
| --- | --- | --- |
| 07:30 | ID 7 sitzt im Bus, ID 6 wartet am Markt. | Haltestelle 1 krank, Bus 0 krank, Stadt 1 krank. |
| 07:31 | ID 6 steigt zu. | Haltestelle 0 krank, Bus 1 krank, Stadt 1 krank. |
| 07:40 | Fünf an Bord, auf dem Tisch ist kein Fahrgast sichtbar. ID 7 wechselt von S nach E. | Im Busdetail bleibt ID 7 blau. Die rote Kurve bleibt bei 1. |
| 07:45 | Beide steigen aus und gehen zum Büro. | Bus 0 krank, Stadt 1 krank. |
| 07:50 | Beide sind im Büro. Unter den 248 Anwesenden ist ID 6 außerhalb des gezeichneten Ausschnitts. | Büro 1 krank, Stadt 1 krank. ID 7 ist noch blau. |
| 08:00 | Die Figur mit der gelben Tasche wird im Büro rot. | Büro 2 krank, Stadt 2 krank. Die Kurve steigt auf 2. |

## Was M3 liefern soll

| Abschnitt | Prüfbares Ergebnis |
| --- | --- |
| 3.1a und 3.1b | Die fünf Zustände S, E, I, R und D folgen den Bewohnern durch die Stadt. Ein Tag lässt sich mit identischen Eingaben wiederholen. |
| 3.2a und 3.2b | Der erste Fall ist im Spiel zu sehen. Die vier Zähler ergeben zusammen 2.500, auch nach einem Todesfall. |
| 3.3 | In der Detailansicht lassen sich anwesende, sichtbare und erkrankte Menschen auseinanderhalten. Die Stadtstatistik bleibt beim Wechsel erhalten. |
| 3.4 | Die rote Kurve zeigt beim Referenzstand 146, selbst im leeren Büro. Der Test mit E und ohne I führt später wieder zu einem roten Fall. |

## Arbeitsweise und Testlauf

Im Stammordner unter PowerShell den Pfad zur Godot-Konsole setzen. Den Import beim ersten Start und nach neuen Skripten ausführen. Die letzte Zeile ist der **Testlauf** für jeden Abschnitt.

```powershell
$Godot = 'D:\Godot\Godot_v4.5.1-stable_mono_win64\Godot_v4.5.1-stable_mono_win64_console.exe'
& $Godot --headless --path game --import
& $Godot --headless --path game --script res://tests/run.gd
```

Der Ausgangsstand meldet `M2-Tests OK`. Die 18 bisherigen Tests bleiben erhalten. Neue Tests in [run.gd](../../../game/tests/run.gd) aus `run()` aufrufen. Mit `check(Bedingung, Meldung)` den Testnamen und die betroffene Stadtminute melden. `TestLog` erfasst Skriptfehler. Ein fehlerhafter Testlauf endet mit Exitcode 1, ein erfolgreicher mit 0. Ab dem ersten M3-Abschnitt lautet die Erfolgsmeldung `M3-Tests OK`.

Pro Abschnitt nur die genannten Dateien, neue `.gd.uid`-Dateien und den Fortschritt in diesem Plan vormerken. Vor dem Commit `git diff --cached --check` ausführen. Den zugehörigen Punkt im [Entwicklungsplan](../../entwicklungsplan.md#m3--der-erste-fall) erst nach allen zugehörigen Prüfungen abhaken. Rohdaten und Aufnahmen bleiben unter `build/`.

### Task 3.1a · Der erste rote Einwohner

**Dateien** · Neu `game/city/outbreak.gd` und `game/tests/fixtures/first_case.gd`. Tests in `game/tests/run.gd`.

**Schnittstellen** · `class_name Outbreak` erbt von `RefCounted`. `reset(seed_value: int, ids: Array, initial: Dictionary = {}) -> void` legt pro ID einen Eintrag in `phase` an. `initial` enthält Abweichungen von S, etwa `{6: &"I"}`. `due` enthält die nächste fällige Stadtminute für E und I. `advance_due(minute: int) -> Array` gibt die neu verstorbenen IDs zurück.

- [x] `test_health_phases` mit den IDs 6 und 7 schreiben. Aus E wird erst in der fälligen Minute I. Für I beide Ausgänge prüfen. R und D bleiben bis zum Neustart unverändert.

```gdscript
health.reset(42, [6, 7], {6: &"I", 7: &"E"})
check(health.phase.size() == 2 and health.phase[6] == &"I", "test_health_phases: erster Fall")
health.advance_due(19)
check(health.phase[7] == &"E", "test_health_phases: zu früh sichtbar")
health.advance_due(20)
check(health.phase[7] == &"I", "test_health_phases: Wechsel fehlt")
```

- [x] Testlauf starten. Die fehlende Zustandsverwaltung muss auffallen.
- [x] In `Outbreak` die beiden Wege S → E → I → R und S → E → I → D abbilden. Für den ersten Spielversuch 20 Stadtminuten in E und 180 in I ansetzen. Nur für E und I jeweils einen Folgetermin setzen. Einen eigenen `RandomNumberGenerator` mit dem Startwert zurücksetzen. Die Erzeugung der Stadt und die Animationen verwenden ihn nie.
- [x] Für den Test in `first_case.gd` von `Outbreak` erben. Die Entscheidung `ends_in_d(id: int) -> bool` für vorgegebene IDs erzwingen. Den normalen Zufallsentscheid und dessen Spielwert in `outbreak.gd` bündeln. Der Test darf den Ausgang wechseln, ohne die Uhr oder den Zustandswechsel zu ersetzen.
- [x] Testlauf wiederholen. Einen Ablauf bis R und einen bis D prüfen. Beim nächsten Aufruf darf dieselbe ID kein zweites Mal als verstorben gemeldet werden. Ein erneutes `reset` entfernt alle alten Termine.
- [x] Als `M3.1a · Gesundheitszustände pro Einwohner führen` committen.

### Task 3.1b · Wer ist wirklich zusammen unterwegs?

**Dateien** · Neu `game/city/encounters.gd`. Ändern `game/city/outbreak.gd`, `game/city/city_day.gd`, `game/tests/fixtures/first_case.gd` und `game/tests/run.gd`.

**Schnittstellen** · `Encounters.groups(day: CityDay) -> Array` liefert Gruppen aus echten Personen-IDs. `Outbreak.meet(minute: int, groups: Array) -> void` verarbeitet sie. `CityDay.reset(seed_value: int, roster: Dictionary = {}, initial: Dictionary = {}) -> void` reicht den Startstand an `day.health` weiter. Ohne Startfälle bleiben die M2-Vergleichsläufe möglich.

- [x] `test_encounter_groups` mit zwei Wohnungen, zwei Autos, einer Warteschlange und einem Bus schreiben. Nur ID 6 ist anfangs rot. Einen leeren Sitz, eine getrennt wartende Person, E und R als mögliche Kontakte prüfen. Ein Ortswechsel in derselben Minute darf niemanden doppelt erfassen. Weder leere Plätze noch E oder R dürfen einen Fall auslösen.
- [x] `test_second_bus` für den Morgen aus der Tabelle schreiben. Vor `reset` eine Instanz aus `first_case.gd` als `day.health` einsetzen. `reset` setzt die vorhandene Instanz zurück. Die Testklasse entscheidet in `accepts(minute: int, id: int) -> bool` nur bei Minute 100 für ID 7 positiv. Im Gegenlauf in einer Kopie des Tagesplans nur ID 6 erst bei Minute 101 von zu Hause losschicken. Dann muss ID 7 in S bleiben.

```gdscript
day.reset(42, {}, {6: &"I"})
day.advance_minutes(100)
var frame := CityFrame.new().build(day, 0.0)
var row := DayReport.sample(day, frame)
check(row.bus == 5 and row.drawn_bus_riders == 0, "test_second_bus: Fahrt am Tischrand")
check(day.seats.has(6) and day.seats.has(7), "test_second_bus: gemeinsame Fahrt fehlt")
check(day.health.phase[7] == &"E", "test_second_bus: Begegnung im Hintergrund fehlt")
```

- [x] Testlauf ausführen. Die fehlende Begegnung im Bus und die Trennung der beiden Autos müssen prüfbar sein.
- [x] In `encounters.gd` jeden Haushalt, jeden Halt und jede Garage getrennt behandeln. Für den Bus belegte `seats` ohne Platzhalter `0` nehmen. Pro Auto nur `car.ids` verwenden. `members.car` fasst alle Wagen zusammen und dient der Zählung. Der Sammelort `walk` bildet keine gemeinsame Gruppe.
- [x] Für Schule, Büro und Werkstatt beim Neustart je Ziel die IDs aufsteigend in feste Achtergruppen aufteilen. Davon nur Anwesende berücksichtigen. In Café, Park und Markt jeweils die aktuell Anwesenden nach ID in Gruppen bis acht teilen. Das ist die erste Vereinfachung für große Räume. Keine Sitz- oder Warteliste der Stadt beim Sortieren verändern.
- [x] In `Outbreak.meet` nur für Personen in S mit mindestens einer Person in I in derselben Gruppe eine Zufallsentscheidung treffen. Je ID und Minute höchstens einmal entscheiden, in aufsteigender ID-Reihenfolge. Neue E erst nach der Auswertung übernehmen. Die normale Variante von `accepts` verwendet den eigenen Zufallsgenerator. Den Prüffall ausschließlich in der Testklasse festlegen.
- [x] In `CityDay.advance_minutes` jede volle Minute einzeln verarbeiten. Zuerst fällige Zustandswechsel, anschließend den vorhandenen Verkehrsablauf `_tick()`, danach die Begegnungen. `state()` um Phasen, Termine und Zufallszustand ergänzen. `snapshot()` muss auch davon unabhängige Kopien liefern. Die spielbare Hauptszene erhält ihren Startfall erst mit 3.2.
- [x] Testlauf wiederholen. Für den Gegenlauf, vertauschte Reihenfolge der Gruppen, den Sprung von Minute 89 auf 110 und 21 Einzelschritte die erwarteten Zustände vergleichen. Ohne Startfall bleiben alle 2.500 in S.
- [x] Als `M3.1b · Begegnungen aus Halten, Fahrten und Aufenthalten ableiten` committen.

### Task 3.2a · Wer nicht mehr am Stadttag teilnimmt

**Dateien** · Ändern `game/city/city_day.gd`, `game/views/city_frame.gd`, `game/tests/run.gd` und `game/tests/fixtures/first_case.gd`.

**Schnittstellen** · `CityDay._retire(id: int) -> void` behandelt D beim Laden und unmittelbar vor `_tick()`. `places[id]` erhält `&"inactive"`. Die ID bleibt über `members.inactive` genau einmal auffindbar. `frame.counts.inactive` gibt die Größe dieser Gruppe an.

- [ ] `test_retire_in_transit` mit einem Wechsel nach D zu Hause, auf einem Fußweg, in beiden Warteschlangen, auf einem Bussitz, in einer Garage und im Auto anlegen. Im Test die Fälligkeit über `day.health.due[id]` gezielt auf die Ankunfts- oder Abfahrtsminute legen. Fahrer, Mitfahrer und letzte Person eines Wagens getrennt testen.
- [ ] Testlauf starten. Die betroffene Person würde noch aufbrechen oder mitfahren.
- [ ] `_retire` bei jedem anfänglichen D nach dem Aufbau der Ortslisten und bei jeder von `advance_due` gemeldeten ID aufrufen. Gehweg, offene Ankünfte und Abfahrten, nächstes Ziel, Wartelisteneintrag und Sitzplatz bereinigen. Den Platz im Bus mit `0` freigeben. Die inaktive Gruppe von allen Begegnungen ausschließen. `members.inactive` bei jedem Neustart auch dann anlegen, wenn die Gruppe leer ist.
- [ ] In einem besetzten Auto die ID entfernen. Fällt der Fahrer aus, den ersten verbleibenden Mitfahrer als neuen Schlüssel in `cars` einsetzen. Startminute, Richtung, Ziel der übrigen und Ankunft nach `CityDay.DRIVE_TIME` bleiben erhalten. Einen leeren Wagen entfernen.
- [ ] In `CityFrame.sync_minute` D aus der bisherigen Restrechnung für `home` abziehen. Bei ID 7 den Status `inactive` bis zur Anzeige weitergeben. Freie Plätze und alte Animationen überprüfen.
- [ ] Testlauf bis zum Tagesende wiederholen. `check_population` und `check_transit` bestehen weiter. In jeder Minute gilt `home + out + away + inactive == 2500` für die volle Stadt. Keine inaktive ID steht in `visible_ids` oder kehrt später auf einen Weg zurück.
- [ ] Als `M3.2a · Ausgeschiedene Personen aus dem laufenden Verkehr nehmen` committen.

### Task 3.2b · Farben, vier Stadtzähler und rote Kurve

**Dateien** · Neu `game/city/health_stats.gd`. Ändern `game/city/city_day.gd`, `game/main.gd` und in `game/views/` die Dateien `city_frame.gd`, `figures.gd`, `crowd.gd`, `street.gd`, `upper_road.gd`, `queue.gd`, `vehicle.gd`, `detail.gd` und `sidebar.gd`. Tests in `game/tests/run.gd`.

**Schnittstellen** · `day.stats` ist eine Instanz von `HealthStats`. `record(minute: int, phase: Dictionary) -> void` zählt S, E, I, R und D. `public_counts() -> Dictionary` liefert `quiet`, `sick`, `recovered` und `dead`. `CityFrame` gibt diese als `frame.health`, die rote Reihe als `frame.curve` und die sichtbare Klasse je ID als `frame.status` weiter.

- [ ] `test_city_counters` mit den IDs 1 bis 5 in der Reihenfolge S, E, I, R, D schreiben. Zusätzlich eine Minute ohne Änderung, einen Wechsel S → E, einen Wechsel E → I und einen Sprung über mehrere Minuten prüfen.

```gdscript
check(frame.health == {"quiet":2, "sick":1, "recovered":1, "dead":1}, "test_city_counters: fünf IDs")
check(frame.status[1] == frame.status[2], "test_city_counters: S und E unterscheidbar")
check(frame.curve.size() == day.minute + 1 and frame.curve[-1] == frame.health.sick, "test_city_counters: Kurvenende")
```

- [ ] Testlauf ausführen. Bisher fehlen Stadtzahlen, Farbklassen und Verlauf.
- [ ] In `HealthStats` für **Unauffällig** S und E zusammenzählen. Für **Krank**, **Genesen** und **Verstorben** jeweils I, R und D übernehmen. Den Startstand bei Minute 0 und anschließend jede abgeschlossene Stadtminute genau einmal erfassen. Für die Kurve je Minute die Anzahl in I übernehmen. Bei Neustart eine frische Statistik anlegen. Die Kurve bleibt bei Pause, Kamerawechsel und reinem Neuzeichnen unverändert.
- [ ] In `main.gd` für Start und Neustart denselben Startstand `{6: &"I"}` verwenden. Die 18 M2-Tests über einen leeren Startstand weiterlaufen lassen. Dazu vor `add_child` die einstellbare Eigenschaft `main.initial_health` für reine M2-Szenen auf `{}` setzen. Tag, Projektion und gespeicherte Ansicht bei Neustart gemeinsam zurücksetzen.
- [ ] In `CityFrame.sync_minute` pro Minute die Werte bereitstellen. In `figures.gd` eine gemeinsame Farbauswahl für Figuren und Miniaturen anlegen. S und E bleiben blau, I wird rot, R grün. D erscheint grau in der Statistik. Kopf und Körper in Warteschlange, Bus, Auto, Büro und Straßenansicht prüfen. Die Tasche bleibt gelb. Bei D für ID 7 zeigt die Leiste „Verstorben“ und keine Figur mehr.
- [ ] Die rechte Leiste auf 282 × 666 Entwurfspunkten einteilen. Titel und Uhr oben kompakter setzen. Bis Höhe 290 Einwohnerzahl, **Unauffällig**, **Krank**, **Genesen**, **Verstorben** und die rote Kurve unterbringen. Den letzten Wert der Kurve auch als Zahl zeigen. Zwischen 290 und 449 bleiben Tagesorte, Tasche und Verkehr. Ab 450 die bisherigen Schalter und Klickflächen beibehalten.
- [ ] Testlauf wiederholen. `test_layout` bei 1.280 × 720 und 1.920 × 1.080 um die Grenzen der neuen Text- und Kurvenflächen ergänzen. Kurven mit einem Punkt, nur Nullen und 2.500 Kranken prüfen. Bei gleicher Uhrzeit müssen Tisch und Detail dieselben Farben je ID zeigen.
- [ ] Als `M3.2b · Ersten Fall auf dem Tisch und in der Stadtkurve zeigen` committen.

### Task 3.3 · Im Bild, vor Ort und in der ganzen Stadt

**Dateien** · Ändern `game/city/health_stats.gd`, `game/city/city_day.gd`, `game/views/city_frame.gd`, `game/views/detail.gd` und `game/tests/run.gd`.

**Schnittstellen** · `HealthStats.sick_here(ids: Array, phase: Dictionary) -> int` zählt I am gewählten Ort. `frame.local_sick` enthält `stop`, `bus` und `office`. `day.stats.ever_sick` und `day.stats.exposed_curve` bleiben für den Rückblick im Stadtzustand. `day.stats.is_active() -> bool` prüft, ob mindestens eine Person in E oder I ist.

- [ ] `test_office_counts` an den zweiten Bus anschließen. Mit derselben `CityFrame`-Instanz ab Minute 0 jede Minute `sync_minute(day)` aufrufen, damit die festen Plätze aus M2 erhalten bleiben. Um 07:50 Uhr die Kopfzeile mit der tatsächlichen Belegung und den Figuren aus `Activity.office(frame)` vergleichen. Um 08:00 Uhr den Farbwechsel und beide Zähler prüfen.

```gdscript
var occupants := preload("res://views/activity.gd").office(frame)
var drawn_ids := occupants.map(func(person): return person.id)
check(frame.counts.office == 248 and occupants.size() == 8, "test_office_counts: Belegung um 07:50")
check(not drawn_ids.has(6) and drawn_ids.has(7), "test_office_counts: Bildausschnitt")
check(frame.local_sick.office == 1 and frame.health.sick == 1, "test_office_counts: verdeckte Person")
```

- [ ] `test_history` über S → E → I → R und I → D schreiben. Die ersten Fälle zählen ab Minute 0. Bei R oder D bleibt die Person in der bisherigen Gesamtzahl. E allein erhöht sie noch nicht.
- [ ] Testlauf ausführen. Ortszahlen und Rückblick fehlen.
- [ ] `sick_here` mit `members.stop_market`, `members.bus` und `members.office` aufrufen. In der Detailansicht unter der Belegung eine eigene Zeile für die Kranken vor Ort ergänzen. Für 07:50 Uhr lautet der Bürokopf **8 von 248 im Bild** und **1 krank vor Ort**. Auch bei leerem Ort die Null anzeigen. Auf der rechten Seite bleibt die ganze Stadt maßgeblich.
- [ ] `HealthStats.record` um die E-Reihe und die Zahl aller jemals Erkrankten ergänzen. Da R und D endgültig sind, gilt für M3 `ever_sick = I + R + D`. Die Historie mit den Minuten 0 bis 1.440 in `CityDay.snapshot()` sichern. Im laufenden Bild nur die rote Reihe ausgeben.
- [ ] Testlauf wiederholen. Im Prüflauf enthalten die Minuten 100 bis 119 je eine Person in E. Bei Minute 120 ist E leer. Zwei Personen sind aktuell krank und insgesamt waren seit Spielbeginn zwei Personen krank. Einen alten Schnappschuss mit einem späteren vergleichen und auf unveränderte frühere Werte prüfen.
- [ ] Als `M3.3 · Erkrankte vor Ort, in der Stadt und im Rückblick unterscheiden` committen.

### Task 3.4 · Beweisen, dass die Zahlen stimmen

**Dateien** · Neu `game/tests/fixtures/health_cases.gd`, `game/tests/second_bus.gd` und `docs/messungen/m3-erster-fall.md`. Ändern `game/tests/run.gd`, `game/tests/morning.gd`, [README](../../../README.md) und [Abnahmeprotokoll](../../entwicklungsplan.md#abnahmeprotokoll). Den [M2-Morgen](../../../game/tests/fixtures/morning.json) unverändert wiederverwenden.

**Schnittstellen** · `HealthCases.initial(name: StringName) -> Dictionary` erzeugt für `CityDay.reset` die Startzustände aus der Tabelle. Die IDs aufsteigend auf I, R, D und E verteilen. Alle übrigen beginnen in S. Bei `counts` steht jede Person in R oder D für einen früheren Fall.

| Teststand | S | E | I | R | D | Unauffällig | Jemals erkrankt | Aktiv |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `counts` | 2.270 | 14 | 146 | 62 | 8 | 2.284 | 216 | ja |
| `hidden` | 2.499 | 1 | 0 | 0 | 0 | 2.500 | 0 | ja |
| `clear` | 2.499 | 0 | 0 | 1 | 0 | 2.499 | 1 | nein |

- [ ] `test_reference_counts` für die drei Startstände schreiben. Bei `counts` um 06:00 Uhr pausieren und das leere Büro öffnen. Bei `hidden` bis Minute 20 spielen. `clear` dient als Gegenprobe für das Ende des Ausbruchs.

```gdscript
check(frame.health == {"quiet":2284, "sick":146, "recovered":62, "dead":8}, "test_reference_counts: Stadt")
check(frame.local_sick.office == 0 and frame.curve[-1] == 146, "test_reference_counts: leeres Büro")
check(day.stats.ever_sick == 216 and day.stats.is_active(), "test_reference_counts: Bilanz")
```

- [ ] `test_health_replay` für alle vier Kombinationen aus 1× und 2× mit und ohne Zoom anlegen. Mit dem normalen Zufallsgenerator und Startwert 42 je Minute den Stadtzustand einschließlich Phasen, Terminen, Zufallszustand und Statistik vergleichen. Den Test mit der erzwungenen Busbegegnung zusätzlich bei offenem Büro ausführen.
- [ ] Testlauf starten. Ohne die drei Startstände und den erweiterten Vergleich fehlt der Nachweis für M3.
- [ ] Die Teststände in `health_cases.gd` aufbauen und über denselben Startweg wie im Spiel laden. Im Test prüfen, dass der letzte Kurvenwert, der Zähler **Krank** und die Anzahl der IDs in I stets gleich sind. Für `hidden` muss die Kurve von 0 auf 1 steigen. Nur `clear` beginnt mit beendetem Ausbruch.
- [ ] `test_morning_replay` für beide Startarten wiederverwenden. Zwischen Minute 30 und 180 alle 151 Stände vergleichen. Pro Zoomlauf alle zwölf Wechsel abschließen. Für einen zweiten Vergleich in allen vier Läufen bei Minute 75 auf **Pro Auto 1** umstellen. Nur Läufe mit denselben Verkehrseingaben miteinander vergleichen.
- [ ] `test_full_day` um einen separaten M3-Tag ergänzen. An allen 1.441 Zeitpunkten die 2.500 IDs, Orte und Sitze prüfen. Die vier Zähler aus den Einzelzuständen unabhängig nachzählen und ihre Summe auf 2.500 prüfen. Zusätzlich mit einem großen Zeitschritt das gleiche Ende erreichen. Pause mitten im Zoom, Neustart und einen weiteren Schritt nach Tagesende testen. Nach Neustart gibt es genau den ersten Kurvenpunkt.
- [ ] Testlauf wiederholen. `M3-Tests OK`, Exitcode 0, keine ausgelassenen Wechsel und keine Abweichung im Vergleich. Bei einem Fehler die erste betroffene Minute, ID und Ansicht ausgeben.
- [ ] In `morning.gd` den regulären M3-Startfall beim Zurücksetzen erhalten. Messdaten unter `build/m3-morgen/` ablegen. Die vier Messläufe mit Grafik ausführen.
- [ ] Für die Sichtprüfung `second_bus.gd` als `SceneTree` mit der echten `main.tscn` anlegen. Vor `add_child` die Testklasse aus `first_case.gd` als `main.day.health` einsetzen. Bis 07:25 Uhr vorspulen und pausiert auf dem Tisch beginnen. Die Kamera und die Zeitsteuerung bedienbar lassen. Diesen Ablauf bei beiden Fenstergrößen prüfen.

```powershell
& $Godot --path game --resolution 1920x1080 --script res://tests/morning.gd
& $Godot --path game --resolution 1280x720 --script res://tests/second_bus.gd
& $Godot --path game --resolution 1920x1080 --script res://tests/second_bus.gd
```

- [ ] Im Messbericht Build, Gerät, Auflösung und Bildzeiten mit [M2](../../messungen/m2-verkehr.md) vergleichen. Die vier Zähler, die Kurve, die Platzanzeige der Linie 1 und die gelbe Tasche auf Lesbarkeit prüfen. Bilder mit Uhrzeit und Teststand kennzeichnen.
- [ ] README und Abnahmeprotokoll auf den tatsächlich geprüften Stand bringen. Automatische Ergebnisse, Sichtprüfung und offene Beobachtungen aus dem Spieltest getrennt eintragen.
- [ ] Als `M3.4 · Referenzstände und Wiederholbarkeit des ersten Falls prüfen` committen.

## Spieltest vor M4

Den festen Prüflauf `second_bus.gd` starten. Eine Person die zweite Fahrt beobachten lassen, ohne die Farben zu erklären. Sie soll anschließend das Büro öffnen und die beiden Zahlenanzeigen vergleichen.

- [ ] Kann sie die Figur mit der gelben Tasche auf der Fahrt und im Büro wiederfinden?
- [ ] Kann sie angeben, wie viele Menschen im Büro krank sind und wie viele in der ganzen Stadt?
- [ ] Was vermutet sie, wenn die Figur erst nach der Busfahrt rot wird? Die Antwort festhalten, bevor wir die verdeckte Phase erklären.

Bei Verwechslungen zuerst die Ortsbeschriftung und die Überschrift der Stadtkurve überarbeiten. Für M4 bleibt die Frage, ob die zweite Kurve im Rückblick die Verzögerung verständlich macht.
