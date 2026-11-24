# BL-009 – Ehrungen – Ergebnisdokument

**Version:** v0.4  
**Stand:** 24.11.2026  
**Projekt:** EMC Mitgliederverwaltung – Erfurter Männerchor 1890 e.V.  
**Status:** Implementierung, fachliche Abnahme, Git-Abschluss der Softwareänderungen und DEV-Deployment einschließlich ergänzendem Frontend-Redeployment im Rahmen von BUG-004 abgeschlossen; DEV-Beobachtung, PROD-Schemaangleichung und PROD-Deployment offen  
**Bezugsdokument:** `BL-009-ehrungen-v0.2.md` vom 13.11.2026

## 1. Ziel und Umfang

Die Verwaltung der Ehrungszuordnungen eines Mitglieds wurde von Microsoft Access in die React-/Spring-Boot-Anwendung übernommen. Webanwendung und Access verwenden während der Übergangsphase dieselben fachlichen Daten in MariaDB.

Umgesetzt wurden Anzeige, Neuanlage, Bearbeitung und Löschen von Ehrungen einschließlich Berechtigungen, Validierung und Kennzeichnung zukünftiger Termine. Die Pflege der Ehrungsarten in `tblEhrungen_FT` gehört nicht zu BL-009. BL-010 (Funktionen), BL-011 (Verteiler) und BUG-002 sind nicht Bestandteil der Umsetzung.

Vor dem DEV-Deployment wurden zusätzlich die Datenbankregeln zwischen DEV, TEST und PROD abgeglichen und die Ehrungsübersicht an das mit BL-010 abgestimmte Darstellungskonzept angepasst.

## 2. Umgesetzte Funktionen

- Eigener Ehrungsbereich in der Mitgliedsansicht mit Ehrungsart und optionalem Verleihungsdatum.
- Sortierung nach `EhrungenTermin` absteigend, bei gleichem Datum nach `IDEhrungen` aufsteigend; fehlende Datumswerte zuletzt.
- Neuanlage über Dialog und ausdrückliche Schaltfläche „Speichern“; „Abbrechen“ verwirft die Eingaben.
- Bearbeitung vorhandener Ehrungen mit AutoSave nach 500 ms bei gültigen Änderungen; Bearbeitungsdialog mit „Schließen“.
- Behandlung von Speicherfehlern einschließlich Wiederholungsmöglichkeit und Bestätigung beim Verwerfen noch nicht gespeicherter Änderungen. Bereits erfolgreich gespeicherte Änderungen bleiben erhalten.
- Löschen nach ausdrücklicher Bestätigung; Fehler beim Löschen lassen einen erneuten Versuch zu.
- ADMIN und EDITOR dürfen lesen und ändern; VIEWER darf ausschließlich lesen. Die Schreibberechtigungen werden auch im Backend durchgesetzt.
- Zukünftige Verleihungsdaten sind zulässig und werden in der Übersicht mit „Zukünftiger Termin“ gekennzeichnet. Der Hinweis steht unterhalb der Ehrungsbezeichnung.
- Die Übersicht trägt die Überschrift „Ehrungen“ und besitzt die linksbündig ausgerichteten Spalten „Ehrung“ und „Verliehen am“. Überschriften und Eintragswerte verwenden dieselbe Schriftgröße. Die einzelnen Zeilen bleiben abgerundet und umrandet; fehlende Datumswerte erscheinen als Gedankenstrich (–).

## 3. Abgleich der Anforderungen

