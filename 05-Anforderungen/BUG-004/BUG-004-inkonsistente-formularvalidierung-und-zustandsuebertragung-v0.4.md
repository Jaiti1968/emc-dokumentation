# BUG-004 – Inkonsistente Formularvalidierung und Zustandsübertragung

**Projekt:** EMC Mitgliederverwaltung  
**Dokumenttyp:** Fehlerdokumentation / Umsetzungs- und Prüfergebnis  
**Dokumentversion:** v0.4 – PROD-Abschluss zur Dokumentfreigabe  
**Stand:** 09.12.2026  
**Betroffene Anwendung:** Frontend (React / Vite); Backend (Regressionstests und Dokumentation)  
**Produktversion:** PROD 1.3.0; DEV 1.3.0-SNAPSHOT  
**Umsetzungsstand:** DEV-Abnahme und PROD-Bereitstellung erfolgreich; gezielte PROD-Prüfung bei nächster regulärer Mitgliedsaufnahme vorgesehen  
**Abschlussstatus:** Abgeschlossen am 09.12.2026; Übernahme des Abschlussstatus in den zentralen Backlog noch ausstehend

---

## 1. Zweck und Abgrenzung

Dieses Dokument hält den im Rahmen von BUG-004 untersuchten und bearbeiteten Fehlerkomplex, die getroffenen fachlichen Festlegungen, die Frontend-Anpassungen und die bisherigen Prüfergebnisse fest. Es dient als Grundlage für die fachliche Freigabe und die anschließende Aktualisierung des zentralen Backlogs.

Ein eigenständiges BUG-004-Dokument lag vor dieser Fassung nicht vor. Deshalb beruht die Beschreibung des ursprünglichen Fehlerbilds auf den im Bearbeitungsverlauf festgehaltenen Beobachtungen und Tests; sie ist **keine nachträglich rekonstruierte, bereits genehmigte ursprüngliche Anforderungsspezifikation**.

BUG-004 betrifft die Neuanlage von Mitgliedern mit den Bereichen **Stammdaten**, **Kontakt** und **Mitgliedschaft** sowie kleinere Vereinheitlichungen des Bedienkonzepts beim Anlegen von Mitgliedern und Ehrungen. Die fachliche Überführung der Ehrungen insgesamt ist nicht Bestandteil von BUG-004.

## 2. Ausgangslage und Fehlerbild

Bei der Neuanlage eines Mitglieds werden Eingaben in mehreren Registerkarten erfasst, bevor der neue Datensatz gespeichert wird. Im Bearbeitungsverlauf wurden insbesondere folgende Probleme bzw. Lücken behandelt:

- Die Übertragung der Formularwerte in den übergeordneten Zustand der Anlegeseite war nicht durchgängig zuverlässig; insbesondere vollständig gelöschte Eingaben und Wechsel zwischen Registerkarten mussten korrekt erhalten bleiben.
- Die Formularvalidierung war nicht über alle drei Registerkarten hinweg mit der Freigabe der abschließenden Speicheraktion verknüpft. Ursprünglich wurde die Speicherfreigabe im Wesentlichen aus Vorname/Nachname bzw. Firmenname abgeleitet.
- Fehlermeldungen zu ungültigen Datumswerten unterschieden nicht ausreichend zwischen unvollständigem Format und kalendarisch unmöglichen Daten.
- Die Rückmeldung zur deaktivierten Speicheraktion war zunächst als separater Hinweis unter den Schaltflächen vorgesehen und bezog sich nur auf fehlende Namensangaben.
- Beschriftung und Ausrichtung der Aktionen zum Anlegen waren zwischen Mitgliedern und Ehrungen uneinheitlich.

## 3. Fachliche Festlegungen

### 3.1 Datenerfassung und Zustandsübertragung

Die Anlegeseite führt den übergreifenden Formularzustand. Änderungen in den drei Formularbereichen werden an die Anlegeseite übertragen, auch wenn ein Feld vollständig geleert wird. Ein Wechsel zwischen Registerkarten darf bereits erfasste Werte nicht verwerfen oder durch ältere Ausgangswerte überschreiben.

Bei der **Neuanlage** erfolgt kein automatisches Speichern auf dem Server. Der neue Datensatz wird erst durch **„Speichern“** angelegt. Das vorhandene Autosave-Verhalten beim Bearbeiten bestehender Datensätze bleibt davon getrennt.

### 3.2 Registerkarten

Vor der erstmaligen Anlage eines Mitglieds sind **Ehrungen**, **Datenschutz** und **Chorkleidung** nicht direkt bearbeitbar. Die Registerkarten sind deaktiviert und erhalten den Hinweis „Erst nach dem Anlegen des Mitglieds verfügbar“. Die Backend-Erzeugung initialer Datensätze für Datenschutz und Chorkleidung wird dadurch nicht geändert.

### 3.3 Vorbelegungen

