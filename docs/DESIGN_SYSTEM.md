# Design system et mouvement — eCampus UI

Date : 18 décembre 2026
But : figer une base cohérente pour que les écrans existants et les nouveaux lots (communauté, enseignant, admin) se ressemblent sans recopier des valeurs en dur, et que les animations soient **fluides, utiles et performantes**.

---

## 1. Identité

- **Direction** : campus élégant et calme, papier chaud, bordeaux académique, accents or discrets, transparence « verre » réservée aux surfaces flottantes.
- **Ton** : jeune et vivant par les interactions et la fluidité, pas par la surcharge visuelle.
- **Priorité de lecture** : information scolaire d'abord (cours, échéance, note privée), social ensuite, sans mélange des genres.

## 2. Tokens fondation (à migrer vers `ThemeExtension`)

### 2.1 Couleurs actuelles (base de départ)

| Token proposé | Valeur actuelle | Usage |
|---|---|---|
| `paper` | `#F4F0E6` | Fond général clair |
| `surface` | `#FFFEFA` | Cartes et panneaux |
| `surfaceMuted` | `#F6F3EC` | Zones secondaires, champs |
| `ink` | `#202B39` | Texte principal |
| `inkSoft` | `#4F5B64` | Texte courant secondaire |
| `muted` | `#78818B` | Texte tertiaire (à assombrir légèrement pour AA sur `surface`) |
| `line` | `#E8E3D9` | Bordures et séparateurs |
| `wine` | `#762638` | Action primaire, sélection, accents |
| `wineDeep` | `#56202D` | Texte/icône sur fonds bordeaux clair |
| `wineSoft` | `#F8EFEF` | Fond sélection douce |
| `gold` | `#B3945B` | Accent échéance/mise en avant |
| `goldSoft` | `#F3EDDF` | Fond alerte douce |
| `green` / `greenSoft` | `#567363` / `#EAF0EB` | Succès, note privée, présence réelle |
| `blue` / `blueSoft` | `#466C88` / `#EAF1F5` | Information, communauté |
| `danger` (`redBadge`) | `#A93A49` | Erreur, badge non-lu, destruction |

Règles :
- Ne plus écrire de `Color(0xFF...)` dans un écran : passer par les tokens ou les `ThemeData.colorScheme`.
- Prévoir les tokens sombres équivalents (fond `#12161F`, surface `#1E2532`, texte `#F3F1EA`, bordeaux éclairci pour contraste) avant de réactiver le mode sombre.
- Vérifier les contrastes clés : texte normal ≥ 4.5:1, grand texte ≥ 3:1.

### 2.2 Typographie

- **Titres** : police à empattements expressive et lisible, embarquée dans `assets/fonts` (ex. Fraunces ou Newsreader — à valider).
- **Texte courant / UI** : sans-serif moderne embarquée (ex. Inter ou Manrope — à valider).
- **Échelle minimale** (à appliquer progressivement) :

| Rôle | Taille | Graisse | Remarque |
|---|---|---|---|
| Titre d'écran | 24–26 | 600 | Empattements |
| Titre de section | 16–18 | 600 | Empattements ou sans |
| Titre de carte | 13–14 | 700 | Sans |
| Corps | 13–14 | 400–500 | Hauteur de ligne 1.4–1.6 |
| Méta / secondaire | 11–12 | 400–500 | Minimum lisible ; éviter 7–10 px |
| Badge | 10–11 | 700 | Uniquement compteurs courts |

- Ne plus utiliser `Georgia`/`Segoe UI` sans fallback embarqué : déclarer les polices dans `pubspec.yaml`.
- Respecter `MediaQuery.textScaler` : tester à 130 % et 150 %.

### 2.3 Espacement, rayons, ombres

- Grille de base **4 px** : `4, 8, 12, 16, 20, 24, 32`.
- Padding d'écran mobile : 16 px ; desktop : 24 px ; largeur de lecture max ~720 px pour le fil.
- Rayons : `8` (petits contrôles), `12` (champs/cartes secondaires), `16` (cartes), `20–24` (dialogues/sheets), `32` (barre flottante).
- Élévation : ombres très douces et rares ; privilégier bordure + contraste de surface.
- **Verre** : `BackdropFilter` uniquement pour barre de navigation flottante, en-tête au scroll, bottom sheets, dialogues. Les cartes de liste utilisent surface opaque/translucide sans blur.

## 3. Composants partagés à créer

- `AppScaffold` / `AppShell` : gère mobile vs desktop, `NavigationBar` / `NavigationRail`, `SafeArea`, clavier.
- `SurfaceCard` : carte standard (sans blur) avec variantes `plain`, `outlined`, `highlight`.
- `SectionHeader` : titre + action « Tout voir ».
- `PillTabs` : segments animés (pilule glissante) pour filtres et onglets.
- `StateView` : `loading` (skeleton), `empty` (icône/illustration + message + action), `error` (message + Réessayer).
- `AppAvatar` : photo validée ou initiales, tailles 24/32/40/56/80, anneau optionnel.
- `AppButton` : primaire, secondaire, texte, danger, états disabled/loading.
- `AppToast` : remplace `showFacebookToast`, icône contextuelle, action optionnelle, swipe pour fermer, durée respectant l'accessibilité.
- `AppBottomSheet` : base commune (poignée, coins arrondis, `isScrollControlled`, clavier).
- `ReactionButton` : icône + compteur + état animé + `Semantics` (ex. « J'aime, 12 personnes »).

## 4. Mouvement et animations

### 4.1 Tokens de mouvement

| Token | Durée | Courbe | Usage |
|---|---|---|---|
| `motionFast` | 120–160 ms | `easeOut` | hover, pression, switch, badge |
| `motionBase` | 200–260 ms | `easeOutCubic` | apparition de contenu, pilule, bouton |
| `motionScreen` | 280–350 ms | `easeInOutCubicEmphasized` | transitions d'écran/onglets |
| `motionEmphasis` | 450–650 ms | ressort léger / `easeOutBack` discret | burst cœur, confirmation |
| `stagger` | 35–50 ms | — | apparition feed, max 4 éléments |

Règles :
- Pas d'animation > 450 ms sur une action répétée (scroll, like, ouverture d'onglet).
- Respecter `MediaQuery.disableAnimations` : remplacer les translations/scale par un fondu court ou aucune animation.
- Éviter les `setState` globaux déclenchant la reconstruction de tout l'écran pour une micro-animation locale.
- Tester sur un appareil Android milieu de gamme ; si le scroll perd des frames, retirer d'abord les blur/ombres avant les transitions.

