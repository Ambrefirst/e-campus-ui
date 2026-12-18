# Correspondance écrans Flutter ↔ API e-Campus

Date : 18 décembre 2026
Références API : `e-campus-api` (`README.md`, `RESUME_API_ET_UI.md`, `docs/PLAN_ACTION.md`).
Base locale : `http://localhost:8081`.

> Statuts API : **Existant** (vérifié), **Partiel** (existe mais insuffisant pour l'écran), **À ajouter** (planifié dans le plan d'action).

---

## 1. Principes de branchement

1. **Auth** : `POST /api/auth/token` renvoie un access token (1 h). Aujourd'hui le champ s'appelle `username` (alias `identifiant`) ; l'alias `email` est à ajouter (`API-101`). Le client envoie `Authorization: Bearer <token>`.
2. **Identité** : appeler `GET /api/auth/me` au démarrage et après connexion. Aujourd'hui la réponse ne contient que `username` et `role` ; elle doit être enrichie (`API-101`) avant de piloter l'UI par rôle.
3. **Rôles** : `STUDENT`, `TEACHER`, `ADMINISTRATOR`. Toute navigation et tout écran doivent vérifier les permissions fournies par le serveur, pas une déduction locale.
4. **Configuration** : `API_BASE_URL` injectée via `--dart-define` ; aucune URL en dur dans les écrans.
5. **Erreurs** : intercepter les statuts 400/401/403/404/409/5xx, tenter un refresh sur 401 (quand disponible), afficher un message clair et un bouton Réessayer.
6. **Dates** : l'API actuelle renvoie des `LocalDateTime` sans fuseau ; en attendant le contrat `API-102`, utiliser le fuseau établissement (à récupérer dans `/api/institution`) et ne pas coder de dates fixes.
7. **Uploads** : multipart avec progression, limite de taille, contrôle MIME côté client en complément du serveur.
8. **Mode démo** : les données mockées actuelles ne doivent être accessibles qu'avec `ENABLE_DEMO_PREVIEW=true` en debug, jamais en production.

---

## 2. Par écran

### 2.1 Connexion — `login_screen.dart`

