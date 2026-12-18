# Changelog — eCampus UI (Flutter)

Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/).

## [Unreleased]

### Added

- Initialisation du dépôt Git dédié du client Flutter.
- Documentation : `README.md`, `docs/AUDIT_UI.md`, `docs/DESIGN_SYSTEM.md`, `docs/API_MAPPING.md`, `CONTRIBUTING.md`, `CHANGELOG.md`.
- Workflow GitHub Actions (`flutter analyze`, `flutter test`) épinglé sur Flutter 3.41.1 (Dart 3.11) et modèle de Pull Request.
- Smoke tests corrigés pour l'état déconnecté et l'accueil étudiant après connexion simulée.

### Changed

- `pubspec.yaml` nettoyé (description et commentaires de modèle).
- `.gitignore` complété pour les fichiers d'environnement locaux.

### Fixed

- Le test widget de départ ne dépendait pas du `Provider` et attendait l'accueil alors que l'application démarre sur l'écran de connexion.
- Débordements horizontaux sur l'écran de connexion (badge de rôle) et l'accueil (en-têtes de cartes, échéance, raccourcis) ; les raccourcis de cours deviennent horizontalement défilables.

## [0.1.0] — prototype

- Prototype d'interface Flutter : coque mobile/desktop, connexion simulée, accueil, cours et détail, calendrier, communauté/messagerie, profil.
- Identité visuelle verre/bordeaux/or et animations de base (apparition d'écran, double-tap cœur, barre de navigation).
