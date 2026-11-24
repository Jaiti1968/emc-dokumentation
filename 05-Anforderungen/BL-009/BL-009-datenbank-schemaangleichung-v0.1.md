# BL-009 Ehrungen – Datenbank-Schemaangleichung PROD

**Projekt:** EMC Mitgliederverwaltung  
**Version:** 0.1  
**Stand:** 24.11.2026  
**Status:** Vorgehen abgestimmt; SQL vorbereitet, nicht ausgeführt und nicht praktisch erprobt. Keine PROD-Freigabe.

## 1. Anlass und Grundlagen

Die Bestandsaufnahme `BL-009-BL-010-Datenbank-Bestandsaufnahme-Ergebnis-v0.1.md` vom 23.11.2026 und die anschließenden SHOW-CREATE-TABLE-Ausgaben für DEV und PROD bestätigen zwei Abweichungen in `tblEhrungen`. Fachlich darf jede Ehrungsart je Mitglied nur einmal zugeordnet werden; das Verleihungsdatum bleibt optional.

| Eigenschaft | PROD aktuell | Ziel (wie DEV/TEST) |
|---|---|---|
| IDEhrungen | int(10) DEFAULT NULL | int(10) NOT NULL |
| Unique-Index | uq_mitglied_ehrung_termin (Mitgliedsnummer, IDEhrungen, EhrungenTermin) | uq_mitglied_ehrung (Mitgliedsnummer, IDEhrungen) |
| EhrungenTermin | date DEFAULT NULL | unverändert |

Der bisherige Unique-Index erlaubt Mehrfachzuordnungen bei unterschiedlichen Terminen und aufgrund der NULL-Semantik auch bei fehlenden Terminen. Die Bestandsaufnahme ergab in PROD 329 Zuordnungen, keine NULL-Ehrungsarten und keine doppelten Kombinationen aus Mitglied und Ehrungsart. Diese Ergebnisse sind vor der Ausführung erneut zu prüfen.

Unverändert bleiben Primärschlüssel `IDTabEhrungen`, AUTO_INCREMENT-Eigenschaft, Index `fk_ehrungen_ehrungen_ft`, beide Fremdschlüssel, InnoDB, Zeichensatz utf8mb3 und Kollation utf8mb3_uca1400_ai_ci. Die Fremdschlüsselregeln bleiben RESTRICT bei Änderungen der referenzierten Schlüssel, RESTRICT beim Löschen einer Ehrungsart und CASCADE beim Löschen eines Mitglieds. Unterschiedliche AUTO_INCREMENT-Zähler sind kein Angleichungsbedarf.

## 2. Abgrenzung und Auswirkungen

- DEV und TEST benötigen nach Bestandsaufnahme keine Schemaänderung.
- Backend-Fachlogik und Repository benötigen nach bisheriger Bewertung keine Änderung. Die Serviceprüfung ersetzt nicht den Unique-Index bei konkurrierenden Schreibvorgängen. Eine gesonderte Behandlung solcher Konflikte bleibt ein optionaler Prüfpunkt, keine beschlossene Erweiterung.
- Die bisherigen 41 BL-009-Integrationstests und der vollständige Backend-Testlauf (162 Tests erfolgreich am 20.11.2026) bilden den bisherigen Nachweis. Die Repository-Tests zur Ablehnung doppelter Zuordnungen bei INSERT und UPDATE sind besonders relevant. Die Tests gegen TEST belegen nicht die PROD-Struktur; eine automatische Schemaangleichung durch JUnit ist nicht nachgewiesen.
- Frontend-Darstellungsanpassung und BL-010 sind nicht Bestandteil dieser Maßnahme.
- Die PROD-Angleichung ist erst unmittelbar vor dem späteren PROD-Deployment vorgesehen, nach ausdrücklicher Freigabe. Sie ist keine Voraussetzung für das DEV-Deployment.

## 3. Voraussetzungen und Vorprüfung

