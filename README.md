# TP25 — Conteneurisation des microservices avec Docker et Consul

Ce projet reprend les services Client, Voiture et Gateway du TP23 et les déploie avec MySQL, Consul et phpMyAdmin au moyen de Docker Compose.

## Architecture

| Service Compose | Rôle | Port local |
| --- | --- | --- |
| `mysql` | Base de données des deux services | 3306 |
| `consul` | Découverte et contrôle de santé | 8500 |
| `client` | API des clients, base `Micro_ClientDB` | 8088 |
| `voiture` | API des voitures, base `Micro_VoitureDB` | 8089 |
| `gateway` | Routes vers les services enregistrés dans Consul | 8888 |
| `phpmyadmin` | Interface de gestion MySQL | 8081 |

Les six conteneurs partagent le réseau Docker `tp25`. Les adresses internes sont `mysql` et `consul`, jamais `localhost`. Le service Voiture résout `service-client` grâce à Spring Cloud LoadBalancer et Consul. Les Dockerfiles compilent le code dans une étape Maven, puis exécutent le JAR dans une image Java distincte.

## Démarrage

Prérequis : Docker Desktop avec le moteur Linux et Docker Compose.

```powershell
Copy-Item .env.example .env
# Modifier les deux mots de passe dans .env avant de démarrer.
docker compose up -d --build
docker compose ps
```

Le script `mysql/init.sql` crée la deuxième base et accorde les droits à l'utilisateur `tp25`. MySQL crée `Micro_ClientDB` et cet utilisateur via les variables d'environnement. L'initialisation SQL ne s'exécute que lors de la création du volume `mysql_data`.

## Vérification

```powershell
./scripts/smoke.ps1
```

Le script vérifie les API directes, les routes de la Gateway, la présence des trois services dans Consul et la relation entre une voiture et son client. Les URL utiles sont :

- [Consul](http://localhost:8500/ui/) : `gateway`, `service-client`, `service-voiture` doivent être enregistrés.
- [phpMyAdmin](http://localhost:8081/) : connexion avec `tp25` et le mot de passe `MYSQL_PASSWORD` du fichier `.env`.
- [Clients directs](http://localhost:8088/api/client) et [Voitures directes](http://localhost:8089/api/car).
- [Clients via Gateway](http://localhost:8888/clients) et [Voitures via Gateway](http://localhost:8888/voitures).
- [Santé Client](http://localhost:8088/actuator/health), [Voiture](http://localhost:8089/actuator/health) et [Gateway](http://localhost:8888/actuator/health).

La base Client contient trois exemples et la base Voiture trois voitures. L'insertion initiale vérifie que la table est vide pour éviter les doublons après un redémarrage.

Pour inspecter les journaux ou redémarrer Client :

```powershell
docker compose logs -f client voiture gateway
docker compose restart client
docker compose down
```

Le volume MySQL persiste après `docker compose down`.

## État des vérifications dans cet environnement

- `docker compose config --quiet` : valide.
- Compilation Java des trois modules : réussie. Le JAR Gateway a été produit avec succès.
- Création des JAR Client et Voiture, puis démarrage complet : non vérifiés ici. Le disque C: était plein pendant le téléchargement des images Docker ; le téléchargement a été arrêté. Le script de vérification peut être lancé dès que de l'espace est disponible.

## Structure

```text
clientService/     API Client et Dockerfile
voitureService/    API Voiture et Dockerfile
gatewayService/    Gateway et Dockerfile
mysql/init.sql     Deuxième base de données
compose.yaml       Six services, réseau et volume
scripts/smoke.ps1  Contrôles des API et de Consul
```
