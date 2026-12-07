# Kevenfall · v1.4.0 · Le jeu complet

Les trois actes et les trois fins (environ une heure et demie, 11 chapitres) du jeu original **Kevenfall**, fait avec **Godot 4.3**.
L'écran titre est une stèle runique plantée dans le paysage ; elle n'a qu'un gros bouton d'action (« Graver », ou « Continuer » avec le chapitre où l'on reprend) ; « Nouvelle partie », « Chapitres » (reprendre directement au chapitre voulu) et « Quitter » sont des boutons discrets en dessous.

## Lancer le jeu
1. Ouvre Godot 4.3 (ou plus récent en 4.x).
2. « Importer » → choisis le fichier `project.godot` de ce dossier.
3. Appuie sur **F5** (ou le bouton ▶ en haut à droite).

Sur Mac, en ligne de commande : `godot --path <ce dossier>`

## Commandes
| Action | Clavier | Manette |
|---|---|---|
| Marcher | ← → ou A / D | croix / stick |
| Sauter (maintenir pour sauter plus haut) | Espace, W ou ↑ | A |
| Parler / valider | E ou Entrée | X |
| Foudre (quand le Gamin la possède) | X ou J | B |
| Se cacher derrière une caisse (chapitre 2) | ↓ ou S | croix bas |
| Choisir dans les menus | ↑ ↓ (← → pour la cible) | croix |
| Annuler la cible | Échap | |
| Pause (exploration, quand on a la main : pas pendant un dialogue ni une cinématique) | Échap | Start (B pour revenir au titre) |
| Passer un carton de texte (ouverture des actes) | Entrée, E ou Espace | A |

Au doigt (téléphone, tablette) : en exploration, flèches en bas à gauche (↓ pour se cacher), saut, Foudre et action en bas à droite, pause en haut au milieu (en pause, le bouton maison ramène au titre). Un toucher passe les cartons de texte. En combat, on touche directement la commande (deux colonnes de grosses cases) puis l'ennemi visé (✕ pour annuler le choix de la cible) ; la fin du combat se valide avec son gros bouton. L'écran titre et les cartes de fin se touchent directement ; dans les autres menus : croix, ✓ pour valider, ✕ pour revenir. Toutes les cibles font au moins 44 dp, même sur un téléphone couché de 360 dp de haut. Le bouton retour d'Android revient en arrière (pause, chapitres, cible) et ferme l'appli depuis le menu principal. Les boutons restent hors de l'encoche et de la barre d'accueil.

## L'appli Android
Chaque fusion dans `main` publie l'APK : **https://github.com/yankamkevin/kevenfall/releases/latest/download/kevenfall.apk**
(sur le téléphone : ouvrir le lien, télécharger, ouvrir le fichier et autoriser l'installation).

- Export Godot sans Gradle (`export_presets.cfg`, préréglage « Android ») : arm64 et x86_64, plein écran immersif, paysage. Tests et outils exclus de l'APK.
- `mobile/export_android.sh` exporte en local (templates 4.3 vérifiés par empreinte ; `ANDROID_HOME` et `JAVA_HOME` requis).
- `mobile/test_android.sh` essaie l'APK sur un émulateur ou un téléphone branché : lancement, arrière-plan et reprise, bouton retour. La CI (`.github/workflows/android.yml`) le lance sur un Pixel 7 émulé.
- Signature : une fois, sur ton Mac, `bash mobile/creer-cle.sh` range la clé de Kevin dans les secrets du dépôt. Sans elle, l'APK est signé avec une clé jetable (il faudra désinstaller l'ancien à chaque version).
- Le numéro de version de l'APK suit `project.godot` (test `test_version_android`) : penser à mettre à jour `version/name` et `version/code` dans `export_presets.cfg`.

## Les chapitres
### Acte I · L'Oiseau d'Orage
1. **Le village des Plumes** : le soir de la fête de l'Orage, le Gamin allume les trois paratonnerres du village avec sa Foudre, affronte des Cauchemerles (premier combat, en solo), puis la Foreuse de l'Empire descend des nuages et la Soldate l'emmène.
2. **Le convoi** : de nuit, le Gamin s'échappe de sa cage. Infiltration : éviter la lumière des lanternes des gardes, se cacher derrière les caisses. Chaque fois qu'il est pris, la Soldate le rattrape... et lui parle un peu plus. Au bout du chemin, elle l'attend près du feu.
3. **Le Pont de l'Oiseau** : la halte sur le pont, le Golem enchaîné, le Spectre, et le grand combat à deux héros (Éclair, Garde, attaque combinée Onde de choc). Puis la fin de l'acte.

### Acte II · La Tortue-Montagne
4. **Le centre d'extraction** : on joue la Soldate, dans la capitale creusée dans la carapace de la Tortue. Elle lit trois rapports d'extraction (les secousses augmentent à chaque fois), croise la Chancelière Orsane, choisit son camp et libère le Gamin. Combat contre l'Extracteur et deux gardes : l'Éclair chaîné (Foudre niveau 2) touche tous les ennemis, et l'Extracteur craint la Foudre mais vole le Rêve.
5. **Les mines profondes** : en fuite, le Gamin éclaire les mines avec sa Foudre en allumant cinq cristaux, la Soldate le suit. Au bord du lac de brume, rencontre avec Ilo, Prêtre des Marées. Premier combat à trois héros contre les Rongerocs cuirassés, avec le Voile de brume d'Ilo et deux nouvelles attaques combinées : Sables mouvants (Soldate + Ilo, ralentit) et Orage invisible (Gamin + Ilo, impossible à esquiver).
6. **Le rêve de la Tortue** : Ilo fait entrer l'équipe dans le rêve de la Tortue. Le Gamin rallume les lanternes du rêve avec sa Foudre pour faire réapparaître le chemin, puis affronte le Gardien du Rêve (sa carapace se reforme : il faut la briser avec les attaques combinées). Première communion : **le joueur choisit Bercer ou Éveiller**. Puis la Tortue montre au Gamin la vérité : il est un rêve de l'Oiseau devenu enfant. Il le cache à la Soldate, mais Ilo a compris.
7. **La Grande Foreuse** : Orsane fore jusqu'au cœur de la Tortue et la capitale s'effondre. Fuite sous une pluie de débris (une lueur rouge annonce où ils tombent), Tess aide à évacuer, puis combat contre le Noyau de la Grande Foreuse et ses deux forets. La Tortue se lève à moitié, Orsane part avec la flotte vers le Serpent. Fin de l'acte II.

### Acte III · Le Serpent des Marées
8. **La mer de brume** : le vieux bateau du culte s'échoue sur les îles-écailles du Serpent. On avance d'écaille en écaille en dissipant les Spectres à la Foudre (s'ils te touchent, retour en arrière), puis combat contre un Spectre ancien.
9. **Le dernier temple** : on joue Ilo. Il lit les fresques de son culte et avoue la vérité : le culte savait que les titans peuvent parler, et l'a caché. **Deuxième communion, avec le Serpent : Bercer ou Éveiller.** La nuit, le Gamin avoue son secret à la Soldate, qui refuse de choisir entre lui et le monde.
10. **La flotte d'Orsane** : on joue la Soldate, à l'assaut des vaisseaux accrochés au Serpent, sous les tirs de canon. Combat contre Orsane et ses trois Kevrês volés (Foudre, puis Pierre et son armure, puis Brume et ses esquives). L'extraction réveille l'Oiseau : le Gamin commence à s'effacer.
11. **Le Rêve Commun** : le donjon final, où les rêves des trois titans se mêlent. Les Kevrês passent au niveau 3 et une jauge commune apparaît : chaque action la remplit, et pleine, elle déclenche l'attaque des trois héros, **Rêve Commun**. On peut écouter chacun des trois titans. Combat final contre le Cauchemar Commun, puis le dernier choix.

### Les trois fins
- **Le Long Sommeil** (surtout Bercer) : les titans se rendorment, les Kevrês s'éteignent, le Gamin devient un enfant ordinaire.
- **Le Réveil** (surtout Éveiller) : les titans se lèvent, le monde change de forme, le Gamin devient la voix de l'Oiseau.
- **L'Accord**, la vraie fin : il faut avoir **écouté les trois titans** dans le Rêve Commun **et** ne pas avoir fait le même choix avec la Tortue et le Serpent. Une troisième option apparaît alors au dernier choix.

### Bercer ou Éveiller
Les choix des communions changent les pouvoirs de l'équipe :
| | Bercer | Éveiller |
|---|---|---|
| Pierre niveau 2 (Soldate) | Rempart : bouclier sur toute l'équipe et petit soin | Séisme : frappe tous les ennemis et brise les armures |
| Foudre (Gamin) | Arc apaisant : ralentit toutes les jauges ennemies | Tempête : énormes dégâts, mais risque de surcharge (le Gamin perd un tour) |
| Brume niveau 2 (Ilo, choix du Serpent) | Berceuse : soigne l'équipe et endort les jauges ennemies | Marée noire : vole la jauge des ennemis pour l'équipe |

Au niveau 3 (Rêve Commun), ces pouvoirs deviennent plus forts.

Treize **Éclats de rêve** sont cachés (2 au village, 3 sur le pont, 2 dans les mines, 2 dans le rêve de la Tortue, 2 dans la mer de brume, 2 dans le Rêve Commun). Chacun révèle un souvenir de l'Oiseau d'Orage et donne +6 PV au Gamin dans les combats.

## Premier lancement et fins de combat (grille « top 10 » des jeux mobiles)
- **Premier geste guidé** : « Graver », un seul carton d'ouverture (les trois phrases arrivent l'une après l'autre, un toucher le passe), une réplique du Gamin, et le joueur a la main en moins de 10 s, en 2 touchers. Une main fantôme désigne la flèche → (la cible reste éclairée, le reste s'assombrit), puis le bouton d'action quand Mamé Sauge est à portée. Elle ne capte aucun toucher et ne revient jamais une fois la conversation commencée (`guide_done` dans la sauvegarde). Règles pures dans `scripts/Guide.gd`, affichage dans `scripts/hud/GuideHand.gd`.
- **Victoire** : un titre parmi sept, selon la performance (« Sans faillir », « Magistral », « De justesse »…), une phrase qui la nomme (durée, PV restants, héros à terre, attaques combinées), le récit, les récompenses, puis la suite (prochain chapitre) en dernier ; une ligne toutes les 0,3 s (`--mouvement-reduit` : tout d'un coup). Un gros bouton « Continuer » dans la zone du pouce.
- **Défaite** : courte, elle dit pourquoi (qui tient encore, à combien de PV), rappelle le conseil du combat et se relance en un toucher (« Réessayer »).
- Règles pures dans `scripts/Praise.gd`, affichage dans `scripts/battle/EcranFin.gd` ; boutons du jeu : `scripts/hud/BoutonAction.gd` (pierres gravées ; une seule pierre d'action, l'ardoise de nuit aux lettres d'éclair ; sélection marquée par une rainure creusée et deux encoches en chevron, jamais par la couleur seule).

## Identité : la saga gravée dans la pierre (v1.4.0)
L'interface est faite de la matière du monde : des pierres runiques. Le menu est un objet du jeu.
- **Matière** (`scripts/hud/Pierre.gd`) : dalles taillées (coins abattus au ciseau, biseau clair en haut et sombre en bas, grain de la pierre, mousse légère au pied des pierres grises). Textures calculées une seule fois à partir d'un bruit déterministe, puis gardées en cache : rien n'est recalculé pendant la partie. Dialogue, panneaux et commandes du combat, pause, choix, consignes et compteur d'éclats sont des dalles d'ardoise ; les boutons au doigt sont des galets d'ardoise.
- **Écran titre** (`scripts/hud/Stele.gd`) : une stèle runique au sommet arrondi, plantée au milieu du paysage peint ; le nom y est gravé, une bande de runes du futhark court le long du bord, un éclair est gravé entre le nom et les boutons. La liste des chapitres change la stèle en mur de dalles.
- **Lettrage** : Uncial Antiqua (titres, noms, boutons) et Alegreya Sans (textes longs), licence OFL, embarquées dans `fonts/` avec leur licence.
- **Palette** : ardoise de nuit `#1C2A44`, éclair `#F2D43D`, pierre `#8C96A3`, craie `#E9E4D6`.
- **Verbe** : « Graver » remplace « Jouer » (on grave sa saga).
- **Mouvement au repos** : les runes de la stèle s'allument et s'éteignent lentement, comme sous un orage lointain, et un éclair du ciel les ravive un instant (une boucle sur l'opacité d'un calque, rien n'est redessiné). Avec `--mouvement-reduit`, elles restent allumées, immobiles. En partie, tout l'habillage est statique.
- Tests : `tests/unit/test_scene_pierre.gd` (pierre déterministe, coins taillés, contrastes mesurés sur le vrai grain, polices et licences, stèle qui ne capte pas le doigt, boutons sertis dans la stèle, verbe, cibles de 44 dp, sélection marquée par la forme, mouvement réduit) ; `test_palette.gd` mesure les textes sur le pixel le plus clair de l'ardoise.

## Équilibrage
Le combat du pont a été réglé en simulant 2 400 parties (`tools/sim_combat.py`) : environ 99 % de victoires en jouant bien, environ 90 % en jouant au hasard une fois sur trois, pour une durée d'une minute et demie à deux minutes.

## Organisation du projet
- `scripts/` : le code du jeu (Main, Title, Exploration, Dialogue, Battle, Ending, Game…).
- `art/` : les illustrations peintes avec Codex (héros, monstres, décors).
- `audio/` : musiques et bruitages générés (`tools/audio_synth.py`).
- `tools/art/` : les prompts Codex et le script `generer.sh` pour repeindre ou ajouter des visuels.
- `scripts/battle/`: le combat, découpé en couches qui s'héritent : `BattleBase` (état, aides, fin de combat), `BattleStage` (scène, combattants, interface, menu), `BattleHeroes` (actions des héros, combos), `BattleEnemies` (tour des ennemis). `scripts/Battle.gd` ne garde que la boucle et les entrées. Les règles pures (jauges, dégâts, esquives, phases, issue du combat) sont dans `BattleRules.gd`, sans scène, et testées.
- `scripts/exploration/` : le moteur d'exploration, en couches : `ExploreBase` (état, décor, interface, météo), `ExploreMotion` (déplacement, interactions, éclats), `ExploreStory` (mise en scène : cartons, choix, illustrations), plus `GroundDeck`, `GlowLayer`, `DreamShard`, `Revelin`. `scripts/Exploration.gd` assemble le niveau.
- `scripts/Story.gd` : l'ordre des 11 chapitres, la suite de chaque combat et les règles des trois fins (testées).
- `scripts/levels/` : les chapitres (Village, Convoi, Pont, Centre, Mines, Reve, Effondrement, Brume, Temple, Flotte, ReveCommun).
- `tests/` : les tests unitaires (`tests/unit/test_*.gd`, lanceur maison `tests/TestRunner.gd`, API proche de GUT).
- `tools/AutoShots.gd` (+ `tools/bot/`) : le robot qui joue tout le jeu tout seul (`--act2` pour commencer à l'acte II, `--fin2` pour commencer au chapitre 6, `--eveiller` pour choisir Éveiller, `--act3` pour l'acte III (`--stop-after=act3a` s'arrête avant le chapitre 11), `--final` pour le chapitre 11 seul, `--fin=accord|sommeil|reveil` pour la fin). Il vérifie que chaque chapitre est traversé, que sa sauvegarde se relit et que la fin jouée est celle visée. Sans rendu : `--parcours` ; avec captures : `godot --path . -- --shots=/chemin`.
- Aucun script ne dépasse 400 lignes (`tools/check_sizes.sh`, vérifié en CI).

## Sauvegarde
La partie est sauvegardée automatiquement au début de chaque chapitre (`user://sauvegarde.json`) ; « Continuer » apparaît alors sur l'écran titre. Le menu « Chapitres » sert au rejeu et n'écrase pas la sauvegarde.
Le format est versionné (`scripts/SaveData.gd`, `VERSION`, actuellement 3) : toute évolution du format incrémente la version et ajoute une migration (`migrate()`, une sauvegarde v1 ou v2 se recharge ; la v3 ajoute `guide_done`, le premier geste guidé déjà fait, vrai pour toute sauvegarde migrée). Une sauvegarde abîmée ou venant d'une version plus récente est ignorée, jamais chargée à moitié ni effacée. L'écriture passe par un fichier temporaire, et la sauvegarde précédente est gardée en secours (`.bak`) : si le fichier principal est abîmé, la partie reprend sur le secours. Un drapeau inconnu du format est écarté (avec un avertissement) au lieu de rendre la sauvegarde illisible.

## Arrière-plan
Quand la fenêtre (ou l'appli, ou l'onglet) passe en arrière-plan, le jeu se met en pause et se tait ; il reprend au retour (`Game.set_background`).

## Version
Le numéro est dans `project.godot` (`application/config/version`), lu par `Game.version()` et affiché sur l'écran titre.

## Tests
```bash
tools/check.sh                                   # taille des fichiers, import, chargement des scripts, tests unitaires
godot --headless --path . -- --unit              # tests unitaires et de scènes (--unit=save,scene pour filtrer)
tools/parcours.sh --fin=accord                   # le robot joue les 11 chapitres sans rendu (~20 s)
tools/parcours.sh --eveiller --fin=reveil        # … une autre fin
GODOT=godot tools/ci.sh --final                  # partie avec rendu et captures (écran virtuel)
```
(`GODOT=/chemin/vers/godot` si `godot` n'est pas dans le PATH.)

Les avertissements GDScript qui signalent de vrais défauts (variable inutilisée ou masquée, code inatteignable…) sont bloquants (`project.godot`, section `[debug]`).

Le test **grille** (`tests/unit/test_scene_grille.gd`) vérifie la grille « top 10 » sur les vrais écrans : gros bouton de l'accueil (au moins 240 × 52 dp, centré entre 72 et 79 % de la hauteur, contraste du texte), touchers avant de jouer (2 au plus), premier geste en moins de 10 s, main fantôme visible puis disparue pour de bon, cibles d'au moins 44 dp (accueil, chapitres, menu de combat au doigt, fins de combat et d'acte), victoire et défaite au doigt. `tests/unit/test_palette.gd` (outils dans `tests/support/Vision.gd`) mesure le contraste des textes (alpha composé sur le décor le plus clair) et l'écart ΔE des couleurs qui portent une règle en protanopie, deutéranopie et tritanopie ; `test_guide.gd` et `test_praise.gd` testent les règles pures.

Les **tests de scènes** (`tests/unit/test_scene_*.gd`, base `tests/SceneCase.gd`) ouvrent les vrais écrans sous un faux enchaîneur (`tests/FakeMain.gd`, qui note les changements d'écran au lieu de les faire) : écran titre (menus, Continuer, Chapitres), les 11 chapitres (construction, marche, pause clavier et manette, invites, éclats), les 9 combats (mise en place, menu et cible, victoire et défaite vers le bon écran), la boîte de dialogue et la fin de l'acte I. Sans rendu, les polices ne sont pas mesurées comme à l'écran : la mise en page fine se relit sur les captures du robot.

La CI GitHub (`.github/workflows/tests.yml`) bloque une PR si une de ces étapes échoue : vérifications et tests unitaires, puis trois parcours complets (une par fin : l'Accord, le Long Sommeil, le Réveil). La partie avec captures d'écran se lance à la main (onglet Actions, case « captures »).

## À décider par Kevin
Ces points ne sont pas des bugs ; ils demandent un choix de ta part, rien n'a été changé :
- **Export web et mobile** : il n'y a pas encore de préréglage d'export (`export_presets.cfg`). Pour le web, Godot 4.3 sait exporter sans fils d'exécution (option « Thread Support » décochée), ce qui évite d'avoir à régler les en-têtes COOP/COEP sur l'hébergeur (GitHub Pages ne les permet pas). Pour Android ou iOS, il faudrait d'abord des **commandes tactiles** (le jeu n'en a aucune aujourd'hui : clavier et manette seulement), puis un compte développeur et des clés de signature.
- **Protection de la branche `main`** (GitHub › Settings › Branches) : exiger les contrôles « Vérifications et tests unitaires » et les trois « Parcours (…) » avant toute fusion.
- **Pause pendant les cinématiques** : la pause ne s'ouvre que quand le joueur a la main (elle laissait la scène continuer derrière le panneau). Faire vraiment geler une cinématique (minuteries et animations comprises) est possible, mais c'est un choix de confort à trancher.
- **Sous-titre de l'écran titre** : « L'Oiseau d'Orage · La Tortue-Montagne » ne cite que les deux premiers actes ; le Serpent des Marées (acte III) n'y figure pas. Texte du jeu, donc inchangé.
- **Nom public, icône et fiche store** (grille « top 10 ») : propositions dans la PR de la v1.3.0, rien n'a été changé.
- **Rétention** (série quotidienne, déblocages annoncés) et **demande de notifications** : hors du périmètre de la v1.3.0.
- **Pause en combat** : la pause n'existe qu'en exploration ; en combat, Échap annule seulement le choix de la cible et on ne peut pas revenir au titre (la mise en arrière-plan de la fenêtre, elle, met bien le combat en pause).
