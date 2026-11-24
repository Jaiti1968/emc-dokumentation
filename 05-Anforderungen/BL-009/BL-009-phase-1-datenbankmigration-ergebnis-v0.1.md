# BL-009 – Phase 1: Datenbankmigration – Ergebnis

**Version:** 0.1  
**Stand:** 15.11.2026  
**Projekt:** EMC Mitgliederverwaltung  
**Status:** TEST und DEV abgeschlossen; PROD ausstehend

## 1. Ziel und Umfang

Die Datenbankintegrität für die Verwaltung der Ehrungen wird an die fachlichen Anforderungen von BL-009 angepasst. Je Mitglied darf eine Ehrungsart höchstens einmal vorkommen, unabhängig vom Ehrungsdatum. Eine Ehrungsart ist Pflicht; ein Ehrungsdatum darf fehlen.

Umgesetzt wurde ausschließlich die Strukturänderung an `tblEhrungen` in den Datenbanken `emc_mitglieder_test` und `emc_mitglieder_dev`. Die Produktivdatenbank wurde nicht verändert. Backend- und Frontend-Implementierung sind nicht Bestandteil dieser Phase.

## 2. Datenbankänderung

| Element | Vorher | Nachher |
|---|---|---|
| Spalte `IDEhrungen` | `INT(10) NULL` | `INT(10) NOT NULL` |
| Unique-Index | `uq_mitglied_ehrung_termin` auf (`Mitgliedsnummer`, `IDEhrungen`, `EhrungenTermin`) | `uq_mitglied_ehrung` auf (`Mitgliedsnummer`, `IDEhrungen`) |
| Spalte `EhrungenTermin` | `DATE NULL` | Unverändert |
| Primärschlüssel `IDTabEhrungen` | `INT(10)` mit Auto-Increment | Unverändert |
| Fremdschlüsselindex `fk_ehrungen_ehrungen_ft` | Vorhanden | Unverändert |

Verwendete Migration:

```sql
ALTER TABLE `tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) NOT NULL,
    DROP INDEX `uq_mitglied_ehrung_termin`,
    ADD UNIQUE INDEX `uq_mitglied_ehrung` (`Mitgliedsnummer`, `IDEhrungen`);
```

Die DDL-Anweisung ist nicht als beliebig wiederholbare Migration ausgelegt. MariaDB führt bei DDL implizite Commits aus. Vor einer erneuten Ausführung muss der Istzustand geprüft werden.

## 3. TEST – Durchführung und Ergebnis

**Datenbank:** `emc_mitglieder_test`

- Datenbankzuordnung mittels `SELECT DATABASE()` bestätigt.
- Ausgangsbestand: 0 Datensätze in `tblEhrungen`.
- Ursprünglicher Unique-Index `uq_mitglied_ehrung_termin` und Spaltendefinitionen geprüft.
- Separate SQL-Sicherung vor der Migration: `emc_mitglieder_test_pre_BL-009_2026-11-15.sql`, 21 KB, heruntergeladen am 15.11.2026 um 10:12 Uhr.
- SQL-Export auf Vorhandensein von `CREATE TABLE` und `INSERT INTO` geprüft; kein Wiederherstellungstest.
- Preflight-Skript laut Ausführungsrückmeldung erfolgreich.
- Migration erfolgreich ausgeführt; `SHOW FULL COLUMNS` und `SHOW INDEX` bestätigen die Zielstruktur.

### 3.1 Datenbankfunktionstests in TEST

| Test | Durchführung | Ergebnis |
|---|---|---|
| Ehrung ohne Ehrungsart | INSERT für Mitglied `N1001` mit `IDEhrungen = NULL` | Erwarteter Fehler `#1048`; Einfügen abgelehnt |
| Gültige Ehrung anlegen | INSERT `N1001`, Ehrungsart `1`, Datum `2026-05-06` | Erfolgreich; Testdatensatz `IDTabEhrungen = 378` |
| Doppelte Ehrungsart mit anderem Datum | INSERT `N1001`, Ehrungsart `1`, Datum `2027-05-06` | Erwarteter Fehler `#1062` auf `uq_mitglied_ehrung`; Einfügen abgelehnt |
| Testdaten bereinigen | Gezieltes DELETE für Datensatz `378` | Genau 1 Datensatz gelöscht |
| Abschließende Bestandskontrolle | `SELECT COUNT(*) FROM tblEhrungen` | 0 Datensätze |