Für die Neuanlage sind die Werte `mitgliedsstatusId = "4"` und `stimmeId = "6"` vorbelegt. Sie bleiben vom Benutzer änderbar. Die fachliche Bedeutung dieser IDs ist in diesem Dokument nicht erneut verifiziert; sie wird aus der bestehenden Anwendung übernommen.

### 3.4 Validierung und Speicherfreigabe

„Speichern“ ist nur aktiv, wenn die vorhandenen Validatoren für **Stammdaten**, **Kontakt** und **Mitgliedschaft** jeweils keine Fehler melden. Diese Prüfung ist unabhängig von der aktuell geöffneten Registerkarte. Optionale, leere Felder dürfen das Speichern nicht verhindern.

Die Regeln unterscheiden Personen und Firmen. Bei einer Person sind Vorname und Nachname erforderlich; bei einer Firma ist der Firmenname erforderlich, nicht aber ein Vorname. Der technische Feldschlüssel `nachname` bezeichnet bei Firmen den Firmennamen; `vorname` kann dort als Firmenzusatz verwendet werden.

### 3.5 Datumsprüfung

Ein nicht leeres Datum muss im Format **TT.MM.JJJJ** vollständig und kalendarisch gültig sein. Beispiele: `31.02.2026` und `29.02.2025` sind ungültig; `29.02.2024` ist gültig. Unvollständige Eingaben erhalten die Formatmeldung, kalendarisch unmögliche Werte die Meldung **„Bitte ein gültiges Datum eingeben“**. Die vorhandene Regel „Austritt darf nicht vor Eintritt liegen“ bleibt bestehen.

### 3.6 Bedienkonzept

- **„Mitglied anlegen“** und **„Ehrung anlegen“** bezeichnen Aktionen, die ein Erfassungsformular öffnen. Ein vorangestelltes Pluszeichen entfällt.
- **„Speichern“** übernimmt die Angaben bei einer Neuanlage; **„Abbrechen“** beendet die Erfassung ohne Anlage.
- Die beiden Aktionen stehen rechtsbündig, **„Abbrechen“ links von „Speichern“**.
- Beim Bearbeiten einer bestehenden Ehrung bleibt das bestehende Autosave-Konzept erhalten; dort wird kein zusätzliches Schaltflächenpaar „Abbrechen/Speichern“ eingeführt.

## 4. Technische Umsetzung

### 4.1 `CreateMemberPage.jsx`

Die Seite hält die Zustände `stammdaten`, `kontakt` und `mitgliedschaft`. Sie empfängt Formularänderungen über `onFormValuesChange`. Für die Stammdaten wird über die Zustandsvariable `stammdatenBearbeitet` festgehalten, ob der Benutzer bereits Eingaben im Stammdatenformular vorgenommen hat. Beim Aufruf von „Mitglied anlegen“ wird das Formular zunächst mit seinen Standardwerten angezeigt. Sobald das Stammdatenformular Änderungen an die Anlegeseite überträgt, setzt `handleStammdatenChange` diese Variable auf `true`. Beim Wechsel zwischen den Registerkarten bleibt der Zustand erhalten. So wird bei der erneuten Anzeige der Stammdaten die Validierung nicht wieder wie bei einem erstmals geöffneten, noch unberührten Formular behandelt. Das gilt auch dann, wenn zuvor eingegebene Werte wieder vollständig gelöscht wurden. Ein Registerkartenwechsel allein setzt die Variable nicht auf `true`.

Die Freigabe von „Speichern“ erfolgt über `validateMemberCreation(stammdaten, kontakt, mitgliedschaft)`. Die Funktion liefert die Fehlerlisten der drei Bereiche und den booleschen Wert `canCreate`. In der ursprünglichen Umsetzung blieben die lokalen Payload-Normalisierungen bestehen. Diese wurden nach dem DEV-Befund durch gemeinsame Payload-Funktionen ersetzt (Abschnitt 4.7).

Der bisherige Hinweistext unter den Aktionsschaltflächen wurde entfernt. Die Seite zeigt bei deaktiviertem „Speichern“ stattdessen einen Tooltip an. Der Tooltip ist auf einem umschließenden Element angebracht, da native deaktivierte Schaltflächen nicht in allen Browsern zuverlässig Tooltips anzeigen.

### 4.2 Formular-Komponenten

**`MemberStammdatenForm.jsx`**: Übertragung der aktuellen Formularwerte an die Anlegeseite; keine Rücksetzung auf veraltete Ausgangswerte im Create-Modus; keine automatische Speicherung bei Neuanlage; verzögerte Validierung mit bestehendem Stammdatenvalidator; Beibehaltung des Bearbeitungsstatus beim Registerkartenwechsel.

**`MemberContactForm.jsx`**: Entsprechende Zustandsübertragung und Unterbindung von Reset/Autosave im Create-Modus; verzögerte Validierung mit dem Kontaktvalidator. Auch vollständig gelöschte Werte werden übernommen.

**`MemberMembershipForm.jsx`**: Entsprechende Zustandsübertragung und Unterbindung von Reset/Autosave im Create-Modus; verzögerte Validierung mit dem Mitgliedschaftsvalidator. Dies betrifft auch Datumsfelder und Kontrollkästchen.

