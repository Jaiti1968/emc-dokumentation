# BL-009 – Ehrungen: Frontend-Konzept

**Version:** 0.1  
**Stand:** 17.11.2026  
**Projekt:** EMC Mitgliederverwaltung  
**Komponente:** React-/Vite-Frontend  
**Status:** Konzeptentwurf zur fachlichen und technischen Prüfung; keine Implementierungsfreigabe

## 1. Ziel und Grundlagen

Ehrungen werden in der webbasierten Mitgliederverwaltung innerhalb der bestehenden Mitgliederdetailansicht angezeigt und bearbeitet. Die Fachregeln aus `BL-009-ehrungen-v0.2.md` (ER-001 bis ER-011) bleiben verbindlich. Die REST-API ist bereits implementiert; siehe `BL-009-backend-ergebnis.md`. Die Analyse basiert auf `mitglieder-frontend(3).zip`.

**Abgrenzung:** Keine Pflege der Ehrungsarten-Stammdaten, keine Änderung am Datenbankschema und keine Backend-Codeänderung. BL-010 Funktionen und BL-011 Verteiler werden nicht vorweg implementiert.

## 2. Festgestellter Frontend-Bestand

| Bestandteil | Istzustand | Konsequenz |
|---|---|---|
| `MemberDetailPage.jsx` | Mitgliederdetails, React Query, Rollenprüfung und bestehende AutoSave-Steuerung | Ehrungsbereich hier einbinden |
| `MemberTabs.jsx` | Fünf Reiter: Stammdaten, Kontakt, Mitgliedschaft, Datenschutz, Chorkleidung | Reiter „Ehrungen“ ergänzen, vorgesehen nach „Mitgliedschaft“ |
| `src/api/memberApi.js` | Mitgliedsbezogene API-Aufrufe | Ehrungs-API in eigener Datei oder passend abgegrenztem Modul ergänzen |
| `src/api/apiClient.js` | `apiGet`, `apiPost`, `apiPut`; Antwortbehandlung für 204 vorhanden | `apiDelete` ergänzen |
| `src/api/lookupApi.js` | Mitgliederstatus und Stimmen | Ehrungsarten-Lookup ergänzen |
| `DateField.jsx` | Wiederverwendbares Datumsfeld | Für `honorDate` verwenden, Eignung im Dialog prüfen |
| `useAutoSaveForm.js` | Debounce (500 ms), Validierung, Fehler-Rückmeldungen | Nicht ungeprüft für einzelne Ehrungsdatensätze übernehmen |
| `useAutoSaveStatus.js`, `useUnsavedChanges.js`, `UnsavedChangesDialog.jsx` | Speicherrückmeldungen und Schutz beim Verlassen der Mitgliederdetailseite | Dialogspezifischen Schutz gegen Datenverlust ergänzen |

## 3. Einbindung und Übersicht

- Eigener Reiter **Ehrungen** innerhalb der vorhandenen Mitgliederdetailseite; der Mitgliedskopf bleibt erhalten.
- Die Liste zeigt **Ehrungsbezeichnung** und **Ehrungsdatum** sowie, bei Schreibberechtigung, Aktionen zum Bearbeiten und Löschen. Eine Aktion **Ehrung hinzufügen** steht ebenfalls nur Berechtigten zur Verfügung.
- Fehlt das Datum, wird es als nicht bekannt beziehungsweise leer dargestellt; es wird kein Ersatzdatum erzeugt.
- Bei einem Datum **nach dem aktuellen Kalendertag** erscheint „Zukünftiger Termin“. Am Termintag entfällt der Hinweis. Das ist reine Anzeigelogik, kein gespeichertes Statusfeld.
- Die vom Backend gelieferte Reihenfolge wird **unverändert** übernommen: Datum absteigend, bei gleichem Datum Ehrungsart-ID aufsteigend, `NULL` zuletzt (ER-009). Keine zweite Frontend-Sortierung.
- Bei fehlenden Einträgen erscheint ein verständlicher Leerzustand. Lade- und Fehlerzustände orientieren sich an vorhandenen Komponenten.
- Die Darstellung muss auch auf schmalen Bildschirmen bedienbar bleiben; die konkrete responsive Gestaltung wird bei der Implementierung geprüft.

## 4. Dialog „Ehrung hinzufügen“

| Feld/Aktion | Verhalten |
|---|---|
| Ehrungsart | Pflichtauswahl aus `GET /api/lookups/honors` |
| Ehrungsdatum | Optional; `null` zulässig; zukünftige Daten erlaubt |
| Mitgliedsbezug | Vom geöffneten Mitglied übernommen, nicht änderbar |
| Speichern | Erst bei gültiger Ehrungsart aktiv; sendet POST |
| Abbrechen | Schließt ohne Speicherung; Eingaben werden verworfen |

