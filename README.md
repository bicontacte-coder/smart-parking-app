# Smart Parking App

## Présentation du projet

Application mobile de gestion des parkings intelligents.

Groupe 6 - Développement Mobile S5.

## Fonctionnalités principales

- Affichage des places libres en temps réel.
- Réservation des places de parking.
- Paiement simulé.
- Guidage vers les parkings.

## Technologies utilisées

- Flutter
- Dart
- flutter_map
- latlong2
- web_socket_channel

## Architecture du projet

```text
lib/
├── core/
│   ├── constants/
│   └── theme/
├── data/
│   ├── models/
│   ├── repositories/
│   └── services/
├── domain/
│   ├── entities/
│   └── repositories/
├── presentation/
│   ├── screens/
│   └── widgets/
└── main.dart
```

## Installation du projet

```bash
git clone https://github.com/bicontacte-coder/smart-parking-app.git
cd smart-parking-app
flutter pub get
flutter run
```
