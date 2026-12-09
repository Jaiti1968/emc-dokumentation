# EMC Mitgliederverwaltung – Changelog

Alle relevanten Änderungen an der EMC Mitgliederverwaltung werden in dieser Datei dokumentiert.

Ziel:

- nachvollziehbare technische und fachliche Änderungen
- Unterstützung für Deployment und Betrieb
- strukturierte Versionshistorie
- Support- und Diagnoseunterstützung

---

## Historischer Hinweis

Diese Changelog-Dokumentation wurde nachträglich eingeführt.

Frühere Entwicklungsphasen und Änderungen vor dem ersten dokumentierten Eintrag sind nicht vollständig historisch in dieser Datei erfasst.

Der erste Eintrag markiert den Beginn der strukturierten Änderungsdokumentation für:

- Betrieb
- Deployment
- technische Nachvollziehbarkeit
- Versionierung

---

## Versionsschema

Die Anwendung verwendet ein pragmatisches komponentenbezogenes Versionsschema:

```text
MAJOR.MINOR.PATCH-SNAPSHOT
```

Beispiele:

| Komponente | Beispiele                                   |
| ---------- | ------------------------------------------- |
| Frontend   | `1.0.0-SNAPSHOT`, `1.0.0`, `1.0.1-SNAPSHOT` |
| Backend    | `1.1.1-SNAPSHOT`, `1.1.1`, `1.1.2-SNAPSHOT` |

Bedeutung:

| Bestandteil   | Bedeutung                                         |
| ------------- | ------------------------------------------------- |
| MAJOR         | größere fachliche / architektonische Änderungen   |
| MINOR         | funktionale Erweiterungen                         |
| PATCH         | Fehlerbehebungen / kleinere technische Änderungen |
| SNAPSHOT      | Entwicklungsstand                                 |
| ohne SNAPSHOT | definierter stabiler Stand                        |

---

## Änderungsregeln

Ein neuer Changelog-Eintrag wird erstellt bei:

| Änderung                                         | Versionsänderung             |
| ------------------------------------------------ | ---------------------------- |
| Frontend Funktionalität                          | Frontend                     |
| Frontend technische Änderungen mit Nutzerwirkung | Frontend                     |
| Backend API Änderungen                           | Backend                      |
| Backend funktionale Änderungen                   | Backend                      |
| Datenbank Schemaänderungen                       | Backend                      |
| Security Änderungen                              | Backend                      |
| Deployment-relevante Änderungen                  | je nach betroffenem Bereich  |
| reine Dokumentationsänderungen                   | kein Software-Versionssprung |

Hinweis:

Kleine interne Refactorings ohne operative Relevanz müssen nicht einzeln dokumentiert werden.

---

## Struktur eines Changelog-Eintrags

Jeder Eintrag dokumentiert soweit relevant:

- Versionen
- fachliche Änderungen
- technische Änderungen
- Dokumentationsänderungen
- Deployment Hinweise
- Teststatus
- Datenbankänderungen

---

# Changelog Einträge

---

## Unreleased

Nächste geplante Änderungen werden hier gesammelt.

---

## [2026-12-09] BL-009 und BUG-004 – Produktivsetzung Release v1.3.0

### Versionen

| Komponente      | Bisherige Version | Neue Version |
| --------------- | ----------------- | ------------ |
| Frontend (PROD) | `1.2.3`           | `1.3.0`      |
| Backend (PROD)  | `1.2.1`           | `1.3.0`      |
| Frontend (DEV)  | `1.3.0-SNAPSHOT`  | Unverändert  |
| Backend (DEV)   | `1.3.0-SNAPSHOT`  | Unverändert  |

---

### Added

- BL-009: Verwaltung der Ehrungen eines Mitglieds in der produktiven Webanwendung bereitgestellt.
- Rollenbasierte Anzeige und Bearbeitung der Ehrungen entsprechend dem abgestimmten Berechtigungskonzept.

---

### Changed

- Backend und Frontend auf die stabile Release-Version `1.3.0` umgestellt.
- Die am 24.11.2026 in DEV bereitgestellten und abgenommenen Änderungen von BL-009 und BUG-004 in PROD übernommen.
- Datenbankschema der PROD-Tabelle `tblEhrungen` an die fachlichen Anforderungen von BL-009 angeglichen.

---

### Fixed

- BUG-004: Formularzustand und Formularvalidierung bei der Mitgliedsneuanlage korrigiert.
- Gemeinsame Payload-Funktionen für Mitgliedsneuanlage und Bearbeitung verwendet.
- Fachliche Datumswerte werden im ISO-Format (`YYYY-MM-DD`) oder als `null` an das Backend übertragen.

Die detaillierte Beschreibung der fachlichen und technischen Änderungen ist im Changelog-Eintrag vom 24.11.2026 enthalten.

---

### Technical

| Bereich                       | Änderung                                                           |
| ----------------------------- | ------------------------------------------------------------------ |
| Backend                       | Release `1.3.0`, Commit `b85a76a`                                  |
| Frontend                      | Release `1.3.0`, Commit `81142fe`                                  |
| Git Backend                   | Annotierter Release-Tag `v1.3.0`, veröffentlicht                   |
| Git Frontend                  | Annotierter Release-Tag `v1.3.0`, veröffentlicht                   |
| Backend-Image                 | `emc-mitglieder-backend:1.3.0`                                     |
| Frontend-Image                | `emc-mitglieder-frontend:1.3.0`                                    |
| Backend-Image-ID auf dem NAS  | `88beac0072d3`                                                     |
| Frontend-Image-ID auf dem NAS | `55a19fb23c44`                                                     |
| Infrastruktur                 | Docker-Compose-Konfigurationen unverändert                         |
| Datenbank                     | Pflichtfeld und Unique Constraint für Ehrungszuordnungen umgesetzt |

---

### Deployment Notes

| Prüfung / Maßnahme                                | Ergebnis                               |
| ------------------------------------------------- | -------------------------------------- |
| MariaDB-Backup vor PROD-Deployment                | Erfolgreich am 09.12.2026 um 14:00 Uhr |
| Integritätsprüfung des komprimierten PROD-Backups | Erfolgreich                            |
| SHA-256-Prüfung Backend-JAR                       | Lokale Datei und NAS-Datei identisch   |
| SHA-256-Prüfung Frontend-TAR                      | Lokale Datei und NAS-Datei identisch   |
| Backend-Docker-Build auf dem NAS                  | Erfolgreich                            |
| Frontend-Image-Import auf dem NAS                 | Erfolgreich                            |
| Backend-PROD-Redeployment über Portainer          | Erfolgreich                            |
| Frontend-PROD-Redeployment über Portainer         | Erfolgreich                            |
| Laufende Container und Image-Zuordnungen          | Geprüft                                |
| Backend-Datenbankverbindung                       | Erfolgreich                            |
| Anmeldung                                         | Erfolgreich                            |
| Versionsanzeige                                   | Backend und Frontend `1.3.0`           |
| Mitgliederübersicht und Mitgliederdetails         | Erfolgreich                            |
| Ehrungsverwaltung                                 | Erfolgreich                            |
| Bestehende Mitgliederfunktionen                   | Erfolgreich                            |
| Reporting                                         | Erfolgreich                            |
| Uptime Kuma                                       | PROD-Monitore grün                     |
| Rollback-Sicherungen                              | Vorhanden                              |

Zusätzliche Hinweise:

- Backend vor Frontend produktiv gesetzt.
- Beide Komponenten verwenden weiterhin den festen Docker-Image-Tag `prod` und zusätzlich den versionsbezogenen Tag `1.3.0`.
- DEV-Container und DEV-Versionen bleiben unverändert.
- Keine Anpassung der Docker-Compose-Konfigurationen erforderlich.
- Beide Release-Commits und Release-Tags wurden nach erfolgreicher PROD-Funktionsprüfung veröffentlicht.
- Beide Software-Repositories sind mit `origin/master` synchron.

#### Backup und Rollback

