# Smart Parking App – G6

## Présentation du projet

Smart Parking est une application mobile de gestion intelligente du stationnement permettant de rechercher des parkings à proximité, de réserver une place et de bénéficier d’un guidage GPS.

Projet universitaire – Développement Mobile S5.

## Fonctionnalités principales

- Inscription et connexion des utilisateurs.
- Consultation des parkings en mode visiteur.
- Géolocalisation et recherche de parkings.
- Affichage des places disponibles en temps réel.
- Sélection et réservation d’une place.
- Calcul automatique du prix selon la durée.
- Paiement simulé.
- Suivi et annulation des réservations.
- Guidage GPS et localisation de la place réservée.
- Consultation de l’historique et gestion du profil.
- Prévention des réservations multiples.

## Technologies utilisées

### Frontend
- Flutter et Dart
- Figma
- flutter_map
- Geolocator
- latlong2
- web_socket_channel

### Backend
- Node.js et Express.js
- PostgreSQL
- API REST et WebSocket
- JWT et bcrypt

### Cartographie
- OpenStreetMap
- Overpass API
- OSRM

### Déploiement
- Ubuntu
- Docker
- PM2
- Cloudflare Tunnel

## Architecture du projet

L’application repose sur une architecture client-serveur. Le frontend Flutter communique avec le backend Node.js via une API REST et des WebSockets. Les données sont stockées dans PostgreSQL.

```text
smart-parking-app/
├── backend/
└── lib/
    ├── core/
    ├── data/
    ├── domain/
    ├── presentation/
    │   ├── screens/
    │   └── widgets/
    └── main.dart
```

## Installation du projet

Prérequis : Flutter SDK et Android SDK.

```bash
git clone https://github.com/bicontacte-coder/smart-parking-app.git
cd smart-parking-app
flutter pub get
flutter run
```

Le fonctionnement complet de l’application nécessite un accès au serveur backend.

## Tests et validation

- Tests manuels des interfaces et de la navigation.
- Tests des API avec Postman.
- Tests de réservation et de paiement simulé.
- Tests de géolocalisation et de guidage GPS.
- Tests sur émulateur Android et appareil physique.

## Membres du groupe G6

- Bilal Laaziz
- El-Achab Ayoub
- N'ghouch Bilal
- Saghouri Ayoub

Université Mohammed Premier – Oujda.