Nach erfolgreichem POST wird der Dialog geschlossen und die Ehrungsliste aktualisiert. Bei Fehlern bleibt der Dialog mit Eingaben geöffnet; fachliche Meldungen (etwa Duplikat, HTTP 409) werden angezeigt. Clientseitige Prüfung ersetzt die Backend-Validierung nicht.

## 5. Dialog „Ehrung bearbeiten“

- Die bestehende Ehrungsart **und** das Datum sind änderbar; das Datum kann entfernt werden.
- Gültige Änderungen werden automatisch gespeichert (**AutoSave**); der Dialog hat **Schließen**, nicht „Speichern“ oder „Abbrechen“.
- Das AutoSave-Verhalten muss auch für das optionale Datum und das Leeren eines vorhandenen Datums funktionieren.
- Während der Debounce-Zeit, bei laufendem PUT und nach einem fehlgeschlagenen PUT sind Änderungen als noch nicht sicher gespeichert zu behandeln.
- **Keine parallelen PUT-Anfragen für dieselbe Ehrung.** Neue Änderungen während einer laufenden Anfrage dürfen nicht von einer älteren Antwort überschrieben werden; die technische Lösung wird im Implementierungsschritt anhand des Hooks konkretisiert.
- Nach einem Fehler muss erneutes Speichern möglich sein. Der Dialog darf nicht unbemerkt schließen und ungespeicherte Eingaben verwerfen.
- Wird trotz ungespeicherter Änderungen „Schließen“ gewählt, ist eine Sicherheitsabfrage erforderlich. Nach ausdrücklicher Bestätigung dürfen nur **noch nicht gespeicherte** Änderungen verworfen werden; bereits erfolgreich gespeicherte Änderungen bleiben bestehen.
- Nach erfolgreichem PUT wird die Ehrungsliste aktualisiert. Die Backend-Identität (`honorId`) bleibt unverändert.

**Technische Leitlinie:** Bestehende Validierungs- und Rückmeldemuster wiederverwenden, aber eine datensatzbezogene Speichersteuerung vorsehen. Kein pauschaler Umbau der bisherigen Mitgliederformulare im Rahmen von BL-009.

## 6. Löschen

- Nur ADMIN und EDITOR erhalten die Löschaktion.
- Vor DELETE wird eine Sicherheitsabfrage angezeigt, möglichst mit der Ehrungsbezeichnung.
- Abbrechen der Abfrage verändert keine Daten.
- Nach erfolgreichem DELETE (`204 No Content`) wird die Liste aktualisiert.
- Bei einem Fehler bleibt der Datensatz sichtbar und eine verständliche Fehlermeldung erscheint.

## 7. API-Anbindung und Datenhaltung

| Operation | Methode und Endpunkt | Erfolgsstatus |
|---|---|---|
| Ehrungen lesen | `GET /api/members/{mitgliedsnummer}/honors` | 200 |
| Ehrungsarten lesen | `GET /api/lookups/honors` | 200 |
| Ehrung anlegen | `POST /api/members/{mitgliedsnummer}/honors` | 201 |
| Ehrung ändern | `PUT /api/members/{mitgliedsnummer}/honors/{honorId}` | 200 |
| Ehrung löschen | `DELETE /api/members/{mitgliedsnummer}/honors/{honorId}` | 204 |

Die Ehrungszuordnung verwendet `honorId`, `mitgliedsnummer`, `honorTypeId`, `honorName` und `honorDate`. Schreibanfragen übertragen `honorTypeId` und `honorDate`. Datumswerte werden als `YYYY-MM-DD` beziehungsweise `null` übertragen, ohne Zeitzonen- oder Uhrzeitumrechnung.

Die Liste wird mit React Query je Mitglied geladen. Nach erfolgreicher Mutation wird der zugehörige Query-Cache gezielt invalidiert. Beim Wechsel des Mitglieds dürfen Daten und Dialogzustände des vorherigen Mitglieds nicht weiterverwendet werden.

## 8. Berechtigungen und Validierung

| Rolle | Lesen | Anlegen | Bearbeiten | Löschen |
|---|---|---|---|---|
| ADMIN | Ja | Ja | Ja | Ja |
| EDITOR | Ja | Ja | Ja | Ja |
| VIEWER | Ja | Nein | Nein | Nein |

Die Frontend-Sichtbarkeit richtet sich nach der vorhandenen Rollenprüfung. Das Backend erzwingt die Berechtigungen unabhängig von der Oberfläche.

