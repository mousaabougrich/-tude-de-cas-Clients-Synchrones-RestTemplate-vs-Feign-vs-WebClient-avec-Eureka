# Guide Rapide d'Exécution - Tests de Performance

## ⚡ Démarrage Rapide (5 étapes)

### Étape 1️⃣ : Démarrer Docker (Prometheus + Grafana)
```bash
docker-compose up -d
```
✅ Prometheus: http://localhost:9090  
✅ Grafana: http://localhost:3000 (admin/admin)

---

### Étape 2️⃣ : Démarrer Eureka Server
```bash
cd eureka-server
mvn clean package -DskipTests
java -jar target/eureka-server-0.0.1-SNAPSHOT.jar
```
✅ Dashboard Eureka: http://localhost:8761  
⏳ Attendre ~10 secondes pour le démarrage

---

### Étape 3️⃣ : Démarrer Service-Voiture (nouvel onglet terminal)
```bash
cd service-voiture
mvn clean package -DskipTests
java -jar target/service-voiture-0.0.1-SNAPSHOT.jar
```
✅ Doit s'enregistrer sur Eureka  
⏳ Attendre ~5 secondes

---

### Étape 4️⃣ : Démarrer Service-Client (nouvel onglet terminal)
```bash
cd service-client
mvn clean package -DskipTests
java -jar target/service-client-0.0.1-SNAPSHOT.jar
```
✅ Doit s'enregistrer sur Eureka  
✅ Accessible sur http://localhost:8080

---

### Étape 5️⃣ : Lancer les Tests JMeter

#### Option A : Mode Graphique (Recommandé pour la première fois)
```bash
jmeter.bat    # Windows
jmeter.sh     # Linux/Mac
```
1. File → Open → Sélectionner `test_plan.jmx`
2. Clic droit sur "Load Test - 10 utilisateurs" → Edit
3. Modifier "Number of Threads" si nécessaire
4. Clic sur le bouton ▶️ (Run)

#### Option B : Mode Ligne de Commande (Pour production)
```bash
# Test avec 10 utilisateurs
jmeter -n -t test_plan.jmx -l results_10_users.jtl

# Test avec 50 utilisateurs
jmeter -n -t test_plan.jmx -l results_50_users.jtl

# Test avec 100 utilisateurs
jmeter -n -t test_plan.jmx -l results_100_users.jtl

# Test avec 200 utilisateurs
jmeter -n -t test_plan.jmx -l results_200_users.jtl
```

---

## 📊 Observer les Résultats en Temps Réel

Pendant que JMeter exécute les tests, ouvrez Grafana:

1. Aller sur http://localhost:3000
2. Login: **admin** / **admin**
3. Aller dans **Dashboards** → Chercher "Performance"
4. Sélectionner "Performance Tests - Service Client & Voiture"

**Métriques à observer:**
- 📈 **CPU Usage (%)** - Augmentation progressive avec la charge
- 💾 **Memory Usage (MB)** - Consommation mémoire
- 📊 **Request Rate (req/s)** - Débit de requêtes
- ⏱️ **Response Time P95 (ms)** - Latence au 95e centile
- 🔥 **JVM Heap Memory (MB)** - Utilisation du heap Java

---

## 🎯 Endpoints Testés

Trois implémentations de client HTTP sont comparées:

| Endpoint | Type | Client HTTP |
|----------|------|-------------|
| `/api/clients/1/car/rest` | Synchrone | RestTemplate |
| `/api/clients/1/car/feign` | Synchrone | Feign |
| `/api/clients/1/car/webclient` | Asynchrone | WebClient |

---

## 📋 Configuration par Charge

| Utilisateurs | Threads | Ramp-Up | Itérations | Durée Estimée |
|--------------|---------|---------|-----------|---------------|
| 10 | 10 | 20s | 50 | ~5 min |
| 50 | 50 | 100s | 50 | ~10 min |
| 100 | 100 | 200s | 50 | ~15 min |
| 200 | 200 | 400s | 50 | ~25 min |

---

## 🛑 Arrêter Tous les Services

### Services Java
```bash
# Ctrl+C dans chaque terminal des services
```

### Docker
```bash
docker-compose down

# Optionnel: Supprimer les données
docker-compose down -v
```

---

## 🔧 Configuration Alternative - Démarrage Automatique (Windows)

```bash
# Lancer le script qui démarre tous les services automatiquement
start-all.bat
```

⚠️ **Attention:** Assurez-vous que Docker Desktop est en cours d'exécution

---

## ❓ Dépannage

### Prometheus ne voit pas les métriques
- Vérifier que les services Java sont en cours d'exécution
- Vérifier l'endpoint `/actuator/prometheus` sur http://localhost:8080/actuator/prometheus

### Grafana ne montre pas de données
- Attendre 30 secondes (première scrape de Prometheus)
- Vérifier que la source de données Prometheus est bien configurée (Configuration → Data Sources)

### JMeter ne peut pas se connecter
- Vérifier que http://localhost:8080 répond
- Vérifier que tous les services sont enregistrés sur Eureka (http://localhost:8761)

### Erreur "Port 8080 is already in use"
```bash
# Trouver le processus sur le port 8080
netstat -ano | findstr :8080  # Windows
lsof -i :8080                 # Linux/Mac

# Arrêter le processus
taskkill /PID <PID> /F        # Windows
kill -9 <PID>                 # Linux/Mac
```

---

## 📚 Liens Utiles

- 🔗 **Eureka Dashboard**: http://localhost:8761
- 🔗 **Prometheus**: http://localhost:9090
- 🔗 **Grafana**: http://localhost:3000
- 🔗 **Service-Client Health**: http://localhost:8080/actuator/health
- 🔗 **Service-Voiture Health**: http://localhost:8081/actuator/health
- 🔗 **Service-Client Metrics**: http://localhost:8080/actuator/prometheus
- 🔗 **Service-Voiture Metrics**: http://localhost:8081/actuator/prometheus

---

## 💡 Tips & Astuces

### 1️⃣ Tester un seul endpoint
Modifier le plan de test JMeter pour inclure/exclure des HTTP Samplers

### 2️⃣ Augmenter le timeout
Dans JMeter: HTTP Request → Advanced Tab → Timeouts (en ms)

### 3️⃣ Ajouter des assertions
Pour vérifier que les réponses sont correctes (Status 200, JSON valide, etc.)

### 4️⃣ Exporter les résultats en HTML
```bash
jmeter -g results_10_users.jtl -o report_10_users/
```

### 5️⃣ Créer un rapport comparatif
Exporter les résultats de chaque test et les comparer dans Excel/LibreOffice

---

## 📝 Prochaines Étapes

Une fois les tests terminés:

1. ✅ Analyser les graphiques Grafana
2. ✅ Comparer les 3 types de clients (RestTemplate vs Feign vs WebClient)
3. ✅ Documenter les observations
4. ✅ Identifier les goulots d'étranglement
5. ✅ Optimiser selon les résultats

---

*Dernière mise à jour: January 2026*

