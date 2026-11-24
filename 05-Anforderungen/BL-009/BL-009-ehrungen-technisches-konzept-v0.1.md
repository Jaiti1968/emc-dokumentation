# BL-009 – Ehrungen: Technisches Konzept

**Version:** 0.1 (Arbeitsentwurf)  
**Datum:** 13.11.2026  
**Status:** Konsolidierung der bisher abgestimmten technischen Festlegungen; noch nicht zur Umsetzung freigegeben  
**Geltungsbereich:** Ehrungen in der EMC Mitgliederverwaltung (React/Vite, Spring Boot, MariaDB)

## 1. Ziel und Abgrenzung

Überführung der Ehrungsverwaltung aus Access in die webbasierte Mitgliederverwaltung. Ehrungen werden als eigenständige Zuordnungsdatensätze eines Mitglieds verwaltet. Die vorhandenen Mitgliedsformulare und deren AutoSave bleiben unverändert. Die Verwaltung der Ehrungsarten selbst gehört nicht zu BL-009.

BL-010 (Funktionen) und BL-011 (Verteiler) sollen dieselben geeigneten Bedien- und Architekturprinzipien nutzen, aber ihre eigenen fachlichen Regeln behalten. Insbesondere darf eine Funktion bei unterschiedlichen Zeiträumen mehrfach vorkommen.

**Grundlage:** bisher abgestimmter Anforderungsstand BL-009 v0.1, Entscheidungen TK-002 bis TK-005 und Sichtung der bereitgestellten Projektarchive `mitglieder-frontend(2).zip` und `mitglieder-backend(2).zip`.

## 2. Fachliche Vorgaben

| Kennung | Vorgabe |
|---|---|
| ER-001 | Pro Mitglied ist jede Ehrungsart höchstens einmal zulässig. |
| ER-002 | Ehrungsart ist Pflichtfeld. |
| ER-003 | Ehrungsdatum ist optional. |
| ER-004 | Zukünftige Ehrungsdaten sind zulässig. |
| ER-005 | Zukünftige Termine werden dynamisch mit „Zukünftiger Termin“ gekennzeichnet. |
| ER-006 | Datum bezeichnet den tatsächlichen Ehrungstag; bei noch ausstehender Ehrung ist es vorläufig und bei Bedarf zu korrigieren. |
| ER-007 | Ehrungsart und Datum sind bearbeitbar. |
| ER-008 | Einzelne Ehrungen sind nach Sicherheitsabfrage löschbar; beim Löschen eines Mitglieds gilt die vorhandene Kaskade. |
| ER-009 | Sortierung nach Ehrungsdatum absteigend, bei Gleichstand Ehrungsart-ID aufsteigend; fehlende Termine zuletzt. |
| ER-010 | ADMIN/EDITOR dürfen lesen und ändern; VIEWER nur lesen. |
| ER-011 | Änderungen an bestehenden Ehrungen per AutoSave; Neuanlage mit explizitem Speichern. |

## 3. Frontend-Konzept (TK-002)

### 3.1 Einbindung

- Neue Registerkarte **Ehrungen** nach **Mitgliedschaft** in `MemberTabs.jsx`.
- Eigenständige Ehrungsübersicht innerhalb der bestehenden Mitgliedsdetailseite (`MemberDetailPage.jsx`).
- Darstellung als kompakte Liste/Tabelle: **Ehrung**, **Datum**, **Aktionen**; Kennzeichnung zukünftiger Termine.
- Button **Ehrung hinzufügen** für ADMIN/EDITOR; Bearbeiten und Löschen je Datensatz. VIEWER sieht ausschließlich lesbare Informationen.
- Keine automatische Anlage von Ehrungsdatensätzen beim Erstellen eines Mitglieds.

### 3.2 Dialoge und Speichern

| Vorgang | Verhalten |
|---|---|
| Anlegen | Separater Dialog; Ehrungsart als Auswahlfeld, Datum optional; „Speichern“ erst bei gültiger Auswahl aktiv; „Abbrechen“ verwirft die Neuanlage. |
| Bearbeiten | Separater Dialog mit vorbelegten Werten; AutoSave; „Schließen“ statt „Abbrechen“. |
| Löschen | Sicherheitsabfrage, danach sofortige Löschung und Aktualisierung der Übersicht. |

Bereits zugeordnete Ehrungsarten bleiben im Auswahlfeld **sichtbar, aber deaktiviert**. Bei der Bearbeitung bleibt die dem aktuellen Datensatz zugeordnete Art auswählbar; andere bereits vergebene Arten sind deaktiviert.

### 3.3 AutoSave bei Fehlern (vorläufig vereinbart)

