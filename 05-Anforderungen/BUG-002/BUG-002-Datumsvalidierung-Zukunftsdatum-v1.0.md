# BUG-002 – Fachliche Validierung zukünftiger Datumswerte

**Dokumentversion:** 1.0  
**Stand:** 12.11.2026  
**Status:** Zurückgestellt (Fehler weiterhin offen)  
**Entscheidung zur Zurückstellung:** 12.11.2026

---

# Fehlerbeschreibung

Im React-Frontend der EMC-Mitgliederverwaltung kann bei einem Mitglied ein **Geburtsdatum in der Zukunft** eingegeben und gespeichert werden.

Ein zukünftiges Geburtsdatum ist fachlich ungültig und muss abgewiesen werden.

Der Fehler wurde bei den Funktionstests zur Datenmigration **BL-027** in der lokalen Entwicklungsumgebung gegen die DEV-Datenbank festgestellt.

Zusätzliche Beobachtungen:

- Beim **Datenschutzdatum** ist bereits eine Prüfung auf zukünftige Werte vorhanden.
- Im Bereich **Chorkleidung** ist die Zukunftsprüfung teilweise vorhanden. Ob die bestehenden Regeln fachlich richtig sind, ist noch offen.
- Ein zukünftiges **Eintrittsdatum** kann fachlich sinnvoll sein; die konkrete Regel ist noch zu klären.
- Ein zukünftiges **Austrittsdatum** ist fachlich sinnvoll, etwa bei einem angekündigten Austritt zum Jahresende.

Diese Beobachtungen bedeuten nicht, dass alle genannten Felder fehlerhaft sind.

---

# Entscheidung zur Zurückstellung

BUG-002 wird bis zum Abschluss der funktionalen Ablösung der ACCESS-Mitgliederverwaltung zurückgestellt.

ACCESS wird weiterhin produktiv für noch nicht vollständig in die neue EMC-Mitgliederverwaltung übernommene Arbeitsbereiche genutzt, insbesondere **Ehrungen** und **Funktionen**. Die Überführung des Bereichs **Verteiler** steht ebenfalls noch aus.

Die ACCESS-Anwendung und die neue Mitgliederverwaltung greifen auf dieselbe produktive MariaDB-Datenbank zu. Während des Parallelbetriebs sollen im Rahmen von BUG-002 **keine zusätzlichen fachlichen Datumsvalidierungen in ACCESS** und **keine neuen gemeinsamen Datenbankbeschränkungen mit möglichen Auswirkungen auf ACCESS** eingeführt werden.

Die vollständige fachliche Bewertung der Datumsfelder und die technische Umsetzung von BUG-002 erfolgen erst nach Abschluss der ACCESS-Ablösung. Die erforderlichen Prüfungen sollen dann in der neuen Mitgliederverwaltung (Frontend und Backend) umgesetzt werden.

**Der Geburtsdatumsfehler bleibt bis dahin bekannt und ungelöst.** Die Zurückstellung ist eine Priorisierungsentscheidung und keine fachliche Freigabe zukünftiger Geburtsdaten.

**Voraussetzung für die Wiederaufnahme:** Die für die reguläre Datenpflege erforderlichen ACCESS-Funktionen sind in die neue Mitgliederverwaltung übernommen und ACCESS wird für diese Pflege nicht mehr benötigt.

---

# Ursache

Noch nicht abschließend untersucht.

Zu prüfen ist insbesondere, ob die Validierung des Geburtsdatums im neuen Frontend fehlt, nicht aufgerufen wird oder beim Speichern umgangen werden kann. Eine technische Bestandsaufnahme des neuen Frontends und Backends erfolgte im Rahmen dieser Teiluntersuchung noch nicht.

---

# Fachlicher Prüfpunkt – alle Datumsfelder

**Sämtliche fachlichen Datumsfelder der EMC-Mitgliederverwaltung** sind systematisch darauf zu prüfen, ob ein Datum in der Zukunft zulässig ist.

Für jedes Feld ist festzuhalten:

- Fachliche Bedeutung des Datumsfeldes.
- Ob zukünftige Datumswerte **zulässig**, **unzulässig** oder **nur unter bestimmten Bedingungen zulässig** sind.
- Welche Validierung derzeit in ACCESS, Frontend und gegebenenfalls Backend besteht.
- Ob die tatsächliche Validierung der festgelegten fachlichen Regel entspricht.
- Ob eine Anpassung erforderlich ist und in welchem System sie umgesetzt werden muss.

