-- BL-009 Ehrungen - Constraint-Test v0.1 - 26.11.2026
-- Nur emc_mitglieder_migration_test, nach erfolgreicher Hinmigration.
-- Keine parallelen Schreibzugriffe. Neue SQL-Sitzung ohne offene Transaktion.
-- Als Administrator ausfuehren. Keine DDL, keine PROD-Schreibzugriffe.
-- DELIMITER ist eine Client-Anweisung (phpMyAdmin SQL/Import).
DELIMITER $$
BEGIN NOT ATOMIC
    DECLARE v_id INT DEFAULT 1;
    DECLARE v_ai BIGINT;
    DECLARE v_ai_after BIGINT;
    DECLARE v_dup_member VARCHAR(5);
    DECLARE v_dup_honor INT;
    DECLARE v_dup_date DATE;
    DECLARE v_member VARCHAR(5);
    DECLARE v_honor INT;
    DECLARE v_bad_member VARCHAR(5);
    DECLARE v_bad_honor INT DEFAULT -1;
    DECLARE v_n INT DEFAULT 0;
    DECLARE v_case INT DEFAULT 1;
    DECLARE v_errno INT DEFAULT 0;
    DECLARE v_expected INT;
    DECLARE v_m VARCHAR(5);
    DECLARE v_h INT;
    DECLARE v_d DATE;
    DECLARE v_label VARCHAR(100);
    DECLARE v_results LONGTEXT DEFAULT '[]';
    DECLARE v_missing INT;
    DECLARE v_extra INT;
    DECLARE v_changed INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF @@SESSION.in_transaction <> 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Offene Transaktion: neue Sitzung verwenden';
    END IF;
    IF @@SESSION.foreign_key_checks <> 1 OR @@SESSION.unique_checks <> 1
       OR (FIND_IN_SET('STRICT_TRANS_TABLES', @@SESSION.sql_mode) = 0
           AND FIND_IN_SET('STRICT_ALL_TABLES', @@SESSION.sql_mode) = 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sitzungseinstellungen ungeeignet';
    END IF;
    SELECT AUTO_INCREMENT INTO v_ai FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = 'emc_mitglieder_migration_test'
      AND TABLE_NAME = 'tblEhrungen' AND ENGINE = 'InnoDB';
    IF v_ai IS NULL OR v_ai <> 375 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unerwarteter Ausgangszaehler oder Engine';
    END IF;
    START TRANSACTION;
    WHILE v_id < v_ai AND EXISTS (SELECT 1 FROM emc_mitglieder_migration_test.tblEhrungen WHERE IDTabEhrungen = v_id) DO
        SET v_id = v_id + 1;
    END WHILE;
    IF v_id >= v_ai THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kein freier Primaerschluessel unter AUTO_INCREMENT';
    END IF;
    SELECT Mitgliedsnummer, IDEhrungen, EhrungenTermin INTO v_dup_member, v_dup_honor, v_dup_date
    FROM emc_mitglieder_migration_test.tblEhrungen
    WHERE IDEhrungen IS NOT NULL AND EhrungenTermin IS NOT NULL
    ORDER BY IDTabEhrungen LIMIT 1;
    SELECT m.Mitgliedsnummer, f.IDEhrungen INTO v_member, v_honor
    FROM emc_mitglieder_migration_test.tblMitglieder m
    CROSS JOIN emc_mitglieder_migration_test.tblEhrungen_FT f
    WHERE NOT EXISTS (SELECT 1 FROM emc_mitglieder_migration_test.tblEhrungen e
        WHERE e.Mitgliedsnummer = m.Mitgliedsnummer AND e.IDEhrungen = f.IDEhrungen)
    ORDER BY m.Mitgliedsnummer, f.IDEhrungen LIMIT 1;
    SET v_bad_member = 'Z0000';
    WHILE EXISTS (SELECT 1 FROM emc_mitglieder_migration_test.tblMitglieder WHERE Mitgliedsnummer = v_bad_member) AND v_n < 9999 DO
        SET v_n = v_n + 1;
        SET v_bad_member = CONCAT('Z', LPAD(v_n,4,'0'));
    END WHILE;
    WHILE EXISTS (SELECT 1 FROM emc_mitglieder_migration_test.tblEhrungen_FT WHERE IDEhrungen = v_bad_honor) DO
        SET v_bad_honor = v_bad_honor - 1;
    END WHILE;
    IF v_dup_member IS NULL OR v_member IS NULL OR v_honor IS NULL OR EXISTS
        (SELECT 1 FROM emc_mitglieder_migration_test.tblMitglieder WHERE Mitgliedsnummer = v_bad_member) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Keine geeigneten Testdaten gefunden';
    END IF;
    WHILE v_case <= 7 DO
        SET v_m = v_member, v_h = v_honor, v_d = '2026-11-26', v_errno = 0;
        CASE v_case
            WHEN 1 THEN SET v_label = 'Duplikat mit anderem Datum', v_m = v_dup_member, v_h = v_dup_honor, v_d = IF(v_dup_date = '2026-11-26','2026-11-25','2026-11-26'), v_expected = 1062;
            WHEN 2 THEN SET v_label = 'Duplikat ohne Datum', v_m = v_dup_member, v_h = v_dup_honor, v_d = NULL, v_expected = 1062;
            WHEN 3 THEN SET v_label = 'NULL-Ehrungsart', v_h = NULL, v_expected = 1048;
            WHEN 4 THEN SET v_label = 'Gueltige Zuordnung mit Datum', v_expected = 0;
            WHEN 5 THEN SET v_label = 'Gueltige Zuordnung ohne Datum', v_d = NULL, v_expected = 0;
            WHEN 6 THEN SET v_label = 'Unbekannte Ehrungsart', v_h = v_bad_honor, v_expected = 1452;
            WHEN 7 THEN SET v_label = 'Unbekanntes Mitglied', v_m = v_bad_member, v_expected = 1452;
        END CASE;
        SAVEPOINT test_case;
        BEGIN
            DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
                GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO;
            INSERT INTO emc_mitglieder_migration_test.tblEhrungen
                (IDTabEhrungen, Mitgliedsnummer, IDEhrungen, EhrungenTermin)
            VALUES (v_id, v_m, v_h, v_d);
        END;
        ROLLBACK TO SAVEPOINT test_case;
        RELEASE SAVEPOINT test_case;
        SET v_results = JSON_ARRAY_APPEND(v_results, '$', JSON_OBJECT(
            'id', CONCAT('C0',v_case), 'test',v_label, 'expected',v_expected,
            'actual',v_errno,'status',IF(v_errno = v_expected,'OK','FEHLER')));
        SET v_case = v_case + 1;
    END WHILE;
    ROLLBACK;
    SELECT AUTO_INCREMENT INTO v_ai_after FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = 'emc_mitglieder_migration_test' AND TABLE_NAME = 'tblEhrungen';
    SELECT COUNT(*) INTO v_missing FROM emc_mitglieder_prod.tblEhrungen p LEFT JOIN emc_mitglieder_migration_test.tblEhrungen t USING (IDTabEhrungen) WHERE t.IDTabEhrungen IS NULL;
    SELECT COUNT(*) INTO v_extra FROM emc_mitglieder_migration_test.tblEhrungen t LEFT JOIN emc_mitglieder_prod.tblEhrungen p USING (IDTabEhrungen) WHERE p.IDTabEhrungen IS NULL;
    SELECT COUNT(*) INTO v_changed FROM emc_mitglieder_prod.tblEhrungen p JOIN emc_mitglieder_migration_test.tblEhrungen t USING (IDTabEhrungen)
    WHERE NOT ((BINARY p.Mitgliedsnummer <=> BINARY t.Mitgliedsnummer) AND (p.IDEhrungen <=> t.IDEhrungen) AND (p.EhrungenTermin <=> t.EhrungenTermin));
    SELECT * FROM JSON_TABLE(v_results, '$[*]' COLUMNS (
        Testfall VARCHAR(3) PATH '$.id', Beschreibung VARCHAR(100) PATH '$.test',
        Erwarteter_SQL_Fehler INT PATH '$.expected', Tatsaechlicher_SQL_Fehler INT PATH '$.actual', Bewertung VARCHAR(10) PATH '$.status')) AS r;
    SELECT v_missing AS Fehlende, v_extra AS Zusaetzliche, v_changed AS Abweichende,
        v_ai AS AutoIncrementVorher, v_ai_after AS AutoIncrementNachher,
        IF(v_missing=0 AND v_extra=0 AND v_changed=0 AND v_ai <=> v_ai_after,'OK','FEHLER') AS Bewertung;
END$$
DELIMITER ;
