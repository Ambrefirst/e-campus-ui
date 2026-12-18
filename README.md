# eCampus UI (Flutter)

[![UI CI](https://github.com/Ambrefirst/e-campus-ui/actions/workflows/ci.yml/badge.svg)](https://github.com/Ambrefirst/e-campus-ui/actions/workflows/ci.yml)

Client mobile et desktop de l'application **eCampus**, construit avec Flutter et l'API REST [`e-campus-api`](https://github.com/Ambrefirst/e-campus-api).

> **Statut actuel : prototype d'interface (données simulées).**
> Les écrans, la navigation, l'identité visuelle et plusieurs micro-interactions sont en place, mais l'application n'est **pas encore branchée sur l'API** : l'authentification, les cours, les notes, les messages, les photos et les publications sont des données de démonstration dans `lib/state.dart`. Les actions non implémentées ne doivent pas être présentées comme fonctionnelles.

## Objectif produit

Une application de gestion scolaire qui emprunte les codes des applications sociales (fil, réactions, commentaires, messagerie, profil, notifications, animations fluides) sans perdre la clarté d'une app d'école :

- le socle scolaire reste prioritaire : cours, supports, travaux, échéances, notes privées, absences ;
- les annonces officielles et le fil communautaire restent clairement séparés ;
- chaque rôle (Étudiant, Enseignant, Administrateur) aura son interface et ses permissions côté serveur ;
- les travaux hors classe (TP, exercices, projets) sont distingués des examens surveillés ;
- les notes et messages restent privés, sans classement public de popularité.

## Démarrage local

Prérequis : Flutter 3.41.1 (Dart 3.11), version validée en local et en CI, avec un émulateur/appareil ou Chrome/Windows.

```shell
flutter pub get
flutter run -d chrome        # ou -d windows / -d android
```

Vérifications :

```shell
flutter analyze
flutter test
```

## Structure

```text
lib/
  main.dart                 # point d'entrée, Provider
  theme.dart                # palette, GlassContainer, AnimatedFadeSlide, toast
  models.dart               # modèles UI (cours, posts, conversations…)
  state.dart                # état et données mockées (à éclater par feature)
  screens/
    login_screen.dart       # connexion simulée
    main_shell.dart         # coque mobile/desktop, navigation, modales
    home_screen.dart        # accueil et tableau de bord
    courses_screen.dart     # liste des cours
    course_detail_screen.dart # onglets Aperçu / Supports / Travail / Notes / Discussion
    calendar_screen.dart    # calendrier semaine/mois (dates figées)
    community_screen.dart   # fil communautaire et messagerie
    profile_screen.dart     # profil, édition, photo, enregistrés
test/widget_test.dart       # smoke tests
```

## Documentation

- [`docs/AUDIT_UI.md`](docs/AUDIT_UI.md) — audit écran par écran du prototype et corrections priorisées.
- [`docs/DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md) — tokens visuels, composants, animations et accessibilité.
- [`docs/API_MAPPING.md`](docs/API_MAPPING.md) — correspondance écrans ↔ endpoints API existants/à venir.
- [`CONTRIBUTING.md`](CONTRIBUTING.md) — workflow Git, conventions et checklist PR.
- [`CHANGELOG.md`](CHANGELOG.md) — historique des évolutions.

Documents de référence dans le dépôt API :
- [`RESUME_API_ET_UI.md`](https://github.com/Ambrefirst/e-campus-api/blob/main/RESUME_API_ET_UI.md)
- [`docs/PLAN_ACTION.md`](https://github.com/Ambrefirst/e-campus-api/blob/main/docs/PLAN_ACTION.md)

## Prochaines étapes

1. Lot 0 : dépôt propre, tests, CI (fait).
2. Lot 1 : couche réseau Flutter réelle, auth, accueil, cours, calendrier, notes et profil branchés sur l'API.
3. Lot 2 : refonte fluide du fil communautaire et de la messagerie (listes paresseuses, uploads, animations, modération).
4. Lot 3 : interfaces Enseignant et Administration pilotées par les permissions serveur.
5. Lot 4 : design system final, mode sombre complet, accessibilité, performances et livraison.
