# BUG-005 – ESLint im Frontend nicht ausführbar

**Status:** Offen  
**Priorität:** Mittel (Vorschlag)  
**Betroffener Bereich:** Frontend – Entwicklungsumgebung und Qualitätssicherung  
**Festgestellt am:** 24.11.2026  
**Festgestellt bei Version:** 1.3.0-SNAPSHOT

### Fehlerbeschreibung

Im Rahmen der abschließenden Qualitätssicherung für BL-009 und BUG-004 wurde festgestellt, dass die statische Codeprüfung des Frontends mittels ESLint nicht mehr ausführbar ist.

Der Aufruf

```powershell
npm run lint
```

bricht bereits beim Laden der ESLint-Konfiguration mit folgender Fehlermeldung ab:

```text
TypeError: Cannot read properties of undefined (reading 'recommended')
```

Betroffen ist die Datei `eslint.config.js`, insbesondere die Verwendung von:

```javascript
reactHooks.configs.flat.recommended
```

Die eigentliche Prüfung des Quellcodes findet nicht statt.

### Bisherige Ursachenanalyse

Die installierte Version `5.2.0` des Pakets `eslint-plugin-react-hooks` stellt die in der Konfiguration verwendete Struktur `configs.flat.recommended` nicht bereit.

Die Untersuchung der Git-Historie ergab, dass am 15.05.2026 mit Commit `861d2d1` im Zusammenhang mit der Einführung von Vitest mehrere Entwicklungsabhängigkeiten auf niedrigere Versionsstände umgestellt wurden. Darunter befanden sich auch ESLint und die zugehörigen Plugins.

Die ESLint-Konfiguration wurde dabei nicht entsprechend angepasst.

Es ist daher davon auszugehen, dass der Fehler bereits seit dieser Umstellung besteht. Der genaue Zeitpunkt des erstmaligen Auftretens ist jedoch nicht durch einen damaligen Testlauf belegt.

Ein ursächlicher Zusammenhang mit BL-009, BUG-004 oder dem späteren Vitest-Sicherheitsupdate wurde nicht festgestellt.

### Auswirkungen

- Die statische Codeprüfung des Frontends ist derzeit nicht verfügbar.
- Verstöße gegen konfigurierte ESLint-Regeln können nicht automatisiert erkannt werden.
- Die Qualitätssicherung des Frontend-Quellcodes ist dadurch unvollständig.
- Die automatisierten Vitest-Tests und der Frontend-Build sind weiterhin ausführbar.
- Funktionale Auswirkungen auf die laufende Anwendung in DEV oder PROD wurden nicht festgestellt.

### Zielsetzung

Die Funktionsfähigkeit von ESLint soll wiederhergestellt und die statische Codeprüfung als regulärer Bestandteil der Frontend-Qualitätssicherung etabliert werden.

### Vorgesehene Maßnahmen

1. Bestandsaufnahme der installierten ESLint-Abhängigkeiten und der vorhandenen Konfiguration.
2. Prüfung der Kompatibilität zwischen ESLint, den verwendeten Plugins und der Konfigurationsstruktur.
3. Anpassung der Konfiguration beziehungsweise gezielte Anpassung der erforderlichen Abhängigkeiten.
4. Prüfung, ob die bisher vorgesehenen Regeln weiterhin wirksam sind, insbesondere die Regeln für React Hooks und React Refresh.
5. Vollständige Ausführung der statischen Codeprüfung.
6. Analyse und Bewertung der dabei festgestellten Quellcodebefunde.
7. Festlegung der zukünftigen Einbindung von ESLint in den Entwicklungs-, Merge- und Deploymentprozess.
8. Aktualisierung der Frontend-Entwicklerdokumentation und gegebenenfalls der übergreifenden Teststrategie.

### Abnahmekriterien

- `npm run lint` ist ohne Konfigurations- oder Laufzeitfehler ausführbar.
- Die vorgesehenen ESLint-Regeln sind aktiv und werden nachweislich angewendet.
- Festgestellte Quellcodebefunde sind dokumentiert und bewertet.
- Der Umgang mit verbleibenden Fehlern und Warnungen ist festgelegt.
- Die vollständige Frontend-Testsuite ist weiterhin erfolgreich.
- Der Frontend-Build ist weiterhin erfolgreich.
- Die zukünftige Verwendung von ESLint im Entwicklungsprozess ist dokumentiert.

### Abgrenzung

BUG-005 dient zunächst der Wiederherstellung einer funktionsfähigen statischen Codeprüfung.

Eine umfassende Bereinigung sämtlicher möglicherweise vorhandener Quellcodebefunde ist nicht automatisch Bestandteil dieser Fehlerkorrektur. Über deren Bearbeitung wird nach der Bestandsaufnahme entschieden.

Ein pauschales Update sämtlicher Frontend-Abhängigkeiten ist nicht vorgesehen. Funktionale Änderungen an der Mitgliederverwaltung sowie Änderungen an Backend, Datenbank und Infrastruktur sind nicht Bestandteil von BUG-005.

Die Notwendigkeit eines DEV- oder PROD-Deployments ergibt sich aus den tatsächlich vorgenommenen Änderungen und ist im Rahmen der Bearbeitung gesondert zu bewerten.

### Bezug zu bestehenden Anforderungen und Dokumenten

- BL-015 – Teststrategie und Qualitätssicherung
- BUG-004 – Inkonsistente Formularvalidierung und Zustandsübertragung, Ergebnisdokument v0.3
- BL-009 – Ehrungen, Ergebnisdokument v0.4
- Gemeinsames `CHANGELOG.md`, Eintrag vom 24.11.2026
- Frontend `README_DEVELOPER.md`