# Spielkonzept

[Projektübersicht](../README.md) · [Gestaltung](gestaltung.md) · [Namensrecherche](namensrecherche.md)

## Die erste Busfahrt

Du entdeckst ein rotes Strichmännchen zwischen den blauen auf dem Weg zur Arbeit. Es steigt in den Bus. Ein paar Haltestellen später verteilen sich die Fahrgäste auf Büro, Schule und Marktplatz. Erst als am Café weitere rote Figuren auftauchen, wird klar, dass du mehr als diese eine Busfahrt im Blick behalten musst.

Beim nächsten Versuch führst du früh eine Maskenpflicht ein. Die Masken sind sofort zu sehen. Ob du damit durch die morgendliche Stoßzeit kommst, zeigt sich erst, wenn die Menschen aus den Büros zur Mittagspause zurückkehren.

Diese kleine Geschichte beschreibt den Kern des Spiels. Man soll einer Figur aus Neugier folgen können und dabei etwas über die ganze Stadt erfahren.

## Grundidee

- **Rolle** – Du leitest das Gesundheitsministerium und entscheidest für die ganze Stadt. Die Strichmännchen wählen ihre Wege selbst.
- **Ziel** – Möglichst viele Menschen sollen den Ausbruch überleben. Wer die Ausbreitung eindämmt und Immunität aufbaut, kann die Stadt durch die Krise bringen.
- **Dauer** – Der erste Entwurf sieht drei bis fünf Minuten Spielzeit vor. Als längere Variante stehen zehn bis fünfzehn Minuten zur Diskussion. Die Lesezeit während einer Sonderausgabe kommt jeweils hinzu.
- **Wiederholung** – Nach der Auswertung kannst du dieselbe Stadt mit einer anderen Strategie spielen oder zu einem neuen Schauplatz wechseln.

Die Krankheit bleibt fiktiv. Das Spiel veranschaulicht Ansteckungsketten und die Folgen von Entscheidungen. Es liefert keine medizinischen Vorhersagen. Sämtliche Zahlen in den Entwürfen sind Spielbeispiele.

## Die ganze Stadt auf einem Tisch

![Spielansicht mit der Miniaturstadt auf einem Holzsockel, dem gelben Bus im Vordergrund, der Statistik und sechs Maßnahmen rechts sowie dem Nachrichtenticker unten.](bilder/diorama-tisch.png)

In der Grundansicht siehst du die ganze Stadt bis zum Rand des Holzsockels. Du kannst den Weg von den Wohnhäusern über den Marktplatz bis zur Schule überblicken, ohne über eine Karte zu scrollen. Zoomst du näher heran, erkennst du erst die Schlange an der Haltestelle, dann die einzelnen Fahrgäste und schließlich die weißen Masken in den Busfenstern.

Rechts bleiben Uhr, Pause, Zeitraffer, Stadtwerte und die sechs Maßnahmen beim Zoomen an ihrem Platz. Die rote Kurve zeigt, wie sich die Zahl der aktuell Erkrankten entwickelt. Darunter siehst du, wie viel Geld noch da ist und wie es um Zufriedenheit und Wirtschaft steht. Unten läuft der Nachrichtenticker über die gesamte Bildschirmbreite.

## Wer in der Stadt lebt

Für die erste Kleinstadt wollen wir **2.500 Einwohner individuell simulieren**. Jeder hat einen Wohnort, einen Tagesablauf, bevorzugte Wege und Verkehrsmittel sowie einen Gesundheitszustand. Wer an der Schule aus dem Bus steigt, ist dieselbe Person, die am Marktplatz eingestiegen ist. Auch hinter einer Hauswand läuft ihr Tag weiter.

In der Gesamtansicht sollen tagsüber meist **120 bis 180 Strichmännchen gleichzeitig** zu sehen sein. Wie viele es tatsächlich sind, ergibt sich aus dem Tagesablauf und deinen Entscheidungen. Morgens können an den Haltestellen mehr Menschen zusammenkommen. Nachts oder während eines Lockdowns dürfen die Straßen fast leer sein.

