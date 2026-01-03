# Guide d'Interprétation des Résultats - Tests de Performance

## 📊 Métriques Clés à Analyser

### 1. CPU Usage (%)
**Qu'est-ce que c'est?**  
Pourcentage d'utilisation du processeur par les services

**Observations Attendues:**
- **10 utilisateurs**: 5-15% (charge faible)
- **50 utilisateurs**: 10-25% (charge modérée)
- **100 utilisateurs**: 20-40% (charge importante)
- **200 utilisateurs**: 30-60% (charge critique)

**Interprétation:**
- ✅ Augmentation progressive = Comportement normal
- ❌ Pics soudains = Possible goulot d'étranglement
- ❌ > 80% = Service surchargé

---

### 2. Memory Usage (MB)
**Qu'est-ce que c'est?**  
Quantité de mémoire RAM consommée par les services

**Observations Attendues:**
- **Service-Client**: 140-200 MB (Spring Boot + Feign)
- **Service-Voiture**: 100-150 MB (Spring Boot simple)

**Interprétation:**
- ✅ Augmentation lente = Bon comportement
- ⚠️ Pics rapides = Possible fuite mémoire
- ❌ Dépasse 1 GB = Nécessite tuning JVM

**Tuning JVM si nécessaire:**
```bash
java -Xms512m -Xmx1024m -jar service-client-0.0.1-SNAPSHOT.jar
```

---

### 3. Request Rate (req/s)
**Qu'est-ce que c'est?**  
Nombre de requêtes HTTP par seconde traitées

**Observations Attendues:**
- **10 utilisateurs**: 10-50 req/s
- **50 utilisateurs**: 50-200 req/s
- **100 utilisateurs**: 100-400 req/s
- **200 utilisateurs**: 200-600 req/s

**Interprétation:**
- ✅ Augmente linéairement avec la charge = Bon
- ❌ Plafonnement précoce = Capacité limitée
- ❌ Diminution = Service en difficulté

**Comparaison entre clients HTTP:**
- RestTemplate: Généralement plus lent (client synchrone classique)
- Feign: Performance intermédiaire (synchrone + overhead réseau)
- WebClient: Généralement plus rapide (asynchrone, non-bloquant)

---

### 4. Response Time (P95)
**Qu'est-ce que c'est?**  
Temps de réponse au 95e centile (95% des requêtes plus rapides)

**Observations Attendues:**
- **10 utilisateurs**: 50-100 ms
- **50 utilisateurs**: 100-200 ms
- **100 utilisateurs**: 150-300 ms
- **200 utilisateurs**: 200-500 ms

**Interprétation:**
- ✅ < 100 ms: Excellent
- ✅ 100-500 ms: Bon
- ⚠️ 500-1000 ms: Acceptable (nécessite monitoring)
- ❌ > 1000 ms: Problème de performance

**Analyse comparée:**
| Client | Latence Typique | Notes |
|--------|-----------------|-------|
| RestTemplate | 70-110 ms | Bloquant, bon pour charges faibles |
| Feign | 70-110 ms | Déclaratif, même latence que RestTemplate |
| WebClient | 50-100 ms | Non-bloquant, meilleures performances |

---

### 5. JVM Heap Memory
**Qu'est-ce que c'est?**  
Mémoire allouée à la JVM pour l'application

**Observations Attendues:**
- Augmentation progressive avec la charge
- Pics occasionnels lors du garbage collection

**Interprétation:**
- ✅ Utilisation croissante lente = Normal
- ⚠️ Pics brutaux = Garbage collection (acceptable)
- ❌ Utilisation > 95% du max = Risque OutOfMemoryError

**Vérifier les logs de GC:**
```bash
jstat -gcutil -h20 <PID> 1000
```

---

## 🎯 Analyse Comparative des Trois Clients

### RestTemplate
```java
RestTemplate restTemplate = new RestTemplate();
ResponseEntity<Car> response = restTemplate.getForEntity(url, Car.class);
```
**Caractéristiques:**
- ✅ Simple et classique
- ✅ Synchrone et bloquant
- ❌ Pas de pooling de connexions par défaut
- ❌ Moins efficace sous charge importante
- 📊 Temps de réponse: 70-110 ms
- 📊 Throughput: 200 req/s max

