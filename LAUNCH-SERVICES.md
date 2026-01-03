# 🚀 DÉMARRAGE RAPIDE DES SERVICES - MANUEL

## ❌ PROBLÈME ACTUEL
```
Error: dial tcp [::1]:8080: connect: connection refused
Error: dial tcp [::1]:8081: connect: connection refused
```

**Cause**: Les services Java ne sont pas lancés

## ✅ SOLUTION FACILE

### Option 1: Double-clic (Plus simple) ⭐⭐⭐
```
Double-cliquez sur:
START-ALL-SERVICES.bat
```

Cela démarre automatiquement:
- ✅ Docker Compose
- ✅ Eureka Server
- ✅ Service-Voiture
- ✅ Service-Client

**C'est tout ! Attendez 60 secondes et vérifiez Prometheus.**

---

### Option 2: Manuel (Si Option 1 ne fonctionne pas)

Ouvrez **4 terminaux PowerShell différents** (IMPORTANT: 4 terminaux séparés!)

#### Terminal 1: Docker Compose
```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka"
docker-compose restart prometheus
docker-compose ps
```

✅ Vérifier que Prometheus et Grafana sont "Up"

---

#### Terminal 2: Eureka Server
```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\eureka-server"
mvn clean package -DskipTests
java -jar target/eureka-server-0.0.1-SNAPSHOT.jar
```

✅ Attendez jusqu'à voir: `Tomcat started on port(s): 8761`

---

#### Terminal 3: Service-Voiture
```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\service-voiture"
mvn clean package -DskipTests
java -jar target/service-voiture-0.0.1-SNAPSHOT.jar
```

✅ Attendez jusqu'à voir: `Tomcat started on port(s): 8081`

---

#### Terminal 4: Service-Client
```powershell
cd "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\service-client"
mvn clean package -DskipTests
java -jar target/service-client-0.0.1-SNAPSHOT.jar
```

✅ Attendez jusqu'à voir: `Tomcat started on port(s): 8080`

---

## ✅ VÉRIFICATION

### Après ~60 secondes, vérifiez:

#### 1️⃣ Eureka
```
http://localhost:8761
```
**Vous devez voir**:
- SERVICE-VOITURE ✅
- SERVICE-CLIENT ✅

#### 2️⃣ Prometheus
```
http://localhost:9090/targets
```
**Vous devez voir**:
- service-client: UP ✅
- service-voiture: UP ✅

#### 3️⃣ Grafana
```
http://localhost:3000
```
**Créer un test panel avec**:
```
sum(rate(process_cpu_usage[1m])) by (service) * 100
```
**Vous devez voir une courbe** 📈

---

## 🎯 APRÈS VÉRIFICATION

### Lancer JMeter
```powershell
& "C:\Users\mousaab\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat"
```

Puis:
1. File → Open → `test_plan.jmx`
2. Clic sur ▶️ (Run)
3. Regarder Grafana en direct ! 📊

---

## ⚠️ PROBLÈMES COURANTS

### "Maven not recognized"
```powershell
# Vérifier Maven
mvn -version

# Si erreur, ajouter à PATH:
$env:Path += ";C:\apache-maven-3.9.9\apache-maven-3.9.11\bin"
```

### "Java not recognized"
```powershell
java -version
# Si erreur, Java n'est pas dans le PATH
```

### "Docker not running"
```powershell
# Ouvrir Docker Desktop
# Attendre que l'icône soit verte
# Puis relancer la commande
docker ps
```

### "Port already in use"
```powershell
# Vérifier les ports
netstat -ano | findstr :8080
netstat -ano | findstr :8081

# Arrêter le processus (remplacer PID par le numéro)
taskkill /PID <PID> /F
```

---

## ⏱️ TIMING

| Service | Compilation | Démarrage | Total |
|---------|------------|-----------|-------|
| Eureka | 30s | 5s | ~35s |
| Service-Voiture | 30s | 5s | ~35s |
| Service-Client | 30s | 5s | ~35s |
| **TOTAL** | - | - | **~100s (1:40)** |

**Soyez patient! La première fois prend du temps.**

---

## 📍 RÉSUMÉ

```
✅ Services lancés
   ↓
✅ Prometheus voit les services (UP)
   ↓
✅ Grafana affiche les données
   ↓
✅ JMeter génère de la charge
   ↓
✅ Voir les métriques monter en temps réel! 🎉
```

---

**Avez-vous besoin d'aide? Consultez GRAFANA-COMPLETE-GUIDE.md**

