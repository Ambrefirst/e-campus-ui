# Audit de l'UI Flutter eCampus

Date : 18 décembre 2026
Périmètre : `e_campus_ui/lib` (prototype actuel), comparé à la maquette `social-navigation-preview.html` et à l'API `e-campus-api`.
Objectif : lister précisément ce qui fonctionne, ce qui est simulé et ce qui doit être corrigé pour une application **fonctionnelle, fluide et crédible**.

> Légende priorités : **P0** bloquant avant branchement réel · **P1** important pour l'expérience · **P2** finition / polish.
> Référence plan : `e-campus-api/docs/PLAN_ACTION.md` (IDs `UI-xxx`, `API-xxx`).
> Corrections déjà appliquées au lot 0 : test widget réparé (Provider + écran de connexion), débordements horizontaux corrigés sur l'écran de connexion et l'accueil, raccourcis de cours rendus défilables horizontalement.
> Version SDK : le prototype est validé avec Flutter 3.35.7 (Dart 3.11). Les versions stables plus récentes (≥ 3.47) déprécient `package:flutter/material.dart` au profit de `package:material_ui/material_ui.dart` ; la migration correspondante est à planifier avant de monter de version.

---

## 1. Verdict global

Le prototype a une **vraie base visuelle et fonctionnelle côté navigation** : palette cohérente, coque mobile/desktop, 5 sections, écrans riches, double-tap cœur, recherche, notifications, profil éditable. `flutter analyze` ne remonte aucune erreur.

En revanche, **tout le comportement est simulé** :
- pas de client HTTP ni de stockage de session ;
- authentification et rôle déduits du texte de l'email ;
- données codées en dur dans `lib/state.dart` ;
- badges et compteurs fixes ;
- actions qui affichent un succès sans rien appeler ni téléverser ;
- écrans Notes / Travail à faire / Discussion et administration absents.

Le prototype est donc une **excellente maquette interactive**, pas encore une application. La priorité n'est pas d'ajouter d'autres effets, mais de **brancher les parcours réels**, puis de transformer les animations en micro-interactions utiles et performantes.

### Ce qui est bon et à garder

- Identité visuelle papier chaud / bordeaux / or / verre, sobre et distinctive.
- Navigation 5 onglets (Accueil, Cours, Agenda, Communauté, Profil), coque desktop avec rail.
- Séparation visuelle annonces officielles / fil communautaire / notes privées.
- Onglets de cours (Aperçu, Supports, Travail à faire, Notes, Discussion) et filtres du calendrier.
- Carte d'identité du profil, édition « À propos » et liens, modale « Enregistrés ».
- Double-tap cœur, apparition des écrans, barre de navigation en verre.
- Structure lisible : thème, modèles, état, écrans séparés.

---

## 2. Problèmes transverses