Die Statistik erfasst die ganze Stadt. Im Bild sind am dritten Tag um 08:30 Uhr von den ursprünglich 2.500 Einwohnern 2.284 gesund, 146 krank, 62 genesen und 8 verstorben. Nur ein Teil der 146 Erkrankten ist draußen zu sehen. Ein Klick auf die Schule könnte zum Beispiel zeigen, wie viele Menschen sich gerade dort aufhalten und wie viele davon krank sind.

### Tagesablauf und sichtbare Figuren

Die folgenden Zahlen sind Richtwerte für die Gestaltung der Gesamtansicht. Sie sind weder feste Obergrenzen noch gemessene Leistungswerte.

| Tageszeit | Sichtbar | Was im Wimmelbild passiert |
| --- | ---: | --- |
| Morgens | 160–220 | In den Wohnhäusern gehen die Lichter an. Kinder laufen zur Schule, Erwachsene fahren mit Rad, Auto oder Bus zu Büro und Fabrik. |
| Vormittags | 80–120 | Die Büros sind besetzt, auf dem Schulhof ist es bis zur Pause ruhig. |
| Mittags | 140–180 | Aus den Büros strömen Menschen ins Café, zum Markt und in den Park. Im Supermarkt bildet sich eine Schlange. |
| Abends | 100–150 | Der Bus fährt zurück ins Wohnviertel. Manche Figuren treffen Freunde im Restaurant, andere gehen direkt nach Hause. |
| Nachts | 10–30 | Auf den Straßen wird es ruhig. In Wohnungen und Krankenhaus bleiben einzelne Fenster hell. |

### Was im Hintergrund weiterläuft

Im Bus genügt es, die Fahrgäste der jeweiligen Fahrt zuzuordnen. In einem Gebäude kann die Simulation festhalten, wer sich in welchem Raum aufhält und wann die nächste Aktivität beginnt. Nur die sichtbaren Figuren brauchen eine laufende Animation. Ein Kameraschwenk oder Zoom darf weder Begegnungen noch die Stadtwerte verändern.

Für spätere Städte wollen wir die Simulation mit **10.000 Einwohnern** testen. **50.000** wären ein weiterer Belastungstest. Ein erster Rechenversuch hat nur Ortswechsel und Zähler erfasst. Wie viele Einwohner mit Wegfindung, Begegnungen, Grafik und Zeitraffer flüssig laufen, muss der spielbare Prototyp zeigen.

### Der erste Fall

Ein Ausbruch beginnt mit einer oder wenigen erkrankten Figuren. Begegnungen können zu weiteren Erkrankungen führen. Wer sich neu angesteckt hat, trägt die Krankheit im Laufe des eigenen Tages an andere Orte. Aus wenigen roten Punkten können ganze Gruppen werden. Weitere Ausbrüche sind für neue Runden vorgesehen. Ob es mehrere Wellen innerhalb einer Runde gibt, ist offen.

### Was die Farben erzählen

Blau und Rot sind die beiden zentralen Signale. Die übrigen Zustände sind Vorschläge für die Auswertung und die Darstellung im Spiel.

| Zustand | Darstellung | Bedeutung im Spiel |
| --- | --- | --- |
| Gesund | Blau, ursprünglich auch Schwarz erwogen | Die Figur geht ihrem Alltag nach. |
| Krank | Rot, gelegentlich mit kleinen Hustenstrichen | Die Figur kann andere anstecken. |
| Genesen | Grün | Die Figur hat die Krankheit überstanden und ist im Spiel vorerst immun. |
| Geimpft | Violett oder kleines Abzeichen | Die Figur hat an der Impfkampagne teilgenommen. |
| Verstorben | Grau in Statistik und Bilanz | Die Figur nimmt nicht mehr am Stadtleben teil. |

**Vorschlag für eindeutige Zähler.** Eine Impfung kann sich mit anderen Zuständen überschneiden. Deshalb könnte ein Abzeichen die Impfung zeigen, während die Körperfarbe den aktuellen Gesundheitszustand angibt. Wer geimpft und krank ist, bleibt so als rote Figur sichtbar und wird in der Bevölkerung nur einmal gezählt.

## Entscheidungen während der Runde

Du beobachtest die Stadt, aktivierst oder lockerst Maßnahmen und siehst, wie sich der Alltag ändert. Eine sichtbare Reaktion zeigt sofort, dass die Entscheidung angekommen ist. Der Verlauf der Runde zeigt später, ob sie ausgereicht hat.

