# BL-009 / BL-010 – Datenbank-Bestandsaufnahme: Ergebnis

**Projekt:** EMC Mitgliederverwaltung  
**Version:** 0.1  
**Stand:** 23.11.2026  
**Status:** Bestandsaufnahme abgeschlossen; Änderungen noch nicht durchgeführt  
**Umgebungen:** `emc_mitglieder_dev`, `emc_mitglieder_test`, `emc_mitglieder_prod` (MariaDB)

## 1. Anlass und Ziel

Im Rahmen der Anforderungsanalyse zu **BL-010 Funktionen** wurden Datenbankregeln mit der bereits behandelten Funktion **BL-009 Ehrungen** verglichen. Ziel war die Feststellung des tatsächlichen Schemazustands in DEV, TEST und PROD sowie des Änderungsbedarfs. Die Untersuchung erfolgte ausschließlich durch lesende Abfragen auf `information_schema` und Bestandsdaten. **Es wurden keine Datenbankänderungen durchgeführt.**

Der Vergleich umfasst die Tabellen `tblEhrungen`, `tblEhrungen_FT`, `tblFunktionen` und `tblFunktionen_FT`, ihre Fremdschlüssel und Indizes sowie ausgewählte Datenqualitätsprüfungen.

## 2. Spaltenstrukturen

### 2.1 Zuordnungstabellen

| Tabelle | Spalte | Datentyp | DEV | TEST | PROD |
|---|---|---|---|---|---|
| `tblEhrungen` | `IDTabEhrungen` | `int(10)` | NOT NULL, AUTO_INCREMENT | gleich | gleich |
| `tblEhrungen` | `Mitgliedsnummer` | `varchar(5)` | NOT NULL | gleich | gleich |
| `tblEhrungen` | `IDEhrungen` | `int(10)` | **NOT NULL** | **NOT NULL** | **NULL erlaubt** |
| `tblEhrungen` | `EhrungenTermin` | `date` | NULL erlaubt | gleich | gleich |
| `tblFunktionen` | `IDTabFunktionen` | `int(10)` | NOT NULL, AUTO_INCREMENT | gleich | gleich |
| `tblFunktionen` | `Mitgliedsnummer` | `varchar(5)` | NOT NULL | gleich | gleich |
| `tblFunktionen` | `IDFunktionen` | `int(11)` | NULL erlaubt | gleich | gleich |
| `tblFunktionen` | `FunktionenTerminvon` | `date` | NULL erlaubt | gleich | gleich |
| `tblFunktionen` | `FunktionenTerminbis` | `date` | NULL erlaubt | gleich | gleich |

### 2.2 Fachtabellen

| Tabelle | Spalte | Definition in allen drei Umgebungen |
|---|---|---|
| `tblEhrungen_FT` | `IDEhrungen` | `int(10) NOT NULL AUTO_INCREMENT` |
| `tblEhrungen_FT` | `Ehrungen` | `varchar(50)`, NULL erlaubt |
| `tblFunktionen_FT` | `IDFunktionen` | `int(11) NOT NULL DEFAULT 0` |
| `tblFunktionen_FT` | `Funktion` | `varchar(255)`, NULL erlaubt |

**Befund:** Bei den untersuchten Spalten besteht genau eine Abweichung zwischen den Umgebungen: `tblEhrungen.IDEhrungen` erlaubt in PROD noch NULL. Für `tblFunktionen.IDFunktionen` ist NULL derzeit in allen drei Umgebungen erlaubt.

## 3. Fremdschlüssel und Referenzregeln

Alle vier nachfolgend aufgeführten Fremdschlüssel existieren **in DEV, TEST und PROD mit identischen Regeln**.

| Quelltabelle / Spalte | Referenz | ON UPDATE | ON DELETE |
|---|---|---|---|
| `tblEhrungen.IDEhrungen` | `tblEhrungen_FT.IDEhrungen` | RESTRICT | RESTRICT |
| `tblEhrungen.Mitgliedsnummer` | `tblMitglieder.Mitgliedsnummer` | RESTRICT | CASCADE |
| `tblFunktionen.IDFunktionen` | `tblFunktionen_FT.IDFunktionen` | RESTRICT | RESTRICT |
| `tblFunktionen.Mitgliedsnummer` | `tblMitglieder.Mitgliedsnummer` | RESTRICT | CASCADE |