| ID | Anforderung | Ergebnis / Nachweis |
|---|---|---|
| ER-001 | Ehrungsart höchstens einmal je Mitglied | Umgesetzt; Validierung und Backend-Prüfungen; UNIQUE in DEV/TEST, Angleichung in PROD vorbereitet; unterschiedliche Ehrungsarten am selben Tag zulässig |
| ER-002 | Ehrungsart als Pflichtfeld | Umgesetzt; Frontend-Validierung und Backend-Prüfungen; NOT NULL in DEV/TEST, Angleichung in PROD vorbereitet |
| ER-003 | Optionales Ehrungsdatum (`NULL`) | Umgesetzt; Validierungs- und Darstellungstests |
| ER-004 | Zukünftige Daten zulässig | Umgesetzt; manuell geprüft |
| ER-005 | Zukunftshinweis nur vor dem Termintag | Umgesetzt; manuell und mit vier gezielten Frontend-Tests geprüft; Hinweis unterhalb der Ehrungsbezeichnung |
| ER-006 | Datum ist tatsächlicher bzw. vorgesehener Verleihungstag | Fachliche Bedeutung übernommen; kein separates Statusfeld |
| ER-007 | Ehrungsart/Datum bearbeiten, Datum entfernen | Umgesetzt; Bearbeitungs- und Validierungsprüfungen |
| ER-008 | Löschen mit Bestätigung; Kaskade bei Mitgliedslöschung | Löschdialog und Löschfehler getestet; bestehende `ON DELETE CASCADE`-Regel beibehalten |
| ER-009 | Festgelegte Sortierung | Backend-SQL geprüft |
| ER-010 | Rollen ADMIN/EDITOR/VIEWER | Backend-Sicherheitskonfiguration geprüft; Integrationstests erfolgreich |
| ER-011 | Explizites Speichern bei Neuanlage, AutoSave bei Bearbeitung, Fehlerbehandlung | Umgesetzt; manuelle Prüfungen und Komponententests erfolgreich |

**Abnahmekriterium 5 aus v0.2 präzisiert:** „Abbrechen speichert nichts“ gilt für die Neuanlage. Beim Bearbeiten werden gültige Änderungen automatisch gespeichert; „Schließen“ macht bereits erfolgreich gespeicherte Änderungen nicht rückgängig. Bei Speicherfehlern können noch nicht gespeicherte Änderungen nach Bestätigung verworfen werden. Diese Präzisierung entspricht bereits ER-007 und ER-011 der Anforderungsfassung v0.2.

## 4. Festlegung zum Datumswechsel (ER-005)

Der Hinweis „Zukünftiger Termin“ erscheint nur, wenn das Verleihungsdatum **nach** dem aktuellen Kalendertag liegt. Am Termintag und danach entfällt er; bei fehlendem Datum erscheint er nicht.

Eine automatische Aktualisierung exakt um Mitternacht ist nicht erforderlich. Die Neuberechnung beim erneuten Laden der Ehrungsansicht genügt. Zusätzliche Timer-Logik ist nicht vorgesehen. Diese fachliche Festlegung wurde am 20.11.2026 bestätigt.

## 5. Datenmodell und Datenqualität (DB-001)

Das bestehende Datenmodell wurde beibehalten. Es erfolgte **keine Schemaänderung** und keine Einführung neuer Constraints. Die vorhandene Fremdschlüsselregel zum automatischen Löschen der Ehrungszuordnungen bei Mitgliedslöschung bleibt bestehen.

Die in der Anforderungsfassung dokumentierten zwei ungültigen Zuordnungen ohne Ehrungsart wurden nach fachlicher Bestätigung in DEV und PROD entfernt. Anschließende Kontrollen ergaben:

| Kontrolle | DEV | PROD |
|---|---|---|
| Doppelte Zuordnung derselben Ehrungsart zu einem Mitglied | Keine festgestellt | Keine festgestellt |
| Zuordnungen mit `IDEhrungen IS NULL` | Keine festgestellt | Keine festgestellt |
| Leere/NULL-Bezeichnungen der Ehrungsarten | Keine festgestellt | Keine festgestellt |
| Doppelte Bezeichnungen der Ehrungsarten | Keine festgestellt | Keine festgestellt |

### 5.1 Ergänzender Datenbankabgleich vom 23.11.2026

Die gemeinsame Bestandsaufnahme für BL-009 und BL-010 bestätigte folgende Unterschiede:

| Regel | DEV / TEST | PROD |
|---|---|---|
| `IDEhrungen` | NOT NULL | NULL erlaubt |
| UNIQUE | `uq_mitglied_ehrung` (`Mitgliedsnummer`, `IDEhrungen`) | `uq_mitglied_ehrung_termin` (`Mitgliedsnummer`, `IDEhrungen`, `EhrungenTermin`) |

In PROD wurden 329 Zuordnungen ohne NULL-Ehrungsarten oder doppelte Kombinationen aus Mitglied und Ehrungsart festgestellt. Die vollständigen Tabellendefinitionen von DEV und PROD wurden am 24.11.2026 verglichen. Die Fremdschlüsselregeln bleiben unverändert, insbesondere `ON DELETE CASCADE` gegenüber der Mitgliedertabelle.

Die Angleichung von PROD an DEV/TEST ist fachlich abgestimmt und technisch vorbereitet, aber noch nicht zur Ausführung freigegeben. Für DEV und TEST sind keine Schemaänderungen erforderlich. Die Backend-Prüfung ergab keinen zwingenden Code- oder JUnit-Anpassungsbedarf. Die praktische Erprobung der Änderungs- und Rückfallskripte auf einer isolierten Kopie steht aus. Vor der PROD-Änderung sind die Daten erneut zu prüfen, eine Sicherung vorzusehen und Schreibzugriffe zu unterbinden. Anschließend ist die Access-Kompatibilität erneut zu prüfen.

Bezugsdokumente:

- `BL-009-BL-010-Datenbank-Bestandsaufnahme-Ergebnis-v0.1.md`
- `BL-009-datenbank-schemaangleichung-v0.1.md`

Die bisherige Serviceprüfung allein schützt nicht vollständig vor konkurrierenden Schreibvorgängen. Der UNIQUE-Index sichert die Eindeutigkeit datenbankseitig ab. Eine gezielte Behandlung konkurrierender Unique-Konflikte im Backend bleibt ein gesonderter technischer Prüfpunkt.

## 6. Qualitätssicherung

### 6.1 Frontend

Am 20.11.2026 wurde die vollständige Frontend-Testsuite für Version `1.3.0-SNAPSHOT` ausgeführt:

- **14 Testdateien, 110 Tests erfolgreich, 0 fehlgeschlagen.**
- Darin enthalten: Validierung und Payload für Ehrungen, Lösch- und Verwerfungsdialoge, AutoSave und Fehlerbehandlung.
- `MemberHonorsSection.test.jsx`: 5 Tests, davon 4 gezielt zu ER-005 (zukünftiges, heutiges, vergangenes und fehlendes Datum).
- Die ursprüngliche Darstellung wurde zusätzlich im Browser geprüft.

Am 24.11.2026 wurde nach der Layoutanpassung die vollständige Frontend-Testsuite erneut ausgeführt: **14 Testdateien, 112 Tests erfolgreich, 0 fehlgeschlagen**, Laufzeit 8,74 Sekunden. Vier ER-005-Tests wurden an die neue Darstellung angepasst; zwei Tests zur bedingten Anzeige der Spaltenüberschriften wurden ergänzt. Die neue Darstellung wurde im Browser visuell und funktional abgenommen. Die fachliche Logik einschließlich AutoSave blieb unverändert.

Nach der ergänzenden BUG-004-Korrektur wurde die vollständige Frontend-Testsuite auf `master` am 24.11.2026 erneut erfolgreich ausgeführt: **15 Testdateien, 118 Tests**, Laufzeit 9,66 Sekunden. Die sechs zusätzlichen Tests betreffen die Mitgliedsneuanlage. Die bisherigen Ehrungstests sind weiterhin Bestandteil der Gesamtsuite.

### 6.2 Backend

Der gezielte Testlauf `./mvnw.cmd test "-Dtest=MemberHonor*IntegrationTest"` wurde erfolgreich abgeschlossen: **41 Integrationstests, 0 Fehler, 0 Fehlschläge, 0 übersprungen**. Die Backend-Berechtigungen wurden zusätzlich anhand der Sicherheitskonfiguration geprüft.

