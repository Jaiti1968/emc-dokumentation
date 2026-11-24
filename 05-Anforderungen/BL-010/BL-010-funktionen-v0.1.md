# BL-010 – Funktionen: Anforderungsentwurf

**Projekt:** EMC Mitgliederverwaltung  
**Dokument:** `BL-010-funktionen-v0.1.md`  
**Version:** 0.1  
**Stand:** 23.11.2026  
**Status:** Anforderungsentwurf – fachliche Festlegungen aus der Analyse übernommen; Dokument noch nicht freigegeben  
**Bezug:** BL-009 Ehrungen; `BL-009-BL-010-Datenbank-Bestandsaufnahme-Ergebnis-v0.1.md`

## 1. Ziel und Ausgangssituation

Die in der bisherigen Access-Mitgliederverwaltung vorhandenen **Funktionszuordnungen** werden in die webbasierte EMC Mitgliederverwaltung überführt. Die Verwaltung erfolgt in der vorhandenen React-Anwendung über das Spring-Boot-Backend und die bestehende MariaDB-Datenbank.

BL-010 ergänzt die Mitgliederverwaltung um die Anzeige, Anlage, Bearbeitung und Löschung von Funktionen eines Mitglieds. Das Bedienkonzept orientiert sich an **BL-009 Ehrungen**. Der wesentliche fachliche Unterschied: **Dieselbe Funktion darf ein Mitglied mehrfach ausüben, wenn sich die zugehörigen Zeiträume nicht überschneiden.**

## 2. Geltungsbereich und Abgrenzung

**Bestandteil von BL-010:**

- Funktionszuordnungen eines Mitglieds anzeigen, anlegen, bearbeiten und löschen.
- Vorhandene Funktionsarten aus `tblFunktionen_FT` zur Auswahl anbieten.
- Zeiträume, zeitliche Konflikte und fachliche Zulässigkeit prüfen.
- Den aus Datumswerten abgeleiteten Status einer Zuordnung anzeigen.
- Die bereits beschlossenen Berechtigungen und das vorhandene Bedienverhalten berücksichtigen.
- Notwendige Anpassungen an `tblFunktionen` in DEV, TEST und PROD vorbereiten und im Umsetzungsprozess ausführen.

**Nicht Bestandteil:**

- Pflege der Funktionsarten in `tblFunktionen_FT` (Anlage, Umbenennung oder Löschung von Funktionsarten).
- Eigenständige Neugestaltung der Mitgliederverwaltung oder des Berechtigungssystems.
- Fachliche Änderungen an BL-009 Ehrungen.
- Implementierung eines allgemeinen Löschdialogs für Mitglieder; die hierfür beschlossene Datenbankregel ist dennoch zu beachten.

## 3. Datenbasis

### 3.1 Bestehende Tabellen

**`tblFunktionen`**

| Spalte | Bedeutung | Fachliche Vorgabe |
|---|---|---|
| `IDTabFunktionen` | Technischer Primärschlüssel | Automatisch erzeugt, nicht manuell editierbar |
| `Mitgliedsnummer` | Zugehöriges Mitglied | Pflicht; aus dem gerade bearbeiteten Mitglied abgeleitet |
| `IDFunktionen` | Funktionsart | Pflicht |
| `FunktionenTerminvon` | Beginn der Funktionsausübung | Optional, reines Datum |
| `FunktionenTerminbis` | Ende der Funktionsausübung | Optional, reines Datum |

**`tblFunktionen_FT`** enthält `IDFunktionen` und `Funktion`. Die bestehenden Funktionsarten werden gelesen, nicht innerhalb von BL-010 gepflegt. Zum Zeitpunkt der Analyse sind sieben Funktionsarten vorhanden.

### 3.2 Datenbankabgleich

Die abgeschlossene Bestandsaufnahme ergab:

- `tblFunktionen.IDFunktionen` erlaubt derzeit in **DEV, TEST und PROD** NULL; Ziel ist `NOT NULL` in allen drei Umgebungen.
- Die beiden erforderlichen Fremdschlüssel sind bereits in allen drei Umgebungen vorhanden.
- Funktionsart → Fachtabelle: `ON UPDATE RESTRICT`, `ON DELETE RESTRICT`.
- Funktionszuordnung → Mitglied: `ON UPDATE RESTRICT`, `ON DELETE CASCADE`.
- `ON DELETE CASCADE` gegenüber der Mitgliedertabelle ist **ausdrücklich gewünscht**: Wird ein Mitglied tatsächlich gelöscht, sollen dessen abhängige Daten vollständig gelöscht werden. Ein regulärer Austritt oder Todesfall ist **keine** Löschung.
- Der vorhandene UNIQUE-Index `uq_mitglied_funktion_zeitraum` ersetzt die fachliche Prüfung auf Überschneidungen nicht, insbesondere bei NULL-Datumswerten.
- In DEV und PROD wurden jeweils elf Funktionszuordnungen und **keine** NULL-Werte in `IDFunktionen` festgestellt. Eine entsprechende Bestandsdatenprüfung für TEST steht aus.

Die technischen Einzelbefunde und die gesonderte BL-009-Schemaangleichung stehen im referenzierten Ergebnisdokument. **Es wurden noch keine Datenbankänderungen durchgeführt.**

## 4. Fachliche Regeln

### 4.1 Mehrfache Funktionsausübung

Ein Mitglied kann mehrere unterschiedliche Funktionen innehaben; deren Zeiträume dürfen sich überschneiden.

Ein Mitglied darf **dieselbe Funktion mehrfach** erhalten, sofern die einzelnen Zeiträume **nicht überlappen**. Die zeitlichen Grenzen sind einschließlich zu verstehen: Endet ein Zeitraum am 31.12.2024, darf der nächste Zeitraum derselben Funktion frühestens am 01.01.2025 beginnen.

Beispiel:

| Funktion | Von | Bis | Bewertung |
|---|---|---|---|
| Schatzmeister | 01.01.2020 | 31.12.2024 | Zulässig |
| Schatzmeister | 01.01.2025 | 31.12.2026 | Zusätzlich zulässig |
| Schatzmeister | 01.01.2024 | 31.12.2026 | Konflikt mit dem ersten Zeitraum |
| Andere Funktion | 01.01.2024 | 31.12.2026 | Trotz zeitlicher Überlappung zulässig |

### 4.2 Optionale und offene Datumsangaben

- Beginn und Ende dürfen unabhängig voneinander fehlen (`NULL`).
- Ein fehlendes Enddatum bedeutet einen **offenen, nicht abgeschlossenen Zeitraum**.
- Ein fehlendes Beginndatum bedeutet, dass der Beginn unbekannt ist; es ist nicht automatisch ein bestimmtes Datum anzunehmen.
- Ein Enddatum darf nicht vor dem Beginndatum liegen, sofern beide vorhanden sind.
- Bei derselben Funktion darf es nicht mehrere Zuordnungen mit offenem Ende geben, wenn sich die Überschneidungsfreiheit nicht nachweisen lässt.
- Auch mehrere historische Einträge mit unbekanntem Beginn sind unzulässig, wenn sich ihre Überschneidungsfreiheit nicht nachweisen lässt.
- Grundregel: Eine weitere Zuordnung derselben Funktion darf nur gespeichert werden, wenn die Zeiträume **nachweislich überschneidungsfrei** sind. Unbekannte Grenzen dürfen nicht als Beweis für getrennte Zeiträume gewertet werden.
- Zukünftige Zeiträume sind erlaubt, auch im Anschluss an eine aktuell laufende Zuordnung derselben Funktion, sofern diese ein passendes Enddatum besitzt.

### 4.3 Abgeleiteter Status

Der Status wird **berechnet und nicht in einer eigenen Datenbankspalte gespeichert**:

| Status | Regel |
|---|---|
| **Zukünftig** | Bekanntes Von-Datum liegt nach dem heutigen Datum |
| **Abgeschlossen** | Bekanntes Bis-Datum liegt vor dem heutigen Datum |
| **Laufend** | Weder zukünftig noch abgeschlossen; insbesondere bei aktuell einschließendem oder offenem Zeitraum |

Die Berechnung berücksichtigt ausschließlich das Datum, keine Uhrzeit. Grenztage gehören zum jeweiligen Zeitraum. Bei unvollständigen Datumsangaben ist „Laufend“ eine technische Anzeige nach diesen Regeln und kein Beleg für einen historisch bekannten Beginn.

### 4.4 Zulässige Mitglieder

