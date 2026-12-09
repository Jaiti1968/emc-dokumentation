# BL-009 – Ergebnisdokument Datenbankmigration PROD

**Version:** 0.1  
**Stand:** 26.11.2026  
**Projekt:** EMC Mitgliederverwaltung  
**Release:** 1.3.0  
**Status:** Datenbankmigration abgeschlossen; Anwendungsdeployment ausstehend

## 1. Ziel und Umfang

Angleichung der Tabelle `tblEhrungen` in `emc_mitglieder_prod` an den bereits in DEV und TEST erprobten Schemazustand für BL-009. Pro Mitglied darf jede Ehrungsart nur einmal zugeordnet werden, unabhängig vom Verleihungsdatum. Die Ehrungsart ist verpflichtend, das Verleihungsdatum bleibt optional. Bestehende Daten und die Kompatibilität mit Access sowie der bisherigen Webanwendung sind zu erhalten.

Nicht Gegenstand dieses Arbeitsschritts sind das Deployment der Anwendungsversion 1.3.0 und Änderungen an anderen Fachtabellen.

## 2. Ausgangszustand und Zielzustand

| Eigenschaft | Vor Migration | Nach Migration |
|---|---|---|
| IDEhrungen | INT(10) DEFAULT NULL | INT(10) NOT NULL |
| EhrungenTermin | DATE DEFAULT NULL | unverändert |
| Unique-Index | uq_mitglied_ehrung_termin (Mitgliedsnummer, IDEhrungen, EhrungenTermin) | uq_mitglied_ehrung (Mitgliedsnummer, IDEhrungen) |
| Primärschlüssel | IDTabEhrungen | unverändert |
| AUTO_INCREMENT | 375 | 375 unmittelbar nach Migration |
| Engine | InnoDB | unverändert |
| Zeichensatz/Kollation | utf8mb3 / utf8mb3_uca1400_ai_ci | unverändert |

MariaDB: 11.8.6-MariaDB-ubu2404. Fremdschlüsselprüfung während der dokumentierten Preflight-/Postflight-Abfragen aktiv. Beide Fremdschlüssel bleiben erhalten: `fk_ehrungen_ehrungen_ft` mit UPDATE/DELETE RESTRICT und `fk_ehrungen_mitglied` mit UPDATE RESTRICT und DELETE CASCADE.

## 3. Vorbereitung und Migrationsprobelauf (10.5–10.6)

Die SQL-Skripte wurden an die Schemaangleichung angepasst. Preflight, Migration und Rückfallskript liegen in Version 0.2, Postflight in Version 0.1 vor. Für den Probelauf wurden gesonderte Varianten mit festem Ziel `emc_mitglieder_migration_test` verwendet. Die Skripte wurden im Dokumentationsrepository unter `05-Anforderungen/BL-009/Scripte/` abgelegt.

Die temporäre Datenbank wurde mit dem Datenbankstandardzeichensatz utf8mb4 und der Kollation utf8mb4_unicode_ci angelegt. Anschließend wurden Struktur und Daten der PROD kopiert, einschließlich Constraints und AUTO_INCREMENT-Werten, ohne Übernahme der PROD-Berechtigungen. Alle 16 Tabellen waren vorhanden; die exakten Datensatzanzahlen stimmten je Tabelle überein. Die zwölf geprüften Fremdschlüssel der Kopie verwiesen auf Tabellen innerhalb der Testdatenbank. Der vollständige Feldinhaltsvergleich von tblEhrungen ergab keine Abweichungen.

Für Access wurde der temporäre Benutzer `emc_access_migration_test_rw` eingerichtet; seine dokumentierten direkten Schema-Rechte umfassen SELECT, INSERT, UPDATE und DELETE auf der Testdatenbank. Eine separate Access-Anmeldung mit diesem Benutzer ist im hier ausgewerteten Verlauf nicht nachgewiesen.

