# Installationsanleitung

## Voraussetzungen

- Redmine 4.0 oder höher
- Ruby 2.6 oder höher
- Rails 5.2 oder höher

## Installation

1. **Plugin kopieren**
   ```bash
   cd /path/to/redmine/plugins
   cp -r redmine_devops .
   ```

2. **Abhängigkeiten installieren**
   Das Plugin verwendet nur Standard-Ruby-Bibliotheken (net/http, json, uri), die bereits in Redmine enthalten sind.

3. **Datenbank-Migrationen ausführen**
   ```bash
   cd /path/to/redmine
   rake redmine:plugins:migrate RAILS_ENV=production
   ```

4. **Redmine neu starten**
   ```bash
   # Je nach Setup:
   sudo systemctl restart redmine
   # oder
   touch tmp/restart.txt
   ```

5. **Plugin aktivieren**
   - Gehe zu Administration → Plugins
   - Das Plugin sollte jetzt sichtbar sein
   - Aktiviere das DevOps-Modul in den Projekteinstellungen

## Konfiguration

### GitHub

1. Erstelle einen GitHub Personal Access Token:
   - Gehe zu GitHub → Settings → Developer settings → Personal access tokens
   - Erstelle einen neuen Token mit den Berechtigungen: `repo`, `read:org`

2. In Redmine:
   - Projekteinstellungen → DevOps → GitHub
   - Aktivieren
   - Token eingeben
   - Owner/Organisation und Repository-Name eingeben

### GitLab

1. Erstelle einen GitLab Private Token:
   - Gehe zu GitLab → User Settings → Access Tokens
   - Erstelle einen Token mit den Berechtigungen: `api`, `read_repository`

2. In Redmine:
   - Projekteinstellungen → DevOps → GitLab
   - Aktivieren
   - Token und GitLab-URL eingeben
   - Project ID eingeben (findest du in der Projekt-URL)

### Jenkins

1. Erstelle einen Jenkins API Token:
   - Gehe zu Jenkins → Manage Jenkins → Manage Users
   - Wähle deinen Benutzer → Configure
   - Erstelle einen neuen API Token

2. In Redmine:
   - Projekteinstellungen → DevOps → Jenkins
   - Aktivieren
   - Benutzername, API Token und Jenkins-URL eingeben
   - Optional: Spezifischen Job-Namen eingeben

### Zabbix

1. In Redmine:
   - Projekteinstellungen → DevOps → Zabbix
   - Aktivieren
   - Benutzername, Passwort und Zabbix-URL eingeben

### UptimeKuma

1. Optional: Erstelle einen API Token:
   - Gehe zu UptimeKuma → Settings → API Token
   - Erstelle einen neuen Token

2. In Redmine:
   - Projekteinstellungen → DevOps → UptimeKuma
   - Aktivieren
   - UptimeKuma-URL eingeben
   - Optional: API Token eingeben (wenn Authentifizierung erforderlich)

## Verwendung

### Dashboard-Blöcke

Nach der Konfiguration kannst du Dashboard-Blöcke für die verschiedenen Services hinzufügen:
- Gehe zum Dashboard
- Klicke auf "Blöcke hinzufügen"
- Wähle die gewünschten DevOps-Blöcke aus

### Ticket-Commit-Verknüpfung

Das Plugin erkennt automatisch Ticket-Referenzen in Commit-Messages:
- Format: `#123` oder `PROJ-123`
- Die Verknüpfung erfolgt beim Synchronisieren der Commits

### Synchronisation

Führe regelmäßig die Commit-Synchronisation aus:

```bash
rake redmine:devops:sync_commits RAILS_ENV=production
```

Empfohlen: Als Cron-Job einrichten (z.B. alle 15 Minuten):
```bash
*/15 * * * * cd /path/to/redmine && rake redmine:devops:sync_commits RAILS_ENV=production
```

## Fehlerbehebung

### Plugin wird nicht geladen

- Prüfe die Redmine-Logs: `log/production.log`
- Stelle sicher, dass alle Dateien korrekt kopiert wurden
- Prüfe die Berechtigungen der Plugin-Dateien

### API-Verbindungsfehler

- Prüfe die API-Credentials in den Projekteinstellungen
- Verwende den "Verbindung testen"-Button
- Prüfe die Netzwerkverbindung zu den externen Services
- Prüfe Firewall-Regeln

### Dashboard-Blöcke zeigen keine Daten

- Stelle sicher, dass das DevOps-Modul im Projekt aktiviert ist
- Prüfe die Konfiguration der Services
- Prüfe die Berechtigungen des Benutzers

## Deinstallation

1. **Migrationen rückgängig machen**
   ```bash
   rake redmine:plugins:migrate NAME=redmine_devops VERSION=0 RAILS_ENV=production
   ```

2. **Plugin-Verzeichnis löschen**
   ```bash
   rm -rf /path/to/redmine/plugins/redmine_devops
   ```

3. **Redmine neu starten**