Die Prüfung umfasst auch Datumsfelder, die derzeit ausschließlich in ACCESS oder direkt in Tabellen bearbeitet werden können, insbesondere die im Rahmen von BL-027 migrierten Felder. Bei Wiederaufnahme ist der dann aktuelle Anwendungsumfang maßgeblich.

**Bereits bekannte fachliche Einordnung:**

| Datumsfeld / Bereich | Vorläufige Einordnung |
|---|---|
| Geburtsdatum | Zukunft unzulässig; bestätigter Fehler |
| Eintrittsdatum | Zukunft grundsätzlich denkbar; fachliche Regel klären |
| Austrittsdatum | Zukunft zulässig, z. B. Austritt zum Jahresende |
| Datenschutzdatum | Zukunftsprüfung vorhanden; Regel und Umsetzung prüfen |
| Chorkleidung | Teilweise Zukunftsprüfung vorhanden; Fachlichkeit prüfen |
| Übrige fachliche Datumsfelder | Einzeln prüfen und bewerten |

Die fachliche Prüfung ist von der technischen Umstellung der Datenbankspalten von `DATETIME` auf `DATE` in BL-027 zu trennen. Die bestehende `LocalDate`-Verarbeitung im Backend bleibt erhalten.

---

# Bisherige Untersuchung ACCESS

**Untersuchungsdatum:** 12.11.2026  
**Umfang:** Teiluntersuchung, keine vollständige Validierungsinventur

## Technische Ausgangssituation

Die ACCESS-Anwendung verwendet über ODBC verknüpfte Tabellen der produktiven MariaDB-Datenbank `emc_mitglieder_prod`. Die Untersuchung des ACCESS-Frontends erfolgte an einer Sicherungskopie, deren Tabellenverknüpfungen weiterhin auf PROD zeigten. Es wurden keine Datensatzänderungen als Teil der Untersuchung beauftragt oder durchgeführt.

## Bestand der Datumsfelder

Die Auswertung der ACCESS-Tabellendefinitionen ergab **18 Felder vom ACCESS-Typ Datum/Uhrzeit in neun Tabellen**. Nach Auskunft des Anwenders sind `tblDatenschutz2` (ein Datumsfeld) und `tblFunktionen2` (zwei Datumsfelder) nicht mehr benötigte Altbestände und liegen nicht auf dem NAS. Sie werden für diese Bestandsaufnahme ausgeklammert.

Es verbleiben **15 Datumsfelder in sieben Tabellen**:

| Tabelle | Datumsfelder | Anzahl |
|---|---|---:|
| `tblAllgemein_FT` | `Bezugsdatum`, `TerminkalenderDatumSelektiert` | 2 |
| `tblChorkleidung` | `UebergabeAm`, `DatumAnteil`, `RueckgabeAm`, `Kaufdatum`, `SommerkleidungErhalten`, `SommerkleidungRueckgabe` | 6 |
| `tblDatenschutz` | `DatumDatenschutz` | 1 |
| `tblEhrungen` | `EhrungenTermin` | 1 |
| `tblFunktionen` | `FunktionenTerminvon`, `FunktionenTerminbis` | 2 |
| `tblMitglieder` | `Geburtsdatum` | 1 |
| `tblMitgliedschaft` | `Eintritt`, `Austritt` | 2 |
| **Gesamt** | | **15** |

Die fachliche Bedeutung und die Validierungsregeln dieser Felder wurden nicht vollständig untersucht. Die Zuordnung zu den 14 im Rahmen von BL-027 auf MariaDB-`DATE` umgestellten Feldern wurde nicht verifiziert; die Zahlen sind daher nicht gleichzusetzen.

## Geburtsdatum bei Neuanlage: `frmMitglied_anlegen`

- Steuerelement `txtGeburtsdatum`: ungebunden; keine Gültigkeitsregel und keine Ereignisprozeduren am Steuerelement.
- Die Schaltfläche zum Speichern ruft `cmdSpeichern_Click()` auf.
- Diese Prozedur schreibt `Geburtsdatum` mittels SQL-`INSERT` in `tblMitglieder` und enthält **keinen Vergleich mit dem aktuellen Datum**.
- Auch `Eintritt` und `Austritt` werden dort ohne erkennbare Zukunftsprüfung verarbeitet.
- Eine vollständige Prüfung sämtlicher übriger Formular- und Datenbankregeln wurde nicht vorgenommen.