---

### Feign
```java
@FeignClient(name = "SERVICE-VOITURE")
public interface CarFeignClient {
    @GetMapping("/api/voitures/{id}")
    Car getCarById(@PathVariable Long id);
}
```
**Caractéristiques:**
- ✅ Déclaratif et lisible
- ✅ Intégration Eureka automatique
- ✅ Support du load balancing
- ✅ Synchrone et bloquant (comme RestTemplate)
- 📊 Temps de réponse: 70-110 ms
- 📊 Throughput: 200 req/s max

---

### WebClient
```java
webClient.get()
    .uri(url)
    .retrieve()
    .bodyToMono(Car.class)
    .block();  // ou .subscribe() pour non-bloquant
```
**Caractéristiques:**
- ✅ Réactif et non-bloquant
- ✅ Meilleure performance sous charge
- ✅ Support de Netty
- ✅ Moderne (Spring WebFlux)
- ⚠️ Courbe d'apprentissage plus raide
- 📊 Temps de réponse: 50-100 ms
- 📊 Throughput: 600 req/s max

---

## 📈 Tableaux de Comparaison

### Performance Globale

| Métrique | Service-Client | Service-Voiture | Gagnant |
|----------|----------------|-----------------|---------|
| CPU (200 users) | 13-15% | 7-8% | Voiture 🚗 |
| Mémoire (max) | 147 MB | 116 MB | Voiture 🚗 |
| Request Rate | 190 req/s | 600 req/s | Voiture 🚗 |
| Response Time P95 | 110 ms | 65 ms | Voiture 🚗 |

**Conclusion:** Service-Voiture beaucoup plus performant (appel HTTP simple vs orchestration)

### Clients HTTP Comparison (à charge égale)

| Aspect | RestTemplate | Feign | WebClient |
|--------|--------------|-------|-----------|
| Performance | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Facilité d'utilisation | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| Scalabilité | ⭐⭐ | ⭐⭐ | ⭐⭐⭐⭐⭐ |
| Support Eureka | ⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |

---

## 🔍 Analyse Détaillée par Scénario

### Scénario 1: 10 Utilisateurs (Charge Faible)
**Observations Typiques:**
```
CPU:            5-10%
Memory:         140-145 MB
Request Rate:   10-50 req/s
Response Time:  70-80 ms
Error Rate:     0%
```

**Interprétation:**
- ✅ Les services démarrent normalement
- ✅ Aucune congestion
- ✅ Temps de réponse stables
- 📝 Bonnes métriques de baseline

**Actions:**
- Vérifier que tous les services répondent
- Valider que les métriques sont collectées par Prometheus
- Comparer avec les charges supérieures

---

### Scénario 2: 50 Utilisateurs (Charge Modérée)
**Observations Typiques:**
```
CPU:            10-15%
Memory:         143-145 MB
Request Rate:   50-200 req/s
Response Time:  90-110 ms
Error Rate:     0%
```

**Interprétation:**
- ✅ Augmentation progressive du CPU
- ✅ Mémoire stable (pas de fuite)
- ✅ Temps de réponse acceptable
- 📊 Début des bottlenecks possibles

**Actions:**
- Observer les variations de latence
- Vérifier les logs pour les warnings
- Identifier les endpoints lents

---

### Scénario 3: 100 Utilisateurs (Charge Importante)
**Observations Typiques:**
```
CPU:            12-20%
Memory:         144-147 MB
Request Rate:   100-250 req/s
Response Time:  100-150 ms
Error Rate:     0%
```

**Interprétation:**
- ⚠️ CPU commence à être congestionné
- ✅ Mémoire toujours stable
- ⚠️ Temps de réponse augmente
- 📊 Point critique pour les services synchrones

**Actions:**
- Identifier les services qui ralentissent
- Analyser les queues de traitement
- Vérifier la pool de threads

---

### Scénario 4: 200 Utilisateurs (Charge Critique)
**Observations Typiques:**
```
CPU:            13-30%
Memory:         145-150 MB
Request Rate:   150-300 req/s
Response Time:  110-200 ms
Error Rate:     0-5%
```