| Sicherung                 | Ablage / Bezeichnung                                                                     |
| ------------------------- | ---------------------------------------------------------------------------------------- |
| PROD-Datenbank-Backup     | `/backup/202612091400.emc_mitglieder_prod.sql.gz` im Backup-Container                    |
| Bisheriges Backend-JAR    | `/volume1/docker/build/archive/backend/mitglieder-backend-1.2.1-prod-20261209.jar`       |
| Bisheriges Frontend-Image | `/volume1/docker/build/mitglieder-frontend-prod/image/emc-mitglieder-frontend-1.2.3.tar` |
| Backend-Rollback-Tag      | `emc-mitglieder-backend:rollback-prod-1.2.1`                                             |
| Frontend-Rollback-Tag     | `emc-mitglieder-frontend:rollback-prod-1.2.3`                                            |

Die praktische Wiederherstellung aus den Sicherungen wurde nicht durchgeführt.

---

### Tests

| Bereich                                      | Ergebnis                                             |
| -------------------------------------------- | ---------------------------------------------------- |
| Backend-Tests                                | 170 von 170 erfolgreich                              |
| BL-009 Backend-Integrationstests             | 41 von 41 erfolgreich, in Gesamttestsuite enthalten  |
| Frontend Vitest                              | 118 von 118 erfolgreich                              |
| BUG-004 Regressionstests                     | Erfolgreich, in den Gesamttestsuiten enthalten       |
| DEV-Abnahme BL-009                           | Erfolgreich                                          |
| DEV-Abnahme BUG-004                          | Erfolgreich                                          |
| Backend- und Frontend-Release-Builds         | Erfolgreich                                          |
| PROD-Funktionsprüfung                        | 11 von 11 Prüfpunkten erfolgreich                    |
| PROD-Monitoring                              | Erfolgreich                                          |
| Gezielte PROD-Prüfung der Mitgliedsneuanlage | Bei nächster regulärer Mitgliedsaufnahme nachzuholen |
| ESLint                                       | Bekannter Konfigurationsfehler, siehe BUG-005        |

BUG-004 wird auf Grundlage der erfolgreichen DEV-Abnahme, der automatisierten Regressionstests und der erfolgreichen PROD-Bereitstellung abgeschlossen.

Auf die Anlage eines künstlichen Testmitglieds in PROD wird bewusst verzichtet. Die gezielte Prüfung der Mitgliedsneuanlage erfolgt bei der nächsten regulären Aufnahme eines Mitglieds.

---

### Datenbank

| Thema                      | Status                                       |
| -------------------------- | -------------------------------------------- |
| Schemaänderung             | Ja – `tblEhrungen`                           |
| Datenmigration             | Keine gesonderte Datenmigration dokumentiert |
| Manuelles SQL              | Ja – Schemaangleichung                       |
| Kontrolle des PROD-Schemas | Erfolgreich am 09.12.2026                    |

Die Kontrolle mittels `SHOW CREATE TABLE tblEhrungen` in der Datenbank `emc_mitglieder_prod` bestätigt:

- `IDEhrungen` ist als `NOT NULL` definiert.
- Der Unique Constraint `uq_mitglied_ehrung` über `Mitgliedsnummer` und `IDEhrungen` ist vorhanden.
- `EhrungenTermin` bleibt ein optionales Datumsfeld.
- Die Fremdschlüsselbeziehungen sind vorhanden.

Die für BL-009 geforderte Schemaangleichung ist damit nachweislich umgesetzt.

BUG-004 erfordert keine Datenbankschemaänderung.

---

### Documentation

- BL-009-Ergebnisdokument auf Version v0.5 aktualisiert:
  - `05-Anforderungen/BL-009/BL-009-ehrungen-Ergebnisdokument-v0.5.md`
- BUG-004-Ergebnisdokument auf Version v0.4 aktualisiert:
  - `05-Anforderungen/BUG-004/BUG-004-inkonsistente-formularvalidierung-und-zustandsuebertragung-v0.4.md`
- Zentralen Backlog `02-Projekt/02.30-backlog.md` aktualisiert.
- BL-009 und BUG-004 mit Abschlussdatum 09.12.2026 als abgeschlossen eingestuft.
- Nachgelagerte PROD-Prüfung von BUG-004 bei der nächsten regulären Mitgliedsaufnahme dokumentiert.
- BL-009-Ergebnisdokument v0.4 durch die konsolidierte Version v0.5 ersetzt.
- SQL-Skripte zu BL-009 im Unterverzeichnis `Scripte/` zusammengeführt.
- Ergebnisdokument zur PROD-Datenbankmigration von BL-009 ergänzt.

---

### Offene Folgepunkte

- Beobachtung der PROD-Umgebung im laufenden Betrieb.
- Gezielte Prüfung der Mitgliedsneuanlage bei der nächsten regulären Mitgliedsaufnahme.
- BUG-005 – ESLint-Konfigurationsfehler separat bearbeiten.
- Praktische Wiederherstellungsprüfung der Sicherungen weiterhin offen.
- BL-010 (Funktionen) bleibt eine eigenständige Anforderung.
- BUG-002 bleibt zurückgestellt.

---

## [2026-11-24] BL-009 und BUG-004 – Ehrungen, Formularvalidierung und DEV-Deployment v1.3.0-SNAPSHOT

### Versionen

| Komponente      | Bisherige Version | Neue Version     |
| --------------- | ----------------- | ---------------- |
| Frontend (DEV)  | `1.2.3-SNAPSHOT`  | `1.3.0-SNAPSHOT` |
| Backend (DEV)   | `1.2.1-SNAPSHOT`  | `1.3.0-SNAPSHOT` |
| Frontend (PROD) | `1.2.3`           | Unverändert      |
| Backend (PROD)  | `1.2.1`           | Unverändert      |

---

### Added

- BL-009: Verwaltung der Ehrungen eines Mitglieds in der webbasierten Mitgliederverwaltung.
- Anzeige der zugeordneten Ehrungen einschließlich des optionalen Verleihungsdatums.
- Anlegen, Bearbeiten und Löschen von Ehrungen.
- Bereitstellung der Ehrungsarten aus der zugehörigen Fachtabelle.
- Fachliche Validierung zur Verhinderung mehrfacher Zuordnungen derselben Ehrungsart zu einem Mitglied.
- Hinweis bei zukünftigen Verleihungsdaten.
- Rollenbasierte Berechtigungssteuerung: ADMIN und EDITOR mit Schreibberechtigung, VIEWER mit Leseberechtigung.
- Automatisierte Backend-Integrations- und Frontend-Komponententests.

---

### Changed

- Mitgliederdetailansicht um den Bereich „Ehrungen“ erweitert.
- Ehrungsübersicht mit den Spalten „Ehrung“ und „Verliehen am“ entsprechend dem abgestimmten Bedienkonzept gestaltet.
- Spaltenüberschriften werden nur bei vorhandenen Ehrungen angezeigt.
- Fehlende Verleihungsdaten werden durch einen Gedankenstrich dargestellt.
- Sortierung nach Verleihungsdatum absteigend, ohne Datum am Ende; bei identischem Datum nach ID der Ehrungsart aufsteigend.
- Explizites Speichern beim Anlegen, AutoSave beim Bearbeiten und Bestätigungsdialog beim Löschen.
- Backend und Frontend auf `1.3.0-SNAPSHOT` umgestellt.

---

### Fixed

- BUG-004: Formularzustand bei der Mitgliedsneuanlage registerkartenübergreifend erhalten, auch bei vollständig geleerten Feldern.
- Speicherfreigabe an die Validierung von Stammdaten, Kontakt und Mitgliedschaft gekoppelt; Tooltip mit Registerkarte, Feld und Fehlermeldung.
- Unvollständige und kalendarisch ungültige Datumsangaben werden unterschiedlich behandelt; optionale leere Datumsfelder bleiben zulässig.
- Vor der Mitgliedsanlage sind Ehrungen, Datenschutz und Chorkleidung deaktiviert; die vorhandenen Vorbelegungen bleiben änderbar.
- Beschriftungen „Mitglied anlegen“ und „Ehrung anlegen“ sowie Anordnung von Abbrechen und Speichern vereinheitlicht.
- Bei der ersten DEV-Abnahme scheiterte P11 (Mitglied anlegen): Das Frontend übermittelte das Geburtsdatum im deutschen Anzeigeformat statt im ISO-Format. Jackson konnte den Wert nicht als `LocalDate` deserialisieren. Die ergänzende Korrektur verwendet die gemeinsamen Payload-Funktionen auch bei der Neuanlage.
- Optionale Datumswerte werden als ISO-Datum (`YYYY-MM-DD`) oder `null` übertragen; leere Geburtsdaten werden auch beim AutoSave als `null` gesendet. Die Formularwerte bleiben im deutschen Anzeigeformat bzw. leer.
- P11 nach erneutem DEV-Deployment erfolgreich wiederholt; AutoSave und Bedienkonzept ebenfalls erfolgreich geprüft.

