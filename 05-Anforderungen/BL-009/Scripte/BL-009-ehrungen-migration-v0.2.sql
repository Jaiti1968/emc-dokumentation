-- BL-009 Ehrungen
-- Migration v0.2
-- Stand: 26.11.2026
-- Zielumgebung: PROD
--
-- ACHTUNG: Dieses Skript aendert das Datenbankschema.
--
-- Voraussetzungen:
-- - Hin- und Rueckmigration praktisch erprobt
-- - Aktuelle, wiederherstellbare PROD-Datenbanksicherung
-- - Schreibzugriffe aller Clients unterbunden
-- - Preflight erfolgreich abgeschlossen
-- - Ausdrueckliche Freigabe der PROD-Migration
--
-- Nicht erneut ausfuehren, wenn die Migration bereits
-- vollstaendig oder teilweise durchgefuehrt wurde.
--
-- MariaDB-DDL kann implizite COMMITs ausloesen.
-- Ein transaktionales ROLLBACK ist keine Rueckfallstrategie.

ALTER TABLE `emc_mitglieder_prod`.`tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) NOT NULL,
    ADD UNIQUE INDEX `uq_mitglied_ehrung`
        (`Mitgliedsnummer`, `IDEhrungen`),
    DROP INDEX `uq_mitglied_ehrung_termin`;

-- Anschliessend das separate Postflight-Skript ausfuehren.
-- Schreibzugriffe bis zur Freigabe unterbunden lassen.
