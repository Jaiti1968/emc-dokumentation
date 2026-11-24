# BL-009 – Ehrungen

**Anforderungsdokument – Version v0.2**  
**Stand:** 13.11.2026  
**Status:** Fachlich abgestimmt; technische Umsetzung noch nicht freigegeben  
**Projekt:** EMC Mitgliederverwaltung – Erfurter Männerchor 1890 e.V.  
**Geltungsbereich:** BL-009; gemeinsame Leitlinien für BL-010/BL-011 nur vorläufig

## 1. Ziel und Abgrenzung

Die Verwaltung der einem Mitglied zugeordneten Ehrungen wird aus Microsoft Access in die React-/Spring-Boot-Anwendung übernommen. Die Webanwendung nutzt die vorhandene MariaDB. Die Pflege der Ehrungsarten in `tblEhrungen_FT` ist **nicht** Bestandteil von BL-009; sie erfolgt vorerst direkt in der Datenbank und wird später gesondert behandelt. BL-010 (Funktionen) und BL-011 (Verteiler) werden nicht mitimplementiert. Allgemeine Datumsvalidierungen aus BUG-002 bleiben zurückgestellt.

**Keine Implementierung und keine Schemaänderung ohne gesonderte Freigabe.** Access und Webanwendung greifen während der Übergangsphase auf dieselben fachlichen Daten zu.

## 2. Festgestellter Istzustand in Access

- Ehrungen werden beim ausgewählten Mitglied auf der Registerkarte „Ehrungen und Funktionen“ tabellarisch angezeigt; sichtbar sind Ehrungsart und Verleihungsdatum.
- Eigene Dialoge zum Anlegen und Bearbeiten; Auswahl der Ehrungsart aus einer Fachtabelle; Löschen nach Sicherheitsabfrage.
- Angezeigte Mitgliedsnamen sind aus den Mitgliedsstammdaten übernommen und in den Zuordnungsdialogen nicht änderbar.
- Die bisherige gemeinsame Registerkarte mit Funktionen ist **keine** Vorgabe für die neue Oberfläche.
- Die konkrete Access-VBA-Logik und SQL-Abfragen wurden noch nicht vollständig untersucht. Aussagen zum Istzustand beruhen bislang auf Screenshots und den bestätigten fachlichen Erläuterungen.

## 3. Fachliche Anforderungen

| ID | Verbindliche Anforderung |
|---|---|
| ER-001 | Ein Mitglied darf jede der derzeit vorhandenen Ehrungsarten höchstens einmal erhalten. Verschiedene Ehrungsarten am selben Tag sind zulässig. |
| ER-002 | Beim Anlegen und Bearbeiten ist die Ehrungsart eine Pflichtangabe; Auswahl aus `tblEhrungen_FT`. |
| ER-003 | Das Ehrungsdatum ist optional. Unbekannte historische Daten dürfen als `NULL` gespeichert werden. |
| ER-004 | Zukünftige Ehrungsdaten sind zulässig. |
| ER-005 | Liegt das Ehrungsdatum nach dem aktuellen Datum, erscheint in der Übersicht „Zukünftiger Termin“. Am Termintag entfällt der Hinweis. Kein persistiertes Statusfeld. |
| ER-006 | Das Ehrungsdatum bezeichnet grundsätzlich den tatsächlichen Tag der Verleihung. Ein zukünftiger Eintrag ist zunächst ein vorgesehener Termin; bei Verschiebung wird er korrigiert. Ein Datum allein beweist nicht, dass die Ehrung stattgefunden hat. |
| ER-007 | Bei bestehenden Ehrungen dürfen sowohl Ehrungsart als auch Datum geändert beziehungsweise das Datum entfernt werden. ER-001 bleibt zu beachten. Bei der Neuanlage verwirft „Abbrechen“ die Eingaben; bei der Bearbeitung gilt das AutoSave-Verhalten nach ER-011. |
| ER-008 | Berechtigte Benutzer dürfen einzelne Ehrungen nach Sicherheitsabfrage löschen. Beim Löschen eines Mitglieds werden dessen Ehrungen durch die vorhandene Fremdschlüsselregel automatisch gelöscht. Keine zusätzliche Archivierung in BL-009. |
| ER-009 | Anzeige nach `EhrungenTermin` **absteigend**, bei gleichem Datum nach `IDEhrungen` **aufsteigend**; Datensätze ohne Datum zuletzt. |
| ER-010 | ADMIN und EDITOR dürfen lesen, anlegen, ändern und löschen. VIEWER darf ausschließlich lesen. Berechtigungen müssen auch im Backend erzwungen werden. |
| ER-011 | Beim Anlegen erfolgt die Speicherung ausdrücklich über „Speichern“; die Schaltfläche ist erst bei gültiger Ehrungsart aktiv. „Abbrechen“ verwirft die Neuanlage. Beim Bearbeiten bestehender Ehrungen werden gültige Änderungen automatisch gespeichert (AutoSave). Der Bearbeitungsdialog bietet „Schließen“, nicht „Abbrechen“. Bei Speicherfehlern bleibt eine Wiederholung möglich; nach Sicherheitsabfrage kann der Dialog auch ohne Übernahme noch nicht gespeicherter Änderungen verlassen werden. Bereits erfolgreich gespeicherte Änderungen bleiben bestehen. Löschen erfolgt nach ausdrücklicher Sicherheitsabfrage. Nach erfolgreichen Änderungen wird die Liste aktualisiert. Das AutoSave-Verhalten wird in DEV praktisch erprobt. |

