# Script pour télécharger et installer JMeter
# Run as Administrator

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Téléchargement et Installation de JMeter" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier si Java est installé
Write-Host "✓ Vérification de Java..." -ForegroundColor Green
java -version
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Java n'est pas installé!" -ForegroundColor Red
    exit 1
}

# Créer le répertoire de destination
$jmeterDir = "C:\JMeter"
$downloadDir = "C:\Users\$env:USERNAME\Downloads"
$jmeterZip = "$downloadDir\apache-jmeter-5.6.3.zip"

Write-Host ""
Write-Host "📥 Téléchargement de JMeter 5.6.3..." -ForegroundColor Yellow

# Télécharger JMeter
$url = "https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-5.6.3.zip"
$progressPreference = 'silentlyContinue'

try {
    Invoke-WebRequest -Uri $url -OutFile $jmeterZip
    Write-Host "✓ Téléchargement terminé" -ForegroundColor Green
} catch {
    Write-Host "✗ Erreur lors du téléchargement: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "📂 Extraction de JMeter..." -ForegroundColor Yellow

# Extraire le fichier ZIP
try {
    Expand-Archive -Path $jmeterZip -DestinationPath $jmeterDir -Force
    Write-Host "✓ Extraction terminée" -ForegroundColor Green
} catch {
    Write-Host "✗ Erreur lors de l'extraction: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "🔧 Configuration du PATH..." -ForegroundColor Yellow

# Ajouter JMeter au PATH
$jmeterBin = "$jmeterDir\apache-jmeter-5.6.3\bin"
$currentPath = [Environment]::GetEnvironmentVariable("Path", "User")

if (-not $currentPath.Contains($jmeterBin)) {
    [Environment]::SetEnvironmentVariable("Path", "$currentPath;$jmeterBin", "User")
    Write-Host "✓ JMeter ajouté au PATH" -ForegroundColor Green
} else {
    Write-Host "✓ JMeter déjà dans le PATH" -ForegroundColor Green
}

Write-Host ""
Write-Host "==================================" -ForegroundColor Green
Write-Host "✓ Installation terminée!" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Green
Write-Host ""
Write-Host "📍 JMeter installé à: $jmeterBin" -ForegroundColor Cyan
Write-Host ""
Write-Host "Prochaines étapes:" -ForegroundColor Yellow
Write-Host "1. Redémarrez PowerShell pour que le PATH soit mis à jour"
Write-Host "2. Puis exécutez: jmeter.bat"
Write-Host ""
Write-Host "Ou lancez directement:" -ForegroundColor Yellow
Write-Host "& '$jmeterBin\jmeter.bat'" -ForegroundColor Magenta
Write-Host ""