Die Verzögerung der feldbezogenen Validierungsanzeige beträgt in den bearbeiteten Formularen **500 ms**. Die übergreifende Freigabeprüfung der Anlegeseite wird dagegen anhand des jeweils übertragenen Zustands berechnet.

### 4.3 Gemeinsame Datumsvalidierung

In `dateHelpers.js` wird die Vollständigkeit eines Datums einschließlich kalendarischer Gültigkeit geprüft. In `validationHelpers.js` unterscheidet `validateCompleteDate` zwischen einem unvollständigen Format und einem formal vollständigen, aber unmöglichen Datum. Diese gemeinsame Hilfsfunktion wird von mehreren Formularvalidatoren verwendet; die Änderung ist daher nicht auf das Mitgliedschaftsformular beschränkt.

### 4.4 Testbare Freigabeprüfung

Neue Datei: **`src/utils/forms/validateMemberCreation.js`**.

Die Funktion ruft `validateStammdaten`, `validateKontakt` und `validateMitgliedschaft` auf und gibt die drei Fehlerlisten sowie `canCreate` zurück. Damit ist die Freigabelogik ohne React-Komponente, Navigation oder API-Aufrufe testbar.

### 4.5 Tooltip mit Fehlerzuordnung

Die Meldungen werden in `CreateMemberPage.jsx` nach dem Muster **„Registerkarte – Feldname: Fehlermeldung“** aufbereitet, beispielsweise:

```text
Kontakt – E-Mail: Bitte eine gültige E-Mail-Adresse eingeben
Mitgliedschaft – Eintritt: Bitte ein gültiges Datum eingeben
Mitgliedschaft – Austritt: Bitte ein gültiges Datum eingeben
```

Die Feldzuordnung umfasst die von den drei Validatoren verwendeten Felder. Die Bezeichnungen für Firmenzusatz und Firmenname passen sich dem Person/Firma-Modus an. Die Validatoren selbst werden für diese Darstellung nicht verändert.

### 4.6 Beschriftungen

Folgende sichtbare Texte wurden vereinheitlicht:

| Datei | Neue Beschriftung |
|---|---|
| `MembersPage.jsx` | „Mitglied anlegen“ |
| `CreateMemberPage.jsx` | „Mitglied anlegen“ |
| `MemberHonorsSection.jsx` | „Ehrung anlegen“ |
| `MemberHonorCreateDialog.jsx` | „Ehrung anlegen“ |

Die internen Komponenten- und Funktionsnamen bleiben unverändert.

### 4.7 Ergänzende Fehlerkorrektur nach DEV-Deployment am 24.11.2026

Bei P11 scheiterte die tatsächliche Mitgliedsneuanlage. Zwei POST-Anfragen an `/api/members` führten laut Backend-Protokoll um 15:11:14 und 15:11:42 zu einer `HttpMessageNotReadableException` mit `InvalidFormatException`: Das Geburtsdatum `15.06.1980` konnte nicht als `LocalDate` deserialisiert werden. Die Verarbeitung scheiterte vor dem Controller; es wurde kein Mitglied angelegt.

Ursache war die Übertragung der rohen Formularwerte über die lokalen Normalisierungsfunktionen in `CreateMemberPage.jsx`. Die geänderte Zustandsübertragung lieferte nicht mehr die bereits technisch aufbereiteten Werte. Die vorhandenen gemeinsamen Payload-Funktionen wurden bei der expliziten Neuanlage nicht verwendet. Auch Eintritt und Austritt waren von diesem strukturellen Problem betroffen.

Die lokalen Funktionen `normalizeStammdaten`, `normalizeKontakt` und `normalizeMitgliedschaft` wurden entfernt. Die Neuanlage verwendet nun dieselben Funktionen wie die bestehenden Speicherwege:

| Datei unter `src/utils/forms/payloads/` | Funktion |
|---|---|
| `stammdatenPayload.js` | `createStammdatenPayload()` |
| `contactPayload.js` | `createKontaktPayload()` |
| `membershipPayload.js` | `createMitgliedschaftPayload()` |

Die gemeinsame Stammdatenfunktion liefert bei fehlendem Geburtsdatum oder Firma/Organisation ausdrücklich `null` statt `""`. Diese Änderung betrifft auch AutoSave. Die Mitgliedschaftsfunktion überträgt optionale Datumswerte bereits als ISO-Datum oder `null` und Lookup-IDs als Zahlen.

| Ebene | Datum vorhanden | Optionales Datum fehlt |
|---|---|---|
| Formularzustand | `15.06.1980` | `""` |
| JSON-Payload | `"1980-06-15"` | `null` |
| Backend | `LocalDate` | `null` |
| Datenbank (DATE) | `1980-06-15` | SQL `NULL` |