---

### Technical

| Bereich        | Änderung                                                                                                                                                      |
| -------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Backend        | REST-API für mitgliedsbezogene Ehrungen unter `/api/members/{memberId}/honors`                                                                                |
| Backend        | Lookup-Endpunkt `/api/lookups/honors`                                                                                                                         |
| Backend        | Fachliche Validierung und rollenbasierte Zugriffskontrolle                                                                                                    |
| Backend        | Optionales Verleihungsdatum als `LocalDate`                                                                                                                   |
| Backend        | 41 BL-009-Integrationstests                                                                                                                                   |
| Frontend       | Komponente `MemberHonorsSection`                                                                                                                              |
| Frontend       | AutoSave mit 500 ms Verzögerung                                                                                                                               |
| Frontend       | Responsives Spaltenlayout und Hinweis auf zukünftige Verleihungsdaten                                                                                         |
| Datenbank      | Bestehende Tabellen `tblEhrungen` und `tblEhrungen_FT` weiterverwendet                                                                                        |
| Kompatibilität | Gegenseitige Nutzung der Ehrungsdaten durch Access und Webanwendung geprüft                                                                                   |
| Git Backend    | Laufzeitstand `a1d8d24`; ergänzende Tests und Dokumentation `ab01adc`, Merge `f71bcd6` (master, gepusht)                                                      |
| Git Frontend   | Erstes Deployment `3ed51c3`; BUG-004-Korrektur `d0b6d24`, Merge `80939e4` (master, gepusht)                                                                   |
| Frontend       | `validateMemberCreation.js` bündelt die vorhandenen Validatoren für die Speicherfreigabe                                                                      |
| Frontend       | `CreateMemberPage.jsx` nutzt `createStammdatenPayload`, `createKontaktPayload` und `createMitgliedschaftPayload`; lokale Normalisierungen entfernt            |
| Backend        | Acht zusätzliche Controller-Regressionstests für POST und PUT: ISO-Datum, null, Leerstring und fehlendes Geburtsdatum; kein produktiver Backend-Code geändert |
| Deployment     | Feste DEV-Image-Tags und versionsbezogene Image-Tags                                                                                                          |
| Infrastruktur  | Docker-Compose-Konfigurationen unverändert                                                                                                                    |

---

### Documentation

| Dokument / Bereich                           | Änderung                                                                                         |
| -------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| BL-009                                       | Fachliche Anforderungen, Bedienkonzept, technische Umsetzung und Testergebnisse dokumentiert     |
| BL-009 / BL-010                              | Gemeinsame Datenbank-Bestandsaufnahme durchgeführt                                               |
| BL-009                                       | Erforderliche Schemaangleichung der PROD-Datenbank dokumentiert                                  |
| BL-009                                       | Ergebnisdokument v0.4 einschließlich DEV-Deployment und ergänzender BUG-004-Korrektur übernommen |
| Frontend `README.md`                         | Ehrungsverwaltung und Entwicklungsstand dokumentiert                                             |
| Frontend `README_DEVELOPER.md`               | Technische Umsetzung und Testumfang aktualisiert                                                 |
| BUG-004                                      | Ergebnisdokument v0.3 einschließlich ergänzender Fehlerkorrektur und DEV-Abnahme übernommen      |
| Frontend `README.md` / `README_DEVELOPER.md` | BUG-004, gemeinsame Payload-Funktionen und Teststand aktualisiert                                |
| Backend `README.md` / Validierungskatalog    | Datumsübertragung und Regressionstests dokumentiert                                              |
| `CHANGELOG.md`                               | Gemeinsames DEV-Deployment und ergänzende Fehlerkorrektur vom 24.11.2026 dokumentiert            |
| BUG-005                                      | Fehlerbeschreibung v0.1 erstellt und in das Projektbacklog aufgenommen                           |

---

### Deployment Notes

| Prüfung / Maßnahme                       | Ergebnis                                                                    |
| ---------------------------------------- | --------------------------------------------------------------------------- |
| Backend DEV `1.3.0-SNAPSHOT`             | Erfolgreich bereitgestellt                                                  |
| Frontend DEV `1.3.0-SNAPSHOT`            | Erfolgreich bereitgestellt                                                  |
| Backend-Build                            | 24.11.2026, 12:00:52                                                        |
| Frontend-Build (erstes Deployment)       | 24.11.2026, 14:52:00                                                        |
| Backend-Image-ID auf dem NAS             | `4c259efd335c`                                                              |
| Frontend-Image-ID auf dem NAS            | Erstes Deployment `29056a0b4f45`; korrigierter Stand `9e95ada21aa4`         |
| Frontend-Redeployment                    | 24.11.2026 abends; Container `ca1c62bc1eb7`, Image `9e95ada21aa4` bestätigt |
| Frontend-Build nach Korrektur            | 24.11.2026 abends; Vite-Build erfolgreich, TAR-Export 20:30:10              |
| Technischer Smoke-Test nach Redeployment | 10/10 erfolgreich                                                           |
| BUG-004 DEV-Abnahme                      | 118/118 Prüfpunkte erfolgreich, einschließlich Wiederholungsprüfung P11     |
| Frontend-Image-Architektur               | `linux/arm64`                                                               |
| Nginx-Version                            | `1.31.10`                                                                   |
| Docker-Compose-Konfigurationen           | Geprüft und unverändert                                                     |
| Portainer-Redeployment                   | Erfolgreich                                                                 |
| Systeminformationen                      | Beide Versionen und Umgebung DEV korrekt                                    |
| Anmeldung und Mitgliederfunktionen       | Erfolgreich                                                                 |
| BL-009-Funktionstest                     | Alle neun Prüfpunkte erfolgreich                                            |
| Container-Protokolle                     | Keine relevanten Betriebsfehler festgestellt                                |
| Backend-Healthchecks                     | Erfolgreich                                                                 |
| Uptime Kuma                              | Alle Monitore in Ordnung                                                    |
| Rollback-Sicherungen                     | Vorhanden                                                                   |

Zusätzliche Hinweise:

- Backend vor Frontend in DEV bereitgestellt.
- Beide Komponenten verwenden weiterhin den festen Docker-Image-Tag `dev` und zusätzlich den versionsbezogenen Tag `1.3.0-SNAPSHOT`.
- Die bisherigen versionsbezogenen DEV-Images bleiben erhalten.
- Bisheriges Backend-JAR im zentralen NAS-Archiv gesichert: `/volume1/docker/build/archive/backend/mitglieder-backend-1.2.1-SNAPSHOT-dev-2026-11-24_12-05.jar`.
- Bisheriges Frontend-DEV-Image im zentralen NAS-Archiv gesichert: `/volume1/docker/build/archive/frontend/emc-mitglieder-frontend-1.2.3-SNAPSHOT-dev-2026-11-24.tar`.
- Die Wiederherstellung aus den archivierten Dateien wurde nicht praktisch getestet.
- Unterschiedliche Größenangaben der Frontend-Docker-Images wurden nicht abschließend erklärt. Anwendungsdateien und Architektur wurden kontrolliert; bei den Funktionsprüfungen wurden keine Auswirkungen festgestellt.
- Ergänzende BUG-004-Korrektur nur im DEV-Frontend erneut bereitgestellt; Backend-Laufzeitstand unverändert. Compose-Dateien unverändert, kein Re-pull.
- Bisheriges DEV-Frontend-Image zusätzlich unter `1.3.0-SNAPSHOT-2026-11-24_15-05` gesichert; zentrales Archiv: `/volume1/docker/build/archive/frontend/emc-mitglieder-frontend-1.3.0-SNAPSHOT-dev-2026-11-24_15-05.tar`.
- SHA-256 des zentralen Archivs: `11f98221d338fd8480253c766f7e15eab84cc7782d99026033f28b4917fbdebd`.
- Neues Übertragungsarchiv lokal und NAS mit identischer SHA-256-Prüfsumme `50b2dda597f8f89b46f9ad8121d01735eaab63422f6773a5a2e096b4fdee5a10`; bisheriges Übertragungsarchiv mit Zeitstempel erhalten.
- Abweichende lokale und NAS-Image-IDs nicht abschließend erklärt; Tag-Zuordnung und laufendes NAS-Image geprüft.
- Kein PROD-Deployment durchgeführt.
- DEV wird zunächst im laufenden Betrieb beobachtet.

