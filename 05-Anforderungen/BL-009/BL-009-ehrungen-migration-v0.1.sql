-- BL-009 Ehrungen | Migration v0.1 | 2026-11-15
-- Ziel: TEST zuerst, danach DEV. PROD nur mit gesonderter Freigabe.
-- VORAUSSETZUNGEN: Backup, korrekt gewaehlte Datenbank, Preflight-Pruefungen
-- separat ausgefuehrt und ohne Konflikte; Indexzustand wie dokumentiert.
-- NICHT blind erneut ausfuehren. MariaDB DDL fuehrt implizite COMMITs aus.
-- ACHTUNG: Dieses Skript aendert das Schema.

-- Vor dem Ausfuehren in phpMyAdmin Datenbanknamen nochmals pruefen:
SELECT DATABASE() AS ziel_datenbank;

-- Ausfuehrung erst nach ausdruecklicher Freigabe und Preflight-Kontrolle.
ALTER TABLE `tblEhrungen`
    MODIFY COLUMN `IDEhrungen` INT(10) NOT NULL,
    DROP INDEX `uq_mitglied_ehrung_termin`,
    ADD UNIQUE INDEX `uq_mitglied_ehrung` (`Mitgliedsnummer`, `IDEhrungen`);

-- Nachkontrolle (lesend):
SHOW FULL COLUMNS FROM `tblEhrungen`;
SHOW INDEX FROM `tblEhrungen`;
