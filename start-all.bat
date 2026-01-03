@echo off
REM Script de démarrage automatique pour tous les services

echo ========================================
echo Démarrage de l'Infrastructure de Test
echo ========================================

REM Vérifier si Docker est installé
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERREUR] Docker n'est pas installé ou n'est pas dans le PATH
    exit /b 1
)

REM Vérifier si Maven est installé
mvn --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERREUR] Maven n'est pas installé ou n'est pas dans le PATH
    exit /b 1
)

REM Vérifier si Java est installé
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERREUR] Java n'est pas installé ou n'est pas dans le PATH
    exit /b 1
)

echo.
echo [1] Démarrage de Docker Compose (Prometheus + Grafana)...
docker-compose up -d
if %errorlevel% neq 0 (
    echo [ERREUR] Impossible de démarrer Docker Compose
    exit /b 1
)
echo [OK] Docker Compose démarré

echo.
echo Attente du démarrage de Prometheus et Grafana (15 secondes)...
timeout /t 15 /nobreak

echo.
echo [2] Compilation et démarrage d'Eureka Server...
cd eureka-server
call mvn clean package -DskipTests
if %errorlevel% neq 0 (
    echo [ERREUR] Compilation d'Eureka Server échouée
    cd ..
    exit /b 1
)
echo [OK] Eureka Server compilé

REM Démarrer Eureka Server en arrière-plan
start "Eureka Server" cmd /k "java -jar target/eureka-server-0.0.1-SNAPSHOT.jar"
cd ..

echo Attente du démarrage d'Eureka Server (10 secondes)...
timeout /t 10 /nobreak

echo.
echo [3] Compilation et démarrage de Service-Voiture...
cd service-voiture
call mvn clean package -DskipTests
if %errorlevel% neq 0 (
    echo [ERREUR] Compilation de Service-Voiture échouée
    cd ..
    exit /b 1
)
echo [OK] Service-Voiture compilé

REM Démarrer Service-Voiture en arrière-plan
start "Service-Voiture" cmd /k "java -jar target/service-voiture-0.0.1-SNAPSHOT.jar"
cd ..

echo Attente du démarrage de Service-Voiture (10 secondes)...
timeout /t 10 /nobreak

echo.
echo [4] Compilation et démarrage de Service-Client...
cd service-client
call mvn clean package -DskipTests
if %errorlevel% neq 0 (
    echo [ERREUR] Compilation de Service-Client échouée
    cd ..
    exit /b 1
)
echo [OK] Service-Client compilé

REM Démarrer Service-Client en arrière-plan
start "Service-Client" cmd /k "java -jar target/service-client-0.0.1-SNAPSHOT.jar"
cd ..

echo.
echo ========================================
echo TOUS LES SERVICES SONT DÉMARRÉS !
echo ========================================
echo.
echo URLs d'accès:
echo  - Eureka Dashboard    : http://localhost:8761
echo  - Grafana            : http://localhost:3000 (admin/admin)
echo  - Prometheus         : http://localhost:9090
echo  - Service-Client     : http://localhost:8080
echo  - Service-Voiture    : http://localhost:8081
echo.
echo Prochaines étapes:
echo  1. Configurer le Dashboard Grafana (voir README.md)
echo  2. Lancer JMeter pour les tests de performance
echo.
echo Pour arrêter tous les services:
echo  - Arrêtez chaque fenêtre de terminal Java
echo  - Exécutez: docker-compose down
echo.
pause

