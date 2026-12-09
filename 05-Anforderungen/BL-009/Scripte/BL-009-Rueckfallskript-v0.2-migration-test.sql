-- BL-009 Ehrungen
-- Rueckfallskript v0.2
-- Stand: 26.11.2026
-- Zielumgebung: emc_mitglieder_migration_test
-- Arbeitskopie fuer den Probelauf; keine PROD-Ausfuehrung.
--
-- ACHTUNG: Dieses Skript aendert das Datenbankschema.
--
-- Voraussetzungen:
-- - Tatsaechlicher Schemazustand geprueft
-- - Hinmigration vollstaendig durchgefuehrt
-- - Urspruenglicher Datenbestand als Vergleich verfuegbar
-- - Keine parallelen Schreibzugriffe auf die Testkopie
-- - Ausdrueckliche Freigabe des Rueckfallprobelaufs
--
-- Stellt ausschliesslich das urspruengliche Schema wieder her.
-- Keine Wiederherstellung verlorener oder veraenderter Daten.
--
-- MariaDB-DDL kann implizite COMMITs ausloesen.
-- Ein transaktionales ROLLBACK ist keine Rueckfallstrategie.

ALTER TABLE `emc_mitglieder_migration_test`.`tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) DEFAULT NULL,
    ADD UNIQUE INDEX `uq_mitglied_ehrung_termin`
        (`Mitgliedsnummer`, `IDEhrungen`, `EhrungenTermin`),
    DROP INDEX `uq_mitglied_ehrung`;

-- Anschliessend das separate Postflight-Skript ausfuehren.
-- Ergebnisse mit dem urspruenglichen Preflight vergleichen.
-- Keine parallelen Schreibzugriffe auf die Testkopie zulassen.