### 3.1 Berechtigungsmatrix

| Aktion | ADMIN | EDITOR | VIEWER |
|---|:---:|:---:|:---:|
| Anzeigen | Ja | Ja | Ja |
| Anlegen | Ja | Ja | Nein |
| Bearbeiten | Ja | Ja | Nein |
| Löschen | Ja | Ja | Nein |

## 4. Datenmodell – festgestellter Bestand

### 4.1 `tblEhrungen_FT` (Ehrungsarten)

| Feld | Typ | Null zulässig | Bedeutung |
|---|---|---|---|
| `IDEhrungen` | `INT(10)` | Nein | Primärschlüssel, AUTO_INCREMENT |
| `Ehrungen` | `VARCHAR(50)` | Ja | Bezeichnung |

Zum Zeitpunkt der Sichtprüfung waren 18 Ehrungsarten vorhanden (EMC- und DCV-Jubiläen sowie Ehrenmitglied/Ehrenpräsident). Stammdatenpflege liegt außerhalb von BL-009.

### 4.2 `tblEhrungen` (Mitgliedszuordnungen)

| Feld | Typ | Null zulässig | Bedeutung |
|---|---|---|---|
| `IDTabEhrungen` | `INT(10)` | Nein | Primärschlüssel, AUTO_INCREMENT |
| `Mitgliedsnummer` | `VARCHAR(5)` | Nein | Mitgliedsreferenz |
| `IDEhrungen` | `INT(10)` | Ja | Referenz auf Ehrungsart |
| `EhrungenTermin` | `DATE` | Ja | Ehrungsdatum |

Vorhandene Fremdschlüssel laut Beziehungsansicht:

- `tblEhrungen.IDEhrungen` → `tblEhrungen_FT.IDEhrungen`: `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `tblEhrungen.Mitgliedsnummer` → `tblMitglieder.Mitgliedsnummer`: `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.

`DATE` entspricht BL-027; im Backend sind fachliche Datumsfelder als `LocalDate` abzubilden.

### 4.3 Denkbare Schemaverbesserungen – **nicht beschlossen**

- `tblEhrungen.IDEhrungen` auf `NOT NULL` setzen.
- Eindeutigkeit von `(Mitgliedsnummer, IDEhrungen)` durch Unique-Constraint absichern.
- Optional später die Bezeichnung in `tblEhrungen_FT` auf `NOT NULL` und gegebenenfalls eindeutig setzen; dies berührt die separat geplante Stammdatenpflege.

