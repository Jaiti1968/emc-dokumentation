-- BL-009 Ehrungen
-- Postflight v0.1
-- Stand: 26.11.2026
-- Zielumgebung: emc_mitglieder_migration_test
-- Arbeitskopie fuer den Probelauf; keine PROD-Ausfuehrung.
--
-- Ausschliesslich lesende Pruefungen.
-- Keine Schema- oder Datenaenderungen.
--
-- Nach der Migration oder Rueckmigration ausfuehren.
-- Ergebnisse mit dem urspruenglichen Preflight und dem
-- jeweils erwarteten Schema vergleichen.
--
-- Keine parallelen Schreibzugriffe auf die Testkopie zulassen.

-- 1. MariaDB-Version und Sitzungseinstellungen

SELECT
    VERSION() AS MariaDBVersion,
    @@SESSION.sql_mode AS SqlMode,
    @@SESSION.foreign_key_checks AS ForeignKeyChecks;

-- 2. Tabellenstruktur

SHOW CREATE TABLE `emc_mitglieder_migration_test`.`tblEhrungen`;

-- 3. Datensatzanzahl und NULL-Werte

SELECT
    COUNT(*) AS Anzahl,
    COUNT(*) - COUNT(`IDEhrungen`) AS NullEhrungsarten,
    COUNT(*) - COUNT(`EhrungenTermin`) AS OhneEhrungsdatum
FROM `emc_mitglieder_migration_test`.`tblEhrungen`;

-- 4. Pruefung auf doppelte Ehrungszuordnungen

SELECT
    `Mitgliedsnummer`,
    `IDEhrungen`,
    COUNT(*) AS Anzahl
FROM `emc_mitglieder_migration_test`.`tblEhrungen`
GROUP BY `Mitgliedsnummer`, `IDEhrungen`
HAVING COUNT(*) > 1;

-- 5. Bestehende Indizes

SHOW INDEX FROM `emc_mitglieder_migration_test`.`tblEhrungen`;

-- 6. Bestehende Fremdschluesselregeln

SELECT
    CONSTRAINT_NAME,
    UPDATE_RULE,
    DELETE_RULE
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'emc_mitglieder_migration_test'
  AND TABLE_NAME = 'tblEhrungen';
