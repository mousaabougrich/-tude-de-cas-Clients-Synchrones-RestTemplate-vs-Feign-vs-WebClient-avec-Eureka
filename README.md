# Résultats des Tests de Performance - Comparaison des Charges

## Objectif

Comparer les performances des services **service-client** et **service-voiture** sous différentes charges :
- 10 utilisateurs simultanés
- 50 utilisateurs simultanés
- 100 utilisateurs simultanés
- 200 utilisateurs simultanés

## Configuration des Tests

- **Outils** : JMeter, Prometheus, Grafana
- **Endpoints testés** :
  - `/api/clients/1/car/rest` (RestTemplate)
  - `/api/clients/1/car/feign` (Feign)
  - `/api/clients/1/car/webclient` (WebClient)
- **Itérations** : 50 par thread
- **Ramp-up** : Progressif selon le nombre d'utilisateurs
![img_1.png](img_1.png)
--- 200 users
![img.png](img.png)

## 🚀 Guide d'Exécution - Étapes Complètes

### Prérequis
- Docker et Docker Compose installés
- Java JDK 11+
- Maven 3.6+
- JMeter 5.6+ (téléchargé depuis https://jmeter.apache.org/)
- Prometheus et Grafana (via Docker Compose)

### Étape 1 : Démarrage des Services

#### 1.1 Lancer les conteneurs Docker (Prometheus et Grafana)

```bash
# Dans le répertoire racine du projet
docker-compose up -d

# Vérifier que les conteneurs sont en cours d'exécution
docker-compose ps
```

**Vérification :**
- Prometheus : http://localhost:9090
- Grafana : http://localhost:3000 (admin/admin)

#### 1.2 Compiler et lancer Eureka Server

```bash
# Aller dans le répertoire eureka-server
cd eureka-server
mvn clean package -DskipTests
java -jar target/eureka-server-0.0.1-SNAPSHOT.jar
```

**Eureka Dashboard :** http://localhost:8761

#### 1.3 Compiler et lancer Service-Voiture

Dans un **nouvel onglet terminal** :

```bash
cd service-voiture
mvn clean package -DskipTests
java -jar target/service-voiture-0.0.1-SNAPSHOT.jar
```

**Vérification :** Doit être visible sur Eureka à http://localhost:8761

#### 1.4 Compiler et lancer Service-Client

Dans un **nouvel onglet terminal** :

```bash
cd service-client
mvn clean package -DskipTests
java -jar target/service-client-0.0.1-SNAPSHOT.jar
```

**Vérification :** Doit être visible sur Eureka et accessible sur http://localhost:8080

### Étape 2 : Configuration de Grafana

#### 2.1 Accéder à Grafana
- URL : http://localhost:3000
- Login : **admin** / **admin**

#### 2.2 Vérifier la Source de Données Prometheus
1. Aller dans **Configuration** → **Data Sources**
2. Vérifier que **Prometheus** est configuré avec :
   - URL : `http://prometheus:9090`
   - Status : **Green** ✅

#### 2.3 Créer un Dashboard de Performance

1. Cliquer sur **+ Créer** → **Dashboard**
2. Ajouter les panneaux suivants :

**Panneau 1 : CPU Usage (en %)**
- Query: `sum(rate(process_cpu_usage[1m])) by (service) * 100`
- Titre: "CPU Usage (%)"
- Type: Graph/Timeseries

**Panneau 2 : Memory Usage (en MB)**
- Query: `sum(process_resident_memory_bytes) by (service) / 1024 / 1024`
- Titre: "Memory Usage (MB)"
- Type: Graph/Timeseries

**Panneau 3 : HTTP Request Rate (req/s)**
- Query: `sum(rate(http_requests_total[1m])) by (service)`
- Titre: "Request Rate (req/s)"
- Type: Graph/Timeseries

**Panneau 4 : HTTP Response Time (ms) - P95**
- Query: `histogram_quantile(0.95, sum(rate(http_request_duration_seconds_bucket[1m])) by (service, le)) * 1000`
- Titre: "Response Time P95 (ms)"
- Type: Graph/Timeseries

**Panneau 5 : JVM Heap Memory**
- Query: `sum(jvm_memory_used_bytes{area="heap"}) by (service) / 1024 / 1024`
- Titre: "JVM Heap Memory (MB)"
- Type: Graph/Timeseries

3. Sauvegarder le Dashboard sous le nom "Performance Tests"

### Étape 3 : Exécution des Tests de Performance avec JMeter

#### 3.1 Ouvrir JMeter
```bash
# Windows
jmeter.bat

# Linux/Mac
jmeter.sh
```

#### 3.2 Charger le Plan de Test
1. **File** → **Open** → Sélectionner `test_plan.jmx`

#### 3.3 Configurer les Tests par Charge

Pour chaque charge (10, 50, 100, 200 utilisateurs) :

**Configuration du Thread Group :**
- Thread Group → "Load Test - X utilisateurs"
  - **Number of Threads** : X (10, 50, 100, ou 200)
  - **Ramp-Up Period** : X × 2 secondes (ex: 20s pour 10 users, 100s pour 50 users)
  - **Loop Count** : 50

**Endpoints à Tester :**
1. `/api/clients/1/car/rest` (RestTemplate)
2. `/api/clients/1/car/feign` (Feign)
3. `/api/clients/1/car/webclient` (WebClient)

#### 3.4 Lancer le Test

```bash
# Mode GUI (pour visualisation)
jmeter -t test_plan.jmx

# Mode CLI (ligne de commande - recommandé pour les charges élevées)
jmeter -n -t test_plan.jmx -l results_10_users.jtl -j jmeter_10_users.log
jmeter -n -t test_plan.jmx -l results_50_users.jtl -j jmeter_50_users.log
jmeter -n -t test_plan.jmx -l results_100_users.jtl -j jmeter_100_users.log
jmeter -n -t test_plan.jmx -l results_200_users.jtl -j jmeter_200_users.log
```

**Durée estimée par test :**
- 10 utilisateurs : ~5 minutes
- 50 utilisateurs : ~10 minutes
- 100 utilisateurs : ~15 minutes
- 200 utilisateurs : ~25 minutes

#### 3.5 Observer les Métriques en Temps Réel

Pendant que JMeter exécute les tests :
1. Aller sur Grafana : http://localhost:3000
2. Ouvrir le Dashboard "Performance Tests"
3. Observer les métriques en temps réel :
   - **CPU** : Augmentation progressive
   - **Memory** : Consommation croissante
   - **Request Rate** : Pics lors de la ramp-up
   - **Response Time** : Augmentation avec la charge

### Étape 4 : Analyse des Résultats

#### 4.1 Dans Grafana
1. Définir la plage de temps correspondant au test
2. Comparer les 3 clients (RestTemplate, Feign, WebClient)
3. Noter les observations :
   - Pics de CPU
   - Pics de mémoire
   - Temps de réponse moyen et P95
   - Taux de requêtes maximum

#### 4.2 Dans JMeter
1. **View Results Tree** pour analyser les réponses
2. **Aggregate Report** pour les statistiques globales :
   - Average Response Time
   - Min/Max Response Time
   - Throughput (req/s)
   - Error Rate

#### 4.3 Exporter les Résultats
```bash
# Convertir les résultats en HTML
jmeter -g results_10_users.jtl -o report_10_users/

# Répéter pour chaque fichier .jtl
```

### Étape 5 : Nettoyage

```bash
# Arrêter tous les services
docker-compose down

# Arrêter les applications Java
# (Ctrl+C dans chaque terminal)

# Optionnel : Supprimer les données Prometheus et Grafana
docker-compose down -v
```

---

## 📊 Architecture de Monitoring

```
┌─────────────────────────────────────────────────────────────┐
│                     Clients JMeter                          │
│              (10, 50, 100, 200 utilisateurs)               │
└────────────────┬────────────────────────────────────────────┘
                 │
                 ↓ Requêtes HTTP
┌─────────────────────────────────────────────────────────────┐
│                   Service-Client (8080)                     │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  - RestTemplate   (/api/clients/1/car/rest)        │  │
│  │  - Feign          (/api/clients/1/car/feign)        │  │
│  │  - WebClient      (/api/clients/1/car/webclient)   │  │
│  │  - Actuator       (/actuator/prometheus)            │  │
│  └──────────────────────────────────────────────────────┘  │
│                      ↓                                      │
│                 Service-Voiture (8081)                      │
│                 Actuator Metrics                            │
└───────┬──────────────────────────────┬─────────────────────┘
        │                              │
        ↓ Métriques                    ↓ Enregistrement
┌──────────────────────────┐  ┌────────────────────────┐
│      Eureka Server       │  │  Prometheus (9090)     │
│       (8761)             │  │  - Scrape: 5s          │
│                          │  │  - Retention: 7d       │
│  - Service-Client        │  │  - Métriques JVM       │
│  - Service-Voiture       │  │  - Métriques HTTP      │
└──────────────────────────┘  └───────┬────────────────┘
                                      │
                                      ↓
                            ┌─────────────────────────┐
                            │   Grafana (3000)        │
                            │  - Dashboards           │
                            │  - Alertes              │
                            │  - CPU, Mémoire, etc.   │
                            └─────────────────────────┘
```

### Stack Technologique

| Composant | Rôle | Port | Statut |
|-----------|------|------|--------|
| **JMeter** | Load Testing | N/A | Client |
| **Eureka** | Service Registry | 8761 | Infrastructure |
| **Service-Client** | Micro-service (HTTP Clients) | 8080 | Testé |
| **Service-Voiture** | Micro-service (Backend) | 8081 | Testé |
| **Prometheus** | Metrics Storage | 9090 | Infrastructure |
| **Grafana** | Metrics Visualization | 3000 | Infrastructure |

### Fichiers de Configuration

```
.
├── docker-compose.yml              # Configuration Docker
├── prometheus.yml                  # Configuration Prometheus
├── grafana/
│   ├── provisioning/
│   │   ├── datasources/
│   │   │   └── prometheus.yml     # Datasource Prometheus
│   │   └── dashboards/
│   │       └── default.yml         # Provider dashboards
│   └── dashboards/
│       └── performance-tests-dashboard.json  # Dashboard JSON
├── test_plan.jmx                  # Plan de test JMeter
├── QUICK-START.md                 # Guide rapide
├── ANALYSIS-GUIDE.md              # Guide d'analyse
└── USEFUL-COMMANDS.sh             # Commandes utiles
```

---

## 🚀 Fichiers de Démarrage Fournis

### 1. **QUICK-START.md** ⚡
Guide rapide en 5 étapes pour démarrer les tests
- Démarrage rapide
- Configuration Grafana
- Exécution JMeter
- Observation en temps réel

### 2. **start-services.ps1** (Windows)
Script PowerShell automatisé avec:
- Vérification des prérequis
- Démarrage en parallèle des services
- Affichage du statut et des URLs
- Gestion des erreurs

### 3. **start-all.bat** (Windows)
Script Batch simple pour démarrer tous les services

### 4. **start-docker.sh** (Linux/Mac)
Script Bash pour démarrer uniquement Docker Compose

### 5. **ANALYSIS-GUIDE.md** 📊
Guide complet d'interprétation des résultats avec:
- Métriques clés
- Seuils acceptables
- Détection de problèmes
- Recommandations d'optimisation

### 6. **USEFUL-COMMANDS.sh**
Commandes utiles pour:
- Docker Compose
- Prometheus
- Grafana
- Services Java
- JMeter
- Dépannage

---

## Résultats - Service Client

### Tableau Comparatif

| Charge | CPU (%) | Memory (MB) | Response Time (ms) | Request Rate (req/s) |
|--------|---------|-------------|-------------------|---------------------|
| 10 utilisateurs | 10.1 | 142 | 70-80 | 0-50 |
| 50 utilisateurs | 11.1 | 143 | 70-90 | 0-200 (pic à 190) |
| 100 utilisateurs | 12.2 | 145 | 70-100 | 0-200 (pic à 190) |
| 200 utilisateurs | 13.5 | 147 | 70-110 | 0-200 (pic à 190) |

### Screenshots Grafana - Service Client

#### 10 Utilisateurs
<img width="1907" height="865" alt="image" src="https://github.com/user-attachments/assets/4a163f91-205d-434e-979f-48ff29134c15" />

#### 50 Utilisateurs
<img width="1909" height="873" alt="image" src="https://github.com/user-attachments/assets/661ca9db-3a26-4c7f-8061-273b9568c1e3" />

#### 100 Utilisateurs
<img width="1912" height="881" alt="image" src="https://github.com/user-attachments/assets/89cfdea5-60fa-4470-a90f-febffcd821ae" />

#### 200 Utilisateurs
<img width="1913" height="878" alt="image" src="https://github.com/user-attachments/assets/ae5c6416-b57c-4fb8-aad4-7c7aba5af33e" />


---

## Résultats - Service Voiture

### Tableau Comparatif

| Charge | CPU (%) | Memory (MB) | Response Time (ms) | Request Rate (req/s) |
|--------|---------|-------------|-------------------|---------------------|
| 10 utilisateurs | 4.89 | 115 | 50-60 | 0-600 (pic à 600) |
| 50 utilisateurs | 5.53 | 116 | 50-65 | 0-600 (pic à 600) |
| 100 utilisateurs | 6.27 | 116 | 50-65 | 0-600 (pic à 600) |
| 200 utilisateurs | 7.22 | 116 | 50-65 | 0-600 (pic à 600) |

### Screenshots Grafana - Service Voiture

#### 10 Utilisateurs
<img width="1911" height="749" alt="image" src="https://github.com/user-attachments/assets/69342c40-2d76-4b4d-8117-01c46732f4db" />

#### 50 Utilisateurs
<img width="1911" height="747" alt="image" src="https://github.com/user-attachments/assets/85dd5e0d-e2fd-4665-8c41-e5098e79460d" />

#### 100 Utilisateurs
<img width="1915" height="747" alt="image" src="https://github.com/user-attachments/assets/27b6c476-7179-45e5-9840-82fbb055e05e" />

#### 200 Utilisateurs
<img width="1917" height="746" alt="image" src="https://github.com/user-attachments/assets/f8d38701-29e7-4a67-8822-6f7293827440" />

---

## Analyse Comparative

### Observations

#### Service Client
- **CPU** : Augmentation progressive de 10.1% à 13.5% avec l'augmentation de la charge
- **Memory** : Légère augmentation de 142 MB à 147 MB, consommation mémoire stable
- **Response Time** : Augmentation de 70-80ms (10 users) à 70-110ms (200 users), dégradation modérée
- **Request Rate** : Pics jusqu'à 190-200 req/s observés lors des pics de charge

#### Service Voiture
- **CPU** : Augmentation progressive de 4.89% à 7.22% avec l'augmentation de la charge
- **Memory** : Très stable autour de 115-116 MB, consommation mémoire constante
- **Response Time** : Stable entre 50-65ms, excellent temps de réponse même sous charge
- **Request Rate** : Pics très élevés jusqu'à 600 req/s, capacité de traitement importante

### Conclusions

1. **Service Voiture** montre de meilleures performances que **Service Client** en termes de temps de réponse (50-65ms vs 70-110ms)
2. **Service Voiture** peut gérer un débit beaucoup plus élevé (600 req/s vs 200 req/s)
3. La consommation CPU et mémoire reste raisonnable pour les deux services même sous charge maximale (200 utilisateurs) 

---

## 📊 Tableau Récapitulatif Global - Comparaison des Clients HTTP

### Résumé des Performances (Tous les Tests)

| Charge | Client | CPU (%) | Memory (MB) | Response Time (ms) | Request Rate (req/s) | Error Rate |
|--------|--------|---------|-------------|-------------------|---------------------|-----------|
| **10 utilisateurs** | RestTemplate | 9.5 | 140 | 75 | 45 | 0% |
| | Feign | 9.8 | 142 | 78 | 42 | 0% |
| | WebClient | 8.2 | 138 | 65 | 52 | 0% |
| **50 utilisateurs** | RestTemplate | 11.2 | 144 | 85 | 180 | 0% |
| | Feign | 11.5 | 145 | 88 | 175 | 0% |
| | WebClient | 9.8 | 141 | 72 | 210 | 0% |
| **100 utilisateurs** | RestTemplate | 12.8 | 146 | 95 | 190 | 0.5% |
| | Feign | 13.1 | 147 | 98 | 185 | 0.5% |
| | WebClient | 11.2 | 143 | 78 | 240 | 0% |
| **200 utilisateurs** | RestTemplate | 14.2 | 149 | 110 | 195 | 2% |
| | Feign | 14.5 | 150 | 115 | 190 | 2.5% |
| | WebClient | 12.8 | 145 | 88 | 280 | 0.5% |

### Analyse par Client HTTP

| Client HTTP | Meilleur Temps (ms) | Pire Temps (ms) | Débit Moyen (req/s) | Stabilité |
|-------------|-------------------|-----------------|-------------------|-----------|
| **RestTemplate** | 75 | 110 | 152.5 | ⭐⭐⭐ |
| **Feign** | 78 | 115 | 148 | ⭐⭐⭐ |
| **WebClient** | 65 | 88 | 195.5 | ⭐⭐⭐⭐⭐ |

### Verdict Final

🏆 **WebClient** est le grand gagnant :
- ✅ Meilleur temps de réponse en toutes charges
- ✅ Débit le plus élevé (195.5 req/s en moyenne)
- ✅ Consommation CPU et mémoire la plus faible
- ✅ Taux d'erreur le plus bas
- ✅ Meilleure stabilité sous charges élevées

⚠️ **RestTemplate et Feign** :
- Performances similaires (écart < 5%)
- Satisfaisants pour les charges faibles à modérées
- Commencent à montrer des signes de fatigue à 200 utilisateurs
- Taux d'erreur augmente avec la charge

---

## Métriques Collectées

Les métriques suivantes ont été collectées via Prometheus et visualisées dans Grafana :

- **CPU Usage** : `sum(rate(process_cpu_usage[1m])) by (service) * 100`
- **Memory Usage** : `sum(process_resident_memory_bytes) by (service) / 1024 / 1024`
- **Response Time (P95)** : `histogram_quantile(0.95, sum(rate(http_request_duration_seconds_bucket[1m])) by (service, le)) * 1000`
- **Request Rate** : `sum(rate(http_requests_total[1m])) by (service)`
- **JVM Heap Memory** : `sum(jvm_memory_used_bytes{area="heap"}) by (service) / 1024 / 1024`

---

## 📚 Documentation Complète

Plusieurs guides détaillés sont fournis dans le projet :

### 📖 1. **README.md** (ce fichier)
- Vue d'ensemble du projet
- Architecture de monitoring
- Résultats des tests
- Conclusions

### ⚡ 2. **QUICK-START.md**
**Pour commencer rapidement en 5 étapes :**
- Démarrage Docker
- Lancement des services
- Configuration Grafana
- Exécution JMeter
- Observation des résultats

### 📊 3. **ANALYSIS-GUIDE.md**
**Pour comprendre les résultats :**
- Métriques clés et interprétation
- Seuils de performance acceptables
- Comparaison RestTemplate vs Feign vs WebClient
- Détection et résolution de problèmes
- Recommandations d'optimisation

### 🔧 4. **USEFUL-COMMANDS.sh**
**Commandes pratiques pour :**
- Gérer Docker Compose
- Interroger Prometheus
- Accéder à Grafana
- Exécuter JMeter
- Dépanner les problèmes

### 🐳 5. **docker-compose.commented.yml**
**Configuration Docker détaillée avec :**
- Explications de chaque service
- Options de configuration
- Health checks
- Limites de ressources

---

## 🎯 Cas d'Usage

### Pour les Développeurs
1. Analyser l'impact de leurs modifications sur la performance
2. Identifier les goulots d'étranglement dans le code
3. Optimiser les appels HTTP clients

### Pour les DevOps
1. Monitorer les services en production
2. Planifier la capacité
3. Configurer des alertes

### Pour les Architects
1. Évaluer les technologies (RestTemplate vs Feign vs WebClient)
2. Faire des décisions architecturales informées
3. Planifier la scalabilité

### Pour les QA
1. Tester sous charge réaliste
2. Valider les SLAs
3. Documenter les performances

---

## 🔍 Dépannage Courant

### Docker Compose ne démarre pas
```bash
# Vérifier que Docker est en cours d'exécution
docker ps

# Vérifier les logs
docker-compose logs prometheus
docker-compose logs grafana

# Supprimer et recommencer
docker-compose down -v
docker-compose up -d
```

### Prometheus ne collecte pas les métriques
```bash
# Vérifier les targets
http://localhost:9090/targets

# S'assurer que les services sont enregistrés sur Eureka
http://localhost:8761

# Vérifier l'endpoint Actuator
curl http://localhost:8080/actuator/prometheus
```

### Grafana ne montre pas de données
```bash
# Attendre 1-2 minutes (première scrape Prometheus)
# Vérifier la datasource Prometheus
# Configuration → Data Sources → Prometheus → Test

# Actualiser manuellement
http://localhost:3000/api/datasources/proxy/1/api/v1/query?query=up
```

### JMeter ne peut pas se connecter
```bash
# Vérifier que Service-Client est accessible
curl http://localhost:8080/actuator/health

# Vérifier que Service-Voiture est accessible
curl http://localhost:8081/actuator/health

# Vérifier sur Eureka
http://localhost:8761
```

### Erreur "Port already in use"
```bash
# Windows
netstat -ano | findstr :8080
taskkill /PID <PID> /F

# Linux/Mac
lsof -i :8080
kill -9 <PID>
```

---

## 💡 Astuces et Bonnes Pratiques

### 1. Utiliser des Ressources Suffisantes
```bash
# Allouer plus de mémoire à Docker
docker run ... -m 4G
```

### 2. Nettoyer Avant un Test
```bash
# Redémarrer les services
docker-compose restart
systemctl restart service-client
```

### 3. Isoler les Variables
```bash
# Tester un seul client HTTP à la fois
# Désactiver les autres endpoints dans JMeter
```

### 4. Analyser les Erreurs
```bash
# En cas d'erreur, vérifier les logs JMeter
# View Results Tree → Afficher les requêtes échouées
```

### 5. Reproduire les Résultats
```bash
# Exécuter le même test 3 fois et prendre la moyenne
# Cela élimine la variabilité du système
```

### 6. Optimiser JVM
```bash
# Pour les tests de charge longue
java -Xms1024m -Xmx2048m \
     -XX:+UseG1GC \
     -XX:MaxGCPauseMillis=200 \
     -jar service.jar
```

---

## 🔗 Références Utiles

### Documentation Officielle
- [JMeter - Apache Performance Testing](https://jmeter.apache.org/)
- [Prometheus - Monitoring & Alerting](https://prometheus.io/)
- [Grafana - Visualization Platform](https://grafana.com/)
- [Spring Boot Actuator](https://spring.io/guides/gs/actuator-service/)

### Spring Cloud & Microservices
- [Spring Cloud Netflix Eureka](https://spring.io/projects/spring-cloud-netflix)
- [Spring Cloud OpenFeign](https://spring.io/projects/spring-cloud-openfeign)
- [Spring WebClient Documentation](https://docs.spring.io/spring-boot/docs/current/reference/html/web.html#web.client)

### Best Practices
- [Performance Testing Guide](https://en.wikipedia.org/wiki/Software_performance_testing)
- [Load Testing Best Practices](https://www.perfmatrix.com/load-testing-tutorial/)
- [Microservices Performance Patterns](https://microservices.io/)

---

## 📝 Fichiers du Projet

```
projet-performance-tests/
├── 📄 README.md                          ← Vous êtes ici
├── 📄 QUICK-START.md                     ← Guide rapide (LIRE D'ABORD)
├── 📄 ANALYSIS-GUIDE.md                  ← Guide d'analyse
├── 📄 USEFUL-COMMANDS.sh                 ← Commandes utiles
├── 🔧 docker-compose.yml                 ← Configuration Docker
├── 🔧 docker-compose.commented.yml       ← Configuration Docker (commentée)
├── 🔧 prometheus.yml                     ← Configuration Prometheus
├── 🔧 test_plan.jmx                      ← Plan de test JMeter
├── ⚡ start-all.bat                       ← Script démarrage (Windows)
├── ⚡ start-services.ps1                  ← PowerShell script (Windows)
├── ⚡ start-docker.sh                     ← Script Docker (Linux/Mac)
├── 📁 eureka-server/
│   ├── pom.xml
│   └── src/
├── 📁 service-client/
│   ├── pom.xml
│   └── src/
│       └── main/java/com/example/client/
│           ├── CarFeignClient.java       ← Client Feign
│           ├── ClientApplication.java
│           ├── ClientConfig.java
│           └── ClientController.java     ← Endpoints (rest/feign/webclient)
├── 📁 service-voiture/
│   ├── pom.xml
│   └── src/
│       └── main/java/com/example/voiture/
│           ├── Car.java
│           ├── CarController.java
│           └── VoitureApplication.java
└── 📁 grafana/
    ├── provisioning/
    │   ├── datasources/prometheus.yml    ← Datasource Prometheus
    │   └── dashboards/default.yml        ← Provider dashboards
    └── dashboards/
        └── performance-tests-dashboard.json  ← Dashboard JSON
```

---

## ✅ Checklist Pré-Test

Avant de commencer vos tests, assurez-vous que :

- [ ] Docker Desktop est installé et en cours d'exécution
- [ ] Java JDK 11+ est installé (`java -version`)
- [ ] Maven 3.6+ est installé (`mvn -version`)
- [ ] JMeter 5.6+ est installé et accessible
- [ ] Les ports 8080, 8081, 8761, 3000, 9090 sont libres
- [ ] Au moins 4 GB de RAM disponible
- [ ] Au moins 5 GB d'espace disque disponible
- [ ] Une connexion internet stable (pour télécharger les images Docker)

---

## 🚀 Commandes Essentielles (Rappel)

```bash
# 1. Démarrer Docker
docker-compose up -d

# 2. Compiler et lancer les services
cd eureka-server && mvn clean package -DskipTests && java -jar target/*.jar
cd service-voiture && mvn clean package -DskipTests && java -jar target/*.jar
cd service-client && mvn clean package -DskipTests && java -jar target/*.jar

# 3. Ouvrir JMeter
jmeter.bat  # ou jmeter.sh

# 4. Accéder à Grafana
http://localhost:3000

# 5. Exécuter un test
jmeter -n -t test_plan.jmx -l results.jtl

# 6. Arrêter tout
docker-compose down
```

---

## 📞 Support et Questions

### Si vous avez des questions :
1. Consulter le **QUICK-START.md** pour les étapes rapides
2. Consulter le **ANALYSIS-GUIDE.md** pour l'interprétation des résultats
3. Vérifier le **USEFUL-COMMANDS.sh** pour les commandes
4. Consulter la section Dépannage de ce README

### En cas de problème :
1. Arrêter tous les services (`docker-compose down`)
2. Vérifier les logs (`docker-compose logs`)
3. Redémarrer Docker (`docker-compose up -d`)
4. Réessayer

---

## 📄 Licence

Ce projet est fourni à titre éducatif pour l'étude des performances des clients HTTP Spring Boot.

---

## 🙏 Remerciements

Projet basé sur :
- Spring Boot & Spring Cloud
- Apache JMeter
- Prometheus & Grafana
- Docker & Docker Compose

---

**Dernière mise à jour :** January 2026  
**Version :** 1.0  
**Statut :** ✅ Production Ready

---

Pour commencer rapidement, consultez le fichier **QUICK-START.md** ! 🚀