Die technische Formatumwandlung erfolgt getrennt von der Formularvalidierung. Backend-Produktivcode, Datenbankschema und Infrastruktur wurden für diese Korrektur nicht geändert. Die technische Toleranz des Backends gegenüber leeren oder fehlenden JSON-Datumswerten ist keine Empfehlung für deren Verwendung im Frontend.

**Entwicklungsregel:** Wird dieselbe fachliche Datenstruktur über unterschiedliche Bedien- oder Speicherwege an das Backend übertragen, ist eine gemeinsame Payload-Funktion zu verwenden. Die Aufbereitung technischer Datenformate erfolgt getrennt vom Formularzustand und der Formularvalidierung.

Die Regel wurde im Frontend-Entwicklerhandbuch dokumentiert. Eine pauschale Überarbeitung anderer API-Aufrufe ist nicht Bestandteil dieser Korrektur. Die fachliche Prüfung zukünftiger Datumswerte bleibt BUG-002 zugeordnet.

## 5. Durchgeführte Prüfungen

### 5.1 Manuelle Browserprüfungen

Im Bearbeitungsverlauf wurden folgende Fälle erfolgreich geprüft bzw. vom Anwender als unauffällig bestätigt:

- Erhalt von Eingaben beim Wechsel zwischen Stammdaten, Kontakt und Mitgliedschaft.
- Übernahme vollständig gelöschter Felder, einschließlich Datumsfeldern.
- Erhalt ungültiger Eingaben zur anschließenden Korrektur.
- Validierungsanzeige nach Eingabe und erneutem Öffnen einer Registerkarte.
- Datumsfälle mit unmöglichem Kalendertag, Nicht-Schaltjahr und Schaltjahr.
- Aktivierung von „Speichern“ bei gültigen Angaben und Deaktivierung bei Fehlern in einer beliebigen Registerkarte.
- Tooltip mit mehreren Fehlermeldungen und eindeutiger Zuordnung von Registerkarte und Feld.
- Schaltflächenreihenfolge, Rechtsausrichtung und vereinheitlichte Beschriftungen.

**Historische Einschränkung (Stand 19.11.2026):** Diese Browserprüfungen sind manuelle Funktionskontrollen, kein dokumentierter vollständiger End-to-End-Test einer tatsächlichen Neuanlage mit anschließender Prüfung aller gespeicherten Datenbankwerte.

### 5.2 Automatisierte Tests

Historischer Testlauf am **19.11.2026**:

```text
Test Files  10 passed (10)
Tests       90 passed (90)
Duration    3.56s
```

Ausgeführt mit:

```powershell
npm run test -- --run
```

Der vorherige Stand lag bei **84 erfolgreichen Tests in 9 Testdateien**. Neu hinzugekommen sind **6 Tests** in `src/utils/forms/validateMemberCreation.test.js`:

1. Gültige Angaben erlauben die Anlage.
2. Fehlender Nachname verhindert die Anlage.
3. Ungültige E-Mail-Adresse verhindert die Anlage.
4. Ungültiges Eintrittsdatum verhindert die Anlage.
5. Austritt vor Eintritt verhindert die Anlage.
6. Eine Firma darf ohne Vornamen angelegt werden, wenn der Firmenname vorhanden ist.

Im Zuge der Datumsvalidierung wurden außerdem bestehende Testdateien um Fälle für unmögliche Daten und Schaltjahre ergänzt. Der abschließende Testlauf war vollständig erfolgreich.

### 5.3 Ergänzende automatisierte Regressionstests am 24.11.2026

Frontend: `src/pages/__tests__/CreateMemberPage.test.jsx` prüft die tatsächliche React-Anlegeseite mit gemockten API-Aufrufen. Sechs neue Tests sichern ISO-Datumswerte, leere optionale Datumswerte als `null`, den Wechsel Person/Firma, numerische Standard-IDs, die Sperre bei ungültigem Datum und das Leeren von Datumsfeldern über Registerkarten hinweg ab. Diese Tests ersetzen keine Prüfung gegen eine reale Datenbank.

| Testlauf | Ergebnis |
|---|---|
| Frontend vor ergänzender Korrektur | 112 Tests / 14 Dateien erfolgreich |
| Frontend nach Merge auf master | 118 Tests / 15 Dateien erfolgreich, 9,66 s |
| Backend `MemberControllerTest` | 15 Tests erfolgreich, BUILD SUCCESS |
| Backend vollständiger Lauf `mvn clean verify` | 170 Tests, 0 Fehler, 0 Fehlschläge, 0 übersprungen |

Backend: Acht zusätzliche MockMvc-Tests prüfen jeweils für POST der Mitgliedsneuanlage und PUT der Stammdaten ISO-Datum, explizites `null`, leeren String und fehlendes Geburtsdatum. Der Service ist gemockt. Die vollständige Maven-Schlussmeldung `BUILD SUCCESS` des Gesamtlaufs wurde nicht vorgelegt; die gemeldete Teststatistik ist fehlerfrei.

Der Frontend-Produktionsbuild mit Vite 6.4.6 war erfolgreich (172 Module, 2,84 s). `npm run lint` scheitert dagegen bereits beim Laden der ESLint-Konfiguration (siehe Abschnitt 8).