In der rechten Spalte stehen sechs Maßnahmen zur Wahl. Aktive Maßnahmen sind mintgrün hinterlegt. Kosten, Wirkungsstärke und Dauer sind noch offen.

| Schaltfläche | Entscheidung | Sichtbare Folge |
| --- | --- | --- |
| Masken | Eine Maskenpflicht einführen | Kleine weiße Masken erscheinen auf den Gesichtern, auch im Bus. |
| Hygiene | Händewaschen und Hygienestationen fördern | Spender tauchen an Eingängen auf. Figuren halten dort kurz an. |
| Aufklärung | Eine Informationskampagne finanzieren | Plakate erscheinen an Haltestellen und auf dem Platz. Mehr Figuren beachten die Empfehlungen. |
| Impfen | Eine Impfkampagne starten | Ein Impfzentrum öffnet. Vor dem Eingang entsteht eine Schlange, danach tragen Figuren eine Kennzeichnung. |
| Homeoffice | Büroarbeit nach Hause verlagern | Morgens bleiben einige Wohnungen belebt. Busse und Büros leeren sich. |
| Lockdown | Das öffentliche Leben stark einschränken | Die Tische im Café bleiben leer, der Verkehr versiegt und die Stadt wird leiser. |

Weitere Ideen sind **Schulschließungen**, **Kontaktbeschränkungen** für größere Gruppen und der **Ausbau des Krankenhauses**. Letzterer würde die Versorgungskapazität erhöhen. Beim Beenden einer Kampagne bleiben bereits erfolgte Impfungen bestehen.

### Warum nicht alles gleichzeitig einschalten?

Drei vorgeschlagene Größen machen den Zeitpunkt einer Entscheidung wichtig.

- Das **Budget** begrenzt, welche Kampagnen und Ausbauten du finanzieren kannst.
- Die **Zufriedenheit** kann bei langen oder einschneidenden Einschränkungen sinken.
- Die **Wirtschaft** leidet, wenn Geschäfte geschlossen bleiben und weniger gearbeitet wird.

Ein Beispiel für die letzte Minute einer Runde ist ein fast leerer Marktplatz mit nur noch wenigen roten Figuren. Die Krankenzahl sinkt, die Geschäfte stehen still. Lässt du das Café wieder öffnen, während die Maskenpflicht im Bus bestehen bleibt? Diese Entscheidung soll auch bei einem erfolgreichen Verlauf interessant bleiben.

## Nachrichten aus der Stadt und der Welt

### Der Stadtbote

Es raschelt, die Uhr bleibt stehen und eine Zeitung landet leicht schräg auf dem Tisch. Hinter der **Sonderausgabe des Stadtboten** wird die Stadt dunkler. Die Statistik rechts bleibt lesbar. Ein Klick auf **Weiter** schließt die Zeitung und lässt die Zeit wieder laufen.

![Der Stadtbote liegt über dem abgedunkelten Diorama. Die Titelseite zeigt die Schlagzeile „146 Erkrankte – Sorge um die Linie 1“, ein Foto der Haltestelle und die Schaltfläche „Weiter“.](bilder/diorama-sonderausgabe.png)

Am dritten Tag meldet die Zeitung **„146 Erkrankte – Sorge um die Linie 1“**. Die Zahl stammt aus der Stadtstatistik. Das gerasterte Schwarz-Weiß-Foto zeigt die volle Haltestelle am Marktplatz. Vor der Bustür fällt eine einzige rote Figur auf. Nach dem Lesen kannst du direkt zur Haltestelle zoomen und beobachten, wohin die Fahrgäste weiterfahren.

Welche Ausgabe erscheint, hängt vom Verlauf der Partie ab. Datum, Uhrzeit, Zahlen und Schauplatz sollen zur Situation passen. Für das Titelbild könnte das Spiel im entscheidenden Moment selbst eine Aufnahme vom Tisch machen.

| Ereignis | Mögliche Schlagzeile |
| --- | --- |
| Erster Fall | Erster Krankheitsfall in unserer Stadt! |
| Maskenpflicht tritt in Kraft | Ein neues Gesicht für unsere Stadt |
| Krankenhaus erreicht seine Kapazitätsgrenze | Ärzte und Pflegekräfte am Limit |
| Lockdown beginnt | Eine Stadt steht still |
| Die Zahl der Erkrankten sinkt deutlich | Endlich wieder Hoffnung! |

