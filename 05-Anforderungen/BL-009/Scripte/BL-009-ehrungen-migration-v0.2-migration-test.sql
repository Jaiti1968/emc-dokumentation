-- BL-009 Ehrungen
-- Migration v0.2
-- Stand: 26.11.2026
-- Zielumgebung: emc_mitglieder_migration_test
-- Arbeitskopie fuer den Probelauf; keine PROD-Ausfuehrung.
--
-- ACHTUNG: Dieses Skript aendert das Datenbankschema.
--
-- Voraussetzungen:
-- - Gepruefte Kopie der PROD-Datenbank
-- - Keine parallelen Schreibzugriffe auf die Testkopie
-- - Preflight erfolgreich abgeschlossen
-- - Ausdrueckliche Freigabe des Migrationsprobelaufs
--
-- Nicht erneut ausfuehren, wenn die Migration bereits
-- vollstaendig oder teilweise durchgefuehrt wurde.
--
-- MariaDB-DDL kann implizite COMMITs ausloesen.
-- Ein transaktionales ROLLBACK ist keine Rueckfallstrategie.

ALTER TABLE `emc_mitglieder_migration_test`.`tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) NOT NULL,
    ADD UNIQUE INDEX `uq_mitglied_ehrung`
        (`Mitgliedsnummer`, `IDEhrungen`),
    DROP INDEX `uq_mitglied_ehrung_termin`;

-- Anschliessend das separate Postflight-Skript ausfuehren.
-- Keine parallelen Schreibzugriffe auf die Testkopie zulassen.