| Schritt | Ergebnis |
|---|---|
| Preflight Testkopie | erfolgreich |
| Hinmigration v0.2 | erfolgreich, 1,2002 s |
| Postflight | Zielstruktur bestätigt |
| Feldinhaltsvergleich mit PROD | 0 fehlende, 0 zusätzliche, 0 abweichende Datensätze |
| Zusätzlicher automatisierter Constraint-Test v0.1 | nicht auswertbar, siehe Abschnitt 7 |
| Feldinhaltsvergleich nach Testversuch | alle Abweichungswerte 0 |
| Rückmigration v0.2 | erfolgreich |
| Postflight nach Rückmigration | ursprüngliche Struktur wiederhergestellt, AUTO_INCREMENT 375 |
| Abschließender Feldinhaltsvergleich | alle Abweichungswerte 0 |

Die Testkopie wurde im ursprünglichen Schemazustand belassen und diente anschließend als Datenreferenz für die PROD-Migration.

## 4. Sicherung und Freigabe (10.7.1–10.7.3)

Am 26.11.2026 war laut Betreiber bereits eine reguläre nächtliche Datenbanksicherung erfolgt. Zusätzlich wurde unmittelbar vor der Migration ein vollständiger SQL-Export der PROD-Datenbank über phpMyAdmin erstellt und lokal gesichert. Der erfolgreiche Export wurde bestätigt; Dateigröße und tatsächlicher Dateiname wurden nicht separat protokolliert. Ein Wiederherstellungstest dieser Sicherungsdatei wurde nicht durchgeführt.

Auf eine technische Schreibsperre wurde wegen des alleinigen Anwenders verzichtet. Das vereinbarte Vorgehen war, Access und Webanwendung zu schließen und bis zur Freigabe keine Schreibzugriffe vorzunehmen. Der Betreiber bestätigte die Vorbereitung und den PROD-Preflight als erfolgreich.

## 5. Produktive Migration (10.7.4–10.7.5)

Am 26.11.2026 wurde `BL-009-ehrungen-migration-v0.2.sql` gegen PROD ausgeführt:

```sql
ALTER TABLE `emc_mitglieder_prod`.`tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) NOT NULL,
    ADD UNIQUE INDEX `uq_mitglied_ehrung`
        (`Mitgliedsnummer`, `IDEhrungen`),
    DROP INDEX `uq_mitglied_ehrung_termin`;