### 5.4 Lokale praktische Prüfung gegen DEV-Backend

| Fall | Prüfung | Ergebnis |
|---|---|---|
| L01 | Person mit Geburts-, Eintritts- und Austrittsdatum anlegen | 12/12 |
| L02 | Person ohne optionale Datumswerte anlegen | 10/10 |
| L03 | Wechsel Person/Firma und Anlage | 12/12 |
| L04 | Geburtsdatum über AutoSave ändern | 9/9 |
| L05 | Geburtsdatum über AutoSave leeren | 10/10 |
| L06 | Weitere Kontrolle der Speicherwege | Durch L01–L05 abgedeckt, nicht separat ausgeführt |
| L07 | Direkte SQL-Prüfung in DEV | Erfolgreich |

Die 53 manuellen Prüfpunkte wurden bestätigt. Die Testmitglieder bleiben in DEV bestehen.

L07: Die Spalten `tblMitglieder.Geburtsdatum`, `tblMitgliedschaft.Eintritt` und `tblMitgliedschaft.Austritt` sind vom Typ DATE und erlauben SQL NULL. Die direkte Abfrage in `emc_mitglieder_dev` ergab folgenden Endzustand:

| Mitglied | Nummer | PersonFirma | Geburt | Eintritt | Austritt | Status-ID | Stimme-ID |
|---|---|---:|---|---|---|---:|---:|
| BUG004-L01-20261124 | N1273 | 0 | NULL | 2025-01-01 | 2025-12-31 | 1 | 1 |
| BUG004-L02-20261124 | N1274 | 0 | NULL | NULL | NULL | 4 | 6 |
| BUG004-L03-20261124 | N1275 | 1 | NULL | 2025-01-01 | NULL | 4 | 6 |

Bei L01 wurde das Geburtsdatum zuvor geändert und anschließend geleert. Die SQL-Abfrage belegt den Endzustand, nicht die zwischenzeitlichen Datumswerte; diese wurden durch erneutes Laden im Browser geprüft.

### 5.5 Fachliche DEV-Abnahme am 24.11.2026

| Prüffall | Bestätigte Prüfpunkte | Ergebnis |
|---|---:|---|
| P01 Ausgangszustand | 9/9 | Bestanden |
| P02 Pflichtfelder Person | 6/6 | Bestanden |
| P03 Pflichtfelder Firma | 6/6 | Bestanden |
| P04 Zustandsübertragung | 7/7 | Bestanden |
| P05 Leeren von Eingabefeldern | 9/9 | Bestanden |
| P06 Registerkartenübergreifende Validierung | 9/9 | Bestanden |
| P07 Validierungshinweise | 9/9 | Bestanden |
| P08 Datumsvalidierung | 10/10 | Bestanden |
| P09 Eintritt/Austritt | 8/8 | Bestanden |
| P10 Abbruch der Neuanlage | 9/9 | Bestanden |
| P11 Mitglied anlegen (Wiederholungsprüfung) | 13/13 | Bestanden |
| P12.1 AutoSave: Geburtsdatum ändern | 7/7 | Bestanden |
| P12.2 AutoSave: Geburtsdatum leeren | 8/8 | Bestanden |
| P13 Einheitliches Bedienkonzept | 8/8 | Bestanden |
| **Gesamt** | **118/118** | **Bestanden** |

P01–P10 (82 Prüfpunkte) wurden vor der ergänzenden Korrektur bestätigt und nicht vollständig wiederholt. P11 scheiterte zunächst mit dem in Abschnitt 4.7 beschriebenen Fehler. Nach dem erneuten DEV-Deployment wurde das Mitglied `BUG004-Speichertest-20261124` mit Geburtsdatum 15.06.1980, Eintritt 01.01.2025, leerem Austritt und abweichenden Status-/Stimme-IDs erfolgreich angelegt. Die Daten waren nach vollständigem Neuladen vorhanden; die zusätzlichen Registerkarten waren verfügbar. P12 änderte das Geburtsdatum auf 20.07.1985 und leerte es anschließend; beide Zustände blieben nach Neuladen erhalten. P13 bestätigte die Beschriftungen und Schaltflächenanordnung bei Mitgliedern und Ehrungen.

Die Ergebnisse sind vom Anwender bestätigte manuelle Prüfungen. Für P12.2 wurde keine zusätzliche SQL-Abfrage durchgeführt; der SQL-NULL-Nachweis stammt aus L07.

## 6. Bewertung und Umsetzungsstand

BUG-004 ist lokal umgesetzt und in DEV fachlich geprüft. Der zunächst bei der tatsächlichen Anlage aufgetretene Fehler wurde korrigiert und die Wiederholungsprüfung bestanden. Die ursprüngliche Lücke der rein formularbezogenen Prüfung wurde durch tatsächliche Speicherprüfungen und Regressionstests adressiert.