| # | Constat | Impact | Action | Priorité |
|---|---|---|---|---|
| T1 | `AppState` (556 lignes) mélange auth simulée, données métier, navigation, filtres, profil, posts et messages | Difficile à brancher, à tester et à faire évoluer | Éclater par feature + repositories + client HTTP (`UI-101`) | P0 |
| T2 | Aucune dépendance réseau, aucun stockage sécurisé, aucune couche d'erreur | L'app ne peut pas fonctionner avec l'API | Ajouter `dio`/`http`, `flutter_secure_storage`, `go_router`, modèles typés | P0 |
| T3 | Rôle déduit de l'email (`contains('diallo')`, `teacher`, `prof`) + bascule de rôle locale desktop | Faille de logique et contournement des permissions | Rôle et permissions issus de `/api/auth/me` ; bascule locale supprimée en production (`UI-102`, `UI-301`) | P0 |
| T4 | Données, dates, compteurs et badges codés en dur | Fausse impression de fonctionnement ; bugs visibles | Brancher les endpoints ou afficher des états vides réels ; aucun compteur constant (`UI-103` à `UI-107`) | P0 |
| T5 | Actions factices : téléchargement, ajout de support, photo, signalement, enregistrement d'annonce, recherche | Perte de confiance utilisateur | Supprimer, marquer « démo » en debug, ou implémenter réellement | P0 |
| T6 | Listes dans `SingleChildScrollView` + `ListView(shrinkWrap: true, physics: NeverScrollable)` | Tous les éléments sont construits d'un coup ; scroll et mémoire dégradés avec de vraies données | `CustomScrollView` + `SliverList`/`SliverAnimatedList` paginées (`UI-201`) | P1 |
| T7 | `GlassContainer` avec `BackdropFilter` sur presque chaque carte | Coût GPU élevé, risque de saccades sur mobile modeste | Réserver le blur aux barres flottantes/dialogues/en-têtes ; cartes en surface translucide sans blur | P1 |
| T8 | Couleurs, tailles et polices codées en dur ; `Georgia`/`Segoe UI` non embarquées | Rendu différent selon les appareils, incohérences | Tokens + polices embarquées (`UI-401`) | P1 |
| T9 | Mode sombre partiel : seuls fonds de Scaffold/AppBar/barre changent | Cartes claires, contrastes cassés | Soit mode sombre complet tokenisé, soit masquer l'option en attendant | P1 |
| T10 | Textes 7–11 px fréquents, zones tactiles parfois < 44 px, pas de `Semantics` | Lisibilité et accessibilité insuffisantes | Revoir l'échelle typographique, tailles min, labels sémantiques (`UI-402`) | P1 |
| T11 | Écran reconstruit à chaque changement d'onglet (`switch` sur `currentScreen`) ; état local et scroll perdus | Retour à chaque onglet = perte de contexte et rejeu de `AnimatedFadeSlide` | `go_router` avec `StatefulShellRoute` ou `IndexedStack` ; conserver le scroll | P1 |
| T12 | Aucune gestion chargement / vide / erreur / hors-ligne | Écrans blancs ou données figées en cas de réseau lent | Squelettes shimmer, états vides illustrés, erreurs avec bouton Réessayer | P1 |
| T13 | Aucune interface Enseignant dédiée ni Administration | Rôles API inexploités | Shells et écrans par rôle (`UI-301` à `UI-303`) | P1/P2 |
| T14 | Un seul test widget, initialement cassé (sans `Provider`, attend l'accueil alors que l'app démarre déconnectée) | Aucune protection contre les régressions | Corrigé dans le lot 0 ; ajouter tests d'écrans et de logique | P1 |

---

## 3. Audit écran par écran

### 3.1 Connexion — `login_screen.dart`

**Constat**
- Champs préremplis avec un email de démo et `••••••••` ; boutons « Compte Étudiante / Professeur ».
- `_handleLogin` attend 600 ms puis appelle `state.login(email)`.
- Le rôle est déduit du texte de l'email (`diallo`, `teacher`, `prof`).
- Aucune validation, aucune erreur serveur, aucun « mot de passe oublié », aucune persistance de session.