Weitere verbindliche Fachregeln:

- Dieselbe Ehrungsart darf einem Mitglied höchstens einmal zugeordnet werden; unterschiedliche Ehrungsarten am gleichen Tag sind erlaubt.
- Das Ehrungsdatum ist optional; zukünftige Daten sind ausdrücklich erlaubt.
- **Keine technische Einschränkung nach Mitgliederstatus.** Auch nachträgliche und posthume Ehrungen müssen erfassbar bleiben. Bei Nichtmitgliedern und Sponsoren liegt die fachliche Beurteilung beim Bearbeiter.
- Fehlermeldungen aus dem Backend (einschließlich 400, 403, 404 und 409) sind sichtbar und verständlich darzustellen.

## 9. Wiederverwendung für BL-010 und BL-011

Einheitliche Grundmuster für Übersicht, Dialograhmen, Bestätigungsabfrage, Ladezustände und Fehlerrückmeldungen sind anzustreben. Fachliche Regeln werden **nicht** ungeprüft übertragen:

- **BL-010 Funktionen:** Dieselbe Funktion darf bei einem Mitglied in unterschiedlichen Zeiträumen mehrfach vorkommen.
- **BL-011 Verteiler:** Angezeigte Mitgliedsdaten wie E-Mail stammen aus dem Mitglied und sind im Zuordnungsdialog nicht direkt zu bearbeiten.

Keine allgemeine Komponentenarchitektur auf Vorrat, solange die konkrete Wiederverwendung nicht feststeht.

## 10. Qualitätssicherung und Abnahme

Vorgesehene Prüfungen im Frontend:

1. Ehrungen werden für das richtige Mitglied angezeigt, einschließlich Leerzustand und festgelegter Backend-Reihenfolge.
2. ADMIN/EDITOR können anlegen, ändern und nach Bestätigung löschen; VIEWER kann nur lesen.
3. Anlegen mit leerem Datum ist möglich; Speichern ohne Ehrungsart nicht.
4. Duplikate werden mit der Backend-Fehlermeldung abgewiesen; andere Ehrungsarten mit gleichem Datum bleiben möglich.
5. Zukünftige Termine werden bis zum Vortag markiert, am Termintag nicht mehr.
6. AutoSave speichert Änderungen und das Entfernen des Datums; Fehler, schnelle Folgeänderungen und Schließen während offener Änderungen führen nicht zu stillem Datenverlust.
7. Nach erfolgreichen Schreiboperationen wird die Liste aktualisiert.
8. Bestehende Mitgliederformulare und ihre AutoSave-Funktion bleiben funktionsfähig.

Unit-Tests mit dem vorhandenen Vitest-Setup sind für Datumsanzeige, Validierung und relevante Dialog-/Speicherlogik vorzusehen. Ergänzend erfolgt ein praktischer Test gegen das lokal gestartete Backend mit DEV-Datenbank. Eine vollständige Testfallliste wird vor oder während der Umsetzung konkretisiert.

## 11. Umsetzungsvorschlag

1. API-Funktionen und Lookup-Anbindung ergänzen; `apiDelete` hinzufügen.
2. Ehrungsliste und Reiter einbinden; Rollen- und Ladezustände berücksichtigen.
3. Neuanlage-Dialog mit explizitem Speichern umsetzen.
4. Bearbeitungsdialog mit abgesicherter AutoSave-Steuerung umsetzen.
5. Löschdialog ergänzen.
6. Tests durchführen, in DEV prüfen und das Ergebnis dokumentieren.

**Nicht Bestandteil dieser Konzeptfreigabe:** Commit, Merge, Deployment oder Änderungen am Backend.

## 12. Noch zu verifizieren

- Konkrete vorhandene Dialog- und Benachrichtigungskomponenten auf Wiederverwendbarkeit prüfen.
- Umsetzung des AutoSave-Schutzes im Detail einschließlich Wiederholungsversuch und Wechsel zwischen Reitern.
- Verhalten der Anzeige „Zukünftiger Termin“ bei offen bleibender Anwendung über Mitternacht festlegen und testen.
- Responsive Darstellung und barrierearme Bedienung anhand der vorhandenen Frontend-Muster prüfen.

Diese Punkte sind technische Konkretisierungen, keine Wiedereröffnung der Fachentscheidungen ER-001 bis ER-011.

## 13. Versionshistorie

| Version | Datum | Änderung |
|---|---|---|
| 0.1 | 17.11.2026 | Erstentwurf auf Grundlage von BL-009-ehrungen-v0.2.md, Backend-Ergebnis und Frontend-Bestandsaufnahme |