Vor Ausführung Wartungszeit abstimmen, Schreibzugriffe aus Access, Webanwendung und anderen Clients unterbinden und eine aktuelle, wiederherstellbare PROD-Datenbanksicherung nach dem bestehenden Betriebsverfahren erstellen und kontrollieren. Schreibsperre bis zur technischen Nachprüfung aufrechterhalten. Keine personenbezogenen Daten oder Zugangsdaten in die Projektdokumentation übernehmen.

Die folgenden Abfragen sind rein lesend. Ergebnisse protokollieren; bei Abweichungen vom erwarteten Schema oder bei Datenkonflikten abbrechen und Ursache klären. Keine automatische Datenbereinigung durchführen.

```sql
SELECT VERSION() AS MariaDBVersion, @@SESSION.sql_mode AS SqlMode,
       @@SESSION.foreign_key_checks AS ForeignKeyChecks;
SHOW CREATE TABLE `emc_mitglieder_dev`.`tblEhrungen`;
SHOW CREATE TABLE `emc_mitglieder_test`.`tblEhrungen`;
SHOW CREATE TABLE `emc_mitglieder_prod`.`tblEhrungen`;
SELECT COUNT(*) AS Anzahl,
       COUNT(*) - COUNT(`IDEhrungen`) AS NullEhrungsarten
FROM `emc_mitglieder_prod`.`tblEhrungen`;
SELECT `Mitgliedsnummer`, `IDEhrungen`, COUNT(*) AS Anzahl
FROM `emc_mitglieder_prod`.`tblEhrungen`
GROUP BY `Mitgliedsnummer`, `IDEhrungen`
HAVING COUNT(*) > 1;
```

Erwartung: NULL-Anzahl 0, keine Duplikatgruppen, Fremdschlüsselprüfung aktiv (1), strikter SQL-Modus. Die aktuelle Gesamtanzahl ist als Vergleichswert festzuhalten; sie muss nicht mehr 329 betragen. Bei fehlendem striktem Modus oder deaktivierter Fremdschlüsselprüfung nicht fortfahren. Die Duplikatabfrage kann Mitgliedsnummern enthalten; vor Weitergabe anonymisieren.

Empfohlene zusätzliche technische Absicherung: Hin- und Rückmigration zunächst auf einer isolierten Kopie der PROD-Struktur mit geeigneten Testdaten unter derselben MariaDB-Version erproben. Nicht das bestehende DEV-/TEST-Schema dafür zurückbauen. Dieser Probelauf ist noch nicht erfolgt.

## 4. Änderungsskript

**NICHT AUSFÜHREN ohne gesonderte PROD-Freigabe und erfüllte Voraussetzungen.**

```sql
ALTER TABLE `emc_mitglieder_prod`.`tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) NOT NULL,
    ADD UNIQUE INDEX `uq_mitglied_ehrung`
        (`Mitgliedsnummer`, `IDEhrungen`),
    DROP INDEX `uq_mitglied_ehrung_termin`;
```

Beide Änderungen werden in einem ALTER TABLE zusammengefasst. Die Fremdschlüssel werden nicht ausdrücklich verändert. Ob MariaDB den Austausch des für den Mitglieds-Fremdschlüssel geeigneten Indexes in diesem Schritt akzeptiert, ist im Probelauf zu bestätigen. Bei einem Fehler nicht eigenmächtig Fremdschlüssel entfernen oder Prüfungen deaktivieren, sondern tatsächlichen Schemazustand kontrollieren und Ursache klären. DDL kann einen impliziten Commit auslösen; ein gewöhnliches ROLLBACK ist keine Rückfallstrategie.

## 5. Nachprüfung

```sql
SHOW CREATE TABLE `emc_mitglieder_prod`.`tblEhrungen`;
SHOW INDEX FROM `emc_mitglieder_prod`.`tblEhrungen`;
SELECT COUNT(*) AS Anzahl,
       COUNT(*) - COUNT(`IDEhrungen`) AS NullEhrungsarten
