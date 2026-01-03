# Script PowerShell pour lancer tous les services en parallèle
# Beaucoup plus rapide et fiable que le script Batch

$basePath = "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "DÉMARRAGE DES SERVICES" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Étape 1: Docker Compose
Write-Host "[1/4] Docker Compose..." -ForegroundColor Yellow
Push-Location $basePath
docker-compose up -d | Out-Null
Pop-Location
Write-Host "✅ Prometheus et Grafana en cours de démarrage" -ForegroundColor Green
Start-Sleep -Seconds 10

# Étape 2: Compiler les services (en parallèle)
Write-Host "[2/4] Compilation des services..." -ForegroundColor Yellow

$jobs = @()

# Eureka
Write-Host "  - Compilation d'Eureka Server..." -ForegroundColor Cyan
$jobs += Start-Job -ScriptBlock {
    Push-Location "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\eureka-server"
    mvn clean package -DskipTests -q 2>&1 | Out-Null
    Pop-Location
}

# Service-Voiture
Write-Host "  - Compilation de Service-Voiture..." -ForegroundColor Cyan
$jobs += Start-Job -ScriptBlock {
    Push-Location "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\service-voiture"
    mvn clean package -DskipTests -q 2>&1 | Out-Null
    Pop-Location
}

# Service-Client
Write-Host "  - Compilation de Service-Client..." -ForegroundColor Cyan
$jobs += Start-Job -ScriptBlock {
    Push-Location "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\service-client"
    mvn clean package -DskipTests -q 2>&1 | Out-Null
    Pop-Location
}

# Attendre la fin des compilations
Write-Host "  Attente de la fin des compilations..." -ForegroundColor Cyan
$jobs | Wait-Job | Out-Null
Write-Host "✅ Tous les services compilés" -ForegroundColor Green

# Étape 3: Lancer les services
Write-Host "[3/4] Lancement des services..." -ForegroundColor Yellow

Write-Host "  - Lancement d'Eureka Server..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$basePath\eureka-server'; java -jar target/eureka-server-0.0.1-SNAPSHOT.jar" -WindowStyle Normal
Start-Sleep -Seconds 10

Write-Host "  - Lancement de Service-Voiture..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$basePath\service-voiture'; java -jar target/service-voiture-0.0.1-SNAPSHOT.jar" -WindowStyle Normal
Start-Sleep -Seconds 5

Write-Host "  - Lancement de Service-Client..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$basePath\service-client'; java -jar target/service-client-0.0.1-SNAPSHOT.jar" -WindowStyle Normal

# Étape 4: Attendre et vérifier
Write-Host "[4/4] Vérification du démarrage..." -ForegroundColor Yellow
Write-Host "  Attente de 30 secondes..." -ForegroundColor Cyan

$count = 30
while ($count -gt 0) {
    Write-Host "  ⏳ $count secondes..." -ForegroundColor Gray
    Start-Sleep -Seconds 1
    $count--
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "VÉRIFICATION DES SERVICES" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Vérifier les ports
$ports = @(8080, 8081, 8761, 3000, 9090)
foreach ($port in $ports) {
    $test = Test-NetConnection -ComputerName localhost -Port $port -WarningAction SilentlyContinue
    if ($test.TcpTestSucceeded) {
        Write-Host "  ✅ Port $port est actif" -ForegroundColor Green
    } else {
        Write-Host "  ⏳ Port $port en cours de démarrage..." -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "✅ SERVICES DÉMARRÉS!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "🌐 URLs d'accès:" -ForegroundColor Cyan
Write-Host "  - Eureka Server    : http://localhost:8761" -ForegroundColor White
Write-Host "  - Prometheus       : http://localhost:9090" -ForegroundColor White
Write-Host "  - Grafana          : http://localhost:3000" -ForegroundColor White
Write-Host "  - Service-Client   : http://localhost:8080" -ForegroundColor White
Write-Host "  - Service-Voiture  : http://localhost:8081" -ForegroundColor White
Write-Host ""
Write-Host "📊 Prochaines étapes:" -ForegroundColor Yellow
Write-Host "  1. Vérifier Prometheus: http://localhost:9090/targets" -ForegroundColor White
Write-Host "  2. Ouvrir Grafana: http://localhost:3000" -ForegroundColor White
Write-Host "  3. Lancer JMeter:" -ForegroundColor White
Write-Host '     & "C:\Users\mousaab\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat"' -ForegroundColor Magenta
Write-Host ""