Nach dem Merge wurde am 20.11.2026 die vollständige Backend-Testsuite mit `./mvnw.cmd test` ausgeführt: **162 Tests, 0 Fehler, 0 Fehlschläge, 0 übersprungen; BUILD SUCCESS** (44,490 Sekunden). Die vorhandenen Repository-Tests prüfen auch die datenbankseitige Ablehnung doppelter Ehrungszuordnungen bei Neuanlage und Änderung. Die Tests belegen die Regeln der verwendeten TEST-Datenbank, nicht automatisch die PROD-Struktur. Eine automatische Schemaangleichung durch JUnit ist nicht nachgewiesen.

Nach Ergänzung von acht Controller-Regressionstests zu BUG-004 wurden am 24.11.2026 mit `mvn clean verify` insgesamt **170 Tests in 29 Testklassen ohne Fehler, Fehlschläge oder übersprungene Tests** gemeldet. Die abschließende Maven-Meldung `BUILD SUCCESS` dieses vollständigen Laufs liegt nicht vor. Die 41 BL-009-Integrationstests bleiben Bestandteil der Gesamtsuite. Produktiver Backend-Code wurde bei dieser ergänzenden Korrektur nicht geändert.

### 6.3 Access-Kompatibilität

Die praktische Prüfung erfolgte in beiden Richtungen:

1. In der Webanwendung erfasste beziehungsweise geänderte Ehrungen wurden in Access korrekt angezeigt.
2. Ein in Access geändertes Verleihungsdatum wurde nach dem erneuten Laden in der DEV-Webanwendung korrekt angezeigt.

**Ergebnis:** Das Abnahmekriterium zur gemeinsamen Nutzung der Ehrungsdaten durch Access und Webanwendung ist erfüllt. Der Test bestätigt die geprüften Lese-/Änderungsabläufe, nicht jede denkbare Access-Funktion.

## 7. Abnahmebewertung

Die fachlichen Anforderungen ER-001 bis ER-011 wurden anhand der bisherigen Implementierungsprüfungen, manuellen Tests und automatisierten Tests als erfüllt bewertet. Die Access-Kompatibilität wurde in beiden Richtungen bestätigt. **BL-009 ist damit fachlich und funktional abgenommen.** Die Layoutnacharbeit wurde am 24.11.2026 zusätzlich lokal im Browser abgenommen. Das Deployment der Version `1.3.0-SNAPSHOT` auf dem DEV-NAS wurde am 24.11.2026 erfolgreich abgeschlossen. Alle neun fachlichen DEV-Prüfpunkte wurden bestätigt (siehe Abschnitt 8).

Die fachliche Abnahme und das erfolgreiche DEV-Deployment bedeuten **noch keine PROD-Freigabe**.

Die Abnahmebewertung bleibt nach der ergänzenden BUG-004-Korrektur bestehen. Die automatisierten Gesamttests wurden wiederholt; die neun manuellen BL-009-Prüfpunkte wurden nach dem zweiten Frontend-Deployment nicht vollständig erneut durchgeführt.

## 8. Git-Abschluss und DEV-Deployment vom 24.11.2026

### 8.1 Git-Stand

Der ursprüngliche Implementierungsstand wurde in beiden Repositories nach `master` gemergt und nach GitHub gepusht (Version `1.3.0-SNAPSHOT`): Frontend `f9aa343` (einschließlich BUG-004), Backend `a1d8d24`.

Die Layoutnacharbeit auf `feature/BL-009-layout-anpassung` wurde mit Commit `a03dfca` abgeschlossen, mit Merge-Commit `3ed51c3` nach `master` übernommen und gepusht. Der lokale Feature-Branch wurde gelöscht. Die Frontend-Dokumentation (`README.md`, `README_DEVELOPER.md`) wurde angepasst. Beide Software-Repositories waren vor dem Deployment sauber und mit dem jeweiligen Remote-Stand synchronisiert.

