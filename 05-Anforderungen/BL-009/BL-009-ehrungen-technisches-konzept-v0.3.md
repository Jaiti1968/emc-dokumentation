# BL-009 – Ehrungen: Technisches Konzept

**Version:** 0.3 (konsolidierter Arbeitsentwurf)  
**Datum:** 13.11.2026  
**Status:** O-01 bis O-06 fachlich abgestimmt; technische Prüfung und ausdrückliche Umsetzungsfreigabe stehen noch aus  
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

**Festlegung O-01:** `{id}` bzw. `memberId` bezeichnet die bestehende Mitgliedsnummer (`Mitgliedsnummer`, Zeichenkette). `honorId` bezeichnet ausschließlich `IDTabEhrungen`, nicht die Ehrungsart-ID `IDEhrungen`. Für die Java-Klassen sind `MemberHonorController`, `MemberHonorService` und `MemberHonorRepository` vorgesehen. Die Datenbanknamen bleiben unverändert; die API verwendet englische Feldnamen.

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

## 8. Konsolidierte Entscheidungen O-01 bis O-06

| Nr. | Entscheidung | Status |
|---|---|---|
| O-01 | API-Benennungen `honors`, `memberId`, `honorId`; eindeutige Trennung von Datensatz-ID und Ehrungsart-ID | Vereinbart |
| O-02 | Einheitliche JSON-Felder `honorTypeId`, `honorDate`; Datum `YYYY-MM-DD` oder `null`; `honorId`, `honorName` und `mitgliedsnummer` in GET-/POST-/PUT-Responses | Vereinbart |
| O-03 | AutoSave bestehender Ehrungen mit 500-ms-Verzögerung als Ausgangspunkt; vorhandene Datumsvalidierung; kontrolliertes Schließen und Wiederholen bei Fehlern | Bedienkonzept vereinbart, technische Ausgestaltung und Bewährung noch zu prüfen |
| O-04 | Anzeige `TT.MM.JJJJ`, fehlender Termin `—`, dynamischer Hinweis „Zukünftiger Termin“ | Vereinbart |
| O-05 | Versionierte Migration und separates Rückfallskript; Schemaänderung zu Beginn der Backend-Umsetzung in DEV, PROD erst bei Bereitstellung | Vorgehen vereinbart, SQL noch zu erstellen und zu prüfen |
| O-06 | Backend-, Frontend- und Integrationstests sowie gemeinsame manuelle DEV-Abnahme; AutoSave besonders prüfen | Vereinbart |

### 8.1 O-02 – API-Datenverträge

**GET** `/api/members/{memberId}/honors` liefert je Ehrung beispielsweise:

```json
{
  "honorId": 328,
  "mitgliedsnummer": "N1139",
  "honorTypeId": 3,
  "honorName": "30 Jahre Singen im EMC",
  "honorDate": "2026-11-13"
}
```

**POST** und **PUT** verwenden denselben Request-Inhalt, zum Beispiel:

```json
{
  "honorTypeId": 3,
  "honorDate": null
}
```

Die `mitgliedsnummer` wird bei GET in jedem Ehrungsobjekt und bei POST/PUT in der Erfolgsantwort zurückgegeben; in POST-/PUT-Request-Bodies wird sie nicht übermittelt. DELETE liefert keine Response-Daten. Die Erfolgsantwort von POST/PUT enthält das aktualisierte Ehrungsobjekt mit `honorId`, `mitgliedsnummer`, `honorTypeId`, `honorName` und `honorDate`.

`honorTypeId` ist verpflichtend und referenziert `IDEhrungen`; `honorDate` ist optional und wird als `LocalDate` verarbeitet. Die Mitgliedsnummer steht in der URL; `honorId` wird bei POST durch die Datenbank vergeben. Beim PUT werden stets beide Felder gemeinsam übermittelt. Das konkrete Listen-Response-Envelope, der POST-Erfolgsstatus und die Einbindung in das vorhandene Fehler-DTO werden vor Implementierung am bestehenden API-Stil überprüft; sie sind hier nicht stillschweigend festgelegt.

### 8.2 O-03 – Bearbeitungsdialog und AutoSave

- Neuanlage: ausdrückliches **Speichern** oder **Abbrechen**; Speichern erst bei gültiger Ehrungsart möglich.
- Bestehende Ehrung: AutoSave nach gültiger Änderung, mit **Schließen** statt **Abbrechen**.
- Vorhandene `DateField`-Komponente und Datumsvalidierung aus `dateHelpers` wiederverwenden; keine parallele Datumsprüflogik entwickeln.
- Ungültige/unvollständige Datumseingaben nicht speichern; bewusst geleertes Feld als `null` speichern.
- Zustände **Wird gespeichert …**, **Gespeichert**, Fehler und **Erneut versuchen** für Benutzer erkennbar machen.
- Beim Schließen zunächst ausstehende gültige Änderungen behandeln. Bei andauerndem Fehler nach Warnung das Verlassen ohne Übernahme der noch offenen Änderungen erlauben.
- **Technischer Risikopunkt:** Ein bereits serverseitig angenommener Request lässt sich durch Schließen des Dialogs nicht sicher zurücknehmen. Für laufende Requests, wiederholte Änderungen, veraltete Antworten und das Verwerfen muss die Umsetzung eine nachvollziehbare Strategie besitzen. Diese ist vor der Implementierung anhand des vorhandenen AutoSave-Hooks zu konkretisieren und in DEV zu testen.
- Diese Bedienlösung ist ausdrücklich **zur Erprobung** vereinbart und kann nach der DEV-Abnahme angepasst werden.