Vor einer Änderung: Bestandsdaten prüfen, Access-Kompatibilität beurteilen, Migrations- und Rückfallplan erstellen, ausdrückliche Freigabe einholen.

## 5. Datenqualitätsprüfung und Bereinigung DB-001

| Prüfung | DEV | PROD |
|---|---|---|
| Doppelte Kombinationen `(Mitgliedsnummer, IDEhrungen)` bei nicht leerer Ehrungsart | Keine | Keine |
| Ehrungen ohne Ehrungsart | Zwei Datensätze identifiziert und laut Rückmeldung gelöscht | Zwei Datensätze identifiziert und laut Rückmeldung gelöscht |
| Leere/NULL-Bezeichnungen in `tblEhrungen_FT` | Keine | Noch nicht geprüft |
| Doppelte Bezeichnungen in `tblEhrungen_FT` | Keine | Noch nicht geprüft |

**DB-001:** `IDTabEhrungen` 327 (`N1002`) und 331 (`N1130`) enthielten sowohl bei `IDEhrungen` als auch bei `EhrungenTermin` `NULL`. Beide wurden nach fachlicher Bestätigung in DEV und PROD gezielt gelöscht. Vermutete Herkunft: Tests aus der Access-Entwicklung; nicht nachgewiesen. Die abschließende Kontrollabfrage auf verbliebene `NULL`-Ehrungsarten wurde nicht ausdrücklich mit Ergebnis bestätigt.

Vor der Bereinigung wurden Sicherungsdateien vom 13.11.2026 für DEV und PROD gefunden. Vorhandensein und plausible Größe wurden festgestellt; eine Wiederherstellungsprobe wurde nicht bestätigt.

## 6. Vorläufiges Bedienkonzept

- Ehrungen als eigenständiger Bereich in der Mitgliedsbearbeitung; die konkrete Einbindung richtet sich nach der vorhandenen React-Oberfläche.
- Anzeige aller Ehrungen eines Mitglieds mit Ehrungsart und Datum; ER-009 bestimmt die Reihenfolge.
- Anlegen und Bearbeiten über Dialoge mit Ehrungsart-Auswahl und optionalem Datum; Mitgliedsbezug wird aus dem aktuell ausgewählten Mitglied übernommen und nicht im Dialog geändert.
- Löschen mit verständlicher Sicherheitsabfrage, vorzugsweise mit Ehrungsbezeichnung statt nur interner ID.
- Zukünftige Termine mit Hinweis nach ER-005, ohne gespeicherten Status.
- Für VIEWER keine Änderungsaktionen; Backend-Berechtigung unabhängig davon erforderlich.
- Bestehende Benachrichtigungs-, Fehler- und Dialogmuster der Webanwendung wiederverwenden; keine Sonderlogik ohne Grund.

Die konkrete mobile Darstellung, Dialoggestaltung und Fehlertexte werden erst nach Sichtung der React-Codebasis verbindlich festgelegt.

## 7. Vorläufige gemeinsame Leitlinien für BL-009, BL-010, BL-011

Die drei Bereiche sollen sich beim Anzeigen, Anlegen, Bearbeiten, Löschen, Speichern und Abbrechen möglichst gleich verhalten. Fachliche Felder bleiben verschieden:

| Bereich | Stammdaten | Bisher sichtbare Zusatzangaben |
|---|---|---|
| Ehrungen | `tblEhrungen_FT` | Optionales Ehrungsdatum |
| Funktionen | `tblFunktionen_FT` | Beginn und Ende – Regeln noch zu klären |
| Verteiler | `tblVerteiler_FT` | Zuordnung; angezeigte E-Mail stammt aus Mitgliedsdaten und ist nicht änderbar |