### 8.2 Build und bereitgestellte Versionen

| Merkmal | Backend | Frontend |
|---|---|---|
| Bisherige DEV-Version | `1.2.1-SNAPSHOT` | `1.2.3-SNAPSHOT` |
| Neue DEV-Version | `1.3.0-SNAPSHOT` | `1.3.0-SNAPSHOT` |
| Deployment-Commit | `a1d8d24` | `3ed51c3` |
| Build-Zeitpunkt (Systeminformationen) | 24.11.2026, 12:00:52 | 24.11.2026, 14:52:00 |
| Build-Prüfung | `mvn clean verify` erfolgreich | `npm run build` erfolgreich |
| Automatisierte Tests vor Deployment | 162 erfolgreich, einschließlich 41 BL-009-Integrationstests | 14 Testdateien, 112 Tests erfolgreich |
| Image-ID auf dem NAS (Kurzform) | `4c259efd335c` | `29056a0b4f45` |
| Image-Tags | `dev`, `1.3.0-SNAPSHOT` | `dev`, `1.3.0-SNAPSHOT` |

Der Backend-Build erzeugte das JAR `mitglieder-backend-1.3.0-SNAPSHOT.jar` (54.865.018 Bytes). Das Image wurde auf dem NAS erstellt. Das Frontend-Image wurde lokal für `linux/arm64` mit `nginx-dev.conf` gebaut und mit beiden Tags als TAR-Datei exportiert (29.210.624 Bytes), auf das NAS übertragen und dort geladen. Die Dateigrößen der übertragenen Artefakte wurden kontrolliert.

Das Backend wurde vor dem Frontend bereitgestellt. Die jeweiligen Compose-Konfigurationen in EMC-INFRA, auf dem NAS und in Portainer wurden geprüft. Die festen DEV-Tags blieben unverändert; eine Änderung der Infrastrukturkonfiguration war nicht erforderlich. Beide Container wurden über Portainer ohne erneutes Pull des Images neu erstellt. Die tatsächlich verwendeten Image-IDs wurden mit `docker inspect` bestätigt.

### 8.3 Rückfallmöglichkeiten

Vor der jeweiligen Bereitstellung wurden die bisherigen Artefakte gesichert:

| Artefakt | Ablage auf dem NAS |
|---|---|
| Backend-JAR | `/volume1/docker/build/archive/backend/mitglieder-backend-1.2.1-SNAPSHOT-dev-2026-11-24_12-05.jar` |
| Frontend-Image | `/volume1/docker/build/archive/frontend/emc-mitglieder-frontend-1.2.3-SNAPSHOT-dev-2026-11-24.tar` |

Die bisherigen versionsbezogenen Images bleiben auf dem NAS erhalten: Backend `1.2.1-SNAPSHOT` (`c7f2c46ba428`), Frontend `1.2.3-SNAPSHOT` (`848111c2d134`). Ein lokales TAR-Archiv der bisherigen Frontend-Version war bereits vorhanden. Die Wiederherstellung aus den Archiven wurde nicht praktisch erprobt.

### 8.4 Fachlicher Funktionstest in DEV

| Prüfpunkt | Ergebnis |
|---|---|
| Anzeige vorhandener Ehrungen | Erfolgreich |
| Neues Spaltenlayout | Erfolgreich |
| Ehrung hinzufügen | Erfolgreich |
| Speicherung ohne Verleihungsdatum | Erfolgreich |
| Hinweis bei zukünftigem Verleihungsdatum | Erfolgreich |
| Verhinderung doppelter Ehrungen | Erfolgreich |
| Bearbeitung mit AutoSave | Erfolgreich |
| Dauerhafte Speicherung nach erneutem Laden | Erfolgreich |
| Löschen mit Bestätigungsdialog | Erfolgreich |