---

### Tests

| Bereich                                   | Ergebnis                                                                                                                                                                                       |
| ----------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Backend `mvn clean verify`                | Erstes Deployment: 162/162; nach Ergänzung 170/170 in 29 Testklassen ohne Fehler, Fehlschläge oder übersprungene Tests; abschließendes `BUILD SUCCESS` des letzten Gesamtlaufs nicht vorgelegt |
| BL-009 Backend-Integrationstests          | 41 von 41 erfolgreich, in Gesamttestsuite enthalten                                                                                                                                            |
| Frontend Vitest                           | Erstes Deployment: 112/112 in 14 Dateien; korrigierter master: 118/118 in 15 Dateien                                                                                                           |
| BUG-004 Regressionstests                  | Sechs zusätzliche Frontend-Komponententests und acht Backend-Controller-Tests (in den Gesamtsummen enthalten)                                                                                  |
| Lokale Funktionsprüfung gegen DEV-Backend | L01–L05 erfolgreich; L06 durch diese Fälle abgedeckt; L07 direkte SQL-Prüfung erfolgreich                                                                                                      |
| BUG-004 fachliche DEV-Abnahme             | 118/118; P01–P10 vor der ergänzenden Korrektur, P11–P13 nach Redeployment                                                                                                                      |
| ESLint                                    | `npm run lint` bricht vor der Quellcodeprüfung wegen inkompatibler Konfiguration ab; separat offen                                                                                             |
| Frontend `npm run build`                  | Erfolgreich                                                                                                                                                                                    |
| Docker-Build Backend                      | Erfolgreich                                                                                                                                                                                    |
| Docker-Build Frontend ARM64               | Erfolgreich                                                                                                                                                                                    |
| Access-Kompatibilität                     | In beide Richtungen erfolgreich geprüft                                                                                                                                                        |
| DEV-Anmeldung und Mitgliederfunktionen    | Erfolgreich                                                                                                                                                                                    |
| DEV-Funktionstest BL-009                  | 9 von 9 Prüfpunkten erfolgreich                                                                                                                                                                |
| DEV-Versionsprüfung                       | Erfolgreich                                                                                                                                                                                    |
| DEV-Monitoring                            | Erfolgreich                                                                                                                                                                                    |

---

### Datenbank

| Thema                              | Status     |
| ---------------------------------- | ---------- |
| Schemaänderung beim DEV-Deployment | Nein       |
| Datenmigration beim DEV-Deployment | Nein       |
| Manuelles SQL beim DEV-Deployment  | Nein       |
| Schemaangleichung PROD             | Ausstehend |

Hinweise:

- Die Datenbankschemata von DEV und TEST entsprechen bereits den fachlichen Anforderungen von BL-009.
- In DEV und TEST ist `tblEhrungen.IDEhrungen` als `NOT NULL` definiert.
- Der Unique Constraint `uq_mitglied_ehrung` verhindert mehrfache Zuordnungen derselben Ehrungsart zu einem Mitglied.
- Das PROD-Datenbankschema weicht in diesen Punkten noch ab.
- Die erforderliche Schemaangleichung wurde gesondert dokumentiert und muss vor dem späteren PROD-Deployment durchgeführt werden.
- Die Bestandsaufnahme der PROD-Daten ergab keine fehlenden Ehrungsart-Zuordnungen und keine mehrfachen Zuordnungen derselben Ehrungsart zu einem Mitglied.
- Die vorgesehenen SQL-Anweisungen zur Schemaangleichung und zum Rollback wurden noch nicht praktisch getestet.
- Die PROD-Datenbank blieb beim heutigen Deployment unverändert.
- BUG-004 erforderte keine Schemaänderung oder Migration. Direkte lesende SQL-Prüfung in DEV bestätigte SQL `NULL` für leere optionale Datumswerte; Testmitglieder verbleiben in DEV.

---

### Offene Folgepunkte

- Beobachtung der DEV-Umgebung im laufenden Betrieb.
- BUG-005 – ESLint-Konfigurationsfehler separat bearbeiten: `reactHooks.configs.flat.recommended` ist mit installiertem `eslint-plugin-react-hooks` 5.2.0 nicht verfügbar. Die Paketumstellung vom 15.05.2026 ist ein nachvollziehbarer Anhaltspunkt für den Ursprung; der genaue Beginn der Nichtausführbarkeit ist nicht nachgewiesen.
- Entwicklungsregel: Wird dieselbe fachliche Datenstruktur über unterschiedliche Bedien- oder Speicherwege an das Backend übertragen, ist eine gemeinsame Payload-Funktion zu verwenden. Die Aufbereitung technischer Datenformate erfolgt getrennt vom Formularzustand und der Formularvalidierung.
- Praktische Wiederherstellungsprüfung der Image-Archive weiterhin offen.
- Kontrollierte Schemaangleichung der PROD-Datenbank vor der Produktivsetzung.
- Entscheidung über Zeitpunkt und Umfang des späteren PROD-Releases.
- BL-010 (Funktionen) bleibt eine eigenständige Anforderung.
- BUG-002 bleibt zurückgestellt und ist nicht Bestandteil dieses Deployments.
- BL-009 und BUG-004 verbleiben bis zur abschließenden PROD-Bereitstellung im Backlog-Status „In Arbeit“.

---

## [2026-11-12] Frontend – Sicherheitsupdate der Vitest-Testabhängigkeiten

### Versionen

| Komponente          | Version               |
| ------------------- | --------------------- |
| Frontend (PROD)     | `1.2.3` (unverändert) |
| Backend (PROD)      | `1.2.1` (unverändert) |
| Testwerkzeug Vitest | `3.2.7` → `4.1.12`    |

---

### Changed

- Vitest als Entwicklungsabhängigkeit von Version `3.2.7` auf `4.1.12` aktualisiert.
- Transitive Abhängigkeiten einschließlich der zuvor betroffenen Pakete `@vitest/mocker` und `tinypool` über die Paketauflösung aktualisiert.
- Ausschließlich `package.json` und `package-lock.json` im Frontend-Repository geändert.

---

### Fixed

- Drei zuvor von `npm audit` gemeldete Sicherheitsprobleme im Testwerkzeug-Umfeld behoben (eine moderate und zwei kritische Meldungen).
- Abschließende Prüfung mit `npm audit`: **0 gemeldete Schwachstellen**.

---

### Technical

| Bereich                    | Ergebnis                                                       |
| -------------------------- | -------------------------------------------------------------- |
| Git-Branch                 | `fix/frontend-vitest-security`                                 |
| Änderungs-Commit           | `8f2add6`                                                      |
| Merge-Commit nach `master` | `d24483b`                                                      |
| Frontend-Tests             | 7 Testdateien, 65 von 65 Tests erfolgreich mit Vitest `4.1.12` |
| Frontend-Produktionsbuild  | `npm run build` erfolgreich mit Vite `6.4.6`                   |
| Sicherheitsprüfung         | `npm audit`: 0 Schwachstellen                                  |

---

### Deployment Notes

- **Kein neues DEV- oder PROD-Deployment** für dieses Update durchgeführt; betroffen ist ausschließlich das Entwicklungs- und Testwerkzeug.
- Die produktive Frontend-Version bleibt `1.2.3`, das produktive Backend bleibt `1.2.1`.
- Der bestehende Frontend-Release-Tag `v1.2.3` verweist weiterhin auf Release-Commit `e1991a3`; die Testwerkzeug-Aktualisierung wurde anschließend in `master` übernommen.
- Keine Änderungen an der Datenbank.