Die fachliche DEV-Abnahme wurde am 24.11.2026 abgeschlossen. Am 09.12.2026 folgte die erfolgreiche PROD-Bereitstellung mit Release 1.3.0. Der Anwender stimmte dem Abschluss von BUG-004 auf Grundlage der DEV-Abnahme, der Regressionstests und der erfolgreichen PROD-Bereitstellung zu. Eine gezielte PROD-Prüfung der Mitgliedsneuanlage steht noch aus (siehe Abschnitt 7.6). Der Abschluss ist keine Aussage über die Fehlerfreiheit außerhalb des geprüften Umfangs.

## 7. Versions-, Git- und Deploymentstand

### 7.1 Git und Dokumentation der Anwendung

| Repository | Ergänzender Commit | Merge auf master |
|---|---|---|
| Frontend | `d0b6d24` | `80939e4` |
| Backend | `ab01adc` | `f71bcd6` |

Beide master-Stände wurden gepusht; die Arbeitsverzeichnisse waren sauber und mit origin/master synchron. Frontend `README.md` und `README_DEVELOPER.md` sowie Backend-README und Validierungskatalog wurden aktualisiert. Der Backend-Commit enthält ausschließlich Tests und Dokumentation; ein erneutes Backend-Deployment war daher nicht erforderlich.

### 7.2 DEV-Deployment

Das gemeinsame Änderungspaket BL-009 / BUG-004 wurde am 24.11.2026 als `1.3.0-SNAPSHOT` nach DEV gebracht. Nach dem P11-Befund wurde ausschließlich das DEV-Frontend neu gebaut und erneut bereitgestellt. Die Versionsnummer blieb unverändert.

| Merkmal | Ursprünglicher DEV-Stand | Korrigierter DEV-Stand |
|---|---|---|
| Lokales Frontend-Image | `14d7f37b6ecd` | `d902445242fc` |
| NAS-Frontend-Image | `29056a0b4f45` | `9e95ada21aa4` |
| DEV-Container | `84a6158a5745` | `ca1c62bc1eb7` |
| NAS-Tags | Archiv-Tag | `dev`, `1.3.0-SNAPSHOT` |

Build für linux/arm64 mit `NGINX_CONF=nginx-dev.conf`. Die neuen Build-Artefakte wurden lokal im Image anhand von Dateinamen und Größen kontrolliert (`index-CwwBbUiY.js`, `index-CZE9ibRR.css`). Ein Inhalts-Hashvergleich der einzelnen Assets wurde nicht vorgenommen. Die Abweichung der lokalen und NAS-Image-IDs wurde nicht abschließend untersucht.

Der neue TAR-Export wurde per SCP übertragen; Dateigröße 29.210.624 Bytes und SHA-256 stimmten lokal und NAS überein. Portainer-Redeployment ohne Re-pull, unveränderte Compose-Dateien. Der laufende DEV-Container verwendet das neue Image `sha256:9e95ada21aa45acd1b938ac8557905d04b4eb244c32fd2a9fe3499d263f6f22f`.

### 7.3 Sicherungen und Rückfallstand

Das alte lokale Image und das alte NAS-Image wurden mit `1.3.0-SNAPSHOT-2026-11-24_15-05` zusätzlich getaggt. Die bisherigen Übertragungsarchive wurden entsprechend umbenannt. Auf dem NAS liegen folgende Dateien:

| Pfad relativ zu `/volume1/docker/build/` | SHA-256 |
|---|---|
| `mitglieder-frontend-dev/image/emc-mitglieder-frontend-1.3.0-SNAPSHOT-2026-11-24_15-05.tar` | `be920b2ba2b18ad1787ab6f4b8bfd4be93009c6c3b691a22c6ab4b5410076b6a` |
| `mitglieder-frontend-dev/image/emc-mitglieder-frontend-1.3.0-SNAPSHOT.tar` | `50b2dda597f8f89b46f9ad8121d01735eaab63422f6773a5a2e096b4fdee5a10` |
| `archive/frontend/emc-mitglieder-frontend-1.3.0-SNAPSHOT-dev-2026-11-24_15-05.tar` | `11f98221d338fd8480253c766f7e15eab84cc7782d99026033f28b4917fbdebd` |

Das zentrale Archiv wurde um 20:39 Uhr erstellt (68 MB, Berechtigungen `rw-------`). Es enthält den zusätzlichen Archiv-Tag. Die praktische Wiederherstellung wurde nicht erprobt. Der archivierte ursprüngliche DEV-Stand enthält noch den P11-Fehler und ist kein fachlich freigegebener Stand.

### 7.4 Technische Prüfung und PROD-Abgrenzung

Der Smoke-Test nach Redeployment wurde mit 10/10 Prüfpunkten bestätigt: Browser-Neuladen, Anmeldung, Frontend-Version und neuer Build-Zeitpunkt, Backend-Version, DEV-Anzeige, Mitgliederliste, Mitgliedsdetail, Ehrungen und Uptime Kuma. Alle Monitore waren grün.