### 4.2 Spécifications par interaction

| Interaction | Comportement | Détails |
|---|---|---|
| Double-tap like | Ajoute le like uniquement, jamais l'inverse | Cœur `Hero`-like centré, scale `0.4 → 1.15 → 1.0` puis fondu (550 ms), `HapticFeedback.lightImpact()`, compteur animé ; si déjà aimé, petit pulse sans changer l'état |
| Like simple | Optimiste | Icône/remplissage + compteur en 150 ms ; rollback + toast si échec |
| Enregistrer | Optimiste | Marque-page rempli + toast « Enregistré · Voir » ; swipe pour fermer |
| Filtre / onglet | Pilule glissante | `AnimatedAlign`/`AnimatedContainer` 220 ms ; contenu en `AnimatedSwitcher` fondu 180 ms |
| Apparition feed | Fondu + translate 8–12 px | 220 ms, stagger 40 ms sur les 4 premiers ; pas de rejeu au scroll |
| Skeleton | Shimmer doux | Désactivé si réduire-animations ; remplacé par contenu ou état vide |
| Ouverture post | Transition partagée | `Hero` sur média/avatar + `SharedAxis` horizontal 300 ms |
| Bottom sheet commentaires | Montée + fond assombri | 280 ms, coins 24, poignée, suit le clavier ; nouvelles réponses en fondu + scale 0.96→1 |
| Envoi message | Bulle en apparition | 160 ms fondu + scale 0.96→1 ; scroll auto seulement si déjà en bas |
| Indicateur de saisie | 3 points en vague | 900 ms en boucle douce, uniquement si temps réel validé |
| Badge non-lus | Rebond discret | 180 ms quand le compteur augmente ; jamais en boucle |
| En-tête au scroll | Repli progressif | Hauteur/opacité liées au scroll (pas de saut de 56 px) |
| Re-tap onglet actif | Remonter en haut | `animateTo` 280 ms `easeOutCubic` |
| Navigation écran | `FadeThrough` ou `SharedAxis` | 280–320 ms ; éviter les zooms agressifs |

### 4.3 Performance des listes et médias

- Listes longues : `CustomScrollView` + `SliverList.builder`, pagination par curseur, `AutomaticKeepAlive` seulement si nécessaire.
- Images : dimensions demandées au serveur/CDN, format WebP/AVIF si possible, `cacheWidth`/`cacheHeight`, `fadeIn` 200 ms, `RepaintBoundary`.
- Éviter les `Opacity` coûteux dans les listes : préférer `FadeTransition`/couleurs alpha.
- Profiler avec Flutter DevTools (onglet Performance) sur les écrans Communauté et Messages avant/après.

## 5. Accessibilité

- Contraste AA sur textes et icônes ; ne pas utiliser `muted` trop clair pour du texte essentiel.
- Zones tactiles ≥ 44×44 px (surtout icônes de carte post : like, commentaire, sauvegarde, menu).
- `Semantics`/`Tooltip` sur tous les boutons-icônes ; labels explicites (« J'aime », « Enregistrer », « Plus d'options »).
- Ne pas transmettre une information uniquement par la couleur (badge non-lu = point + compteur/texte).
- Support du texte agrandi et du clavier desktop (focus visible, ordre logique, `Ctrl/Cmd+K`).
- Formulaires : labels persistants, messages d'erreur reliés au champ, boutons désactivés pendant l'envoi.

## 6. Mode sombre (plus tard, mais à préparer)

- Tous les écrans doivent consommer les tokens, pas de couleurs claires en dur.
- Définir une palette sombre complète (fond, surfaces, bordures, textes, états) et tester contraste.
- Tant que ce n'est pas fait, masquer le commutateur « Mode sombre » du prototype plutôt que d'afficher un rendu cassé.

## 7. Do / Don't

| Faire | Éviter |
|---|---|
| Utiliser les tokens et composants partagés | Recopier des `Color(0xFF...)` et tailles magiques |
| Réserver le blur aux surfaces flottantes | Mettre un `BackdropFilter` sur chaque carte |
| Animer l'entrée des contenus avec parcimonie | Rejouer une animation à chaque rebuild/scroll |
| Afficher de vrais états vides/erreur | Laisser un faux contenu ou un spinner infini |
| Tester sur mobile modeste + desktop | Ne valider que sur Chrome large |
| Utiliser des libellés français clairs et localisés | Textes techniques ou jargon dans l'UI |