---

## [2026-11-12] BUG-003 – Frontend-Release v1.2.3 in PROD

### Versionen

| Komponente | Version               |
| ---------- | --------------------- |
| Frontend   | `1.2.3`               |
| Backend    | `1.2.1` (unverändert) |

---

### Changed

- Nginx-Konfigurationen für LOCAL, DEV und PROD angepasst: Die HTML-Einstiegsdatei `index.html` wird mit `Cache-Control: no-cache` ausgeliefert.
- Frontend-Abhängigkeiten aktualisiert; `npm audit --omit=dev` meldet keine bekannten Schwachstellen in Produktionsabhängigkeiten.
- Frontend von `1.2.3-SNAPSHOT` auf Release `1.2.3` umgestellt. Version `1.2.2` wurde nicht als eigenständiges PROD-Release bereitgestellt.

---

### Fixed

- BUG-003: Fehlende explizite Cache-Steuerung der HTML-Einstiegsdatei behoben, um die Verwendung veralteter Frontend-Einstiegsdateien nach Deployments zu vermeiden.
- Abgrenzung: Ob dies die alleinige Ursache aller zuvor beobachteten weißen Browserseiten war, ist nicht abschließend nachgewiesen. BUG-003 wurde nach erfolgreichen DEV- und PROD-Prüfungen am 12.11.2026 abgeschlossen.

---

### Technical

| Bereich          | Änderung                                                                  |
| ---------------- | ------------------------------------------------------------------------- |
| Frontend / Nginx | `Cache-Control: no-cache` für `/index.html`; SPA-Routenbehandlung geprüft |
| Frontend         | Abhängigkeiten aktualisiert; 65 Vitest-Tests erfolgreich                  |
| Deployment       | ARM64-Image `emc-mitglieder-frontend:1.2.3`, fester PROD-Tag `:prod`      |
| Git              | Release-Commit `e1991a3`, annotierter Tag `v1.2.3`                        |
| Backend          | Keine Änderung; PROD bleibt auf `1.2.1`                                   |

---

### Documentation

| Dokument / Bereich                                                            | Änderung                                    |
| ----------------------------------------------------------------------------- | ------------------------------------------- |
| `05-Anforderungen/BUG-003/BUG-003-frontend-browser-cache.md`                  | Fehlerkorrektur abgeschlossen am 12.11.2026 |
| `05-Anforderungen/BUG-003/frontend-1.2.3-SNAPSHOT-dev-deployment-ergebnis.md` | DEV-Deployment vom 09.11.2026 dokumentiert  |
| `05-Anforderungen/BUG-003/BUG-003-prod-deployment-ergebnis.md`                | PROD-Deployment vom 12.11.2026 dokumentiert |
| `02-Projekt/02.30-backlog.md`                                                 | BUG-003 nach „Abgeschlossen“ verschoben     |

---

### Deployment Notes

| Prüfung / Maßnahme                         | Ergebnis                                                |
| ------------------------------------------ | ------------------------------------------------------- |
| Frontend PROD `1.2.3`                      | Erfolgreich bereitgestellt am 12.11.2026                |
| Frontend-Build                             | 12.11.2026, 14:24:03                                    |
| Container `emc-mitglieder-frontend-prod`   | Running; neues Image bestätigt                          |
| Anmeldung / Backend-Verbindung             | Erfolgreich                                             |
| Mitgliederverzeichnis und Geburtstagsliste | Erfolgreich geprüft                                     |
| HTTP-Header für `/index.html`              | `200 OK`, `Cache-Control: no-cache`                     |
| Rollback-Sicherung                         | `emc-mitglieder-frontend:rollback-prod-1.2.1` vorhanden |

Zusätzliche Hinweise:

- PROD-Container am 12.11.2026 über Portainer neu erstellt; Image-ID `93a1d860a51b` bestätigt.
- DEV war zuvor mehrere Tage ohne erneut gemeldete weiße Browserseite beobachtet worden.
- Das Backend und die Datenbank wurden bei diesem Deployment nicht verändert.
- Drei gemeldete Schwachstellen in Entwicklungs- und Testabhängigkeiten (Vitest-Umfeld) bleiben zur separaten Bearbeitung offen.

---

### Tests

| Bereich                               | Ergebnis              |
| ------------------------------------- | --------------------- |
| Frontend-Unit-Tests                   | 65 von 65 erfolgreich |
| Frontend-Build                        | Erfolgreich           |
| `npm audit --omit=dev`                | 0 Schwachstellen      |
| Docker-Build ARM64 / `nginx -t`       | Erfolgreich           |
| PROD-Funktions- und Versionsprüfungen | Erfolgreich           |
| PROD-Cache-Control-Prüfung            | Erfolgreich           |

---

### Datenbank

| Thema          | Status |
| -------------- | ------ |
| Schemaänderung | Nein   |
| Datenmigration | Nein   |
| manuelles SQL  | Nein   |

---

## [2026-11-04] BL-019 und BL-027 – Produktivsetzung Release v1.2.1

### Versionen

| Komponente | Version |
| ---------- | ------- |
| Frontend   | `1.2.1` |
| Backend    | `1.2.1` |

---

### Added

- BL-019: Anzeige der tatsächlichen Backend-Laufzeitumgebung `LOCAL`, `DEV` oder `PROD` in der Frontend-Kopfzeile.
- BL-019: Info-Dialog für alle angemeldeten Benutzer mit Frontend- und Backend-Version, Build-Zeitpunkten, aktiven Spring-Profilen sowie Benutzername und Rolle.
- BL-019: Funktion „Informationen kopieren“ zur Übernahme der Diagnoseangaben in die Zwischenablage.

---

### Changed

- BL-019: Kopfzeile überarbeitet; statische Angaben `localhost` und `Proxy → localhost:8080` sowie die dauerhafte Versionsanzeige entfernt.
- BL-019: Laufzeitumgebung wird aus `/api/system/info` ermittelt; bei fehlenden oder ungültigen Angaben wird keine unbelegte Umgebung angezeigt.
- BL-027: Fachliche Datumsverarbeitung im Backend auf `LocalDate` vereinheitlicht; betroffene Frontend-Verarbeitung angepasst beziehungsweise geprüft.
- BL-027: 14 fachliche Datumsfelder in sieben MariaDB-Tabellen von `DATETIME` auf `DATE` umgestellt. Technische Datums-/Zeitfelder außerhalb des festgelegten Umfangs bleiben unverändert.

---

### Technical

| Bereich    | Änderung                                                                                                                                                 |
| ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Frontend   | Gemeinsamer Abruf der Backend-Systeminformationen für Kopfzeile und Info-Dialog; Aktualisierung beim Öffnen des Dialogs                                  |
| Frontend   | Frontend-Build-Zeitpunkt über Vite bereitgestellt; vorhandener Anmeldekontext für Benutzername und Rolle genutzt                                         |
| Backend    | BL-027: Fachliche Datumsfelder auf `LocalDate` harmonisiert; BL-019 nutzt den vorhandenen Endpunkt `/api/system/info` ohne zusätzlichen Backend-Endpunkt |
| Datenbank  | BL-027: Kontrollierte Schemaumstellung der 14 festgelegten Felder in TEST, DEV und PROD                                                                  |
| Deployment | Backend und Frontend als Release `1.2.1` in PROD bereitgestellt                                                                                          |

---

### Documentation

| Dokument / Bereich | Änderung                                                                                      |
| ------------------ | --------------------------------------------------------------------------------------------- |
| BL-019             | Anforderungsdokument v0.4 und Ergebnisdokument v0.2 abgeschlossen                             |
| BL-027             | Anforderungs- und Migrationsdokumentation sowie Ergebnisdokument v0.3 abgeschlossen           |
| `02.30-backlog.md` | BL-019 und BL-027 auf „Abgeschlossen am 04.11.2026“ gesetzt                                   |
| BL-026             | Erneute Prüfung der Kopierfunktion nach der HTTPS-Einführung als Abnahmekriterium aufgenommen |

---

### Deployment Notes

