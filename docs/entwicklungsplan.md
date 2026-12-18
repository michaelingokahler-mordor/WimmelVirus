# Wimmelvirus – Entwicklungsplan

[Projektübersicht](../README.md) · [Spielkonzept](spielkonzept.md) · [Gestaltung](gestaltung.md) · [Arbeitsplan M1](superpowers/plans/2026-12-18-linie-1.md) · [Arbeitsplan M2](superpowers/plans/2026-12-18-stadttag.md) · [Arbeitsplan M3](superpowers/plans/2026-12-18-erster-fall.md)

**Stand 18. Dezember 2026** · [Der erste Fall](../README.md#die-zweite-busfahrt-nachspielen) ist spielbar. Der [M3-Testbericht](messungen/m3-erster-fall.md) dokumentiert die Ortszahlen, den Stadtverlauf und die Zeitmessungen. Die Beobachtung mit einer Person ohne Einweisung steht noch aus.

**Erstes Ziel:** Auf dem Tisch hält die Linie 1. Du klickst auf das Wartehäuschen, siehst eine Person mit gelber Tasche einsteigen und findest sie anschließend im Bus wieder. Während du ins Büro schaust, fährt der Bus weiter. Zurück auf dem Tisch siehst du, wo er inzwischen ist.

**Erste vollständige Partie:** In M4 kannst du dieselbe Kleinstadt zweimal spielen, zu unterschiedlichen Zeitpunkten eingreifen und beide Ergebnisse vergleichen. Vor dem Ausbau prüfen wir, ob sich eine zweite Partie mit einer anderen Strategie lohnt.

| Etappe | Was wir am Ende ausprobieren können |
| --- | --- |
| [M1](#m1--die-erste-busfahrt) | Den Tisch bedienen und zwischen drei Detaildioramen wechseln |
| [M2](#m2--ein-tag-mit-2500-einwohnern) | Eine ganze Stadt morgens, mittags und nachts beobachten |
| [M3](#m3--der-erste-fall) | Die erste rote Figur entdecken und den Verlauf in der Statistik nachvollziehen |
| [M4](#m4--die-erste-spielbare-runde) | Mit Masken und Homeoffice eine Runde bis zur Bilanz spielen |
| [M5](#m5--sechs-maßnahmen-und-ihre-folgen) | Alle sechs Maßnahmen kombinieren und ihre Folgen abwägen |
| [M6](#m6--der-stadtbote) | Eine Sonderausgabe lesen und die Meldung in der Stadt nachprüfen |
| [M7](#m7--die-kleinstadt-ausbauen) | Acht bis zwölf Orte erkunden und kleine Geschichten entdecken |
| [M8](#m8--spieltest-und-erste-testversion) | Die komplette Kleinstadt als eigenständige Testversion spielen |

Wir arbeiten von oben nach unten. Ein Häkchen bedeutet, dass der Schritt geprüft wurde. Zur Abnahme jeder Etappe tragen wir unten den Build oder Commit, das Ergebnis und offene Punkte ein. Ein bestandener automatischer Test ersetzt keinen Spieltest mit einer Person.

## Technischer Startvorschlag

Für den ersten Versuch schlage ich **Godot 4.5.1 mit GDScript und einen lokalen Windows-Build** vor. Der feste Blickwinkel erlaubt gezeichnete Ebenen mit sichtbarer Tiefe, beweglichen Figuren und getrennten Vordergründen. Am Wartehäuschen prüfen wir früh, ob Größenverhältnisse, Schatten und Verdeckungen den Eindruck einer Miniatur ergeben. Die Wahl der Technik für die fertige Grafik bleibt bis dahin offen.

Eine Partie besitzt genau eine Uhr und einen gemeinsamen Stadtzustand. Die Ansichten lesen daraus, wer wo ist. Nur sichtbare Figuren werden animiert. Ein Klick wechselt die Ansicht, ohne Einwohner neu zu erzeugen oder Zeit zu überspringen. Für Vergleichspartien speichern wir Startwert und Entscheidungen mit ihrer Spielzeit.

Die [Gesamtansicht](bilder/diorama-tisch.png) und die [Sonderausgabe](bilder/diorama-sonderausgabe.png) sind Bildvorlagen. Die aktuellen Bedienregeln stehen im [Spielkonzept](spielkonzept.md#mit-einem-klick-ins-detaildiorama). Freie Kamerafahrt, Drehung und automatische Personenverfolgung gehören nicht zur ersten Fassung.

## M1 – Die erste Busfahrt

**Start hier:** [Arbeitsschritte, Dateien und Tests für M1](superpowers/plans/2026-12-18-linie-1.md). Für diesen Versuch genügen einfache Platzhalter und eine kleine, fest besetzte Testfahrt.

- [x] **1.1** Eine startbare Szene mit Holzsockel, Marktplatz, zwei Halten und Büro bauen. Rechts Platz für die Stadtwerte, unten für den Ticker lassen.
- [x] **1.2** Den gelben Bus fahren lassen. Die Schlange rückt vor, die Person mit gelber Tasche steigt ein und am Büro wieder aus. Pause und Zeitraffer funktionieren.
- [x] **1.3** Haltestelle, Bus und Büro als getrennte Ziele hervorheben. Per Klick ins passende Detaildiorama fahren und mit **Zurück zur Stadt** zum ganzen Tisch zurückkehren.
- [x] **1.4** Dieselbe Fahrt mit und ohne Ansichtswechsel vergleichen. Auch während einer Pause muss man in die Details schauen können.

**Abnahme:** Eine Testperson öffnet ohne Erklärung bei haltendem Bus beide Ziele, erkennt die Tasche im Bus wieder und kehrt aus dem Büro zurück. Die Fahrt endet in beiden Durchläufen zur selben Spielzeit mit derselben Belegung. Scheitert die Auswahl, ändern wir zuerst Perspektive oder Klickflächen.

## M2 – Ein Tag mit 2.500 Einwohnern

[Arbeitsschritte, Dateien und Tests für M2](superpowers/plans/2026-12-18-stadttag.md) · Als Erstes bekommt jeder Einwohner einen Haushalt, einen Tagesplan und einen eindeutigen Aufenthaltsort.

- [x] **2.1** Den Testfahrplan durch eine Kleinstadt mit 2.500 eindeutigen Personen ersetzen. Haushalt, regelmäßige Ziele, Tagesplan und aktuellen Aufenthaltsort pro Person festhalten.
- [x] **2.2** Wege zwischen Wohnung, Arbeit, Schule, Freizeit und Zuhause über Fußwege und die Linie 1 verbinden. Volle Busse lassen Wartende für die nächste Fahrt zurück.
- [x] **2.3** Alle Orte im Hintergrund fortschreiben. In den drei vorhandenen Detailansichten die lokale Belegung aus denselben Daten anzeigen. Ein- und Aussteigen darf niemanden verdoppeln.
- [x] **2.4** Einen kompletten Tag protokollieren. Die sichtbaren Figuren mit den [Richtwerten je Tageszeit](spielkonzept.md#tagesablauf-und-sichtbare-figuren) vergleichen. Morgendliche Spitze, Mittagsbetrieb und Nachtruhe auch im Bild prüfen.
- [x] **2.5** Dieselbe morgendliche Fahrt bei Normaltempo und im Zeitraffer mit häufigen Ansichtswechseln messen. Gerät, Auflösung, Bildzeiten und längste Unterbrechung festhalten. Startwert und Zeitpunkte der Wechsel für den späteren Vergleich in M8 aufheben.
- [x] **2.6** Linie 1 als Schleife nach links führen. Am Marktplatz aus dem Bild fahren und von rechts am Büro ankommen. Türen, Beschriftung, Klickfläche und Fahrgäste beim Übergang prüfen.
- [x] **2.7** Die obere Straße für Autos nutzen. Die Wege zwischen Wohnviertel, Tiefgarage und Arbeitsplätzen mit den Tagesplänen verknüpfen. Fahrgemeinschaften bilden und die Besetzung für künftige Fahrten auf eine Person begrenzen können.
- [x] **2.8** Leben in die drei Zoomansichten bringen. Wartende rücken zur Tür vor, Fahrgäste reagieren auf die Fahrt und im Büro wechseln sich Schreibtischarbeit, Gespräche und kurze Wege ab. Pause und Zeitraffer gelten auch hier.

**Abnahme:** Zu jedem Prüfzeitpunkt sind alle 2.500 Personen genau einmal verortet. Am selben Spielzeitpunkt stimmen die Belegungen beider Durchläufe überein. Tagsüber sollen meist 120–180 Figuren erkennbar sein. Abweichungen prüfen wir am Tagesplan, ohne zusätzliche Statisten einzublenden.

## M3 – Der erste Fall

[Arbeitsschritte, Dateien und Tests für M3](superpowers/plans/2026-12-18-erster-fall.md) · Auf der zweiten Fahrt der Linie 1 prüfen wir, ob eine Begegnung im Bus auch dann zählt, wenn gerade das Büro zu sehen ist.

- [x] **3.1** Die [fünf Zustände aus dem Spielkonzept](spielkonzept.md#fünf-zustände-pro-einwohner) pro Person abbilden. Für die fiktive Krankheit mit einer oder wenigen roten Figuren beginnen. Begegnungen aus dem Stadtzustand ableiten, unabhängig von Kamera und Bildrate.
- [x] **3.2** Die vier Stadtzähler und die rote Verlaufskurve anschließen. S und E bleiben gemeinsam blau unter „Unauffällig“, I ist rot, R grün und D grau in der Bilanz. Verstorbene nehmen am Tagesablauf nicht mehr teil.
- [x] **3.3** Erkrankte vor Ort, aktuell Erkrankte in der ganzen Stadt und alle jemals Erkrankten getrennt zählen. Den Verlauf von E für den Rückblick aufzeichnen.
- [x] **3.4** Einen vorgegebenen Teststand mit 2.284 unauffälligen, 146 kranken, 62 genesenen und 8 verstorbenen Personen prüfen. Zusätzlich einen Stand mit I = 0 und E > 0 abspielen.

**Abnahme:** Die vier Zähler ergeben immer 2.500. Die Kurve zeigt im Teststand 146, auch wenn gerade ein leeres Büro offen ist. Bei verbleibenden Personen in E gilt der Ausbruch weiter als aktiv. Gleicher Startwert und gleiche Eingaben liefern denselben Verlauf.

## M4 – Die erste spielbare Runde

- [ ] **4.1** Start, Pause, Zeitraffer, Rundenende, Bilanz und Neustart verbinden. Zunächst fünf Minuten aktive Spielzeit bei Normaltempo ansetzen. Bei Zeitablauf den aktuellen Stand werten. Wenn E und I leer sind, den Ausbruch als beendet kennzeichnen.
- [ ] **4.2** Masken und Homeoffice einschaltbar und wieder aufhebbar machen. Masken an den Figuren zeigen und ihre Schutzwirkung im fiktiven Spielmodell berücksichtigen. Bei Homeoffice ändern sich die nächsten Arbeitswege, bereits fahrende Personen bleiben bis zum Ausstieg im Bus.
- [ ] **4.3** Erste Spielwerte für Kosten, Zufriedenheit und Wirtschaft hinterlegen. Kosten vor dem Aktivieren anzeigen, unbezahlbare Aktionen erklären und doppelte Abbuchungen verhindern.
- [ ] **4.4** Überlebende, Verstorbene, jemals Erkrankte und verbleibende Stadtwerte gegenüberstellen. Im Rückblick die verdeckte Phase E und die Zeitpunkte der Entscheidungen einblenden.
- [ ] **4.5** **Gleiche Stadt erneut spielen** mit identischer Ausgangslage und **Neue Partie** mit neuem Startwert anbieten. Letzte Bilanz zum Vergleich erhalten.

**Abnahme:** Eine vollständige Runde ohne Eingriff und eine zweite mit frühem Homeoffice spielen. Die Person am Rechner kann am Stadtbild eine Veränderung zeigen und nach der Bilanz sagen, was sie beim nächsten Mal anders machen möchte. Falls keine Entscheidung einen erkennbaren Unterschied macht, überarbeiten wir M4 vor dem Ausbau.

## M5 – Sechs Maßnahmen und ihre Folgen

- [ ] **5.1** Die sechs Schaltflächen nach dem [Maßnahmenkatalog](spielkonzept.md#entscheidungen-während-der-runde) in zwei Spalten anordnen. Aktive Felder mintgrün hervorheben und zusätzlich durch ein Symbol kennzeichnen.
- [ ] **5.2** Bei der Hygienekampagne halten Figuren an Spendern vor den Eingängen. Bei der Aufklärung erscheinen Plakate an Haltestellen und mehr Figuren befolgen die Empfehlungen. Beide Reaktionen in einer Vergleichspartie prüfen.
- [ ] **5.3** Das Impfzentrum mit Warteschlange und Abzeichen einführen. Beim Beenden der Kampagne bleiben vergebene Abzeichen erhalten. Das Merkmal ändert die Gruppenzählung nicht.
- [ ] **5.4** Beim Lockdown öffentliche Treffpunkte leeren und den Verkehr hörbar reduzieren. Beim Lockern noch aktive Einzelmaßnahmen berücksichtigen.
- [ ] **5.5** Alle sechs Maßnahmen einzeln und kombiniert durchspielen. Kosten, Laufzeit und Folgen für Budget, Zufriedenheit und Wirtschaft in einer gemeinsamen Abstimmungstabelle dokumentieren.
- [ ] **5.6** Die Belegungsgrenze für Autos an die späteren Verkehrseinschränkungen anschließen. Bei Aktivierung nur neue Fahrten begrenzen. Laufende Fahrgemeinschaften erreichen gemeinsam ihr Ziel. Nach einer Lockerung die noch geltenden Regeln beachten.

**Abnahme:** Eine Testperson erkennt Homeoffice und Lockdown am Stadtbild. Nach dem Aufheben des Lockdowns bleiben separat aktivierte Masken sichtbar. Bei leerem Budget kann man eine laufende Einschränkung weiterhin aufheben.

## M6 – Der Stadtbote

- [ ] **6.1** Meldungen aus Ereignissen der Partie erzeugen. Uhrzeit, Ort und damalige Stadtwerte zusammen festhalten. Lokale Nachrichten, fiktive Weltnachrichten und kleine Kuriositäten im Ticker anzeigen. Die Entenmeldung erst auslösen, wenn die Enten tatsächlich am Brunnen zu sehen sind.
- [ ] **6.2** Wichtige Ereignisse als Sonderausgabe mit Schlagzeile, passendem Bild, kurzem Artikel und **Weiter** darstellen. Die Zeit während des Lesens anhalten und danach das vorherige Tempo wiederherstellen.
- [ ] **6.3** Wiederholte Meldungen zum selben Ereignis unterdrücken. Treffen mehrere gleichzeitig ein, bekommt nur das wichtigste Ereignis eine Titelseite. Die übrigen Meldungen laufen im Ticker.
- [ ] **6.4** Den [Entwurf der Sonderausgabe](bilder/diorama-sonderausgabe.png) mit dem Teststand aus M3 nachstellen. Danach eine Partie mit anderen Zahlen und eine ruhige Partie ohne Pflichtmeldungen prüfen.

**Abnahme:** Die Schlagzeile passt zum Stand beim Ereignis. Auch in der Busansicht kann man die Zeitung schließen und weiterspielen. Während des Lesens bleibt der Bus stehen. Bei vorheriger Pause bleibt die Partie pausiert. Der Ticker allein hält die Zeit nie an.

## M7 – Die Kleinstadt ausbauen

- [ ] **7.1** Ein gemeinsames Muster für die Detailansichten festlegen. Pro Ort gehören dazu der anklickbare Bereich, ein wiedererkennbares Motiv, die passenden Personen, eine Alltagsszene und der Rückweg.
- [ ] **7.2** Wohnung und Café ergänzen. Die gelbe Tasche und die gestreifte Markise verbinden Detail- und Gesamtansicht. Zusammen mit M1 sind jetzt fünf Orte erreichbar.
- [ ] **7.3** Schule, Krankenhaus und Supermarkt ergänzen. Hofpause, Wartezimmer und Kassenschlange müssen sich mit Tageszeit und Belegung ändern. Damit stehen acht Orte zur Verfügung.
- [ ] **7.4** Für jeden Ort eine leere und eine belebte Szene prüfen. Park und Fabrik nur ergänzen, wenn sie eine eigene Beobachtung ermöglichen, etwa die Entenmeldung oder den Schichtwechsel.
- [ ] **7.5** Platzhalter durch zusammenpassende Kulissen, Figuren und Animationen ersetzen. Licht, Fenster, Stadtgeräusche, Brunnen, Bus und Papierrascheln auf Tageszeit und Maßnahmen abstimmen. Lautstärke regelbar machen.
- [ ] **7.6** Die drei ersten Zoomszenen weiter ausbauen. An der Haltestelle soll jemand zum Bus eilen, im Bus soll man Fahrgäste bis zum Ausstieg verfolgen können. Im Büro sollen Besprechungen, Mittagspause und Feierabend die Arbeitsplätze sichtbar leeren. Bei längerem Zuschauen auf Wiederholungen und sich kreuzende Figuren achten.
- [ ] **7.7** Für große Szenarien die [sichtbare Verkehrsdichte](spielkonzept.md#wie-viel-verkehr-auf-den-tisch-passt) getrennt von den simulierten Autos und Fahrgästen steuern. Fahrzeuge pro Straßenabschnitt auswählen, Fahrgäste je Fahrzeug. Ausgewählte IDs bis zur Ausfahrt oder zum Ausstieg behalten. Tatsächliche Belegung und gezeigten Ausschnitt im Zoom ausweisen.

**Abnahme:** Mindestens acht Orte lassen sich vom Tisch aus öffnen und wieder verlassen. Ohne Beschriftung erkennt man den jeweils gewählten Ort wieder. Figuren am hinteren Rand, Farben, Symbole und Schaltflächen bleiben auch bei kleinerem Fenster lesbar.

## M8 – Spieltest und erste Testversion

- [ ] **8.1** Szenenwechsel, Pause, Zeitung, Zeitraffer, Rundenende und Neustart in einer zusammenhängenden Partie prüfen. Besonders auf alte Meldungen, doppelte Figuren und weiterlaufende Kosten nach dem Neustart achten.
- [ ] **8.2** Mit Personen, die den Entwurf nicht kennen, die [zehn Fragen für den Spieltest](spielkonzept.md#fragen-für-einen-ersten-spieltest) durchgehen. Die erste Runde ohne Hilfestellung beobachten und erst danach nachfragen.
- [ ] **8.3** Drei bis fünf Minuten mit zehn bis fünfzehn Minuten aktiver Spielzeit vergleichen. Lesezeit gesondert erfassen. Prüfen, ob drei bis fünf Sonderausgaben in einer ereignisreichen kurzen Partie zu oft unterbrechen.
- [ ] **8.4** Anhand der Spieltests Rundendauer, vorzeitiges Ende, Siegschwelle und mögliche Sterne festlegen. Die wichtigste Wertung bleibt die Zahl der Überlebenden. Beispiele für knappen Sieg, Niederlage und überstandenen Ausbruch prüfen.
- [ ] **8.5** Den Lasttest aus M2 mit fertiger Grafik und Zeitung wiederholen. Als vorläufiges Ziel bei 1.920 × 1.080 auf dem dokumentierten Testrechner mindestens 30 Bilder pro Sekunde in der morgendlichen Gesamtansicht anstreben. Stockende Übergänge einzeln untersuchen.
- [ ] **8.6** Eine lokale Testversion exportieren, in einem frischen Ordner ohne Editor starten und bis zur zweiten Partie spielen. Versionsnummer, Bedienung, bekannte Probleme und Pfad zum getesteten Paket festhalten. Den Projektstand in der README aktualisieren.
- [ ] **8.7** Dieselbe Pendlerfahrt mit vollständiger und ausgedünnter Darstellung vergleichen. Warteschlangen, Sitzvergabe, Ankunftszeiten und Stadtzahlen müssen gleich bleiben. Mit einer Testperson prüfen, ob sie auch bei reduzierter Darstellung eine volle Linie und die Zunahme von Einzelfahrten erkennt.

**Abnahme:** Eine außenstehende Person kann die Testversion starten, ohne Erklärung eine Runde beenden und mit derselben Stadt neu beginnen. Für die offenen Entscheidungen liegt ein begründetes Ergebnis vor. Verbleibende Probleme sind mit Schritten zum Nachstellen erfasst.

## Entscheidungen, die wir im Spiel treffen

| Wann | Offene Frage | Woran wir entscheiden |
| --- | --- | --- |
| Nach M1 | Reicht die räumliche Wirkung der gezeichneten Ebenen? | Bus hält am Wartehäuschen, Figuren laufen davor und dahinter. Bei unklarer Tiefe dieselbe Szene mit einfachen 3D-Modellen vergleichen. |
| Nach M4 | Ist „Unauffällig“ verständlich? | Nach dem Rückblick kann die Testperson erklären, warum trotz leerer Busse noch Figuren rot werden. |
| Nach M4 | Sind alle drei Stadtwerte nötig? | Für jeden Wert festhalten, welche Entscheidung er tatsächlich verändert hat. |
| Nach M6 | Welche Ereignisse rechtfertigen eine Pause? | Meldungen, nach denen man regelmäßig nur **Weiter** drückt, zuerst im Ticker ausprobieren. |
| Nach M8 | Welche Rundendauer und Wertung tragen eine zweite Partie? | Beobachten, ob Zeit zum Erkunden bleibt und ein anderer Spielansatz die Bilanz nachvollziehbar verändert. |

## Abnahmeprotokoll

Beim Abschluss einer Etappe eine Zeile ergänzen. Bei einem offenen Problem die betroffene Aufgabe offen lassen und die nächste konkrete Änderung notieren.

| Etappe | Datum und Build oder Commit | Geprüft und beobachtet | Entscheidung oder nächster Schritt |
| --- | --- | --- | --- |
| Planung | 18.12.2026 · Konzeptstand `46f6686` | Spielkonzept und Bildentwürfe vorhanden | Mit 1.1 beginnen |
| M1 · Technik | 18.12.2026 · Windows x64, `Wimmelvirus-M1.exe` | Beide Auflösungen geprüft. Bus und Haltestelle sind getrennt anwählbar. Alle 30 Zustände mit und ohne Kamerafahrt stimmen überein. Wechsel bei Pause funktioniert. Windows-Start ohne Grafik geprüft. | **Abnahme offen.** Eine Person ohne Einweisung spielen lassen. Gefundene Orte, Wiedererkennen der Tasche und Rückweg aus dem Büro dokumentieren. |
| M1 · Spieltest | 18.12.2026 · Linie 1, Stand `e422f75` | Erste Fahrt angespielt. | Die Beobachtungen zur Bedienung ohne Einweisung stehen noch aus. |
| M2 · Stadttag | 18.12.2026 · `97b6210` | 15 Tests bestanden. 1.441 Minutenstände mit je 2.500 eindeutigen IDs. Fünf Bildpaare bei 720p und 1080p geprüft. 32 von 48 Tagesproben im Zielbereich. In vier Läufen alle 151 Stadtminuten identisch. | [Messwerte und Sichtprüfung](messungen/m2-morgen.md) für M8 aufbewahren. An Kreuzungen können Figuren einander verdecken. Wiedererkennen der Tasche mit einer Testperson prüfen. |
| M2 · Verkehr und Detailansichten | 18.12.2026 · `26d6225` | 18 Tests bestanden. Für 588 Personenfahrten waren mit Fahrgemeinschaften 337 Autofahrten nötig, bei Einzelbelegung 588. Alle 24 Zoomwechsel abgeschlossen. | [Messbericht](messungen/m2-verkehr.md) für M8. Belegung und Lesbarkeit bei mehr Verkehr vergleichen. Bei längerem Spiel die Wiederholungen im Büro beobachten. |
| M3 · Der erste Fall | 18.12.2026 · Spielcode `ac023a7` | 28 Tests bestanden. Die vier Zähler ergeben bei allen 1.441 Ständen 2.500. Im leeren Büro bleibt die Kurve beim Referenzwert 146. Alle 24 Kamerafahrten sind abgeschlossen. | [Testbericht](messungen/m3-erster-fall.md) · Vor M4 prüfen, wie eine Testperson das spätere Rotwerden und den Unterschied zwischen Orts- und Stadtwert erklärt. |

## Nach der ersten Testversion

Die nächste Stadt wählen wir nach dem Test der Kleinstadt. Ein Bergdorf mit Gondel oder eine Ferieninsel mit Fähre würde zeigen, wie gut sich das Prinzip der Linie 1 auf einen anderen Tisch übertragen lässt. Für größere Szenarien erst 10.000, später versuchsweise 50.000 Einwohner messen. Beides sind offene Belastungstests.

Weitere Kandidaten sind ein Zeitungsarchiv, eigene Aufnahmen als Titelbilder, Weltereignisse mit Folgen für die Stadt, mehrere Wellen, Schulschließungen, Kontaktbeschränkungen und der Krankenhausausbau. Für die erste Testversion sind sie nicht erforderlich.