Alle neun Prüfpunkte wurden durch den Anwender bestätigt. Die Frontend-Protokolle belegen zusätzlich erfolgreiche Abrufe (HTTP 200), Neuanlage (HTTP 201), Änderung (HTTP 200) und Löschung (HTTP 204) von Ehrungen. Der im Protokoll sichtbare neu angelegte Testdatensatz wurde anschließend wieder gelöscht. Die Rollenprüfung stützt sich weiterhin auf die zuvor durchgeführten Implementierungs- und Integrationstests; ein erneuter vollständiger Test aller Rollen in DEV ist nicht gesondert belegt.

### 8.5 Betriebsprüfung

- Systeminformationen: Frontend und Backend jeweils `1.3.0-SNAPSHOT`, Umgebung DEV, Spring-Profil `dev`.
- Anmeldung, Mitgliederübersicht, Suche und Mitgliederdetails erfolgreich; die Frontend-Protokolle bestätigen die entsprechenden HTTP-200-Antworten.
- Nginx `1.31.10` startete ohne erkennbare Fehler; acht Worker-Prozesse wurden gestartet. HTML, CSS und JavaScript wurden erfolgreich ausgeliefert.
- Die Abweichung der eigenen Nginx-Konfiguration von der mitgelieferten Standardkonfiguration ist erwartet. Der einmalige HTTP-401-Aufruf von `/api/auth/me` vor erfolgreicher Anmeldung ist mit einer fehlenden gültigen Sitzung vereinbar.
- Backend-Protokolle und Healthchecks wurden durch den Anwender als in Ordnung bestätigt. Die regelmäßigen Frontend-Anfragen von Uptime Kuma erhielten HTTP 200; die abschließende Gesamtprüfung in Uptime Kuma wurde ebenfalls als erfolgreich bestätigt.
- PROD-Softwarestände blieben unverändert: Backend `1.2.1`, Frontend `1.2.3`. Beim DEV-Deployment wurden keine Schemaänderungen, Datenmigrationen oder manuellen SQL-Änderungen durchgeführt.

### 8.6 Technische Restbefunde und Dokumentation

Die angezeigten Größen der Frontend-Images unter Windows unterschieden sich deutlich zwischen alter und neuer Version. Auch die lokale und die auf dem NAS angezeigte neue Image-ID waren unterschiedlich. Die genaue Ursache dieser Unterschiede wurde nicht abschließend verifiziert. Die ARM64-Architektur und die erwarteten Anwendungsdateien wurden lokal kontrolliert; die Dateigröße des übertragenen TAR-Archivs stimmte überein. Die Betriebs- und Funktionstests auf dem NAS waren erfolgreich. Eine zusätzliche Hash-Prüfung der einzelnen Anwendungsdateien wurde nicht durchgeführt.

Die gemeinsame `CHANGELOG.md` für Backend und Frontend wurde am 24.11.2026 um BL-009 und das DEV-Deployment ergänzt und chronologisch absteigend sortiert. Der Anwender hat die aktualisierte Datei übernommen. Eine separate Frontend-Changelog-Datei existiert nicht. Die Übernahme der vorliegenden Fortschreibung v0.4, die Backlog-Aktualisierung und der Git-Abschluss der Nachdokumentation sind noch offen. Der ergänzte Stand des gemeinsamen Changelogs ist in Abschnitt 8.8 beschrieben.

**Ergebnis:** Das DEV-Deployment ist technisch und fachlich erfolgreich abgeschlossen. DEV wird zunächst im laufenden Betrieb beobachtet. Eine PROD-Freigabe ist damit nicht verbunden.

### 8.7 Noch ausstehende technische Abschlussarbeiten

- DEV im laufenden Betrieb beobachten.
- Änderungs- und Rückfallskripte für die PROD-Schemaangleichung auf einer isolierten Kopie erproben.
- Zeitpunkt und Umfang des späteren PROD-Releases gesondert festlegen; eine gemeinsame Produktivsetzung mit BL-010 ist noch nicht entschieden.
- PROD-Schemaangleichung vor dem PROD-Deployment nach ausdrücklicher Freigabe durchführen und dokumentieren (siehe Abschnitt 5.1).
- PROD-Deployment erst nach gesonderter Freigabe durchführen; anschließend wesentliche Funktionen, Berechtigungen, Access-Kompatibilität und Betriebszustand prüfen.
- Ergebnisdokument und Projektbacklog übernehmen beziehungsweise aktualisieren; Nachdokumentation committen und pushen.
- Versions- und Änderungsdokumentation nach der späteren Produktivsetzung erneut fortschreiben.

