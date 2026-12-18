# Guide de contribution — eCampus UI (Flutter)

Ce dépôt contient le client Flutter. Le backend et sa feuille de route sont dans [`e-campus-api`](https://github.com/Ambrefirst/e-campus-api).

## 1. Prérequis

- Flutter 3.35.7 (Dart 3.11), version de référence de la CI, et un appareil/émulateur, Chrome ou Windows.
- Lire `docs/DESIGN_SYSTEM.md`, `docs/AUDIT_UI.md` et `docs/API_MAPPING.md` avant de toucher à l'UI.
- Ne pas commiter de secrets, fichiers `.env`, captures temporaires, `build/`, `.dart_tool/`, `.idea/`, `*.iml` ou logs.

Commandes de base :

```shell
flutter pub get
flutter analyze
flutter test
```

## 2. Branches et commits

- `main` = état stable ; pas de push direct ni de force-push.
- Branches courtes : `feat/...`, `fix/...`, `docs/...`, `chore/...`, `refactor/...`.
- Commits conventionnels :
  - `feat(community): ajouter le fil paresseux et les réactions optimistes`
  - `fix(calendar): corriger la navigation de semaine`
  - `docs: compléter l'audit UI`
  - `chore(ci): ajouter le workflow Flutter`
- Référencer les IDs du plan (`UI-201`, `API-105`…) dans les commits et PR.

## 3. Règles d'architecture et d'UI

- **Feature-first** : code par domaine dans `lib/features/<domaine>/`, widgets partagés dans `lib/shared/`, infrastructure dans `lib/core/`.
- **Pas de nouvel état fourre-tout** : éclater `AppState` en états/repositories par feature. Un écran ne doit pas importer directement les données mockées d'un autre domaine.
- **Aucune fonctionnalité factice** : une action non branchée est retirée ou explicitement marquée « démo » (mode debug uniquement). Pas de faux badge ni de compteur codé en dur.
- **Réseau** : passer par les repositories et le client HTTP central ; jamais d'appel HTTP direct dans un `build()`.
- **Permissions** : l'UI s'appuie sur les rôles/permissions fournis par le serveur ; pas de bascule de rôle locale en build de production.
- **Design** : utiliser les tokens et composants du design system ; ne pas introduire de couleurs/tailles codées en dur sans les ajouter aux tokens.
- **Animations** : durées 120–350 ms, courbes cohérentes, respect de `MediaQuery.disableAnimations`, pas d'animation coûteuse dans les listes.
- **Performance** : listes longues en `CustomScrollView`/`SliverList`, éviter `shrinkWrap: true`, limiter `BackdropFilter` aux surfaces flottantes.
- **Accessibilité** : libellés sémantiques, zones tactiles ≥ 44×44, contraste AA, texte lisible (corps ≥ 13 px).

## 4. Tests et PR

- Ajouter ou mettre à jour les tests widget/unitaires pour chaque écran ou logique modifiée.
- `flutter analyze` doit rester sans erreur et `flutter test` vert.
- Mettre à jour `docs/API_MAPPING.md` si un écran change d'endpoint, `docs/PLAN_ACTION.md` (dépôt API) et `CHANGELOG.md` si le comportement change.
- Pour tout changement visuel : joindre une capture mobile et/ou desktop à la PR.

Checklist PR :

- [ ] Branche propre, nom explicite, aucun fichier généré.
- [ ] `flutter analyze` et `flutter test` passent (CI verte).
- [ ] Comportement réel ou état vide/erreur propre (pas de mock caché).
- [ ] Permissions et confidentialité respectées.
- [ ] Design system et accessibilité vérifiés.
- [ ] Documentation et CHANGELOG à jour.