| Prüfung / Maßnahme                          | Ergebnis                   |
| ------------------------------------------- | -------------------------- |
| Backend und Frontend PROD `1.2.1`           | Erfolgreich bereitgestellt |
| MariaDB-PROD-Sicherung vor BL-027-Migration | Erstellt                   |
| BL-027-Schemaumstellung in PROD             | Erfolgreich geprüft        |
| Access-Kompatibilität nach Datumsumstellung | Geprüft                    |
| Backend-Healthchecks / Uptime Kuma          | Erfolgreich / grün         |

Zusätzliche Hinweise:

- Die PROD-Datenbanksicherung vor der Migration liegt unter `/volume1/docker/backups/mariadb/emc_mitglieder_prod_pre_BL-027_20261104.sql`.
- Die temporäre MariaDB-Migrationsdatenbank und die zugehörige ODBC-Testverbindung wurden nach Abschluss entfernt.
- Die Funktion „Informationen kopieren“ aus BL-019 ist im bisherigen HTTP-Betrieb browserabhängig eingeschränkt. Die Funktionsprüfung unter HTTPS ist Bestandteil von BL-026; sie gilt noch nicht als erfolgreich abgenommen.
- BUG-002 (fachliche Validierung zukünftiger Datumswerte) bleibt eine eigenständige offene Fehlerkorrektur.
- BUG-003 (Browser-Cache) ist nicht Bestandteil von Release `1.2.1`; die Korrektur wird gesondert in DEV mit `1.2.2-SNAPSHOT` beobachtet.

---

### Tests

| Bereich                               | Ergebnis                             |
| ------------------------------------- | ------------------------------------ |
| Backend-Tests                         | 99 erfolgreich                       |
| Frontend-Tests                        | 65 erfolgreich                       |
| Frontend-Build                        | Erfolgreich                          |
| PROD-Funktions- und Versionsprüfungen | Erfolgreich im dokumentierten Umfang |
| BL-019-Kopierfunktion unter HTTPS     | Ausstehend (BL-026)                  |

---

### Datenbank

| Thema          | Status                                                                  |
| -------------- | ----------------------------------------------------------------------- |
| Schemaänderung | Ja – 14 fachliche Datumsfelder in sieben Tabellen (`DATETIME` → `DATE`) |
| Datenmigration | Ja – Typumstellung der vorhandenen Datumswerte                          |
| Manuelles SQL  | Ja – kontrollierte Umstellung im Rahmen von BL-027                      |

Hinweise:

- TEST, DEV und PROD wurden entsprechend dem BL-027-Migrationsvorgehen geprüft.
- Die vorhandenen Daten und die Access-Anbindung wurden nach der Umstellung kontrolliert.

---

## [2026-10-26] BL-020 Reporting – Produktivsetzung Release v1.2.0

### Versionen

| Komponente | Version |
| ---------- | ------- |
| Frontend   | `1.2.0` |
| Backend    | `1.2.0` |

---

### Added

- BL-020 Phase 1: Reporting-Grundgerüst mit Berechtigungssteuerung und gemeinsamer Berichtsarchitektur.
- BL-020 Phase 2: Mitgliederverzeichnis als PDF-Bericht im Querformat.
- BL-020 Phase 3: Geburtstagsliste als PDF-Bericht im Hochformat.
- Altersberechnung und farbliche Hervorhebung runder Geburtstage in der Geburtstagsliste.
- Auswahl der verfügbaren Berichte im Frontend.

---

### Changed

- Reporting-Funktionalität in Frontend und Backend integriert.
- Gemeinsame PDF-Berichtsstruktur für unterschiedliche Berichtslayouts weiterentwickelt.
- Frontend und Backend von `1.2.0-SNAPSHOT` auf die Release-Version `1.2.0` umgestellt.
- PROD-spezifische Session-Cookie-Konfiguration an den derzeitigen HTTP-Betrieb angepasst.

---

### Fixed

- Anmeldeproblem nach dem Backend-PROD-Deployment behoben.
- Ursache: Session-Cookie mit `Secure=true` wurde beim Zugriff über HTTP nicht an nachfolgende API-Anfragen übertragen.
- `server.servlet.session.cookie.secure=false` im Backend-PROD-Profil gesetzt.

---

### Technical

| Bereich       | Änderung                                                                           |
| ------------- | ---------------------------------------------------------------------------------- |
| Backend       | Reporting-Funktionen für Mitgliederverzeichnis und Geburtstagsliste bereitgestellt |
| Backend       | Gemeinsame PDF-Berichtsarchitektur weiterentwickelt                                |
| Backend       | PROD-Session-Cookie-Konfiguration in `application-prod.properties` angepasst       |
| Frontend      | Reporting-Auswahl und Integration beider PDF-Berichte                              |
| Frontend      | Produktives ARM64-Docker-Image `emc-mitglieder-frontend:1.2.0` erstellt            |
| Infrastruktur | Frontend-Compose-Konfigurationen für DEV und PROD aktualisiert                     |
| Deployment    | Backend- und Frontend-Release mit Git-Tags `v1.2.0` gekennzeichnet                 |

---

### Documentation

| Dokument / Repository | Änderung                                                                                                           |
| --------------------- | ------------------------------------------------------------------------------------------------------------------ |
| BL-020 Phase 1        | Reporting-Grundlagen und Berechtigungskonzept dokumentiert                                                         |
| BL-020 Phase 2        | Mitgliederverzeichnis und technische Umsetzung dokumentiert                                                        |
| BL-020 Phase 3        | Geburtstagsliste und technische Umsetzung dokumentiert                                                             |
| EMC-INFRA             | Frontend-Image-Versionen für DEV und PROD aktualisiert                                                             |
| `CHANGELOG.md`        | Produktivsetzung von Release `v1.2.0` dokumentiert                                                                 |
| `02-deployment.md`    | Deployment-, Release- und Rollback-Verfahren einschließlich Archivstrategie und Reporting-Smoke-Tests aktualisiert |

---

### Deployment Notes

| Prüfung                   | Ergebnis           |
| ------------------------- | ------------------ |
| Backend PROD `v1.2.0`     | Erfolgreich        |
| Frontend PROD `v1.2.0`    | Erfolgreich        |
| Anmeldung                 | Erfolgreich        |
| Mitgliederübersicht       | Erfolgreich        |
| Mitgliederverzeichnis PDF | Erfolgreich        |
| Geburtstagsliste PDF      | Erfolgreich        |
| Uptime Kuma Monitoring    | Alle Monitore grün |
| Rollback-Sicherungen      | Vorhanden          |

Zusätzliche Hinweise:

- Backend vor Frontend produktiv gesetzt.
- Backend-Release `1.1.2` und Frontend-Release `1.1.1` für einen möglichen Rollback gesichert.
- PROD wird derzeit über HTTP betrieben.
- Die Einstellung `server.servlet.session.cookie.secure=false` ist für diesen Betriebszustand erforderlich, solange keine HTTPS-Terminierung für den Browserzugriff eingerichtet ist.
- **Sicherheitshinweis:** Bei einer späteren Umstellung auf HTTPS muss `Secure=true` wieder aktiviert und die Anmeldung erneut getestet werden. Der HTTP-Betrieb sollte auf ein vertrauenswürdiges internes Netzwerk beschränkt bleiben.

---

### Tests

| Bereich                     | Ergebnis             |
| --------------------------- | -------------------- |
| Backend `mvn clean verify`  | 99 Tests erfolgreich |
| Frontend `npm run build`    | Erfolgreich          |
| Docker-Build Frontend ARM64 | Erfolgreich          |
| DEV-Funktionstests          | Erfolgreich          |
| PROD-Anmeldung              | Erfolgreich          |
| PROD-Mitgliederverzeichnis  | Erfolgreich          |
| PROD-Geburtstagsliste       | Erfolgreich          |
| PROD-Monitoring             | Erfolgreich          |

---

### Datenbank

| Thema          | Status                                       |
| -------------- | -------------------------------------------- |
| Schemaänderung | Nicht gesondert bestätigt                    |
| Datenmigration | Nicht gesondert bestätigt                    |
| manuelles SQL  | Im Rahmen des Deployments nicht durchgeführt |

Hinweise:

- Vor der Produktivsetzung wurde der erfolgreiche PROD-Datenbank-Backup-Lauf kontrolliert.
- Eine Datenbankmigration war im dokumentierten Deployment-Ablauf nicht erforderlich.

---

## [2026-06-19] Security Hardening und Session-Governance

### Versionen

| Komponente | Version          |
| ---------- | ---------------- |
| Frontend   | `1.1.1-SNAPSHOT` |
| Backend    | `1.1.3-SNAPSHOT` |

---

### Added

- Schutz gegen Deaktivierung des letzten aktiven ADMIN-Benutzers
- Schutz gegen Herabstufung des letzten aktiven ADMIN-Benutzers
- Service-Tests für die Benutzerverwaltungslogik
- Session Timeout Konfiguration
- PROD-spezifische Cookie-Sicherheitskonfiguration über Spring Profile

---

### Changed

- generische technische Fehler werden gegenüber Clients neutral beantwortet
- fachliche HTTP-Fehler werden mit Statuscode und fachlicher Fehlermeldung zurückgegeben
- Session- und Cookie-Governance explizit konfiguriert und dokumentiert
- Backend-Dokumentation auf aktuellen Sicherheitsstand aktualisiert

---

### Fixed

- ResponseStatusException wird nicht mehr als unerwarteter technischer Fehler behandelt
- fachliche Konflikte (z. B. letzter ADMIN) werden korrekt als HTTP 409 zurückgegeben

---

### Technical

| Bereich | Änderung                                                   |
| ------- | ---------------------------------------------------------- |
| Backend | Schutzlogik für letzten aktiven ADMIN implementiert        |
| Backend | UserRepository um ADMIN-Prüfungen erweitert                |
| Backend | AdminUserService um Sicherheitsprüfungen erweitert         |
| Backend | ResponseStatusException Handler ergänzt                    |
| Backend | generische Fehlerausgabe gehärtet                          |
| Backend | Session Timeout auf 30 Minuten konfiguriert                |
| Backend | Cookie-Konfiguration mit HttpOnly und SameSite=Lax ergänzt |
| Backend | `Secure=true` im PROD-Profil eingeführt                    |
| Backend | neuer Test `AdminUserServiceTest`                          |
| Backend | Testsuite auf 73 Tests erweitert                           |

---

### Documentation

| Dokument    | Änderung                                                                 |
| ----------- | ------------------------------------------------------------------------ |
| `README.md` | Security Hardening, Session-Governance und Fehlerbehandlung dokumentiert |
| `README.md` | Flyway-Nutzungsstatus dokumentiert                                       |
| `README.md` | Testumfang und Teststand aktualisiert                                    |

---

### Deployment Notes

| Prüfung              | Erwartung                  |
| -------------------- | -------------------------- |
| DEV Deployment       | erfolgreich                |
| Login                | erfolgreich                |
| Benutzerverwaltung   | funktionsfähig             |
| letzter ADMIN Schutz | aktiv                      |
| Systeminformationen  | korrekt                    |
| Healthchecks         | unverändert funktionsfähig |

Zusätzliche Hinweise:

- DEV Deployment erfolgreich validiert.
- Der Schutz des letzten aktiven ADMIN wurde fachlich im Frontend geprüft.
- Fachliche Konflikte werden korrekt als HTTP 409 zurückgegeben.
- Keine Änderungen an Docker-Compose oder Infrastruktur erforderlich.

---

### Tests

| Bereich                        | Kommando               |
| ------------------------------ | ---------------------- |
| Backend Tests                  | `mvn test`             |
| Backend Build                  | `mvn clean package`    |
| Backend Gesamttestsuite        | `73 Tests erfolgreich` |
| DEV Deployment Validierung     | erfolgreich            |
| Security Hardening Validierung | erfolgreich            |

---

### Datenbank

| Thema          | Status |
| -------------- | ------ |
| Schemaänderung | Nein   |
| Datenmigration | Nein   |
| manuelles SQL  | Nein   |

Hinweise:

- Keine Änderungen am Datenbankschema.
- Keine Migrationen erforderlich.
- Bestehende Benutzerdaten bleiben unverändert.

---

## [2026-06-12] Backend Healthchecks und Runtime-Umgebungserkennung

### Versionen

| Komponente | Version          |
| ---------- | ---------------- |
| Frontend   | `1.0.0-SNAPSHOT` |
| Backend    | `1.1.2`          |

---

### Added

- Spring Boot Actuator integriert
- Health Endpoint `/actuator/health`
- Liveness Endpoint `/actuator/health/liveness`
- Readiness Endpoint `/actuator/health/readiness`
- Build-Zeitpunkt in Systeminformationen aufgenommen
- Runtime-Umgebungserkennung über Spring Profiles
- Erweiterte Backend-Systeminformationen über `/api/system/info`

---

### Changed

- Backend-Monitoring auf Actuator-basierte Healthchecks erweitert
- Deployment-Prozess um Healthcheck- und Environment-Prüfungen ergänzt
- DEV- und PROD-Umgebungen verwenden explizite Spring-Profile
- SystemInfo-Endpunkt liefert zusätzliche Betriebsinformationen

---

### Technical

| Bereich       | Änderung                                                                   |
| ------------- | -------------------------------------------------------------------------- |
| Backend       | Spring Boot Actuator aktiviert                                             |
| Backend       | Health-, Liveness- und Readiness-Probes eingeführt                         |
| Backend       | Datenbankverfügbarkeit in Readiness integriert                             |
| Backend       | Build-Time über Build Metadata verfügbar                                   |
| Backend       | Environment-Erkennung über `SPRING_PROFILES_ACTIVE`                        |
| Backend       | `/api/system/info` erweitert um Environment, aktive Profile und Build-Zeit |
| Backend       | Security-Konfiguration für öffentliche Health-Endpunkte angepasst          |
| Backend       | zusätzliche Controller-Tests ergänzt                                       |
| Infrastruktur | Uptime Kuma Monitoring für DEV und PROD erweitert                          |
| Infrastruktur | Backend-Monitoring auf Actuator-Healthchecks umgestellt                    |

---

### Documentation

| Dokument                        | Änderung                                                 |
| ------------------------------- | -------------------------------------------------------- |
| `README.md`                     | Backend Healthchecks und SystemInfo dokumentiert         |
| `02-deployment.md`              | Healthchecks, Environment-Prüfung und Monitoring ergänzt |
| EMC-INFRA `stack-inventory.md`  | DEV/PROD Health- und Readiness-Monitoring dokumentiert   |
| EMC-INFRA `infra-governance.md` | Actuator-Monitoring als Betriebsstandard ergänzt         |

---

### Deployment Notes

| Prüfung                      | Erwartung            |
| ---------------------------- | -------------------- |
| `/actuator/health`           | HTTP 200 / Status UP |
| `/actuator/health/readiness` | HTTP 200 / Status UP |
| Backend-Version              | korrekt              |
| Environment DEV              | `DEV`                |
| Environment PROD             | `PROD`               |
| Uptime Kuma Health           | UP                   |
| Uptime Kuma Readiness        | UP                   |

Zusätzliche Hinweise:

- Für DEV ist `SPRING_PROFILES_ACTIVE=dev` erforderlich.
- Für PROD ist `SPRING_PROFILES_ACTIVE=prod` erforderlich.
- Bei Portainer-Stacks müssen neue Environment-Variablen zusätzlich in den Stack-Variablen gepflegt werden.
- Health- und Readiness-Endpunkte sind bewusst ohne Authentifizierung erreichbar.

---

### Tests

| Bereich                     | Kommando               |
| --------------------------- | ---------------------- |
| Backend Tests               | `mvn test`             |
| Backend Build               | `mvn clean package`    |
| Backend Gesamttestsuite     | `69 Tests erfolgreich` |
| DEV Deployment Validierung  | erfolgreich            |
| PROD Deployment Validierung | erfolgreich            |
| Healthchecks                | erfolgreich            |
| Monitoring Validierung      | erfolgreich            |

---

### Datenbank

| Thema          | Status |
| -------------- | ------ |
| Schemaänderung | Nein   |
| Datenmigration | Nein   |
| manuelles SQL  | Nein   |

Hinweise:

- Keine Änderungen am Datenbankschema.
- Readiness berücksichtigt die Erreichbarkeit der MariaDB-Datenbank.

### Offene Folgepunkte

- Frontend-Anforderung zur Anzeige der Backend-Laufzeitumgebung (`LOCAL` / `DEV` / `PROD`) aus `/api/system/info` in das Projektbacklog aufnehmen.

---

## [2026-05-25] Backend Testarchitektur abgeschlossen / Projektdokumentation konsolidiert

### Versionen

| Komponente | Version          |
| ---------- | ---------------- |
| Frontend   | `1.0.0-SNAPSHOT` |
| Backend    | `1.1.1-SNAPSHOT` |

---

### Added

- dedizierter technischer Test-Datenbankbenutzer für Backend Integration Tests
- vollständige Backend Integration Test-Infrastruktur
- standardisierte DEV / TEST / PROD Datenbanktrennung in der Projektdokumentation
- neues Infrastruktur-Backlog für MariaDB Benutzer- und Rechtebereinigung

---

### Changed

- Backend Teststrategie von Planungsstand auf umgesetzten Zustand aktualisiert
- Projekt-Dokumentation auf aktuellen Architektur- und Betriebsstand konsolidiert
- Release-Prozess um verpflichtende Dokumentationspflege vor Merge / Deployment ergänzt
- Projektbacklog bereinigt und auf aktive Themen fokussiert

---

### Technical

| Bereich             | Änderung                                                                     |
| ------------------- | ---------------------------------------------------------------------------- |
| Backend             | Integration-Testarchitektur produktionsnah mit echter MariaDB Test-Datenbank |
| Backend             | dedizierter Test-DB Benutzer `emc_backend_test_rw`                           |
| Backend             | vollständige Backend Testsuite erfolgreich validiert                         |
| Infrastruktur       | DEV Deployment erfolgreich validiert                                         |
| Infrastruktur       | Betriebs-/Recovery-Dokumentation konsolidiert                                |
| Projektorganisation | verbindliche Doku-Pflege vor Merge etabliert                                 |

---

### Documentation

| Dokument                               | Änderung                                                                       |
| -------------------------------------- | ------------------------------------------------------------------------------ |
| `README.md`                            | Dokumentstruktur / Projektbeschreibung aktualisiert                            |
| `01-installation-betrieb.md`           | DEV / TEST / PROD Modell, Sicherheits- und Betriebsstand aktualisiert          |
| `02-deployment.md`                     | Release-Prozess / Deployment-Ablauf aktualisiert                               |
| `04-architektur.md`                    | Teststrategie, Security, Datenbankmodell, Infrastruktur-Hardening aktualisiert |
| `05-troubleshooting-backup-restore.md` | Betriebs- und Recovery-Konsistenz aktualisiert                                 |
| `06-projektbacklog.md`                 | Backlog konsolidiert / neue Infrastruktur-Themen ergänzt                       |

---

### Deployment Notes

| Prüfung              | Erwartung          |
| -------------------- | ------------------ |
| DEV Deployment       | erfolgreich        |
| Login                | erfolgreich        |
| Mitgliederfunktionen | funktionsfähig     |
| Monitoring           | unverändert stabil |

Hinweise:

- kein PROD Deployment durchgeführt
- keine Runtime-/Funktionsänderung
- kein Software-Versionssprung erforderlich

---

### Tests

| Bereich                    | Kommando               |
| -------------------------- | ---------------------- |
| Backend Tests              | `mvn test`             |
| Backend Integration Tests  | erfolgreich            |
| Backend Gesamttestsuite    | `66 Tests erfolgreich` |
| DEV Deployment Validierung | erfolgreich            |

---

### Datenbank

| Thema          | Status |
| -------------- | ------ |
| Schemaänderung | Nein   |
| Datenmigration | Nein   |
| manuelles SQL  | Ja     |

Hinweise:

- dedizierter Test-Datenbankbenutzer angelegt
- keine Änderungen an PROD-Daten

---

## [2026-05-22] Einführung Versionsinformationen

### Versionen

| Komponente | Version          |
| ---------- | ---------------- |
| Frontend   | `1.0.0-SNAPSHOT` |
| Backend    | `1.1.1-SNAPSHOT` |

---

### Added

Neue technische Versionsanzeige in der Anwendung.

Frontend zeigt:

- Frontend-Version
- Backend-Version

Backend stellt bereit:

```http
GET /api/system/info
```

Beispiel:

```json
{
  "backendVersion": "1.1.1-SNAPSHOT"
}
```

---

### Technical

| Bereich  | Änderung                                 |
| -------- | ---------------------------------------- |
| Frontend | Version aus `package.json`               |
| Frontend | Build Injection via Vite                 |
| Frontend | `import.meta.env.VITE_APP_VERSION`       |
| Frontend | Anzeige im `EnvironmentBadge`            |
| Backend  | Spring Boot Build Metadata aktiviert     |
| Backend  | `META-INF/build-info.properties` erzeugt |
| Backend  | neuer System Endpoint                    |
| Backend  | neuer Test `SystemInfoControllerTest`    |

---

### Documentation

| Dokument                               | Änderung                         |
| -------------------------------------- | -------------------------------- |
| Backend `README.md`                    | System Endpoint / Build Metadata |
| Frontend `README.md`                   | Versionsanzeige                  |
| `README_DEVELOPER.md`                  | technische Versionsinformationen |
| `02-deployment.md`                     | Smoke Test Versionsprüfung       |
| `04-architektur.md`                    | System API / Architektur         |
| `05-troubleshooting-backup-restore.md` | Fehlerbild Versionsabweichung    |

---

### Deployment Notes

| Prüfung             | Erwartung          |
| ------------------- | ------------------ |
| Frontend erreichbar | Anwendung lädt     |
| Login               | erfolgreich        |
| Frontend-Version    | sichtbar / korrekt |
| Backend-Version     | sichtbar / korrekt |

Beispiel:

```text
FE v1.0.0-SNAPSHOT | BE v1.1.1-SNAPSHOT
```

---

### Tests

| Bereich        | Kommando            |
| -------------- | ------------------- |
| Backend Tests  | `mvn test`          |
| Backend Build  | `mvn clean package` |
| Frontend Tests | `npm test`          |
| Frontend Build | `npm run build`     |

---

### Datenbank

| Thema          | Status |
| -------------- | ------ |
| Schemaänderung | Nein   |
| Datenmigration | Nein   |
| manuelles SQL  | Nein   |

---

# Vorlage für neue Changelog-Einträge

> Diese Vorlage nach oben unterhalb von `## Unreleased` kopieren und anpassen.

```markdown
## [YYYY-MM-DD] Kurzbeschreibung der Änderung

### Versionen

| Komponente | Version          |
| ---------- | ---------------- |
| Frontend   | `X.Y.Z-SNAPSHOT` |
| Backend    | `A.B.C-SNAPSHOT` |

---

### Added

- neue Funktionen
- neue Endpunkte
- neue Features

---

### Changed

- geändertes Verhalten
- technische Änderungen mit Auswirkungen

---

### Fixed

- Fehlerbehebungen

---

### Technical

| Bereich  | Änderung     |
| -------- | ------------ |
| Frontend | Beschreibung |
| Backend  | Beschreibung |

---

### Documentation

| Dokument           | Änderung     |
| ------------------ | ------------ |
| `README.md`        | Beschreibung |
| `02-deployment.md` | Beschreibung |

---

### Deployment Notes

| Prüfung             | Erwartung |
| ------------------- | --------- |
| Frontend erreichbar | OK        |
| Login               | OK        |
| Versionen sichtbar  | korrekt   |

Zusätzliche Hinweise:

- manuelle Schritte
- besondere Risiken
- Reihenfolge beachten

---

### Tests

| Bereich  | Kommando   |
| -------- | ---------- |
| Backend  | `mvn test` |
| Frontend | `npm test` |

---

### Datenbank

| Thema          | Status    |
| -------------- | --------- |
| Schemaänderung | Ja / Nein |
| Datenmigration | Ja / Nein |
| manuelles SQL  | Ja / Nein |

Hinweise:

- ggf. SQL Scripts
- Restore Empfehlung
```
