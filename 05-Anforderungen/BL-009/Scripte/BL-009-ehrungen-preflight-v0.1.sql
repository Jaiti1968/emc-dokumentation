-- BL-009 Ehrungen | Lesende Vorpruefung v0.1 | 2026-11-15
-- In TEST und DEV getrennt ausfuehren. Keine Schema- oder Datenaenderung.
SELECT DATABASE() AS ziel_datenbank;
SELECT COUNT(*) AS anzahl_ehrungen,
       COALESCE(SUM(`IDEhrungen` IS NULL), 0) AS ohne_ehrungsart,
       COALESCE(SUM(`EhrungenTermin` IS NULL), 0) AS ohne_ehrungsdatum
FROM `tblEhrungen`;
SELECT `Mitgliedsnummer`, `IDEhrungen`, COUNT(*) AS anzahl
FROM `tblEhrungen`
WHERE `IDEhrungen` IS NOT NULL
GROUP BY `Mitgliedsnummer`, `IDEhrungen`
HAVING COUNT(*) > 1;
SHOW FULL COLUMNS FROM `tblEhrungen`;
SHOW INDEX FROM `tblEhrungen`;