```

Ausführungsdauer: 0,9987 Sekunden. phpMyAdmin meldete erfolgreiche Ausführung ohne SQL-Fehler. Die Fremdschlüssel wurden nicht entfernt.

Der anschließende Postflight (`BL-009-ehrungen-postflight-v0.1.sql`) bestätigte den Zielzustand gemäß Abschnitt 2 einschließlich beider Fremdschlüsselregeln und des AUTO_INCREMENT-Werts.

| Datenprüfung | Vor Migration | Nach Migration |
|---|---:|---:|
| Ehrungen insgesamt | 329 | 329 |
| NULL-Ehrungsarten | 0 | 0 |
| Ehrungen ohne Datum | 3 | 3 |
| Doppelte Zuordnungen | 0 | 0 |

Der vollständige Feldinhaltsvergleich mit der ursprünglichen Testkopie (Schritt 10.6.8) ergab 0 fehlende Datensätze, 0 zusätzliche Datensätze und 0 abweichende Feldinhalte. Verglichen wurden die Primärschlüssel und sämtliche übrigen Felder einschließlich NULL-Werten. Damit ist der unveränderte Erhalt aller 329 Ehrungen zum Zeitpunkt der Migrationsabnahme nachgewiesen.

## 6. Funktionsprüfung und Freigabe (10.7.6–10.7.7)

Der Betreiber bestätigte alle acht Prüfpunkte:

| Prüfung | Ergebnis |
|---|---|
| Access PROD öffnen und Verbindung prüfen | erfolgreich |
| Mitglied mit vorhandenen Ehrungen öffnen | erfolgreich |
| Ehrungen korrekt darstellen | erfolgreich |
| Zulässige Ehrungszuordnung anlegen und wieder entfernen | erfolgreich |
| Anmeldung bisherige Webanwendung | erfolgreich |
| Mitgliederliste anzeigen | erfolgreich |
| Mitglied öffnen und Daten prüfen | erfolgreich |
| Uptime Kuma: alle Monitore grün | erfolgreich |

Der AUTO_INCREMENT-Wert 375 bezieht sich auf den Postflight vor dem praktischen Access-Schreibtest; ein späterer Zählerstand wurde nicht erhoben.

Die Datenbankmigration ist abgeschlossen. Die reguläre Nutzung wurde wieder freigegeben. Backend PROD 1.2.1 und Frontend PROD 1.2.3 bleiben bis zum gesonderten Anwendungsdeployment in Betrieb.

## 7. Einschränkungen und Rückfallstrategie

Der zusätzliche automatisierte Constraint-Test `BL-009-ehrungen-constraint-test-v0.1.sql` lieferte über phpMyAdmin keine auswertbaren Ergebnisse (Fehler #2014, Commands out of sync, bei SET FOREIGN_KEY_CHECKS = ON). Die genaue Ursache wurde nicht abschließend untersucht. Die sieben vorgesehenen Einzeltests gelten daher nicht als bestanden. Der nachfolgende Datenvergleich und der Postflight nach Rückmigration zeigten keine Abweichungen beziehungsweise keinen erhöhten AUTO_INCREMENT-Wert.

Auf weitere Untersuchungen wurde bewusst verzichtet, da das Zielschema bereits in DEV erprobt war, die Schemaangleichung und Rückmigration erfolgreich verliefen und die produktive Funktionsprüfung erfolgreich war. Dies ist kein Deployment-Hindernis.

Das Rückfallskript v0.2 wurde auf der Testkopie erfolgreich erprobt, nicht in PROD ausgeführt. Es stellt die ursprüngliche Spaltendefinition und den ursprünglichen Unique-Index wieder her. MariaDB-DDL kann implizite COMMITs auslösen; ein transaktionales ROLLBACK ersetzt das Rückfallskript nicht. Bei einem späteren Rückfall sind zwischenzeitliche Datenänderungen zu berücksichtigen. Eine vollständige Wiederherstellung aus Sicherung ist eine gesonderte Maßnahme und wurde nicht praktisch erprobt.

## 8. Offene Folgearbeiten

- Release 1.3.0 für Backend und Frontend vorbereiten, deployen und fachlich abnehmen (BL-009 und BUG-004).
- Nach erfolgreichem PROD-Deployment die temporäre Datenbank `emc_mitglieder_migration_test` und den zugehörigen temporären Benutzer entfernen.
- BL-009-Ergebnisdokument, Backlog und CHANGELOG beim Release-Abschluss aktualisieren; Verweise auf das Unterverzeichnis Scripte berücksichtigen.
- Deployment-Handbuch `02-deployment.md` nach Release-Abschluss als versionsunabhängige Arbeitsanweisung überarbeiten; aktuelle Versionsstände gehören ins CHANGELOG.
- Bei der späteren Fachtabellenpflege die unterschiedlichen AUTO_INCREMENT-Definitionen berücksichtigen. Beispielsweise zeigen tblAllgemein_FT, tblAltersstruktur_FT und tblFunktionen_FT keinen AUTO_INCREMENT-Zähler, während tblEhrungen_FT einen besitzt. Keine Änderung im Rahmen dieser Migration.

## 9. Ergebnis

Die produktive Schemaangleichung für BL-009 wurde am 26.11.2026 erfolgreich abgeschlossen. Die Zielstruktur entspricht DEV und TEST, die vorhandenen Ehrungsdaten blieben unverändert und die bisherige Anwendung einschließlich Access ist funktionsfähig. Das Anwendungsrelease 1.3.0 ist noch nicht abgeschlossen.

## 10. Versionshistorie

| Version | Datum | Änderung |
|---|---|---|
| 0.1 | 26.11.2026 | Erstdokumentation des Migrationsprobelaufs und der abgeschlossenen PROD-Migration |
