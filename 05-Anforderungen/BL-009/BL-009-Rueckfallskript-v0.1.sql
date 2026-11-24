-- BL-009 Ehrungen | Rueckfall v0.1 | 2026-11-15
-- Nur nach gesonderter Entscheidung und Zustandsermittlung ausfuehren.
-- Voraussetzung: migrierter Index uq_mitglied_ehrung ist vorhanden.
-- Stellt NUR das urspruengliche Schema wieder her, NICHT geloeschte Daten.
-- DDL ist nicht transaktional rueckrollbar. PROD nicht ohne Freigabe.

SELECT DATABASE() AS ziel_datenbank;

ALTER TABLE `tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) NULL,
    DROP INDEX `uq_mitglied_ehrung`,
    ADD UNIQUE INDEX `uq_mitglied_ehrung_termin`
        (`Mitgliedsnummer`, `IDEhrungen`, `EhrungenTermin`);

SHOW FULL COLUMNS FROM `tblEhrungen`;
SHOW INDEX FROM `tblEhrungen`;