In DEV wurden zusätzlich sämtliche Fremdschlüssel ermittelt, die auf `tblMitglieder` verweisen. Sieben Tabellen verwenden einheitlich `ON UPDATE RESTRICT` und `ON DELETE CASCADE`: `tblChorkleidung`, `tblDatenschutz`, `tblEhrungen`, `tblFunktionen`, `tblKontaktdaten`, `tblMitgliedschaft` und `tblVerteiler`.

### Fachliche Entscheidung zum Löschen

Die zunächst für BL-010 erwogene Regel `ON DELETE RESTRICT` gegenüber `tblMitglieder` wurde nach der Bestandsaufnahme **ausdrücklich verworfen**. Stattdessen gilt:

- **Austritt oder Tod:** Mitglied und historische Zuordnungen bleiben erhalten; die fachlich vereinbarten Regeln zum Beenden laufender Funktionen gelten weiter.
- **Tatsächliches Löschen eines Mitgliedsdatensatzes:** Zugehörige Daten sollen vollständig mitgelöscht werden. Das bestehende `ON DELETE CASCADE` ist daher erwünscht.
- Änderungen der Mitgliedsnummer sind fachlich nicht vorgesehen; die Nummer wird automatisch vergeben und bleibt grundsätzlich unveränderlich.

**Folge:** Für die vier geprüften Fremdschlüssel sind keine Anpassungen erforderlich. Ob sämtliche mitgliedsbezogenen Daten allein durch die ermittelten Fremdschlüssel erfasst werden, ist damit nicht vollständig nachgewiesen; dies ist bei einem späteren Löschkonzept gesondert zu prüfen.

## 4. Indizes und Eindeutigkeit

### 4.1 Ehrungen

| Index | DEV | TEST | PROD |
|---|---|---|---|
| Primärschlüssel auf `IDTabEhrungen` | vorhanden | vorhanden | vorhanden |
| Nicht eindeutiger Index `fk_ehrungen_ehrungen_ft` auf `IDEhrungen` | vorhanden | vorhanden | vorhanden |
| UNIQUE für Mitglied und Ehrungsart | `uq_mitglied_ehrung` (`Mitgliedsnummer`, `IDEhrungen`) | identisch | **abweichend**: `uq_mitglied_ehrung_termin` (`Mitgliedsnummer`, `IDEhrungen`, `EhrungenTermin`) |
| Primärschlüssel `tblEhrungen_FT.IDEhrungen` | vorhanden | vorhanden | vorhanden |

**Bewertung:** DEV und TEST verhindern datenbankseitig die mehrfache Zuordnung derselben Ehrungsart zu einem Mitglied. In PROD ist dieselbe Ehrungsart mit unterschiedlichen Datumswerten mehrfach möglich; bei NULL-Datumswerten kann der zusammengesetzte UNIQUE-Index identische Zuordnungen ebenfalls zulassen. Das entspricht nicht der für BL-009 vereinbarten Eindeutigkeit.

### 4.2 Funktionen

Die folgenden Indizes sind in **allen drei Umgebungen identisch**:

- `PRIMARY` auf `tblFunktionen.IDTabFunktionen`.
- Nicht eindeutiger Index `fk_funktionen_funktionen_ft` auf `IDFunktionen`.
- Nicht eindeutiger zusätzlicher Index `IDTabFunktionen` auf `IDTabFunktionen`.
- UNIQUE `uq_mitglied_funktion_zeitraum` auf (`Mitgliedsnummer`, `IDFunktionen`, `FunktionenTerminvon`, `FunktionenTerminbis`).
- `PRIMARY` auf `tblFunktionen_FT.IDFunktionen`.

**Bewertung:** Der UNIQUE-Index verhindert keine Überschneidungen von Zeiträumen derselben Funktion und erlaubt wegen der NULL-Semantik von MariaDB unter Umständen auch identische Zuordnungen. Die für BL-010 vereinbarte Prüfung zeitlicher Überschneidungen muss daher in der Anwendungslogik erfolgen. Die Wirksamkeit bei konkurrierenden Schreibvorgängen ist bei der technischen Umsetzung zu berücksichtigen. Der zusätzliche Index auf `IDTabFunktionen` erscheint redundant zum Primärschlüssel und sollte vor einer eventuellen Entfernung technisch geprüft werden; eine Entfernung ist noch nicht beschlossen.

## 5. Prüfungen vorhandener Daten