Die gezielte Behandlung konkurrierender Unique-Konflikte bleibt der in Abschnitt 5.1 genannte gesonderte technische Prüfpunkt. Ein Rollback oder eine Wiederherstellungsprobe ist bislang nicht als durchgeführt belegt.

### 8.8 Ergänzendes DEV-Deployment im Rahmen von BUG-004

Bei der fachlichen DEV-Prüfung von BUG-004 wurde nach dem ursprünglichen gemeinsamen Deployment ein Speicherfehler bei der Mitgliedsneuanlage festgestellt. Die Ursache lag in der Übertragung von Datumswerten aus dem Frontend. Die Korrektur vereinheitlichte die Payload-Erzeugung für die Mitgliedsneuanlage und die bestehende AutoSave-Verarbeitung. Die fachliche Ehrungslogik wurde dabei nicht geändert.

Die Korrektur wurde in beiden Software-Repositories nach `master` gemergt und gepusht. Im Backend wurden ausschließlich Regressionstests und Dokumentation ergänzt; ein erneutes Backend-Deployment war deshalb nicht erforderlich. Das Frontend wurde erneut gebaut und am 24.11.2026 in DEV bereitgestellt. Die ursprünglichen Deployment-Nachweise in den Abschnitten 8.1 bis 8.6 bleiben als historischer Stand erhalten.

| Merkmal | Backend | Frontend |
|---|---|---|
| Korrektur-Commit | `ab01adc` | `d0b6d24` |
| Aktueller Merge-Commit auf `master` | `f71bcd6` | `80939e4` |
| Stand des bereitgestellten Anwendungscodes | `a1d8d24` | `80939e4` |
| DEV-Version | `1.3.0-SNAPSHOT` | `1.3.0-SNAPSHOT` |
| Aktuelle Image-ID auf dem NAS (Kurzform) | `4c259efd335c` (unverändert) | `9e95ada21aa4` |
| Automatisierte Gesamttests | 170 ohne Testfehler (siehe Abschnitt 6.2) | 118 erfolgreich in 15 Testdateien |

Der erneute Frontend-Build war erfolgreich. Das ARM64-Image wurde mit den bisherigen Tags `dev` und `1.3.0-SNAPSHOT` bereitgestellt. Das vorherige Frontend-Image wurde zusätzlich unter einem zeitbezogenen Tag archiviert. Die SHA-256-Prüfsummen des übertragenen TAR-Archivs stimmten lokal und auf dem NAS überein. Eine praktische Wiederherstellungsprüfung erfolgte nicht. Die Compose-Konfigurationen blieben unverändert; eine erneute vollständige Kontrolle dieser Konfigurationen wurde auf Wunsch des Anwenders nicht durchgeführt.

Nach dem Redeployment wurden alle zehn technischen Smoke-Test-Prüfpunkte bestätigt, darunter Anmeldung, Versions- und Umgebungsanzeige, Mitgliederübersicht, Mitgliederdetails und Aufruf des Ehrungsbereichs. Alle Uptime-Kuma-Monitore waren grün. Eine erneute gesonderte Prüfung der Container-Protokolle ist für dieses zweite Deployment nicht belegt. Die neun manuellen BL-009-Prüfpunkte aus Abschnitt 8.4 wurden nicht vollständig wiederholt. Die bisherige fachliche Abnahme von BL-009 bleibt bestehen; eine erneute vollständige Abnahme wird für diesen Korrekturstand nicht als durchgeführt ausgewiesen.