### 8.3 O-04 – Datum und Übersicht

| Merkmal | Festlegung |
|---|---|
| Eingabefeld | `Ehrungsdatum` (optional) |
| Anzeige | `TT.MM.JJJJ` |
| API | `YYYY-MM-DD` oder `null` |
| Kein Datum | `—` in der Übersicht; leeres Eingabefeld im Dialog |
| Zukunft | Erlaubt; Hinweis „Zukünftiger Termin“ nur solange Datum > heutiger Tag |
| Prüfung | Bereits vorhandene Frontend-Datumsvalidierung wiederverwenden |

### 8.4 O-05 – Migration und Rückfall

1. Vor Beginn in DEV erneut Datenqualität, Nullwerte, Duplikate, Schlüssel und vorhandene Indizes prüfen.
2. Geeignetes Backup erstellen und Wiederherstellbarkeit im Rahmen der Betriebsverfahren berücksichtigen.
3. Versioniertes Vorwärts-SQL und separates Rückfall-SQL erstellen; DDL anhand tatsächlicher MariaDB-Tabellendefinition und Fremdschlüssel prüfen.
4. **Zu Beginn der Backend-Umsetzung in DEV** `IDEhrungen NOT NULL` und den zweispaltigen Unique-Index herstellen; vorhandenen dreispaltigen Unique-Index ersetzen.
5. Datenbankregeln und Anwendung in DEV testen; PROD erst bei späterer Freigabe/Deployment migrieren.
6. Bei Rückfall vor Nutzung Schema anhand des vorbereiteten Skripts zurücksetzen; nach produktiver Nutzung vorher Datenänderungen bewerten, damit keine neuen Ehrungen verloren gehen.

MariaDB-DDL ist nicht als einheitliche, frei rückrollbare Transaktion anzunehmen. **Keine SQL-Ausführung und keine PROD-Änderung durch dieses Dokument.**

### 8.5 O-06 – Tests und Abnahme

| Ebene | Mindestprüfungen |
|---|---|
| Backend | GET/POST/PUT/DELETE, Pflichtfeld Ehrungsart, gültiger Katalogeintrag, `null`-Datum, Zukunftsdatum, Duplikat 409 bei Anlage und Änderung, 404 bei fehlendem Datensatz, Mitgliedszuordnung, Rollen ADMIN/EDITOR/VIEWER |
| Datenbank | `IDEhrungen NOT NULL`, Unique `(Mitgliedsnummer, IDEhrungen)` einschließlich `NULL`-Datum, Fremdschlüssel, korrekte Sortierung mit fehlenden Daten zuletzt |
| Frontend | Registerkarte, Dialoge, deaktivierte bereits vergebene Ehrungsarten, aktuelle Art bei Bearbeitung auswählbar, vorhandene Datumsvalidierung, `—`, Zukunftshinweis, Löschbestätigung |
| AutoSave | 500-ms-Ausgangsverhalten, ungültige Eingaben, schneller Dialogschluss, langsame Requests, Fehler, Retry, Verwerfen und später eintreffende Antworten |
| Integration/Abnahme | Erfolgreiche automatische Tests und gemeinsame praktische Prüfung in DEV; bestehende Mitgliederfunktionen dürfen nicht beeinträchtigt werden |

**Abnahmekriterium:** BL-009 gilt erst nach erfolgreichen Tests und praktischer DEV-Abnahme als fertig. Die Erprobung des AutoSave-Dialogs ist ein ausdrücklicher Abnahmepunkt.

### 8.6 Abgleich mit Anforderungsdokument v0.2

Das fachliche Anforderungsdokument **`BL-009-ehrungen-v0.2.md`** enthält die nachträglich vereinbarte Präzisierung in ER-011: *Neuanlage explizit speichern/abbrechen; Bearbeitung AutoSave/schließen*. ER-007 verweist für das Verwerfen von Änderungen auf diese Unterscheidung. Der Widerspruch aus v0.1 ist damit bereinigt. Das AutoSave-Verhalten bleibt bis zur praktischen DEV-Abnahme zur Erprobung vereinbart.

## 9. Entscheidungsstand

- **TK-002:** Separate Dialoge; Anlage explizit speichern, Bearbeitung AutoSave – vereinbart.
- **TK-003:** `IDEhrungen NOT NULL` und zweispaltiger Unique-Index – fachlich freigegeben; Umsetzung ausstehend.
- **TK-004:** 409 bei Duplikaten, deaktivierte bereits vergebene Ehrungsarten, Fehlerbehandlung – grundsätzlich vereinbart; AutoSave-Fehlerdialog zunächst zur Erprobung.
- **TK-005:** 404 bei gelöschten Datensätzen, Last-write-wins – vereinbart.

**O-01 bis O-06 sind abgestimmt. Eine gesonderte Implementierungsfreigabe steht weiterhin aus.**


---

**Versionshistorie (Ergänzung)**

| Version | Datum | Änderung |
|---|---|---|
| 0.3 | 13.11.2026 | API-Responses um `mitgliedsnummer` ergänzt; Bezug auf Anforderungsdokument v0.2 aktualisiert |