FROM `emc_mitglieder_prod`.`tblEhrungen`;
SELECT `Mitgliedsnummer`, `IDEhrungen`, COUNT(*) AS Anzahl
FROM `emc_mitglieder_prod`.`tblEhrungen`
GROUP BY `Mitgliedsnummer`, `IDEhrungen`
HAVING COUNT(*) > 1;
SELECT CONSTRAINT_NAME, UPDATE_RULE, DELETE_RULE
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'emc_mitglieder_prod'
  AND TABLE_NAME = 'tblEhrungen';
```

Abnahmekriterien:

- IDEhrungen ist NOT NULL; EhrungenTermin bleibt nullable.
- Neuer Unique-Index umfasst genau Mitgliedsnummer und IDEhrungen in dieser Reihenfolge; alter Unique-Index fehlt.
- Beide Fremdschlüssel und ihre Regeln sind unverändert; Primärschlüssel und Index auf IDEhrungen bleiben erhalten.
- Datensatzanzahl entspricht der unmittelbaren Vorprüfung; keine NULL-Ehrungsarten oder Duplikate. Der reine Anzahlvergleich ist kein vollständiger Nachweis identischer Feldinhalte; bei Bedarf gesicherten Datenbestand zusätzlich vergleichen.
- Access kann die Ehrungen weiterhin lesen. Schreibkompatibilität einschließlich optionalem Termin und Ablehnung doppelter Zuordnungen kontrolliert prüfen, vorzugsweise auf einer isolierten Kopie. Keine ungeplanten Testdatensätze in PROD anlegen.
- Nach erfolgreicher technischer Kontrolle und abgestimmter Freigabe Schreibzugriffe wieder zulassen; nach PROD-Deployment Webanwendung funktional prüfen.

## 6. Rückfallskript

Nur nach Prüfung des tatsächlichen Schemazustands und ausdrücklicher Freigabe verwenden, wenn die Hinmigration vollständig durchgeführt wurde. Schreibzugriffe erneut bzw. weiterhin unterbinden.

```sql
ALTER TABLE `emc_mitglieder_prod`.`tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) DEFAULT NULL,
    ADD UNIQUE INDEX `uq_mitglied_ehrung_termin`
        (`Mitgliedsnummer`, `IDEhrungen`, `EhrungenTermin`),
    DROP INDEX `uq_mitglied_ehrung`;
```

Anschließend ursprüngliche Struktur, Fremdschlüssel und Datenbestand prüfen. Das Skript stellt nur die vorherige Struktur wieder her; es stellt keine verlorenen Daten wieder her. Bei Datenverlust oder nicht beherrschbarem Fehler ist das abgestimmte Wiederherstellungsverfahren aus der Sicherung erforderlich. Auch das Rückfallskript ist noch nicht praktisch erprobt.

## 7. Ausführungsprotokoll (später ergänzen)

| Prüfpunkt | Ergebnis |
|---|---|
| PROD-Freigabe / Zeitpunkt | ausstehend |
| Probelauf Hin- und Rückmigration | ausstehend |
| Vorprüfung / Datensatzanzahl | ausstehend |
| Sicherung / Wiederherstellbarkeit | ausstehend |
| Schreibzugriffe unterbunden | ausstehend |
| Schemaänderung | nicht ausgeführt |
| Nachprüfung / Datensatzanzahl | ausstehend |
| Access-Kompatibilität | ausstehend |
| Freigabe der Schreibzugriffe | ausstehend |
| PROD-Deployment / Funktionsprüfung | ausstehend |

## 8. Abschluss des Vorbereitungsstands

Die fachliche und strukturelle Bewertung ist abgeschlossen. Die SQL-Skripte sind vorbereitet. Die praktische Erprobung und die PROD-Ausführung bleiben offen. Als nächster Arbeitspunkt in BL-009 folgt die separate Frontend-Darstellungsanpassung vor dem DEV-Deployment.
