-- BL-009 Ehrungen
-- Rueckfallskript v0.2
-- Stand: 26.11.2026
-- Zielumgebung: PROD
--
-- ACHTUNG: Dieses Skript aendert das Datenbankschema.
--
-- Voraussetzungen:
-- - Hin- und Rueckmigration praktisch erprobt
-- - Tatsaechlicher Schemazustand geprueft
-- - Hinmigration vollstaendig durchgefuehrt
-- - Aktuelle, wiederherstellbare Datenbanksicherung
-- - Schreibzugriffe aller Clients unterbunden
-- - Ausdrueckliche Freigabe des Rueckfalls
--
-- Stellt ausschliesslich das urspruengliche Schema wieder her.
-- Keine Wiederherstellung verlorener oder veraenderter Daten.
--
-- MariaDB-DDL kann implizite COMMITs ausloesen.
-- Ein transaktionales ROLLBACK ist keine Rueckfallstrategie.

ALTER TABLE `emc_mitglieder_prod`.`tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) DEFAULT NULL,
    ADD UNIQUE INDEX `uq_mitglied_ehrung_termin`
        (`Mitgliedsnummer`, `IDEhrungen`, `EhrungenTermin`),
    DROP INDEX `uq_mitglied_ehrung`;

-- Anschliessend das separate Postflight-Skript ausfuehren.
-- Ergebnisse mit dem urspruenglichen Preflight vergleichen.
-- Schreibzugriffe bis zur Freigabe unterbunden lassen.
