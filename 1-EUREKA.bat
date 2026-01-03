java -jar target/eureka-server-0.0.1-SNAPSHOT.jar
echo.
echo ========================================
echo Lancement d'Eureka Server sur le port 8761
echo ========================================
echo.
mvn clean package -DskipTests
echo Compilation d'Eureka Server...
cd /d "C:\Users\mousaab\Desktop\TPS\Etude-de-cas-Clients-Synchrones-RestTemplate-vs-Feign-vs-WebClient-avec-Eureka\eureka-server"

REM À lancer dans Terminal 1
REM Script simple pour lancer Eureka Server