| Umgebung | Prüfung | Ergebnis |
|---|---|---|
| DEV | `tblFunktionen`: Anzahl Datensätze | 11 |
| DEV | `tblFunktionen.IDFunktionen IS NULL` | 0 |
| PROD | `tblFunktionen`: Anzahl Datensätze | 11 |
| PROD | `tblFunktionen.IDFunktionen IS NULL` | 0 |
| PROD | `tblEhrungen`: Anzahl Datensätze | 329 |
| PROD | `tblEhrungen.IDEhrungen IS NULL` | 0 |
| PROD | Mehrfachvorkommen (`Mitgliedsnummer`, `IDEhrungen`) | Keine Treffer |

Die Prüfungen belegen, dass in den untersuchten DEV-/PROD-Beständen keine NULL-Funktionsarten vorliegen und dass die PROD-Ehrungen weder NULL-Ehrungsarten noch Mehrfachzuordnungen derselben Ehrungsart je Mitglied enthalten. **Eine entsprechende Bestandsdatenprüfung für TEST wurde nicht durchgeführt.** Weitere Datenqualitätsregeln, etwa die zeitliche Überschneidungsfreiheit von Funktionen, wurden mit diesen Abfragen nicht vollständig geprüft.

## 6. Abgeleiteter Änderungsbedarf

| Bereich | Umgebung | Maßnahme | Status |
|---|---|---|---|
| BL-009 Ehrungen | PROD | `tblEhrungen.IDEhrungen` auf `NOT NULL` setzen | Geplant, nicht umgesetzt |
| BL-009 Ehrungen | PROD | UNIQUE (`Mitgliedsnummer`, `IDEhrungen`) an DEV/TEST angleichen | Geplant, nicht umgesetzt |
| BL-010 Funktionen | DEV | `tblFunktionen.IDFunktionen` auf `NOT NULL` setzen | Geplant, nicht umgesetzt |
| BL-010 Funktionen | TEST | `tblFunktionen.IDFunktionen` auf `NOT NULL` setzen | Geplant, nicht umgesetzt |
| BL-010 Funktionen | PROD | `tblFunktionen.IDFunktionen` auf `NOT NULL` setzen | Geplant, nicht umgesetzt |

**Keine Änderung erforderlich:** Bestehende Fremdschlüssel sowie ihre `ON UPDATE`-/`ON DELETE`-Regeln für Ehrungen und Funktionen.

**Technische Prüfpunkte, noch keine beschlossenen Änderungen:** Redundanter Index `tblFunktionen.IDTabFunktionen`; Eignung des UNIQUE-Index für Funktionen; konsistente Bereitstellung des Schemas in JUnit-Tests; mögliche weitere, nicht über Fremdschlüssel abgesicherte Mitgliedsbezüge.

## 7. Vorgehen bei der späteren Umsetzung

1. Änderungen als versionierte Datenbankmigrationen beziehungsweise nachvollziehbare SQL-Änderungsschritte vorbereiten. Vor jeder Änderung aktuelle Struktur und Daten erneut prüfen und eine geeignete Sicherung vorsehen.
2. Anpassungen zuerst in DEV ausführen und prüfen; TEST muss dieselben Regeln erhalten, einschließlich einer möglichen automatisierten Schemaerzeugung oder Zurücksetzung durch JUnit.
3. PROD erst nach gesonderter Prüfung und ausdrücklicher Freigabe anpassen. Die BL-009-Korrektur ist als Schemaangleichung und nicht als fachliche Erweiterung zu behandeln.
4. Backend-Validierung und Tests für BL-010 müssen die fachlichen Zeitregeln abdecken; Datenbank-UNIQUE ersetzt diese Prüfung nicht.

## 8. Abgrenzung und Abschluss

Die Bestandsaufnahme erfasst **Spalten, Fremdschlüssel und Indizes der vier genannten Tabellen in allen drei Datenbanken**, zusätzlich die von `tblMitglieder` abhängigen Fremdschlüssel in DEV sowie ausgewählte Datenprüfungen in DEV und PROD. Sie ist keine vollständige Datenbankinventur und kein Nachweis, dass sämtliche Tabellen oder Testinitialisierungen der drei Umgebungen identisch sind.

**Ergebnis:** Der strukturelle Änderungsbedarf für BL-009 und BL-010 ist auf die in Abschnitt 6 genannten Punkte eingegrenzt. Die Bestandsaufnahme ist abgeschlossen; **keine der Änderungen wurde bisher ausgeführt**. Als nächster fachlicher Arbeitsschritt kann der Anforderungsentwurf `BL-010-funktionen-v0.1.md` erstellt werden.