Neue oder laufende Funktionsausübungen sind fachlich nur für **aktive oder unterstützende Mitglieder** zulässig. Für andere Mitgliederstatus, insbesondere ausgeschiedene oder verstorbene Mitglieder, dürfen keine neuen laufenden Funktionszuordnungen entstehen. Historische Funktionszuordnungen bleiben bei einem Statuswechsel erhalten.

### 4.5 Austritt und Tod

- Für ein Mitglied existiert ein Ein- und Austrittsdatum; bei erneutem Eintritt wird ein neuer Mitgliedsdatensatz angelegt.
- Bei einer Statusänderung auf **Nichtmitglied / ausgeschieden** oder **verstorben** ist das zugehörige Austritts- beziehungsweise Sterbedatum erforderlich.
- Laufende Funktionszuordnungen werden im Zuge dieser Statusänderung auf das Austritts- beziehungsweise Sterbedatum begrenzt.
- Es dürfen danach keine Funktionszeiträume verbleiben, deren Beginn oder Ende nach diesem Datum liegt.
- Entsteht ein Konflikt, beispielsweise durch einen erst nach dem Austritt beginnenden Funktionszeitraum oder ein bereits erfasstes späteres Enddatum, wird die Statusänderung verhindert und der Konflikt angezeigt.
- Die Änderung darf nicht teilweise gespeichert werden: Statusänderung und Anpassung betroffener Funktionszuordnungen müssen zusammen erfolgreich sein oder insgesamt unterbleiben.
- Ein Austritt oder Todesfall löscht **weder den Mitgliedsdatensatz noch historische Funktionszuordnungen**.

## 5. Anzeige und Bedienung im Frontend

### 5.1 Übersicht im Mitglied

Die Funktionen erscheinen im vorhandenen Kontext der Mitgliedsbearbeitung, angelehnt an BL-009 Ehrungen.

- **Keine klassische Datentabelle.** Jede Zuordnung erscheint als eigene, abgerundete, umrandete Zeile.
- Einheitliche, ausgerichtete Spalten mit den Überschriften **Funktion**, **Status**, **Von**, **Bis**.
- Spaltenüberschriften in derselben Schriftgröße wie im vereinbarten BL-009-Bedienkonzept.
- Fehlende Datumswerte werden als **„–“** dargestellt.
- Die Darstellung soll auch auf kleineren Bildschirmen, insbesondere Mobiltelefonen, benutzbar bleiben.
- Für berechtigte Benutzer gibt es die Aktion **„Funktion anlegen“** sowie Aktionen zum Bearbeiten und Löschen einer einzelnen Zuordnung.

### 5.2 Sortierung

Die Anzeige priorisiert **zukünftige und laufende** Zuordnungen vor abgeschlossenen Zuordnungen. Innerhalb des vorderen Bereichs wird absteigend nach dem Von-Datum sortiert; Einträge ohne Von-Datum stehen bei dieser Sortierung hinten. Abgeschlossene Zuordnungen folgen, absteigend nach dem Bis-Datum.

Die technische Umsetzung soll für gleiche Sortierwerte eine stabile, nachvollziehbare Reihenfolge gewährleisten; ein zusätzlicher technischer Tie-Breaker ist im Umsetzungskonzept festzulegen.

### 5.3 Anlage und Bearbeitung

- Die Anlage erfolgt über einen Dialog, entsprechend dem vorhandenen React-Bedienkonzept.
- Bei der Bearbeitung können **Funktionsart, Von-Datum und Bis-Datum** geändert werden.
- Es gibt keinen separaten fachlichen Freigabe- oder Sammelspeichervorgang; eine gültige Änderung wird wie bei den übrigen Formularen **unmittelbar gespeichert**.
- Die Validierungen gelten bei Anlage und Bearbeitung gleichermaßen; bei Bearbeitung wird der aktuell bearbeitete Datensatz nicht als eigener Überschneidungskonflikt behandelt.

### 5.4 Löschen

Vor dem Löschen erscheint eine Bestätigungsabfrage mit **Funktionsbezeichnung und Zeitraum**. Erst nach ausdrücklicher Bestätigung wird die Zuordnung unmittelbar gelöscht. Auch abgeschlossene historische Zuordnungen dürfen gelöscht werden, sofern die Rolle dazu berechtigt.

## 6. Berechtigungen

| Aktion | ADMIN | EDITOR | VIEWER |
|---|---|---|---|
| Funktionen anzeigen | Ja | Ja | Ja |
| Funktion anlegen | Ja | Ja | Nein |
| Funktion bearbeiten | Ja | Ja | Nein |
| Funktion löschen | Ja | Ja | Nein |

