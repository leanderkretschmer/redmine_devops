# Redmine DevOps Plugin

Ein umfassendes Redmine-Plugin zur Integration von DevOps-Tools wie GitHub, GitLab, Jenkins, Zabbix und UptimeKuma.

## Features

- **GitHub Integration**: Anzeige von Commits, Pull Requests, Issues und Workflows
- **GitLab Integration**: Anzeige von Commits, Merge Requests, Pipelines und Issues
- **Jenkins Integration**: Überwachung von Jobs und fehlgeschlagenen Builds
- **Zabbix Integration**: Anzeige von Hosts und Problemen
- **UptimeKuma Integration**: Überwachung von Monitoren und Status-Übersicht
- **Ticket-Commit-Verknüpfung**: Automatische Verknüpfung von Commits mit Redmine-Tickets
- **Dashboard-Blöcke**: Widgets für alle integrierten Services
- **Projektbezogene Konfiguration**: Jedes Projekt kann individuell konfiguriert werden

## Installation

1. Kopiere das Plugin-Verzeichnis nach `redmine/plugins/redmine_devops`
2. Führe die Migrationen aus:
   ```bash
   rake redmine:plugins:migrate RAILS_ENV=production
   ```
3. Starte Redmine neu

## Konfiguration

### GitHub

1. Gehe zu Projekteinstellungen → DevOps
2. Aktiviere GitHub
3. Gib deinen GitHub Personal Access Token ein
4. Konfiguriere Owner, Repository und Branch

### GitLab

1. Gehe zu Projekteinstellungen → DevOps
2. Aktiviere GitLab
3. Gib deinen GitLab Private Token ein
4. Gib die GitLab-URL und Project ID ein

### Jenkins

1. Gehe zu Projekteinstellungen → DevOps
2. Aktiviere Jenkins
3. Gib Benutzername, API Token und Jenkins-URL ein
4. Optional: Spezifischen Job-Namen eingeben

### Zabbix

1. Gehe zu Projekteinstellungen → DevOps
2. Aktiviere Zabbix
3. Gib Benutzername, Passwort und Zabbix-URL ein

### UptimeKuma

1. Gehe zu Projekteinstellungen → DevOps
2. Aktiviere UptimeKuma
3. Gib die UptimeKuma-URL ein
4. Optional: API Token für Authentifizierung

## Ticket-Commit-Verknüpfung

Das Plugin erkennt automatisch Ticket-Referenzen in Commit-Messages. Verwende das Format:
- `#123` für Tickets im aktuellen Projekt
- `PROJ-123` für Tickets in einem anderen Projekt

Die Verknüpfung erfolgt automatisch beim Synchronisieren der Commits.

## Synchronisation

Führe regelmäßig die Commit-Synchronisation aus:

```bash
rake redmine:devops:sync_commits RAILS_ENV=production
```

Dies kann auch als Cron-Job eingerichtet werden.

## Berechtigungen

Das Plugin fügt zwei Berechtigungen hinzu:
- **DevOps anzeigen**: Erlaubt das Anzeigen der DevOps-Informationen
- **DevOps verwalten**: Erlaubt die Konfiguration der DevOps-Einstellungen

## Entwicklung

### Struktur

- `app/controllers/`: Controller für alle Services
- `app/models/`: Datenmodelle
- `app/views/`: Views und Templates
- `lib/api_clients/`: API-Clients für externe Services
- `lib/redmine_devops/`: Plugin-Kern-Logik
- `db/migrate/`: Datenbank-Migrationen

### Tests

```bash
rake test:plugins:redmine_devops
```

## Lizenz

Dieses Plugin ist unter der MIT-Lizenz lizenziert.

## Support

Bei Fragen oder Problemen erstelle bitte ein Issue im GitHub-Repository.