- Erfolgreich gespeicherte Änderungen bleiben bestehen.
- Bei laufender Speicherung wartet ein regulärer Schließversuch zunächst auf das Ergebnis.
- Bei Fehler bleibt der Dialog offen, zeigt den Fehler an und bietet einen erneuten Versuch an.
- Bei anhaltendem Fehler kann der Benutzer nach ausdrücklicher Warnung **ohne Speichern der offenen Änderungen schließen**.
- Technisch sicherstellen, dass ein noch laufender Request nach dem Verwerfen nicht unbemerkt doch Änderungen übernimmt. Insbesondere kann ein bereits an den Server gesendeter Request nicht durch bloßes Schließen garantiert rückgängig gemacht werden. Dieses Verhalten muss bei der Umsetzung und im Test geklärt werden.
- Die praktische Bedienbarkeit dieses Musters wird nach der Implementierung bewertet.

### 3.4 Vorhandene Frontend-Bausteine

- `MemberTabs.jsx` enthält die Registerdefinition.
- `useAutoSaveForm.js` verwendet standardmäßig 500 ms Debounce. Es ist **noch zu prüfen**, ob der Hook für Dialoge geeignet erweitert oder eine getrennte Steuerung vorgesehen wird (laufende Requests, Retry, Schließen, veraltete Antworten).
- `apiClient.js` bietet GET, POST und PUT, aber derzeit keine exportierte DELETE-Hilfsfunktion.
- Vorhandene Formular- und Datumsbausteine sollen nach Prüfung wiederverwendet werden.

## 4. Backend- und API-Konzept (TK-004)

### 4.1 Vorgesehene Schnittstellen

Die folgenden Routen sind **Vorschläge**, keine bereits existierenden Endpunkte:

| Methode | Pfad | Zweck |
|---|---|---|
| GET | `/api/members/{id}/honors` | Ehrungen des Mitglieds abrufen |
| POST | `/api/members/{id}/honors` | Ehrung anlegen |
| PUT | `/api/members/{id}/honors/{honorId}` | Ehrung ändern |
| DELETE | `/api/members/{id}/honors/{honorId}` | Ehrung löschen |
| GET | `/api/lookups/honors` | Ehrungsarten abrufen |

**Noch zu klären:** Die bestehende API verwendet Mitgliedskennungen; die genaue Semantik von `{id}` ist anhand der Controller-/Repository-Konventionen zu vereinheitlichen. Für `{honorId}` ist die Datensatz-ID `IDTabEhrungen` vorgesehen, nicht die Ehrungsart-ID `IDEhrungen`.

### 4.2 Architektur

Bevorzugt separate Controller-, Service-, Repository- und DTO/Request-Bausteine für Ehrungen, analog zur vorhandenen Schichtung. Datenzugriff nach bestehendem JDBC-Muster; kein zusätzlicher ORM-Wechsel.

- Ehrungsart muss existieren und darf nicht `null` sein.
- Optionales Datum als `LocalDate`, ohne Uhrzeit; zukünftige Werte zulassen.
- Pro Mitglied/Ehrungsart nur eine Zuordnung.
- Änderung und Löschung müssen Mitgliedsnummer und Datensatz-ID gemeinsam berücksichtigen, damit kein fremder Datensatz verändert wird.
- Aktualisierung der Frontend-Liste nach erfolgreichen Mutationen.

### 4.3 Fehler und Statuscodes

| Fall | Geplante Reaktion |
|---|---|
| Doppelte Ehrungsart | HTTP **409 Conflict**, Meldung „Diese Ehrungsart ist dem Mitglied bereits zugeordnet.“ |
| Ungültige/fehlende Ehrungsart | HTTP **400 Bad Request** mit Validierungshinweis |
| Mitglied oder Ehrungsdatensatz nicht vorhanden bzw. Zuordnung passt nicht | HTTP **404 Not Found** |
| Unzureichende Berechtigung | HTTP **403 Forbidden** |
| Technischer Speicherfehler | Verständliche Fehlermeldung; offene Eingaben im Dialog erhalten |

Der vorhandene `GlobalExceptionHandler` behandelt u. a. `NotFoundException` und `DuplicateKeyException`. Eine verständliche 409-Antwort muss sowohl für fachlich erkannte Duplikate als auch für konkurrierende DB-Schreibvorgänge sichergestellt werden; keine unkontrollierte Offenlegung von SQL-Details.

### 4.4 Berechtigungen

`SecurityConfig.java` erlaubt derzeit DELETE unter `/api/members/**` nur ADMIN. Für Ehrungen benötigen **ADMIN und EDITOR** die DELETE-Berechtigung. Dafür ist eine **spezifische Regel vor der allgemeinen DELETE-Regel** nötig. Die bisherige ADMIN-Beschränkung beim Löschen von Mitgliedern bleibt bestehen. POST für die neue Ehrungsroute muss ebenfalls ausdrücklich für ADMIN/EDITOR freigegeben werden. VIEWER erhält nur GET.