Die Rechte müssen nicht nur im Frontend sichtbar umgesetzt, sondern auch im Backend durchgesetzt werden. Das bestehende Rollenmodell wird nicht verändert.

## 7. Validierung und Fehlerbehandlung

Die fachlichen Prüfungen werden vor dem Speichern durchgeführt und im Backend verbindlich abgesichert. Das Frontend unterstützt mit unmittelbarer, verständlicher Rückmeldung.

- **Funktionsart fehlt:** Speichern verhindern; Pflichtfeld kenntlich machen.
- **Bis vor Von:** Speichern verhindern; Fehlermeldung am betroffenen Datumsfeld, z. B. „Das Bis-Datum darf nicht vor dem Von-Datum liegen.“
- **Überschneidung derselben Funktion:** Speichern verhindern; Meldung nennt die Funktionsart und den bereits vorhandenen, kollidierenden Zeitraum.
- **Unklare Zeitgrenzen:** Speichern verhindern, wenn die Überschneidungsfreiheit derselben Funktion nicht belegbar ist.
- **Unzulässiger Mitgliederstatus oder Zeitraum nach Austritt/Tod:** Speichern beziehungsweise betroffene Statusänderung verhindern; verständlichen Konflikt anzeigen.
- **Fehlerfall:** Bearbeitungsdialog bleibt geöffnet; bisher gespeicherte Daten bleiben unverändert.

Eine serverseitige Validierung ist auch bei direkten API-Aufrufen erforderlich. Konkurrierende Schreibvorgänge dürfen nicht dazu führen, dass fachlich unzulässige Überschneidungen unbemerkt gespeichert werden. Das Verhalten bei gleichzeitiger Bearbeitung wird **wie bei BL-009 Ehrungen** umgesetzt; für BL-010 wird keine abweichende fachliche Regel eingeführt.

## 8. Backend und Schnittstellen

- Bestehende Funktionszuordnungen eines Mitglieds lesen und mit Funktionsbezeichnung sowie berechnetem Status bereitstellen.
- Anlegen, Ändern und Löschen für ADMIN und EDITOR bereitstellen; lesender Zugriff für VIEWER.
- Alle fachlichen Regeln aus Abschnitt 4 und Abschnitt 7 serverseitig prüfen.
- Änderungen an Mitgliedsstatus, Austritts- und Sterbedatum mit der Behandlung von Funktionszeiträumen konsistent und atomar ausführen.
- Datumswerte als **reine Kalenderdaten ohne Uhrzeit** verarbeiten.
- Vorhandene Projektkonventionen für DTOs, Validierung, Fehlerantworten und Berechtigungen verwenden. Konkrete Endpunkte und Klassen sind Bestandteil des technischen Umsetzungskonzepts, nicht dieses Anforderungsentwurfs.

## 9. Datenbankanforderungen und Migration

### 9.1 Beschlossene Anpassung für BL-010

`tblFunktionen.IDFunktionen` wird in **DEV, TEST und PROD** von nullable auf `NOT NULL` umgestellt. Vor jeder Änderung sind Datenbestand und tatsächliche Struktur erneut zu prüfen. Die bestehenden Fremdschlüssel bleiben bestehen.

### 9.2 Beibehaltung bestehender Referenzregeln

| Beziehung | ON UPDATE | ON DELETE |
|---|---|---|
| `tblFunktionen.IDFunktionen` → `tblFunktionen_FT.IDFunktionen` | RESTRICT | RESTRICT |
| `tblFunktionen.Mitgliedsnummer` → `tblMitglieder.Mitgliedsnummer` | RESTRICT | CASCADE |

Die Mitgliedsnummer wird automatisch vergeben und ist anschließend fachlich unveränderlich. **Tatsächliches Löschen eines Mitglieds** soll sämtliche zugehörigen Daten entfernen; Austritt und Tod sind davon ausdrücklich zu unterscheiden.

### 9.3 Indizes und technische Prüfungen

