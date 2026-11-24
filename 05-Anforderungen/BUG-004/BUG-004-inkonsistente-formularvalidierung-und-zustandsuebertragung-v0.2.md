# BUG-004 – Inkonsistente Formularvalidierung und Zustandsübertragung

**Projekt:** EMC Mitgliederverwaltung  
**Dokumenttyp:** Fehlerdokumentation / Umsetzungs- und Prüfergebnis  
**Dokumentversion:** v0.2 – Entwurf zur fachlichen Abstimmung  
**Stand:** 19.11.2026  
**Betroffene Anwendung:** Frontend (React / Vite)  
**Geplante Produktversion:** 1.3.0-SNAPSHOT; spätere Freigabeversion 1.3.0  
**Umsetzungsstand:** Lokal umgesetzt und geprüft; noch nicht als Bestandteil dieses Änderungspakets nach DEV oder PROD ausgerollt  
**Backlog-Status:** Nach Freigabe dieses Dokuments abzugleichen und zu aktualisieren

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

Die Freigabe von „Speichern“ erfolgt über `validateMemberCreation(stammdaten, kontakt, mitgliedschaft)`. Die Funktion liefert die Fehlerlisten der drei Bereiche und den booleschen Wert `canCreate`. Die bestehenden Payload-Normalisierungen vor dem Aufruf von `createMember` bleiben bestehen.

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

**Einschränkung:** Diese Browserprüfungen sind manuelle Funktionskontrollen, kein dokumentierter vollständiger End-to-End-Test einer tatsächlichen Neuanlage mit anschließender Prüfung aller gespeicherten Datenbankwerte.

### 5.2 Automatisierte Tests

Letzter gemeldeter Lauf am **19.11.2026**:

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

## 6. Bewertung und noch ausstehende Schritte

**Aktueller Befund:** Die besprochenen Änderungen sind lokal umgesetzt. Die gemeldeten Browserprüfungen waren unauffällig, und alle 90 Frontend-Unit-Tests sind erfolgreich. Damit liegt eine Grundlage für die fachliche Freigabe der Umsetzung vor.

**Noch nicht als erledigt zu bewerten:**

- Fachliche Prüfung und Freigabe dieser Dokumentfassung.
- Abgleich und Aktualisierung des zentralen Backlog-Eintrags BUG-004 nach Dokumentfreigabe.
- Entscheidung, ob `README.md` und `README_DEVELOPER.md` im Frontend-Projekt bereits jetzt oder zusammen mit dem Themenbereich Ehrungen aktualisiert werden.
- Git-Commit und gegebenenfalls Merge der lokalen Änderungen.
- Gemeinsames Deployment des Änderungspakets mit Ehrungen nach DEV, dortige Prüfung und anschließende geregelte Übernahme nach PROD.

## 7. Versions- und Deploymentplanung

BUG-004 wird dem geplanten Änderungspaket **1.3.0-SNAPSHOT** zugeordnet. Die spätere freigegebene Produktversion ist **1.3.0**. Der Rollout erfolgt **gemeinsam mit den Änderungen zum Themenbereich Ehrungen**, zunächst nach DEV und nach entsprechender Prüfung nach PROD.

Dieses Dokument bestätigt **weder einen bereits erfolgten Git-Abschluss noch einen bereits erfolgten DEV-/PROD-Rollout**. Die Dokumentfreigabe und die Freigabe einer Produktversion sind getrennte Schritte.

## 8. Dokumentations- und Backlogentscheidungen

Für die weitere Bearbeitung ist folgende Reihenfolge vorgesehen:

1. BUG-004-Dokument v0.2 fachlich abstimmen; bei Bedarf überarbeiten und versioniert freigeben.
2. Danach den BUG-004-Eintrag in `BACKLOG.md` des Repositorys **EMC-DOKUMENTATION** aktualisieren.
3. Anschließend entscheiden, ob `README.md` und `README_DEVELOPER.md` im **Frontend-Projekt** bereits jetzt oder erst gemeinsam mit dem Abschluss des Themenbereichs Ehrungen aktualisiert werden.
4. Git-Abschluss und Deploymentplanung im Zusammenhang mit dem Gesamtpaket 1.3.0-SNAPSHOT / 1.3.0 durchführen.

**Noch offene Entscheidung:** Zeitpunkt der Aktualisierung der beiden Frontend-README-Dateien. In dieser Dokumentfassung wird keine Vorentscheidung getroffen.

## 9. Freigabevermerk

**Dokumentstatus:** Entwurf v0.2 – zur Abstimmung.  
**Fachliche Freigabe:** Ausstehend.  
**Abschluss BUG-004 im Backlog:** Ausstehend.  
**Deployment nach DEV / PROD:** Ausstehend.