## 5. Datenbankkonzept (TK-003 – fachlich freigegeben)

### 5.1 Bestand

- `tblEhrungen`: `IDTabEhrungen` (Primärschlüssel), `Mitgliedsnummer`, `IDEhrungen`, `EhrungenTermin`.
- `tblEhrungen_FT`: `IDEhrungen` (Primärschlüssel), `Ehrungen`.
- Fremdschlüssel zur Ehrungsart mit `ON DELETE RESTRICT`; Mitgliedsbezug mit `ON DELETE CASCADE`.
- Vorhandener Unique-Index `uq_mitglied_ehrung_termin` auf `(Mitgliedsnummer, IDEhrungen, EhrungenTermin)`.

### 5.2 Ziel

1. `IDEhrungen` in `tblEhrungen` auf `NOT NULL` ändern.
2. Bestehenden dreispaltigen Unique-Index entfernen.
3. Neuen Unique-Index auf `(Mitgliedsnummer, IDEhrungen)` anlegen.
4. `EhrungenTermin` bleibt `NULL`-fähig; Fremdschlüssel bleiben erhalten.

Die bisherige Datenbereinigung (zwei ungültige Datensätze) und Duplikatprüfung wurden im Projektverlauf bereits berichtet. **Vor der tatsächlichen Migration** sind die Prüfungen in DEV erneut durchzuführen und der DDL-Ablauf anhand der tatsächlichen Tabellenstruktur zu verifizieren. Änderungen zunächst nur in DEV; PROD erst bei kontrollierter Bereitstellung. Keine DDL-Ausführung im Rahmen dieses Konzepts.

## 6. Gleichzeitige Bearbeitung (TK-005)

- Wird ein Ehrungsdatensatz zwischenzeitlich gelöscht, antwortet das Backend mit 404; Frontend informiert den Benutzer und aktualisiert die Übersicht.
- Bei paralleler Bearbeitung gilt **Last-write-wins**: Der zuletzt erfolgreich gespeicherte Stand bleibt erhalten.
- Keine Optimistic-Locking-Version und keine zusätzliche Konfliktwarnung.
- **Akzeptierte Einschränkung:** Änderungen anderer Benutzer können dadurch unbemerkt überschrieben werden.

## 7. Qualitätssicherung und Einführung

Zu testen sind insbesondere: Pflichtfeld Ehrungsart, optionales und zukünftiges Datum, Kennzeichnung „Zukünftiger Termin“, Reihenfolge einschließlich `NULL`, Duplikate bei Anlage und Bearbeitung, rollenabhängige Aktionen, DELETE-Schutz, 404 bei zwischenzeitlicher Löschung, AutoSave bei langsamer Verbindung/Fehler/Retry/Schließen sowie Datenbank-Unique-Constraint. Bestehende Backend- und Frontend-Tests dürfen nicht beeinträchtigt werden.

Reihenfolge als Vorschlag: (1) DEV-Datenprüfung und Schemaänderung, (2) Backend-API samt Tests, (3) Frontend und Tests, (4) manuelle DEV-Abnahme, (5) dokumentierte PROD-Migration und Deployment. Vor produktiven Datenbankänderungen Backup und Wiederherstellbarkeit beachten.

## 8. Offene Punkte vor Umsetzungsfreigabe

| Nr. | Punkt | Status |
|---|---|---|
| O-01 | Exakte API-Kennung `{id}` und Namenskonventionen gegen bestehenden `MemberController` abgleichen | Offen |
| O-02 | Konkrete Request-/Response-Felder und Fehlerformat verbindlich festlegen | Offen |
| O-03 | Technische AutoSave-Strategie für Dialoge inkl. Retry, ausstehender Requests und sicherem Schließen festlegen | Offen; Bedienkonzept vorläufig akzeptiert |
| O-04 | Datumseingabe und Darstellung bei fehlendem Datum im UI konkret festlegen | Offen |
| O-05 | DB-Migrationsskript, Reihenfolge der DDL-Schritte und Rückfallverfahren ausarbeiten | Offen |
| O-06 | Testfälle und Abnahmekriterien vor Umsetzung detaillieren | Offen |

## 9. Entscheidungsstand

- **TK-002:** Separate Dialoge; Anlage explizit speichern, Bearbeitung AutoSave – vereinbart.
- **TK-003:** `IDEhrungen NOT NULL` und zweispaltiger Unique-Index – fachlich freigegeben; Umsetzung ausstehend.
- **TK-004:** 409 bei Duplikaten, deaktivierte bereits vergebene Ehrungsarten, Fehlerbehandlung – grundsätzlich vereinbart; AutoSave-Fehlerdialog zunächst zur Erprobung.
- **TK-005:** 404 bei gelöschten Datensätzen, Last-write-wins – vereinbart.

**Keine Implementierungsfreigabe durch dieses Dokument.**
