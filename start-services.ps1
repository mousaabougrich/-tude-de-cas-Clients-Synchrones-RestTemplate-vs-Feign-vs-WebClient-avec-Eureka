# Script PowerShell pour démarrer tous les services
# Usage: .\start-services.ps1

param(
    [switch]$SkipDocker = $false,
    [switch]$SkipEureka = $false,
    [switch]$SkipServices = $false,
    [switch]$Help = $false
)

if ($Help) {
    Write-Host "Usage: .\start-services.ps1 [options]"
    Write-Host ""
    Write-Host "Options:"
    Write-Host "  -SkipDocker    Ne pas démarrer Docker Compose"
    Write-Host "  -SkipEureka    Ne pas démarrer Eureka Server"
    Write-Host "  -SkipServices  Ne pas démarrer les services"
    Write-Host "  -Help          Afficher cette aide"
    exit
}

function Test-Command {
    param($CommandName)
    $null = Get-Command $CommandName -ErrorAction SilentlyContinue
    return $?
}

function Write-Status {
    param(
        [string]$Message,
        [ValidateSet("Info", "Success", "Error", "Warning")]
        [string]$Status = "Info"
    )

    $colors = @{
        "Info"    = "Cyan"
        "Success" = "Green"
        "Error"   = "Red"
        "Warning" = "Yellow"
    }

    $symbols = @{
        "Info"    = "ℹ️"
        "Success" = "✅"
        "Error"   = "❌"
        "Warning" = "⚠️"
    }

    Write-Host "$($symbols[$Status]) $Message" -ForegroundColor $colors[$Status]
}

# Vérifier les prérequis
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Vérification des Prérequis" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Command "docker")) {
    Write-Status "Docker n'est pas installé" "Error"
    exit 1
}
Write-Status "Docker trouvé" "Success"

if (-not (Test-Command "mvn")) {
    Write-Status "Maven n'est pas installé" "Error"
    exit 1
}
Write-Status "Maven trouvé" "Success"

if (-not (Test-Command "java")) {
    Write-Status "Java n'est pas installé" "Error"
    exit 1
}
Write-Status "Java trouvé" "Success"

Write-Host ""

# Démarrer Docker Compose
if (-not $SkipDocker) {
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Étape 1 : Démarrage de Docker Compose" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""

    Write-Status "Lancement de Prometheus et Grafana..." "Info"
    docker-compose up -d

    if ($LASTEXITCODE -eq 0) {
        Write-Status "Docker Compose démarré avec succès" "Success"
        Write-Host ""
        Write-Status "Statut des conteneurs:" "Info"
        docker-compose ps
    } else {
        Write-Status "Erreur lors du démarrage de Docker Compose" "Error"
        exit 1
    }

    Write-Status "Attente du démarrage de Prometheus et Grafana (15 secondes)..." "Info"
    Start-Sleep -Seconds 15
    Write-Host ""
}

# Démarrer Eureka Server
if (-not $SkipEureka) {
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Étape 2 : Démarrage d'Eureka Server" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""

    Write-Status "Compilation d'Eureka Server..." "Info"
    Set-Location "eureka-server"
    mvn clean package -DskipTests | Out-Null

    if ($LASTEXITCODE -eq 0) {
        Write-Status "Eureka Server compilé" "Success"
        Write-Status "Lancement d'Eureka Server..." "Info"
        Start-Process -FilePath "cmd" -ArgumentList "/c java -jar target/eureka-server-0.0.1-SNAPSHOT.jar" -WindowStyle Normal -PassThru | Out-Null
        Write-Status "Eureka Server lancé dans une nouvelle fenêtre" "Success"
        Write-Status "URL: http://localhost:8761" "Info"
    } else {
        Write-Status "Erreur lors de la compilation d'Eureka Server" "Error"
        Set-Location ".."
        exit 1
    }

    Set-Location ".."
    Write-Status "Attente du démarrage d'Eureka Server (10 secondes)..." "Info"
    Start-Sleep -Seconds 10
    Write-Host ""
}

# Démarrer Service-Voiture
if (-not $SkipServices) {
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Étape 3 : Démarrage de Service-Voiture" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""

    Write-Status "Compilation de Service-Voiture..." "Info"
    Set-Location "service-voiture"
    mvn clean package -DskipTests | Out-Null

    if ($LASTEXITCODE -eq 0) {
        Write-Status "Service-Voiture compilé" "Success"
        Write-Status "Lancement de Service-Voiture..." "Info"
        Start-Process -FilePath "cmd" -ArgumentList "/c java -jar target/service-voiture-0.0.1-SNAPSHOT.jar" -WindowStyle Normal -PassThru | Out-Null
        Write-Status "Service-Voiture lancé dans une nouvelle fenêtre" "Success"
        Write-Status "Port: 8081" "Info"
    } else {
        Write-Status "Erreur lors de la compilation de Service-Voiture" "Error"
        Set-Location ".."
        exit 1
    }

    Set-Location ".."
    Write-Status "Attente du démarrage de Service-Voiture (10 secondes)..." "Info"
    Start-Sleep -Seconds 10
    Write-Host ""

    # Démarrer Service-Client
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Étape 4 : Démarrage de Service-Client" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""

    Write-Status "Compilation de Service-Client..." "Info"
    Set-Location "service-client"
    mvn clean package -DskipTests | Out-Null

    if ($LASTEXITCODE -eq 0) {
        Write-Status "Service-Client compilé" "Success"
        Write-Status "Lancement de Service-Client..." "Info"
        Start-Process -FilePath "cmd" -ArgumentList "/c java -jar target/service-client-0.0.1-SNAPSHOT.jar" -WindowStyle Normal -PassThru | Out-Null
        Write-Status "Service-Client lancé dans une nouvelle fenêtre" "Success"
        Write-Status "Port: 8080" "Info"
    } else {
        Write-Status "Erreur lors de la compilation de Service-Client" "Error"
        Set-Location ".."
        exit 1
    }

    Set-Location ".."
    Write-Host ""
}

# Résumé final
Write-Host "========================================" -ForegroundColor Green
Write-Host "TOUS LES SERVICES SONT DÉMARRÉS !" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

Write-Status "URLs d'accès:" "Info"
Write-Host "  🌐 Eureka Dashboard    : http://localhost:8761"
Write-Host "  📊 Grafana            : http://localhost:3000 (admin/admin)"
Write-Host "  🔍 Prometheus         : http://localhost:9090"
Write-Host "  🚀 Service-Client     : http://localhost:8080"
Write-Host "  🚗 Service-Voiture    : http://localhost:8081"
Write-Host ""

Write-Status "Prochaines étapes:" "Info"
Write-Host "  1. Ouvrir Grafana (http://localhost:3000)"
Write-Host "  2. Configurer le Dashboard si nécessaire"
Write-Host "  3. Lancer JMeter: jmeter.bat"
Write-Host "  4. Charger le plan de test: test_plan.jmx"
Write-Host "  5. Exécuter les tests"
Write-Host ""

Write-Status "Pour arrêter tous les services:" "Warning"
Write-Host "  1. Fermez chaque fenêtre de terminal Java"
Write-Host "  2. Exécutez: docker-compose down"
Write-Host ""

Write-Status "Pour voir ce script d'aide, exécutez: .\start-services.ps1 -Help" "Info"

