# 📊 GUIDE COMPLET - VOIR LES DONNÉES DANS GRAFANA

## ❌ PROBLÈME
Vous lancez les services mais Grafana n'affiche aucune donnée

## ✅ SOLUTION - ÉTAPES PAR ÉTAPES

---

## 🔴 ÉTAPE 0 : VÉRIFIER QUE DOCKER EST EN COURS D'EXÉCUTION

### Windows
1. **Ouvrir le menu Démarrer**
2. **Taper**: "Docker Desktop"
3. **Cliquer** pour lancer Docker Desktop
4. **Attendre** que l'icône Docker soit verte en bas à droite
5. **Attendre** 30-60 secondes que Docker soit complètement opérationnel

### Vérifier dans PowerShell
```powershell
docker ps
```

**Résultat attendu**: Vous devez voir une liste (même si elle est vide au départ)

---

## 🟢 ÉTAPE 1 : LANCER DOCKER COMPOSE (Prometheus + Grafana)

### Dans PowerShell
```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka"
docker-compose down -v
docker-compose up -d
```

**Attendez 30 secondes** - Cela télécharge et démarre les conteneurs

### Vérifier que ça a marché
```powershell
docker ps
```

**Vous devez voir:**
```
NAMES           STATUS              PORTS
prometheus      Up X seconds        0.0.0.0:9090->9090/tcp
grafana         Up X seconds        0.0.0.0:3000->3000/tcp
```

### Si vous voyez ça, c'est BON ✅
- ✅ Prometheus fonctionne
- ✅ Grafana fonctionne

---

## 🟢 ÉTAPE 2 : LANCER EUREKA SERVER

### Ouvrir un **NOUVEAU** terminal PowerShell

**TRÈS IMPORTANT**: Utilisez un **NOUVEAU** terminal PowerShell, ne fermez pas l'ancien

```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\eureka-server"
mvn clean package -DskipTests
java -jar target/eureka-server-0.0.1-SNAPSHOT.jar
```

**Attendez** jusqu'à voir:
```
Tomcat started on port(s): 8761
```

### Vérifier
Ouvrir dans le navigateur: http://localhost:8761