Die fachliche DEV-Abnahme von BUG-004 wurde mit 118 von 118 bestätigten Prüfpunkten abgeschlossen. P01 bis P10 wurden vor der ergänzenden Korrektur durchgeführt und danach nicht vollständig wiederholt. Die ursprünglich fehlgeschlagene Neuanlage wurde erfolgreich erneut geprüft. Die detaillierten Nachweise sind im BUG-004-Ergebnisdokument enthalten.

**Übergreifender technischer Restbefund:** `npm run lint` ist aufgrund einer inkompatiblen ESLint-Konfiguration nicht ausführbar. Der Fehler tritt vor der eigentlichen Quellcodeprüfung auf. Die Git-Historie weist auf eine frühere Änderung der Entwicklungsabhängigkeiten als Ursache hin; der genaue Beginn des Fehlers ist nicht durch historische Lint-Läufe belegt. Die Behebung und ein gesonderter Backlog-Eintrag sind noch abzustimmen. Der Befund wird nicht als fachlicher Fehler von BL-009 gewertet.

Die gemeinsame `CHANGELOG.md` wurde um BUG-004 und das ergänzende Deployment fortgeschrieben und vom Anwender übernommen. Für die ausführliche Ursachenanalyse, Regressionstests, Datenbankprüfung und Archivierungsnachweise wird auf folgende Dokumente verwiesen:

- `BUG-004-inkonsistente-formularvalidierung-und-zustandsuebertragung-v0.3.md`
- Gemeinsame `CHANGELOG.md`, Eintrag vom 24.11.2026 zu BL-009 und BUG-004

PROD blieb auch beim ergänzenden Deployment unverändert. Die ausstehende Schemaangleichung und die gesonderte PROD-Freigabe bleiben erforderlich. BL-009 ist fachlich abgenommen und in DEV bereitgestellt; der endgültige Projektabschluss steht noch aus.

## 9. Abgrenzung und Folgearbeiten

- **BL-010 Funktionen:** gesonderte fachliche Regeln; insbesondere dürfen Funktionen bei einem Mitglied für unterschiedliche Zeiträume mehrfach vorkommen. Die Eindeutigkeitsregel von Ehrungen wird nicht übernommen.
- **BL-011 Verteiler:** eigenständige Anforderungen und Umsetzung.
- **BUG-002:** allgemeine Behandlung zukünftiger Datumswerte bleibt wie vereinbart zurückgestellt.
- **BUG-004:** eigenständige Fehlerkorrektur der Formularvalidierung, Zustandsübertragung und Payload-Erzeugung; gemeinsame DEV-Version mit BL-009, gesonderte Ergebnisdokumentation (siehe Abschnitt 8.8).
- **Stammdatenpflege Ehrungsarten:** nicht Bestandteil von BL-009. Die vorbereitete PROD-Schemaangleichung gehört dagegen zum technischen Abschluss von BL-009.

## 10. Versionshistorie

| Version | Datum | Änderung |
|---|---|---|
| v0.1 | 20.11.2026 | Erstfassung des Ergebnisdokuments auf Basis von BL-009 v0.2 und den bestätigten Implementierungs-, Test- und Abnahmeergebnissen |
| v0.2 | 24.11.2026 | Git-Stand, Datenbankabgleich und vorbereitete PROD-Schemaangleichung, Layoutnacharbeit, aktualisierte Test- und Abnahmeergebnisse sowie offene Abschlussarbeiten ergänzt |
| v0.3 | 24.11.2026 | Git-Abschluss der Layoutnacharbeit, Build- und Deployment-Nachweise, Rückfallmöglichkeiten, DEV-Funktionstests und Betriebsprüfung sowie aktueller Dokumentationsstand und verbleibende PROD-Arbeiten ergänzt |
| v0.4 | 24.11.2026 | Ergänzende BUG-004-Korrektur und Frontend-Redeployment, aktuelle Git- und Gesamtteststände, Abgrenzung der wiederholten Prüfungen sowie ESLint-Restbefund und gemeinsamer Changelog-Stand ergänzt; fachliche BL-009-Anforderungen unverändert |