- Der bestehende UNIQUE-Index `uq_mitglied_funktion_zeitraum` ist **keine ausreichende Absicherung** gegen Überschneidungen. Seine künftige Ausgestaltung ist technisch zu bewerten; eine Änderung oder Entfernung ist bislang nicht beschlossen.
- Der zusätzliche Index `IDTabFunktionen` erscheint redundant zum Primärschlüssel und ist vor einer eventuellen Änderung zu prüfen.
- Die Datenbankregeln von **TEST** müssen denen von DEV und PROD entsprechen; insbesondere ist zu untersuchen, wie die JUnit-Tests das Schema erzeugen oder zurücksetzen.
- Die Datenbankänderungen sind nachvollziehbar und mit gesonderter Freigabe für PROD umzusetzen.

### 9.4 Gesonderter Befund zu BL-009

Die Datenbank-Bestandsaufnahme hat zusätzlich festgestellt, dass **PROD** bei `tblEhrungen.IDEhrungen` noch NULL erlaubt und einen abweichenden UNIQUE-Index besitzt. Die erforderliche Angleichung an DEV/TEST ist **eine gesonderte BL-009-Schema-Korrektur** und keine Voraussetzung dafür, BL-010 fachlich neu zu definieren. Details stehen im Ergebnisdokument der Bestandsaufnahme.

## 10. Qualitätssicherung und Abnahmekriterien

Mindestens folgende Fälle müssen nachweislich geprüft werden:

| Nr. | Prüffall | Erwartetes Ergebnis |
|---|---|---|
| A-01 | Mitglied mit Funktionen öffnen | Zuordnungen mit Bezeichnung, Status und Daten anzeigen |
| A-02 | ADMIN/EDITOR legt gültige Funktion an | Speicherung und sofortige Anzeige |
| A-03 | VIEWER versucht schreibenden Zugriff | Im Frontend nicht angeboten; Backend verweigert Änderung |
| A-04 | Gleiche Funktion in getrennten Zeiträumen | Zulässig, einschließlich unmittelbar aufeinanderfolgender Zeiträume |
| A-05 | Gleiche Funktion mit überlappenden Zeiträumen | Abgewiesen, vorhandener Konflikt wird genannt |
| A-06 | Unterschiedliche Funktionen mit überlappenden Zeiträumen | Zulässig |
| A-07 | Von/Bis fehlen teilweise oder vollständig | Zulässig, sofern keine unaufklärbare Überschneidung entsteht |
| A-08 | Zweite offene oder zeitlich nicht abgrenzbare Zuordnung derselben Funktion | Abgewiesen |
| A-09 | Bis-Datum vor Von-Datum | Abgewiesen; Feldmeldung; keine Speicherung |
| A-10 | Zukünftige, laufende und abgeschlossene Zeiträume | Richtige Statusberechnung einschließlich Grenztagen |
| A-11 | Sortierung und fehlende Datumswerte | Vereinbarte Reihenfolge; „–“ für fehlende Daten |
| A-12 | Bearbeitung einschließlich Wechsel der Funktionsart | Gültige Änderung gespeichert, Konflikte abgefangen |
| A-13 | Löschen einer historischen Zuordnung | Erst nach Bestätigung; Berechtigung beachtet |
| A-14 | Statuswechsel mit Austritts-/Sterbedatum | Laufende Zuordnungen konsistent beendet oder Gesamtvorgang abgewiesen |
| A-15 | Gleichzeitige Änderungen | Gleiches Verhalten wie BL-009; keine unbemerkte Verletzung der Zeitregeln |
| A-16 | Datenbank-Schema in DEV, TEST, PROD | `IDFunktionen NOT NULL`; bestehende Referenzregeln erhalten |

Die bestehenden Frontend- und Backend-Testverfahren des Projekts sind zu verwenden; insbesondere müssen die Regeln für Zeiträume, Berechtigungen und Fehlerfälle automatisiert abgedeckt werden.

## 11. Umsetzung und Freigabe

1. Fachlichen Anforderungsentwurf prüfen und ausdrücklich freigeben.
2. Technische Umsetzung von Frontend, Backend und Datenbankmigration auf Basis der freigegebenen Anforderungen planen.
3. Zunächst DEV und die automatisierten Tests einschließlich TEST-Datenbank aktualisieren und prüfen.
4. PROD erst nach erfolgreicher Prüfung und separater Freigabe ändern beziehungsweise bereitstellen.

**Stand dieses Dokuments:** Entwurf v0.1. Es wurden weder durch die Bestandsaufnahme noch durch die Erstellung dieses Dokuments Datenbankänderungen vorgenommen.