| Besoin | Endpoint / contrat | Statut | Action UI |
|---|---|---|---|
| Connexion email + mot de passe | `POST /api/auth/token` avec `username`/`email` + `password` | Partiel (email refusé aujourd'hui) | Envoyer `username` pour l'instant, basculer sur email dès `API-101` |
| Identité + rôle + permissions | `GET /api/auth/me` | Partiel | Récupérer aussi prénom, nom, `studentId`/`teacherId`, classe, avatar, permissions (`API-101`) |
| Rafraîchir la session | `POST /api/auth/refresh` | À ajouter | Intercepteur + stockage sécurisé (`UI-101`, `UI-102`) |
| Déconnexion | `POST /api/auth/logout` | À ajouter | Purger jetons + rediriger vers login |
| Mot de passe oublié / changement | endpoints dédiés | À ajouter | Écrans associés |
| Erreurs de validation | format d'erreur normalisé | Partiel | Afficher par champ (`fields[]`) après `API-102` |

### 2.2 Coque et navigation — `main_shell.dart`

| Besoin | Endpoint / source | Statut | Action UI |
|---|---|---|---|
| Rôle et permissions | `/api/auth/me` | Partiel | Routes et onglets par rôle (`UI-301`) |
| Compteurs non-lues | dashboard + `/api/notifications` | Partiel (`API-107`) | Badges réels, masqués à zéro |
| Profil résumé | `/api/auth/me` | Partiel | Avatar réel ou initiales, nom, rôle/classe |
| Recherche globale | `/api/search?q=&types=` | À ajouter (`API-401`) | Debounce, récents, résultats par type |
| Notifications | portail étudiant/enseignant `/notifications` | Partiel | `unreadOnly`, `read-all`, navigation via `target` |
| Menu / paramètres | préférences | À ajouter | Brancher ou masquer les entrées factices |

### 2.3 Accueil — `home_screen.dart`

| Bloc | Endpoint / source | Statut | Action UI |
|---|---|---|---|
| Salutation / identité | `/api/auth/me` | Partiel | `firstName`, rôle, classe |
| Raccourcis cours | `/api/student-portal/courses` (ou teacher) | À ajouter (`API-104`) | Vraie liste, compteur de nouveautés |
| Annonces officielles | `/api/announcements` | Partiel (globales) | Ajouter scope/auteur/épingle/expiration (`API-107`) |
| Prochaines échéances | calendrier fusionné | À ajouter (`API-105`) | Trier par date réelle, lien vers calendrier/cours |
| Note privée | `/api/student-portal/grades` | Partiel (filtres/moyennes à ajouter) | Visible étudiant uniquement (`API-106`) |
| Fil communautaire | posts paginés | À ajouter (`API-201`) | Aperçu de 2–3 posts réels avec lien vers le fil |
| Messages | conversations | À ajouter (`API-203`) | Dernier message + non-lus réels |
| Dashboard | `/api/student-portal/dashboard`, `/teacher-portal/dashboard` | À ajouter (`API-107`) | Un appel agrégé pour l'accueil |

### 2.4 Cours et détail — `courses_screen.dart`, `course_detail_screen.dart`

| Bloc | Endpoint / source | Statut | Action UI |
|---|---|---|---|
| Liste des cours | `/api/student-portal/courses` / `/teacher-portal/courses` | À ajouter (`API-104`) | Contenu réel, recherche/filtre |
| Détail cours | `/api/student-portal/courses/{id}` | À ajouter | En-tête, enseignant, classe, coefficient |
| Leçons par période | inclus dans détail ou `/lessons` | À ajouter | Périodes dynamiques |
| Ressources | `/resources`, upload/download | À ajouter | Téléversement réel enseignant, ouverture/téléchargement étudiant |
| Travail à faire | `/api/student-portal/assignments` + `/credit` | À ajouter (`API-105`) | Liste avec type (TP/exercice/projet/examen), échéance |
| Notes de la matière | `/api/student-portal/grades?subjectId=` | Partiel (`API-106`) | Liste privée, moyenne matière |
| Discussion | posts de scope cours/classe | À ajouter (`API-201`) | À brancher au Lot 2 ou retirer l'onglet d'ici là |

### 2.5 Calendrier — `calendar_screen.dart`

| Bloc | Endpoint / source | Statut | Action UI |
|---|---|---|---|
| Séances hebdomadaires | `/api/student-portal/timetable`, `/teacher-portal/timetable` | Existant | Affichage réel, navigation par date |
| Travaux et examens | calendrier fusionné | À ajouter (`API-105`) | Filtrer `Cours / À rendre / Évaluations` |
| Événements campus | `/api/calendar` + CRUD admin événements | À ajouter (`API-105`) | Filtre Campus |
| Export ICS | `/api/student-portal/timetable.ics` (existant) ; ICS enrichi à venir | Partiel | Bouton d'export |
| Création enseignant | CRUD travaux/événements | À ajouter | Formulaire complet avec date/heure/type |

### 2.6 Communauté — `community_screen.dart`

| Bloc | Endpoint / source | Statut | Action UI |
|---|---|---|---|
| Fil campus/classes | `GET /api/community/posts?scope=&cursor=&limit=` | À ajouter (`API-201`) | Pagination par curseur, slivers, filtres |
| Publication | `POST /api/community/posts` (multipart ou JSON + upload) | À ajouter (`API-201`, `API-202`) | Composer média + audience |
| Réactions | `POST/DELETE /api/community/posts/{id}/reactions` | À ajouter | Likes optimistes, compteurs, double-tap |
| Commentaires | `/api/community/posts/{id}/comments` | À ajouter | Sheet commentaires, réponses |
| Enregistrer | `/api/community/posts/{id}/save` + `GET /saved` | À ajouter | Écran Enregistrés réel |
| Signaler | `POST /api/community/reports` | À ajouter (`API-204`) | Motif + confirmation |
| Masquer / supprimer | endpoints de modération / propriétaire | À ajouter | Annulation, permissions |
| Profil public | `GET /api/users/{id}/profile` (ou `/profiles/{id}`) | À ajouter (`API-103`) | Sans bouton Modifier, données publiques uniquement |
| Modération admin | `/api/admin/community/reports` | À ajouter (`API-204`) | File admin |

### 2.7 Messagerie — `community_screen.dart` (panneau Messages)

| Bloc | Endpoint / source | Statut | Action UI |
|---|---|---|---|
| Conversations | `GET /api/conversations` | À ajouter (`API-203`) | Dernier message, non-lus, tri |
| Fil de discussion | `GET /api/conversations/{id}/messages?cursor=` | À ajouter | Pagination, séparateurs de date |
| Envoi | `POST /api/conversations/{id}/messages` | À ajouter | Optimiste, pièces jointes |
| Marquer lu | `PUT /api/conversations/{id}/read` | À ajouter | Badge non-lus réel |
| Demandes | `/api/contact-requests` (`accept/ignore/reject`) | À ajouter | Accepter / Ignorer / Refuser / Signaler |
| Temps réel (typing, présence) | SSE/WebSocket | À valider (`API-206`) | Ne pas afficher de faux point vert en attendant |

### 2.8 Profil — `profile_screen.dart`

| Bloc | Endpoint / source | Statut | Action UI |
|---|---|---|---|
| Profil privé | `/api/student-portal/profile`, `/teacher-portal/profile` | Partiel (base existante) | Ajouter bio, infos libres, liens, visibilité (`API-103`) |
| Modification | `PATCH` portail | À ajouter | Validation, sauvegarde, erreurs |
| Photo | upload + `PENDING/APPROVED/REJECTED` | À ajouter (`API-103`) | Picker réel, aperçu, consentement, statut, motif de refus |
| Validation admin | `/api/admin/profile-photos` | À ajouter | File de validation |
| Liens cliquables | `url_launcher` | UI | Valider http(s), ouvrir externe |
| Enregistrés | `GET /api/community/saved` | À ajouter | Liste réelle |
| Préférences / confidentialité | préférences | À ajouter | Brancher ou retirer |
| Déconnexion | `/api/auth/logout` | À ajouter | Appeler le serveur puis purger |

---

## 3. Flux auth cible (résumé)

```text
LoginScreen
  └─ POST /api/auth/token { username|email, password }
       └─ stockage sécurisé accessToken + refreshToken
            └─ GET /api/auth/me → { user, role, permissions, studentId|teacherId, ... }
                 └─ go_router redirige vers le shell du rôle (student / teacher / admin)

Requête API
  └─ Authorization: Bearer <accessToken>
       ├─ 200 → données
       ├─ 401 → tentative POST /api/auth/refresh (une seule fois) → rejouer ou rediriger login
       └─ 400/403/404/409/5xx → erreur normalisée { code, message, fields[] }
```

## 4. Modèles Flutter à créer (Lot 1)

- `Session`, `UserIdentity`, `Role`, `Permission`
- `Course`, `Lesson`, `Resource`
- `Assignment` (type `HOMEWORK | PRACTICAL | PROJECT | SUPERVISED_EXAM | OTHER`, `dueAt`, `classId`, `subjectId`)
- `CalendarEvent` (source `COURSE | ASSIGNMENT | EXAM | CAMPUS`)
- `GradeSummary`, `Grade` (privé, `term`, `subjectId`, `average`, `gradeCount`)
- `Announcement`, `AppNotification` (`type`, `readAt`, `target`)
- `Profile`, `ProfilePhotoRequest` (`status`, `rejectionReason`)
- `Post`, `Media`, `Comment`, `ReactionSummary`, `Conversation`, `Message`, `ContactRequest`
- `ApiError` (`code`, `message`, `fields`, `traceId`)

Les données mockées actuelles de `lib/state.dart` servent uniquement de référence visuelle tant que `ENABLE_DEMO_PREVIEW` est actif en debug.