## Geburtsdatum bei Bearbeitung: `frmMitglied_bearbeiten`

- Steuerelement `txtGeburtsdatum`: gebunden an `Geburtsdatum`; keine Gültigkeitsregel und keine Ereignisprozeduren am Steuerelement.
- Die Datensatzquelle des Formulars ist eine Abfrage unter anderem über `tblMitglieder` und `tblMitgliedschaft`.
- Die vorgelegten VBA-Prozeduren `cmdBeenden_Click()` und `Form_Close()` schließen das Formular bzw. aktualisieren die Mitgliederliste; sie enthalten keine Datumsvalidierung.
- Nach Prüfung durch den Anwender sind auf Formularebene keine Ereignisse hinterlegt.
- Eine Zukunftsprüfung wurde in den untersuchten ACCESS-Komponenten **nicht festgestellt**.

## Grenzen der Untersuchung

Die bisherige Prüfung belegt **nicht**, dass sämtliche ACCESS-Formulare oder die MariaDB-Datenbank grundsätzlich keine Datumsvalidierungen enthalten. Weitere Formulare, VBA-Module, Tabellenbeschränkungen und der tatsächliche Speicherversuch eines zukünftigen Datums wurden nicht vollständig untersucht bzw. nicht durchgeführt.

Nach Erinnerung des bisherigen ACCESS-Entwicklers wurden dort grundsätzlich keine besonderen Datumsprüfungen eingebaut. Dies ist als Auskunft und nicht als vollständiger technischer Nachweis zu verstehen.

**Zwischenergebnis:** In den konkret untersuchten Komponenten für die Neuanlage und Bearbeitung von Geburtsdaten wurde keine ACCESS-seitige Zukunftsprüfung gefunden. Die ACCESS-Untersuchung wird wegen der Zurückstellung vorerst nicht fortgesetzt.

---

# Umsetzung

**Zurückgestellt; keine Code- oder Datenbankänderungen im Rahmen von BUG-002.**

Nach der fachlichen Prüfung sind die notwendigen Korrekturen festzulegen. Für das Geburtsdatum ist sicherzustellen, dass ein zukünftiger Wert nicht gespeichert werden kann.

Bei Wiederaufnahme sind zunächst alle dann vorhandenen fachlichen Datumsfelder einschließlich der übernommenen Bereiche Ehrungen und Funktionen zu erfassen und fachlich zu bewerten. Erst nach Freigabe der Regeln werden konkrete Änderungen und Tests in Frontend und Backend festgelegt.

Die im Rahmen von BL-027 etablierte `LocalDate`-Verarbeitung und die Umstellung der betreffenden MariaDB-Spalten von `DATETIME` auf `DATE` werden durch BUG-002 nicht rückgängig gemacht.

---

# Ergebnis

Noch keine Fehlerbehebung. Die Teiluntersuchung von ACCESS und die Entscheidung zur Zurückstellung sind dokumentiert. Die fachliche Gesamtbewertung, die technische Bestandsaufnahme der neuen Anwendung und die Qualitätssicherung bleiben offen.

---

# Dokumentation

Betroffene bzw. bei Wiederaufnahme zu prüfende Komponenten:

- React-Frontend (Formular- und Datumsvalidierung)
- Java-/Spring-Boot-Backend (serverseitige Validierung)
- ACCESS-Mitgliederverwaltung (bisherige Eingaberegeln als Vergleichsbasis; keine geplanten Änderungen)
- Gemeinsame MariaDB-Datenbank (Auswirkungen neuer Beschränkungen prüfen; derzeit keine Änderungen vorgesehen)

Die DEV-Datenmigration aus BL-027 ist funktional geprüft; BUG-002 wird separat bearbeitet.

Der Projektbacklog ist entsprechend auf **Zurückgestellt** zu aktualisieren. Changelog und Release-Dokumentation sind erst im Zusammenhang mit einer späteren Umsetzung zu prüfen.

---

# Abschlussbewertung

BUG-002 ist weiterhin offen, wird jedoch aufgrund der noch nicht abgeschlossenen ACCESS-Ablösung zurückgestellt. Der bestätigte fachliche Fehler beim Geburtsdatum ist nicht behoben.

```text
BUG-002
ZURÜCKGESTELLT
Entscheidung: 12.11.2026
Dokumentversion: 1.0
```