Wiederverwendung von Dialogen, API-Konventionen, Validierungshelfern und Berechtigungsprüfungen ist im technischen Konzept zu untersuchen. **Keine** Übertragung der Ehrungs-Eindeutigkeitsregel oder Datumsregeln auf Funktionen/Verteiler ohne eigene fachliche Prüfung. Keine übermäßig abstrakte Architektur.

## 8. Abnahmekriterien – fachlicher Entwurf

1. ADMIN, EDITOR und VIEWER können die Ehrungen eines Mitglieds in der festgelegten Reihenfolge sehen.
2. ADMIN/EDITOR können eine Ehrung mit gültiger Ehrungsart und leerem Datum anlegen; die Änderung ist unmittelbar nach Speichern sichtbar und dauerhaft vorhanden.
3. Ein zweites Anlegen derselben Ehrungsart für dasselbe Mitglied wird verhindert; eine andere Ehrungsart mit gleichem Datum bleibt möglich.
4. Ein zukünftiges Datum wird gespeichert und bis zum Vortag mit „Zukünftiger Termin“ gekennzeichnet; am Termintag nicht mehr.
5. Ehrungsart und Datum können bearbeitet, das Datum kann geleert werden; Abbrechen speichert nichts.
6. Berechtigte Benutzer können eine Ehrung nach Bestätigung löschen; Abbrechen der Löschabfrage löscht nichts.
7. VIEWER kann keine Änderungen vornehmen, auch nicht über direkte API-Aufrufe.
8. Nach Speichern/Löschen aktualisiert sich die Ansicht; bestehende Fehler- und Rückmeldemuster werden eingehalten.
9. Access kann während der Übergangsphase weiterhin mit denselben fachlichen Ehrungsdaten arbeiten; etwaige Schemaänderungen werden zuvor separat geprüft.

## 9. Offene technische und organisatorische Punkte

- Bestehende React-Mitgliedsansicht, Dialoge, API-Client, Rollenprüfung und Benachrichtigungen untersuchen.
- Spring-Boot-Controller, Services, Repositories, DTOs, Validierung, Fehlerbehandlung und Transaktionen untersuchen.
- Konkret entscheiden, ob und wann Schema-Constraints eingeführt werden; Access-Verhalten bei Regelverletzungen berücksichtigen.
- Abschließende Datenkontrollen in DEV/PROD dokumentieren; offene PROD-Prüfungen der Fachtabelle gegebenenfalls nachholen.
- Festlegen, wie der Hinweis „Zukünftiger Termin“ ohne Neuladen beim Datumswechsel aktualisiert wird, soweit relevant.
- Mobile Darstellung und konkrete Abnahmetests anhand bestehender Frontend-/Backend-Teststrategie planen.
- Deployment- und Rollback-Verfahren für LOCAL → DEV → PROD später festlegen.

## 10. Phasen und Freigaben

- **Phase 1:** Fachliche Bestandsaufnahme – wesentliche Regeln abgestimmt; Dokumentation und Restprüfungen offen.
- **Phase 2:** Dieses Dokument v0.1 gemeinsam prüfen und überarbeiten; erst danach fachliche Freigabe.
- **Phase 3:** Technisches Konzept nach Freigabe der Anforderungen.
- **Phase 4:** Implementierung BL-009 erst nach Freigabe des Fach- und Umsetzungskonzepts.
- Anschließend Tests, Dokumentation und kontrollierte Bereitstellung. BUG-002 bleibt bis nach BL-009, BL-010 und BL-011 zurückgestellt und wird nur in der Webanwendung umgesetzt.

---

**Versionshistorie**

| Version | Datum | Änderung |
|---|---|---|
| 0.1 | 13.11.2026 | Erster zusammengeführter Entwurf aus Access-Screenshots, Datenmodellprüfung und abgestimmten Fachregeln ER-001 bis ER-011 |
| 0.2 | 13.11.2026 | ER-011 an das vereinbarte AutoSave-Dialogverhalten angepasst; Verweis in ER-007 präzisiert; Freigabestatus aktualisiert |