Beim DEV-Deployment am 24.11.2026 blieb PROD unverändert: Frontend `1.2.3`, Image `93a1d860a51b`, Container `af88ffc1ff9b`; Backend `1.2.1`. Zum damaligen Zeitpunkt war die PROD-Bereitstellung einschließlich der für BL-009 erforderlichen Schemaangleichung noch offen. Der aktuelle Stand ist nachfolgend dokumentiert.

### 7.5 PROD-Deployment und Git-Release am 09.12.2026

BUG-004 wurde gemeinsam mit BL-009 als Release `1.3.0` produktiv bereitgestellt.

| Merkmal | Backend | Frontend |
|---|---|---|
| Bisherige PROD-Version | `1.2.1` | `1.2.3` |
| Neue PROD-Version | `1.3.0` | `1.3.0` |
| Release-Commit | `b85a76a` | `81142fe` |
| Annotierter Git-Tag | `v1.3.0` | `v1.3.0` |
| NAS-Image-ID (Kurzform) | `88beac0072d3` | `55a19fb23c44` |
| Image-Tags | `prod`, `1.3.0` | `prod`, `1.3.0` |
| DEV-Version | `1.3.0-SNAPSHOT` | `1.3.0-SNAPSHOT` |

Die lokal erstellten Release-Artefakte wurden auf das NAS übertragen; die SHA-256-Prüfsummen stimmten überein. Das Backend-Image wurde auf dem NAS gebaut, das Frontend-Image aus dem TAR-Archiv importiert. Das Redeployment erfolgte über Portainer, Backend vor Frontend. Die Compose-Konfigurationen und die DEV-Umgebung blieben unverändert. Die tatsächlich verwendeten Images und der Betriebszustand der Container wurden kontrolliert.

Vor dem Software-Deployment wurde ein zusätzlicher MariaDB-Backup-Lauf durchgeführt. Die Integrität der komprimierten PROD-Sicherung wurde erfolgreich geprüft. Die bisherigen Softwarestände wurden für einen Rückfall gesichert.

| Sicherung | Ablage / Bezeichnung |
|---|---|
| PROD-Datenbank | `/backup/202612091400.emc_mitglieder_prod.sql.gz` im Backup-Container |
| Backend-JAR | `/volume1/docker/build/archive/backend/mitglieder-backend-1.2.1-prod-20261209.jar` |
| Frontend-Image | `/volume1/docker/build/mitglieder-frontend-prod/image/emc-mitglieder-frontend-1.2.3.tar` |
| Backend-Rollback-Tag | `emc-mitglieder-backend:rollback-prod-1.2.1` |
| Frontend-Rollback-Tag | `emc-mitglieder-frontend:rollback-prod-1.2.3` |

Eine praktische Wiederherstellung wurde nicht durchgeführt. BUG-004 benötigt keine Schemaänderung; die bestätigte PROD-Schemaangleichung für Ehrungen gehört zu BL-009. Die Sicherung vor dem Software-Deployment ist nicht als Sicherung vor dieser Schemaangleichung nachgewiesen.

Die allgemeine PROD-Funktionsprüfung wurde mit 11/11 Prüfpunkten bestätigt. Anmeldung, Versionsanzeige, Mitgliederübersicht, Mitgliederdetails, Ehrungsverwaltung, bestehende Mitgliederfunktionen und Reporting waren erfolgreich. Beide PROD-Monitore in Uptime Kuma waren grün. Die Backend-Datenbankverbindung wurde erfolgreich aufgebaut. Die gezielte Mitgliedsneuanlage war nicht Bestandteil dieser bestätigten PROD-Prüfung.

Nach der PROD-Funktionsprüfung wurden die Release-Commits und annotierten Tags in beiden Repositories veröffentlicht. Beide Arbeitsverzeichnisse waren sauber und mit `origin/master` synchronisiert.

Die ausführlichen gemeinsamen Deployment-Nachweise sind im `BL-009-ehrungen-Ergebnisdokument-v0.5.md` und im zentralen `CHANGELOG.md` (Eintrag vom 09.12.2026) dokumentiert.

### 7.6 Abschlussentscheidung und nachgelagerte PROD-Prüfung

Die fachliche DEV-Abnahme (118/118 Prüfpunkte, mit den in Abschnitt 5.5 genannten Einschränkungen), die automatisierten Regressionstests (Abschnitt 5.3) und die erfolgreiche PROD-Bereitstellung bilden die Grundlage für den Abschluss am 09.12.2026. Die gemeldeten 170 Backend-Tests ohne Testfehler und 118 erfolgreichen Frontend-Tests stammen aus dem dokumentierten Teststand vom 24.11.2026; ein erneuter vollständiger Testlauf am PROD-Deployment-Tag wird hier nicht behauptet.

Seit der Produktivsetzung wurde noch kein Mitglied regulär über die Webanwendung neu angelegt. Der Anwender hat am 09.12.2026 zugestimmt, auf künstliche PROD-Testmitglieder zu verzichten und die gezielte Prüfung bei der nächsten regulären Mitgliedsaufnahme nachzuholen. Eine Mitgliedslöschung über die Webanwendung ist derzeit nicht implementiert.