Die neue NOT-NULL-Regel und die Eindeutigkeitsregel sind damit durch reale Schreibversuche in TEST bestätigt.

## 4. DEV – Durchführung und Ergebnis

**Datenbank:** `emc_mitglieder_dev`

| Vorprüfung | Ergebnis |
|---|---|
| Ehrungsdatensätze | 329 |
| Datensätze ohne Ehrungsart | 0 |
| Datensätze ohne Ehrungsdatum | 3; fachlich zulässig |
| Doppelte Kombinationen aus Mitgliedsnummer und Ehrungsart | 0 |
| Alter Unique-Index | `uq_mitglied_ehrung_termin`, erwartete drei Spalten |

- Neue SQL-Sicherung vor Migration am 15.11.2026 um 10:29 Uhr heruntergeladen, Größe 99 KB. Der ursprünglich angezeigte Dateiname enthielt doppelte Bestandteile; als gewünschter Archivname wurde `emc_mitglieder_dev_pre_BL-009_2026-11-15.sql` empfohlen. Eine tatsächliche Umbenennung ist nicht bestätigt.
- Migration erfolgreich ausgeführt.
- `SHOW FULL COLUMNS` bestätigt `IDEhrungen NOT NULL` und `EhrungenTermin NULL`.
- `SHOW INDEX` bestätigt `uq_mitglied_ehrung` auf (`Mitgliedsnummer`, `IDEhrungen`) sowie den unveränderten Primärschlüssel und Fremdschlüsselindex.
- Der bisherige Index `uq_mitglied_ehrung_termin` ist entfernt.
- Keine gesonderten Schreibtests in DEV durchgeführt; Datenbestand wurde vor der Migration geprüft, aber nicht anschließend erneut ausgezählt.

## 5. PROD – ausstehend

Die Datenbank `emc_mitglieder_prod` wurde in dieser Phase nicht migriert. Die spätere Umstellung benötigt eine gesonderte Freigabe, aktuelle Bestands- und Duplikatsprüfungen, eine frische Sicherung und eine anschließende Strukturkontrolle. Die Migration ist mit dem Backend-/Frontend-Deployment abzustimmen.

## 6. Zugehörige Arbeitsunterlagen

- `BL-009-ehrungen-preflight-v0.1.sql` – lesende Vorprüfungen.
- `BL-009-ehrungen-migration-v0.1.sql` – Schemaänderung.
- `BL-009-ehrungen-rueckfall-v0.1.sql` bzw. bereitgestellte Kurznamensvariante `BL-009-Rueckfallskript-v0.1.sql` – Schema-Rückfall, keine Wiederherstellung gelöschter oder veränderter Daten.
- `BL-009-ehrungen-v0.2.md` – fachliche Anforderungen.
- `BL-009-ehrungen-technisches-konzept-v0.3.md` – technisches Konzept.

Die SQL-Dateien wurden dem Anwender zum lokalen Download bereitgestellt. Die Inhalte des Rückfallskripts wurden in dieser Ergebnisdokumentation nicht erneut geprüft; eine erfolgreiche Rückfallausführung ist nicht belegt.

## 7. Offene Punkte und Übergabe

1. **Phase 2 – Backend:** Ehrungs-API, Datenzugriff, fachliche Validierung, Berechtigungen und automatisierte Tests auf Basis des neuen Schemas umsetzen.
2. **Phase 3 – Frontend:** Registerkarte, Ehrungsliste, Anlage-/Bearbeitungsdialoge und vereinbartes Speicherverhalten umsetzen.
3. **Integration:** Zusammenspiel von Frontend und Backend in DEV prüfen.
4. **PROD:** Schemaänderung und Anwendung erst nach gesonderter Freigabe ausrollen.
5. **Backup:** Wiederherstellbarkeit der SQL-Sicherungen wurde nicht getestet; für PROD ist ein geeigneter Rückfallplan vor dem Deployment festzulegen.

## 8. Abschlussbewertung

**Phase 1 ist für TEST und DEV hinsichtlich der geplanten Schemaänderung abgeschlossen.** Die neue Integritätsregel wurde in TEST erfolgreich getestet und die Testdaten wurden vollständig entfernt. Die Umsetzung der Anwendung sowie die PROD-Migration bleiben offen.