Im ersten Spieltest wollen wir herausfinden, ob drei bis fünf Sonderausgaben in fünf Minuten zu oft unterbrechen. In ruhigen Partien können es weniger sein. Kleinere Ereignisse gehören in den Ticker. Ein Zeitungsarchiv könnte später die wichtigsten Momente einer Partie zum Nachlesen festhalten.

### Weltnachrichten am unteren Bildrand

Der schmale Lauftext im Stil eines Nachrichtensenders begleitet die Partie, ohne sie zu unterbrechen.

> **WELTNACHRICHTEN** · +++ Erste Fälle in der Nachbarstadt gemeldet +++ Enten erobern den Marktplatz +++

Lokale Meldungen greifen auf, was auf dem Tisch passiert, etwa eine überfüllte Buslinie. Nachrichten aus anderen Städten erzählen, wie sich die Lage außerhalb des Dioramas entwickelt. Dazwischen ist Platz für kleine Geschichten. Wenn die Zeitung meldet, dass die Enten den Brunnen besetzt haben, soll man sie dort auch entdecken können.

Für spätere Runden könnten einzelne Ankündigungen den Tagesablauf oder das Budget verändern. Ein Stadtfest lockt am Abend Menschen auf den Platz, zugesagte Hilfsgelder erweitern den Spielraum für die nächste Maßnahme.

## Vom ersten Fall zur Bilanz

Möglicher Spannungsbogen für eine fünfminütige Runde. Die Ereignisse hängen vom Spielverlauf ab.

| Spielzeit | Situation |
| --- | --- |
| Minute 1 | Die Stadt erwacht. Du entdeckst den ersten Fall. |
| Minute 2 | Mehrere Wege kreuzen sich. Du entscheidest über erste Maßnahmen. |
| Minute 3 | Die Lage spitzt sich zu oder die ersten Gruppen erholen sich. |
| Minute 4 | Du verschärfst Maßnahmen oder wagst erste Lockerungen. |
| Minute 5 | Die Stadt zieht Bilanz. Du vergleichst das Ergebnis mit dem letzten Versuch. |

Im besten Fall klingt der Ausbruch ab und die Stadt überlebt. Im Extremfall erkranken und sterben alle. Für Verläufe dazwischen sind Siegschwelle, ein mögliches vorzeitiges Rundenende und die Gewichtung der Sterne noch festzulegen.

> **Beispiel für einen Ergebnisbildschirm**
>
> Deine Stadt hat überlebt! ★★★★☆
>
> Von 2.500 Einwohnern haben 2.472 überlebt, 28 sind verstorben.
>
> 384 Menschen sind im Verlauf der Runde mindestens einmal erkrankt.
>
> 62 % Budget übrig · 78 % Zufriedenheit · 84 % Wirtschaftsleistung

Die Zahl der aktuell Erkrankten kann am Ende null sein, obwohl im Verlauf der Runde Hunderte krank waren. Die Bilanz trennt diese beiden Angaben.

## Fragen für einen ersten Spieltest

1. Kann man vom ersten roten Strichmännchen bis zum nächsten Halt verfolgen, wer im Bus mitgefahren ist?
2. Erkennen Spielende den Unterschied zwischen Homeoffice und Lockdown allein am Stadtbild?
3. Lassen sich bei 120 bis 180 sichtbaren Figuren die roten Strichmännchen auch am hinteren Tischrand finden? Bleibt die Haltestelle im Berufsverkehr lesbar?
4. Verstehen Spielende, warum die Statistik mehr Erkrankte zählt, als sie auf der Straße sehen?
5. Welche Schlagzeile führt zu einer Entscheidung? Wann stört die Unterbrechung, und wann reicht der Ticker?
6. Reichen drei bis fünf Minuten zum Beobachten und Eingreifen oder spielt sich die Stadt mit zehn bis fünfzehn Minuten besser?
7. Welche der drei Größen Budget, Zufriedenheit und Wirtschaft verändert tatsächlich eine Entscheidung?
8. Können Spielende nach der Bilanz sagen, was sie in der nächsten Runde anders machen möchten?