Für die nachgelagerte Prüfung sind anhand der tatsächlich benötigten Eingaben folgende Kontrollen vorgesehen:

- Formularwerte und Speicherfreigabe bei Registerkartenwechsel kontrollieren.
- Reguläre Mitgliedsneuanlage erfolgreich abschließen; vorhandene beziehungsweise fehlende optionale Datumswerte entsprechend dem tatsächlichen Aufnahmefall berücksichtigen.
- Gespeicherte Angaben nach erneutem Laden kontrollieren und das Ergebnis mit Datum dokumentieren.

Nicht vorkommende Sonderfälle werden nicht als geprüft ausgewiesen. Bei einem erneuten Fehler ist BUG-004 erneut zu bewerten. Die nachgelagerte Prüfung bleibt ein offener Folgepunkt, verhindert aber nach der abgestimmten Entscheidung nicht den Abschluss von BUG-004.

## 8. Offene Punkte und Dokumentationsentscheidungen

- Gemeinsames `CHANGELOG.md` wurde um die PROD-Bereitstellung ergänzt; Abschnitt Documentation nach Abschluss der Dokumentationsarbeiten vervollständigen.
- BL-009-Ergebnisdokument v0.5 wurde übernommen.
- Zentralen Backlog auf Abgeschlossen mit Abschlussdatum 09.12.2026 aktualisieren und die nachgelagerte PROD-Prüfung nachvollziehbar festhalten.
- Dokumentversion v0.4 zur Übernahme abstimmen; Dokumentationsänderungen anschließend gemeinsam committen und pushen.
- PROD im laufenden Betrieb beobachten; gezielte Mitgliedsneuanlage bei nächster regulärer Aufnahme prüfen.
- Wiederherstellbarkeit der Sicherungen praktisch prüfen; bisher keine Wiederherstellungsprobe nachgewiesen.

### 8.1 Separater technischer Befund: ESLint

`npm run lint` scheitert vor der eigentlichen Quellcodeprüfung mit `TypeError: Cannot read properties of undefined (reading 'recommended')` in `eslint.config.js` (Zeile 13). Die Konfiguration verwendet `reactHooks.configs.flat.recommended`, das bei der installierten Version `eslint-plugin-react-hooks` 5.2.0 nicht vorhanden ist. ESLint und `@eslint/js` liegen in Version 9.39.4 vor.

Die Git-Historie weist auf die Abhängigkeitsänderung im Commit `861d2d1` vom 15.05.2026 im Zusammenhang mit Vitest hin: Die Hooks-Version wurde von ^7.1.1 auf ^5.0.0 reduziert, ohne die ESLint-Konfiguration entsprechend anzupassen. Ein historischer erfolgreicher oder fehlgeschlagener Lint-Lauf ist nicht nachgewiesen. Der Befund ist daher wahrscheinlich älter als BUG-004, sein genauer Beginn bleibt ungeklärt.

Es wurde keine ESLint-Korrektur im Rahmen von BUG-004 vorgenommen. Der Befund wird separat unter BUG-005 geführt. Die Wiederherstellung der Lint-Funktion und die anschließende Prüfung tatsächlicher Codebefunde bleiben offen. Ein erfolgreicher Build oder Testlauf ersetzt die fehlende Lint-Prüfung nicht.

## 9. Freigabevermerk

**Dokumentstatus:** v0.4 – zur Abstimmung und Übernahme in EMC-DOKUMENTATION.  
**Fachliche DEV-Abnahme:** Am 24.11.2026 erfolgreich bestätigt (118/118 Prüfpunkte; siehe Abschnitt 5.5).  
**Technische DEV-Prüfung nach Redeployment:** Erfolgreich (10/10).  
**Deployment nach PROD:** Am 09.12.2026 erfolgreich, Release 1.3.0.  
**Allgemeine PROD-Funktionsprüfung:** Erfolgreich (11/11).  
**Gezielte PROD-Prüfung der Mitgliedsneuanlage:** Offen; bei nächster regulärer Mitgliedsaufnahme.  
**Abschluss BUG-004:** 09.12.2026, mit Zustimmung des Anwenders.  
**Backlog-Aktualisierung und Dokumentfreigabe v0.4:** Noch ausstehend.

### Versionshistorie

| Version | Stand | Inhalt |
|---|---|---|
| v0.2 | 19.11.2026 | Ursprüngliches Fehlerbild, fachliche Festlegungen, lokale Umsetzung und Prüfung |
| v0.3 | 24.11.2026 | DEV-Befund P11, ergänzende Payload-Korrektur, Regressionstests, erneutes Deployment, DEV-Abnahme und offene Punkte |
| v0.4 | 09.12.2026 | PROD-Deployment und Git-Release 1.3.0, Sicherungs- und Rückfallnachweise, Abschlussentscheidung und nachgelagerte PROD-Prüfung ergänzt |