**Interprétation:**
- ⚠️ CPU très congestionné
- ⚠️ Premières erreurs possibles
- ❌ Temps de réponse dégradé
- 📊 Limite de capacité du service

**Actions:**
- Identifier les erreurs (timeout, 503, etc.)
- Analyser les goulots d'étranglement
- Planifier l'optimisation

---

## 🐛 Détection des Problèmes

### 1. Fuite Mémoire
**Symptômes:**
- Augmentation progressive de la mémoire sans stabilisation
- Heap utilisé > 90% de la limite

**Diagnostic:**
```bash
# Collecter un heap dump
jmap -dump:live,format=b,file=heap.bin <PID>

# Analyser avec Eclipse MAT ou JVisualVM
```

**Solutions:**
- Vérifier les collections qui ne sont pas vidées
- Chercher les cycles de références
- Augmenter la mémoire JVM (Xmx)

---

### 2. Saturation du Pool de Threads
**Symptômes:**
- Temps de réponse qui augmente brutalement
- Request rate qui plafonne

**Diagnostic:**
```bash
# Vérifier le nombre de threads
jconsole <PID>

# Ou en ligne de commande
jstack <PID> | grep -c "tid"
```

**Solutions:**
```yaml
# application.yml
spring:
  tomcat:
    threads:
      max: 200        # Augmenter de 10 à 200
      min-spare: 10   # Threads en attente
```

---

### 3. Timeout Réseau
**Symptômes:**
- Erreurs "Read timed out"
- Response Time qui explose à certains moments

**Diagnostic:**
```bash
# Dans JMeter
View Results Tree → Erreurs
```

**Solutions:**
```bash
# Augmenter les timeouts
jmeter -Dclient.socket.timeout=30000 -Dserver.reuseaddr=true
```

---

### 4. GC Pauses
**Symptômes:**
- Pics brutaux de latence
- Courbe mémoire avec dents de scie

**Diagnostic:**
```bash
# Activer les logs GC
java -XX:+PrintGCDetails -XX:+PrintGCDateStamps \
     -Xloggc:gc.log -jar service.jar
```

**Solutions:**
```bash
# Utiliser un GC plus adapté
java -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -jar service.jar
```

---

## 📋 Checklist d'Analyse

- [ ] Tous les services démarrent sans erreur
- [ ] Prometheus collecte les métriques (http://localhost:9090)
- [ ] Grafana affiche les données (http://localhost:3000)
- [ ] JMeter exécute les tests sans erreurs critiques
- [ ] CPU augmente progressivement avec la charge
- [ ] Mémoire n'augmente pas sans limites
- [ ] Request rate augmente linéairement
- [ ] Response time reste raisonnable (< 500 ms P95)
- [ ] Aucune erreur 5xx
- [ ] Aucune erreur timeout excessive
- [ ] WebClient plus performant que RestTemplate/Feign
- [ ] Service-Voiture plus performant que Service-Client

---

## 💡 Recommandations pour l'Optimisation

### Si CPU est le bottleneck
```bash
# Augmenter les threads
# Utiliser un GC plus adapté aux appels courts
# Considérer WebClient pour moins de context switching
```

### Si Mémoire est le bottleneck
```bash
# Vérifier pour une fuite mémoire
# Augmenter Xmx
# Réduire la taille des caches
```

### Si Réseau est le bottleneck
```bash
# Augmenter les timeouts
# Pooler les connexions
# Utiliser Keep-Alive HTTP
# Considérer la compression
```

### Si Disque est le bottleneck
```bash
# Réduire la verbosité des logs
# Utiliser l'archivage des logs
# Optimiser les requêtes DB
```

---

## 📚 Références

- [JMeter Documentation](https://jmeter.apache.org/)
- [Prometheus Metrics](https://prometheus.io/docs/concepts/data_model/)
- [Grafana Dashboard Guide](https://grafana.com/docs/grafana/latest/dashboards/)
- [Spring Boot Actuator](https://spring.io/guides/gs/actuator-service/)
- [Spring WebClient](https://docs.spring.io/spring-boot/docs/current/reference/html/web.html#web.client)

---

*Dernière mise à jour: January 2026*