**Action**
- Brancher `POST /api/auth/token` (après ajout de l'alias email côté API), stocker les jetons de façon sécurisée, appeler `/api/auth/me`.
- Afficher les erreurs réelles (`code` + `fields[]`), désactiver le bouton pendant l'appel, gérer clavier/retour.
- Retirer la détection de rôle par email et les presets en production (éventuellement conservés en mode démo debug).
- Ajouter mot de passe oublié / changement de mot de passe quand l'API le propose.
- **Priorité : P0** (`UI-102`).

### 3.2 Coque, navigation, en-tête — `main_shell.dart`

**Constat**
- Navigation par `currentScreen` String ; pas de routes, pas de deep link, pas de conservation d'état d'onglet.
- Barre supérieure affichée/masquée par condition (`appBar: state.isAppBarVisible ? AppBar(...) : null`) : le contenu saute de 56 px au scroll.
- Badges codés en dur : Communauté `3`, Calendrier `2` ; notifications = `state.notifications.length` (total, pas non-lues).
- Le hub « hamburger » contient des entrées factices : « Enregistrements » ouvre le profil, « Groupes & Classes » ouvre la communauté, « Sécurité », « Préférences », « Aide » ne font rien.
- Bascule Étudiante/Enseignante sur desktop purement locale.
- « Rafraîchir » (`refreshData`) attend 600 ms sans recharger de données.
- Barre de navigation mobile en verre : bonne idée, à conserver ; en-tête à animer.
- Pas d'entrée Administration.

**Action**
- `go_router` + shell par rôle ; `StatefulShellRoute` pour conserver les onglets.
- En-tête repliable avec `SliverAppBar`/animation de hauteur et opacité (pas de saut).
- Compteurs réels depuis le dashboard ; masquer un badge à zéro.
- Hub : chaque entrée ouvre un écran réel ou est retirée ; « Enregistrés » ouvre la vraie liste ; réglages branchés.
- Supprimer la bascule de rôle locale ; prévoir éventuellement un mode aperçu debug explicite (`ENABLE_DEMO_PREVIEW`).
- **Priorité : P0/P1** (`UI-101`, `UI-102`, `UI-205`, `UI-301`).

### 3.3 Accueil — `home_screen.dart`

**Constat**
- Cartes entièrement statiques : annonce « Samira Diallo », travail « Projet de base de données », post « Yanis N. », note « 15,0 ».
- La carte de note privée s'affiche aussi pour le rôle Enseignant.
- Le bouton « Enregistrer » de l'annonce affiche juste un SnackBar.
- Le raccourci « Voir mon agenda » est correct ; le bouton enseignant « Créer un travail » ouvre un formulaire qui ajoute un événement au **18 à 14:00** en dur.
- Les raccourcis de cours sont dans une `Row` fixe : risque de débordement avec plus de 4 cours.
- Aucun compteur réel, aucune hiérarchie de chargement.

**Action**
- Alimenter depuis `/api/student-portal/dashboard` (ou équivalent enseignant) : vraies nouveautés, prochaines échéances, non-lues, cours du jour.
- Filtrer les cartes par rôle (pas de note privée côté enseignant).
- Rendre les raccourcis horizontalement scrollables ou en grille adaptative.
- Formulaire de création avec date/heure/type/classe réels + validation.
- Liens vers les sources (cours, calendrier, annonce) et états vide/erreur/chargement.
- **Priorité : P1** (`UI-103`, `API-107`).

### 3.4 Cours et détail — `courses_screen.dart`, `course_detail_screen.dart`

**Constat**
- Liste des cours statique, sans recherche, filtre, état vide, ni compteur réel de nouveautés.
- Détail : onglets construits, mais Notes / Travail à faire / Discussion affichent un simple encart explicatif.
- Supports : un faux PDF « Support de cours · 2,4 Mo » est toujours affiché ; « Ouvrir ↓ » ouvre une fausse visionneuse « Page 1 / 12 » ; « Télécharger » affiche un SnackBar.
- Enseignant : « Ajouter un support » ne demande qu'un titre et un type, crée une taille fictive « 1,5 Mo » et ne téléverse rien.
- Périodes limitées à « Période 1 / Période 2 » avec textes codés en dur.
- Pas de détail de leçon ni de pièces jointes réelles.

**Action**
- Brancher la liste des cours de l'étudiant/enseignant, le détail, les leçons par période et les ressources (URL, téléchargement réel, ouverture PDF/image, lien externe).
- Upload réel côté enseignant avec sélection de fichier, progression, erreur, suppression ; types et tailles réels.
- Implémenter les onglets Notes (notes privées de la matière), Travail à faire (travaux réels de la matière), Discussion (si validée au Lot 2/3, sinon retirer).
- Rendre les périodes dynamiques (semestres/périodes définis par l'établissement).
- **Priorité : P1** (`UI-104`, `API-104`, `API-105`, `API-106`).

### 3.5 Calendrier — `calendar_screen.dart`

**Constat**
- Date de base figée au `11 janvier 2027` ; « aujourd'hui » figé au 14 janvier 2027.
- Vue mensuelle toujours « Janvier 2027 », 31 jours, cases non cliquables ; les jours passés sont calculés avec `dayNum < 14`.
- Les événements sont associés aux jours par leur **numéro** uniquement : collision possible entre mois/semaines.
- La vue Agenda (`calendarView = 'agenda'`) et le filtre `Campus` existent dans l'état mais **pas dans l'interface**.
- L'en-tête (titre + sous-titre longs + bouton) est une `Row` sans `Expanded` autour du texte : risque de débordement sur petit écran.
- Ajout d'événement enseignant : jour `18`, heure `14:00` codés en dur, pas de sélection de classe/type complet.
- Aucun détail d'événement, aucun rappel réel, pas d'export ICS.

**Action**
- Utiliser l'heure et le fuseau réels ; données depuis `/api/student-portal/calendar?from=&to=` (séances, travaux, examens, événements campus).
- Vues Semaine / Mois / Agenda réelles, navigation par semaine/mois, sélection de jour par date complète.
- Ajouter le filtre Campus, la distinction visuelle travail hors classe / examen surveillé.
- Rendre l'en-têteresponsive (`Expanded`/`Wrap`), ajouter un bouton « Aujourd'hui ».
- Formulaire enseignant complet (titre, type, classe/matière, date/heure, consignes) ; export ICS via endpoint.
- **Priorité : P1** (`UI-105`, `API-105`).

### 3.6 Communauté — `community_screen.dart`

#### Fil et composer
**Constat**
- Filtrer les posts repose sur des données locales ; filtres `Pour toi / Mes classes / Campus` sans animation de transition.
- Composer : texte + visibilité uniquement ; **pas de photo/vidéo** contrairement à la maquette ; pas de compteur visible en dehors de `maxLength` masqué ; publication locale instantanée.
- Bouton « réponses » sans action ; compteur `replyCount` statique ; pas de vue détail ni de commentaires.
- « Utile » déclenche un like stocké dans `likedPostIds` ; libellé et état sémantique mélangés ; pas de compteur.
- Double-tap : appelle `toggleLikePost` → un double-tap sur un post déjà aimé **retire** le like ; l'animation est un simple scalaire blanc, non centrée sur le média, sans haptique.
- « Enregistrer » affiche un toast avec icône marque-page même pour d'autres actions (`showFacebookToast`), et le toast n'est pas fermable au swipe.
- « Masquer » retire localement sans annulation ; « Signaler » affiche seulement un SnackBar.
- Carte de post entière dans un `GestureDetector` : le double-tap peut entrer en conflit avec les boutons ; accessibilité limitée.
- `ListView` imbriquée non paresseuse ; aucune pagination ; état local `_selectedAudience` et scroll perdus quand on change d'onglet.
- Le badge « Messages » de l'onglet est codé en dur à `3`.

**Action**
- API sociale complète (`API-201` à `API-205`), puis :
- `CustomScrollView` + `SliverList` paginée par curseur, rafraîchissement réel, états squelette/vide/erreur/fin de liste.
- Likes optimistes avec rollback ; double-tap qui **ajoute uniquement** le like, burst cœur + fondu + scale + haptique, compteur animé.
- Composer avec sélection d'audience, pièces jointes image/vidéo, aperçu, progression d'upload, annulation.
- Bottom sheet commentaires avec réponses imbriquées et clavier géré ; page détail avec transition partagée (`Hero`).
- Menu post : masquer avec « Annuler », signaler avec motif, suppression de ses propres posts.
- Pilule de filtre animée ; en-tête repliable ; re-tap onglet → scroll-to-top animé.
- **Priorité : P1** (`UI-201` à `UI-205`, `UI-208`).

#### Messages et demandes
**Constat**
- La liste des conversations affiche un point vert « en ligne » pour tout le monde, y compris les groupes de classe ; pas de vrai compteur non-lus.
- Le fil de discussion a une hauteur fixe de 280 px ; l'indicateur « Typing Indicator » est annoncé en commentaire mais absent ; pas d'accusé de lecture, pas de séparateur de date, pas d'envoi de pièce jointe.
- `onSubmitted` et bouton d'envoi fonctionnent en local, mais `firstWhere` sur `activeConversationId` peut lever une exception si l'identifiant est invalide.
- `_chatScrollController` est partagé entre conversations ; pas de scroll automatique à l'ouverture.
- Onglet Demandes : Accepter/Ignorer simulés, pas de Refuser/Signaler contrairement à la maquette ; cartes non animées.
- Aucune persistance, aucun non-lu global réel.

**Action**
- Brancher la messagerie REST (`API-203`) : conversations, messages paginés, envoi optimiste, marquage lu, demandes complètes (Accepter/Ignorer/Refuser/Signaler).
- Bulles en apparition animée, séparateurs de date, scroll intelligent (bas uniquement si déjà en bas), clavier géré, bouton envoi désactivé si vide.
- Indicateur de saisie et présence uniquement si le temps réel (`API-206`) est validé ; sinon ne pas l'afficher.
- **Priorité : P1** (`UI-206`, `API-203`, `API-206` à valider).

### 3.7 Profil — `profile_screen.dart`

**Constat**
- La modale photo est une simulation : elle appelle `setCustomProfilePhoto('camera_photo' | 'gallery_photo' | 'file_photo')`, affiche un succès immédiat, ne prend aucune photo et ne respecte pas la règle « en attente de validation admin ».
- `isPhotoPendingValidation`, `submitPhotoRequest` et `customProfilePhoto` existent dans l'état mais ne sont pas utilisés/affichés.
- Pas de sélection de fichier réelle, ni aperçu, ni consentement, ni règles JPG/PNG/WEBP ≤ 5 Mo, ni motif de refus.
- Les liens sont affichés en `Text` non cliquable (`${link['name']} ↗`) ; pas de validation d'URL.
- « Confidentialité du compte » et « Préférences de notification » ne font rien.
- « Enregistrements » ouvre une modale fonctionnelle mais basée sur les posts locaux ; le hub ouvre le profil au lieu de cette modale.
- Le statut de visibilité du profil n'est pas affiché ; aucun profil public d'un pair.

**Action**
- Brancher le profil réel (`GET/PATCH`), validation des champs, état de sauvegarde, gestion des erreurs.
- Implémenter le flux photo complet : picker, compression/contrôle 5 Mo, aperçu, consentement, envoi `PENDING`, affichage du statut, notification de décision admin.
- Ouvrir les liens avec `url_launcher` après validation.
- Brancher ou masquer les réglages non implémentés ; ajouter la consultation de profils publics sans bouton Modifier.
- **Priorité : P1** (`UI-106`, `UI-107`, `UI-207`, `API-103`).

### 3.8 Recherche, notifications et modales — `main_shell.dart`

**Constat**
- Recherche purement locale sur cours/événements/posts, sans personnes, messages, ressources ; aucun debounce ni état « aucun résultat » soigné.
- Les notifications ne sont jamais marquées lues, sans action de navigation par item, sans pagination ni distinction de type ; le badge compte le total.
- Dialogues à largeur fixe (380–480 px) : risque de contrainte sur petits écrans ; pas de bottom sheet mobile.
- `_showGlobalSearchModal` n'affiche rien quand la requête est vide (pas de suggestions/récents).

**Action**
- Recherche serveur `/api/search` avec debounce, filtres par type, récents (stockage local), permissions ; en desktop, raccourci `Ctrl/Cmd+K`.
- Centre de notifications complet : non-lues, marquer lu / tout lire, types avec icône, navigation vers la cible (`target`).
- Modales adaptatives : bottom sheet plein écran sur mobile, dialogue centré sur desktop ; tailles max sûres.
- **Priorité : P1/P2** (`UI-403`, `API-401`, `API-107`).

### 3.9 Thème et composants — `theme.dart`

**Constat**
- Palette centralisée dans `EcampusColors`, mais de nombreuses couleurs sont encore écrites en dur dans les écrans.
- `GlassContainer` utilise `BackdropFilter` partout + ombres ; coût de rendu.
- `showFacebookToast` est mal nommé, utilise toujours une icône marque-page, ne gère pas le swipe ni la durée liée à l'accessibilité.
- `AnimatedFadeSlide` est un composant utile mais rejoué à chaque changement d'écran ; pas de transition entre onglets.
- `fontFamily: 'Georgia'` et `'Segoe UI'` sans assets embarqués : rendu variable.
- Pas de `ThemeExtension` ni de mode sombre complet.

**Action**
- Voir [`DESIGN_SYSTEM.md`](DESIGN_SYSTEM.md) : tokens, typographie embarquée, surfaces, mouvement, accessibilité.
- Renommer/refondre les composants partagés (`AppToast`, `SurfaceCard`, `Motion`), limiter le blur, tokeniser le sombre.
- **Priorité : P1/P2** (`UI-401`, `UI-402`, `UI-404`).

---

## 4. Plan de refonte de la communauté (résumé exécutable)

1. **Socle** : API posts/commentaires/réactions/sauvegardes/signalements + médias (`API-201`, `API-202`), modèle Flutter `Post`, `Comment`, `ReactionCount`, repository paginé.
2. **Liste** : `CustomScrollView` avec en-tête repliable, composer sticky, `SliverList` paginée, chargement initial en skeletons, fin de liste « Vous êtes à jour ».
3. **Carte post** : surfaces sans blur, image avec `Hero`, double-tap burst + haptique + like optimiste non inversible, barre d'actions (réactions, commentaires, enregistrer, menu), compteurs animés (`TweenAnimationBuilder`/`AnimatedSwitcher`).
4. **Commentaires** : `showModalBottomSheet` `isScrollControlled`, liste paresseuse, réponses imbriquées, envoi optimiste, clavier collé.
5. **Composer** : texte + audience + ajout média avec prévisualisation, compression et progression ; publication optimiste ou spinner clair.
6. **Filtres et transitions** : pilule glissante, `AnimatedSwitcher` fil ↔ messages, `SharedAxis` vers le détail, `Hero` avatar → profil.
7. **Messages** : liste avec compteur non-lus réel, thread avec bulles animées, accusés de lecture, demandes complètes ; pas de faux « en ligne ».
8. **Qualité** : tests widget des interactions (double-tap, like rollback, commentaire), profiling scroll, respect `disableAnimations`, mode sombre complet.

---

## 5. Checklist « zéro faux » avant livraison

À vérifier dans toute PR :

- [ ] Aucun compteur/badge constante (`3`, `2`, `state.notifications.length` pour les non-lues).
- [ ] Toute action bouton appelle un endpoint réel ou ouvre un écran réel ; sinon elle est retirée/marquée démo.
- [ ] Aucun téléchargement/upload simulé sans fichier réel.
- [ ] Aucune photo validée sans passage par `PENDING` → `APPROVED`.
- [ ] Aucune date « aujourd'hui » codée en dur.
- [ ] Rôle et permissions issus du serveur ; aucune bascule locale en production.
- [ ] États chargement, vide, erreur et hors-ligne présents sur chaque écran de données.
- [ ] Aucune donnée personnelle réelle dans les exemples ou les tests.