**Vous devez voir**: Une page Eureka Server avec "Instances currently registered with Eureka" (vide pour l'instant)

---

## 🟢 ÉTAPE 3 : LANCER SERVICE-VOITURE

### Ouvrir un **NOUVEAU** terminal PowerShell (3ème terminal)

```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\service-voiture"
mvn clean package -DskipTests
java -jar target/service-voiture-0.0.1-SNAPSHOT.jar
```

**Attendez** jusqu'à voir:
```
Tomcat started on port(s): 8081
```

**Puis attendez 5 secondes** pour l'enregistrement sur Eureka

### Vérifier
```
http://localhost:8081/actuator/health
```

**Vous devez voir**: `{"status":"UP"}`

### Vérifier sur Eureka
Aller à: http://localhost:8761

**Vous devez voir**: "SERVICE-VOITURE" dans "Instances"

---

## 🟢 ÉTAPE 4 : LANCER SERVICE-CLIENT

### Ouvrir un **NOUVEAU** terminal PowerShell (4ème terminal)

```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\service-client"
mvn clean package -DskipTests
java -jar target/service-client-0.0.1-SNAPSHOT.jar
```

**Attendez** jusqu'à voir:
```
Tomcat started on port(s): 8080
```

**Puis attendez 5 secondes** pour l'enregistrement sur Eureka

### Vérifier
```
http://localhost:8080/actuator/health
```

**Vous devez voir**: `{"status":"UP"}`

### Vérifier sur Eureka
Aller à: http://localhost:8761

**Vous devez voir**:
- SERVICE-VOITURE ✅
- SERVICE-CLIENT ✅

---

## 🟡 ÉTAPE 5 : VÉRIFIER PROMETHEUS

### Dans le navigateur
```
http://localhost:9090
```

### Aller à: Status → Targets

**Vous devez voir**:
```
service-client   UP    (host.docker.internal:8080)
service-voiture  UP    (host.docker.internal:8081)
```

⚠️ **Si vous voyez "DOWN"**: Les services Java ne répondent pas
- Vérifier qu'ils sont bien lancés dans les terminaux

---

## 🟡 ÉTAPE 6 : CONFIGURER GRAFANA

### Ouvrir Grafana
```
http://localhost:3000
```

### Login
- **User**: admin
- **Password**: admin

### Vérifier la datasource Prometheus
1. **Cliquer** sur l'icône engrenage (⚙️) en bas à gauche
2. **Cliquer** sur "Data Sources"
3. **Vous devez voir** "Prometheus"
4. **Cliquer** dessus
5. **Voir** "Status: Green" ou "✓ 200 OK"

✅ **Si vous voyez ça, Prometheus est connecté**

---

## 🟢 ÉTAPE 7 : CRÉER UN DASHBOARD DANS GRAFANA

### Créer un nouveau dashboard
1. **Cliquer** sur "+" en haut à gauche
2. **Cliquer** sur "Dashboard"
3. **Cliquer** sur "Add new panel"

### Ajouter le 1er Panneau - CPU Usage
1. **Dans la zone "Metric"**, entrer:
   ```
   sum(rate(process_cpu_usage[1m])) by (service) * 100
   ```

2. **Cliquer** sur le petit oeil 👁️ pour voir les données

3. **Vous devez voir** une courbe qui monte et qui descend

4. **Cliquer** sur "Apply"

5. **Mettre le titre**: "CPU Usage (%)"

### Ajouter le 2ème Panneau - Memory
1. **Cliquer** sur "Add new panel"
2. **Entrer la métrique**:
   ```
   sum(process_resident_memory_bytes) by (service) / 1024 / 1024
   ```
3. **Mettre le titre**: "Memory (MB)"
4. **Cliquer** sur "Apply"

### Ajouter le 3ème Panneau - Request Rate
1. **Cliquer** sur "Add new panel"
2. **Entrer la métrique**:
   ```
   sum(rate(http_requests_total[1m])) by (service)
   ```
3. **Mettre le titre**: "Request Rate (req/s)"
4. **Cliquer** sur "Apply"

### Sauvegarder le Dashboard
1. **Cliquer** sur "Save" en haut à droite
2. **Entrer le nom**: "Performance Tests"
3. **Cliquer** sur "Save"

✅ **MAINTENANT VOUS DEVEZ VOIR LES DONNÉES DANS GRAFANA**

---

## 🔵 ÉTAPE 8 : LANCER JMETER POUR GÉNÉRER DE LA CHARGE

### Lancer JMeter
```powershell
& "C:\Users\mousaab\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat"
```

### Charger le plan de test
1. **File** → **Open**
2. **Naviguer** vers: `C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka`
3. **Sélectionner**: `test_plan.jmx`
4. **Cliquer** sur "Open"

### Configurer le test (pour 10 utilisateurs)
1. **Chercher** "Load Test - 10 utilisateurs"
2. **Clic droit** → **Edit**
3. **Vérifier**:
   - Number of Threads: **10**
   - Ramp-Up Period (seconds): **20**
   - Loop Count: **50**
4. **Cliquer** sur "Save"

### Lancer le test
1. **Cliquer** sur le bouton ▶️ (Run) en haut
2. **Ou** appuyez sur **Ctrl+R**

---

## ✨ RÉSULTAT FINAL

### Dans Grafana
**Aller à**: http://localhost:3000/d/performance-tests

**Vous devez VOIR EN TEMPS RÉEL**:
- 📈 **CPU** qui monte
- 💾 **Memory** qui augmente
- 📊 **Request Rate** qui monte
- ⏱️ **Response Time** qui augmente

### Exemple de ce que vous verrez
```
CPU Usage (%)           Memory (MB)         Request Rate (req/s)
  ↗ 15%                 ↗ 250MB             ↗ 50 req/s
     ↘ 10%                 ↘ 200MB            ↘ 30 req/s
        ↗ 20%                 ↗ 270MB            ↗ 80 req/s
```

---

## 🛠️ DÉPANNAGE

### Grafana affiche "No data" ou "No time series data to visualize"

**CAUSE 1**: Prometheus ne collecte pas les métriques
**SOLUTION**:
```powershell
# Vérifier que les services Java sont UP
http://localhost:9090/targets
```

**CAUSE 2**: Les services Java ne sont pas lancés
**SOLUTION**:
- Vérifier que les 2 services Java tournent
- Voir les 4 terminaux PowerShell

**CAUSE 3**: Les services ne répondent pas à /actuator/prometheus
**SOLUTION**:
```powershell
curl http://localhost:8080/actuator/prometheus
curl http://localhost:8081/actuator/prometheus
```

### Prometheus affiche "DOWN" pour les services

**CAUSE**: Les services Java ne sont pas accessibles

**SOLUTION**:
1. Vérifier qu'ils sont bien lancés: `http://localhost:8761`
2. Vérifier les ports: `netstat -ano | findstr :8080`
3. Relancer les services Java

### Docker Compose ne démarre pas

**CAUSE**: Docker n'est pas en cours d'exécution

**SOLUTION**:
1. Ouvrir Docker Desktop
2. Attendre 30 secondes
3. Relancer: `docker-compose up -d`

---

## 📋 RÉSUMÉ - COMMANDES ESSENTIELLES

### Terminal 1 (Docker)
```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka"
docker-compose up -d
docker ps
```

### Terminal 2 (Eureka)
```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\eureka-server"
mvn clean package -DskipTests
java -jar target/eureka-server-0.0.1-SNAPSHOT.jar
```

### Terminal 3 (Service-Voiture)
```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\service-voiture"
mvn clean package -DskipTests
java -jar target/service-voiture-0.0.1-SNAPSHOT.jar
```

### Terminal 4 (Service-Client)
```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\service-client"
mvn clean package -DskipTests
java -jar target/service-client-0.0.1-SNAPSHOT.jar
```

### Terminal 5 (JMeter)
```powershell
& "C:\Users\mousaab\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat"
```

---

## ✅ CHECKLIST FINALE

- [ ] Docker Desktop est en cours d'exécution
- [ ] Prometheus est UP: http://localhost:9090
- [ ] Grafana est UP: http://localhost:3000
- [ ] Eureka Server est en cours d'exécution: http://localhost:8761
- [ ] SERVICE-VOITURE est enregistré sur Eureka
- [ ] SERVICE-CLIENT est enregistré sur Eureka
- [ ] Prometheus voit les deux services (Status: UP)
- [ ] Dashboard Grafana créé et affiche des données
- [ ] JMeter lancé et test configuré
- [ ] Test en cours d'exécution et données visibles en temps réel ✨

---

**Vous êtes prêt! Suivez ces étapes dans l'ordre et vous verrez les données dans Grafana! 🎉**

---

*Dernière mise à jour: 3 janvier 2026*

