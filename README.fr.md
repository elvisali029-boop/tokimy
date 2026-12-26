<div align="center">

<img src="tokimy.svg" width="120" alt="Icône de Tokimy : une horloge devant laquelle passe une montagne">

# Tokimy

**Horloges et widgets de bureau pour Hyprland, avec effet de profondeur :**
le sujet de votre fond d'écran passe devant l'heure.

[English](README.md) · [Installer](#installer) · [Widgets](#widgets) · [Thèmes](#thèmes-et-galerie) · [Participer](#participer)

![Licence : GPL-3.0](https://img.shields.io/badge/licence-GPL--3.0-blue)
![Hyprland](https://img.shields.io/badge/Hyprland-pris%20en%20charge-58e1ff)
![Quickshell 0.3+](https://img.shields.io/badge/Quickshell-0.3%2B-8a7cff)
![Contributions bienvenues](https://img.shields.io/badge/PR-bienvenues-brightgreen)

![Widgets Tokimy dans le style du HUD de Caelestia sur un fond animé de ville la nuit : météo, à faire, paroles, musique, horloge, agenda, système et GitHub](captures/hud-city.webp)

**▶ Avec le son :** le bureau Caelestia d'Atheon, sur *Remember When* de Wallows, avec les paroles en direct, le bongocat et la mascotte. Tokimy le refait en un clic ([comment](#les-widgets-que-vous-avez-déjà)).

https://github.com/user-attachments/assets/a1d90cfd-1adc-41dc-a143-2d338a4672a3

</div>

Tokimy pose une petite couche de widgets sur votre bureau. Choisissez une horloge, ajoutez quelques widgets, et laissez le sujet de votre fond d'écran passer devant, comme sur l'écran de verrouillage d'un téléphone. Tout se règle à la souris, les couleurs suivent le thème du shell ou le fond d'écran, et l'interface est en anglais par défaut (le français est à un clic, dans *Réglages*).

## Fonctions

- **21 horloges** : classique, empilée, aiguilles, anneau, en toutes lettres, japonaise (kanji à la verticale), volets qui basculent, néon qui grésille, écran LCD à sept segments, panneau LED, binaire, terminal, cadran Bauhaus, contour, éditorial à empattements, journée qui se remplit, chiffres romains, orbites, côte à côte, et deux comme l'écran verrouillé d'iOS 26 : *Verre liquide* (des chiffres en verre épais qui courbent et floutent le fond d'écran à leurs bords, avec des reflets de lumière) et *Géante* (chiffres étirés, faits pour l'effet de profondeur)
- **7 widgets** : météo, système, musique, visualiseur audio, agenda, contributions GitHub, sorties anime
- **Cartes en verre** dans l'esprit des widgets de macOS : météo heure par heure, lecture en cours avec paroles, calendrier du mois, compte à rebours et étiquette. Le fond d'écran est vraiment flouté derrière chaque carte, en quatre matières : *clair*, *givré*, *sombre* ou *teinté* aux couleurs du fond. Elles existent aussi en version compacte : météo, musique et pastille *Jour J*. Quatre thèmes de la galerie les utilisent : **Liquide** (avec l'horloge en verre liquide), **Verre**, **Givre** et **Verre sombre**
- **Vos propres widgets** : texte, image ou GIF animé, résultat d'une commande, configuration conky, ou n'importe quel fichier QML
- **Effet de profondeur** : un détourage par IA, sur votre ordinateur, place le sujet du fond d'écran devant les widgets choisis
- **Éditeur à la souris** : position, taille, police, couleur, opacité, ombre, profondeur, avec annulation
- **Brouillons** : rien ne change sur le bureau sans « Appliquer » ; gardez autant de bureaux que vous voulez
- **Couleurs du thème du shell** (Caelestia, pywal, wallust) par défaut, ou du fond d'écran, ajustées pour rester lisibles selon ce qu'il y a derrière chaque widget
- **Fonds d'écran** : cherchez dans tout le catalogue de [Wallhaven](https://wallhaven.cc) depuis l'onglet *Fonds* (anime, paysages, 4K et plus, tendances ou au hasard), téléchargez avec une barre de progression, puis mettez n'importe quel fond de votre dossier en un clic
- **Fonds animés** : dans *Fonds › Animés*, parcourez des boucles **anime** venues de [Pixabay](https://pixabay.com) (ville la nuit, lofi, pluie, sakura, trains, cyberpunk, pixel art…, avec une clé Pixabay gratuite collée une seule fois) ou des vidéos **nature et espace** sous licence libre venues de [Wikimedia Commons](https://commons.wikimedia.org) (espace, aurores, mer, orages, neige…), par thème ou par recherche, en Full HD ou en 4K, et téléchargez-les avec une barre de progression dans `Vidéos/Wallpapers`. Un clic met une vidéo en fond d'écran (avec [mpvpaper](https://github.com/GhostNaN/mpvpaper)) : elle tourne en boucle, sans le son, sous les widgets, se met en pause quand une fenêtre plein écran la cache, et revient à la session suivante
- **Galerie de thèmes** montrés sur *votre* fond d'écran, et thèmes en un seul fichier `.tokimy` à partager
- **Fait bon ménage avec l'existant** : modifiez ou masquez les widgets Quickshell déjà sur votre bureau
- **Dans le menu des applications, mises à jour depuis l'interface** : plus de terminal après l'installation

<p align="center">
  <img src="captures/horloge.jpg" width="49%" alt="Horloge derrière une montagne, avec la météo et le système">
  <img src="captures/hud-profondeur.jpg" width="49%" alt="La disposition du HUD de Caelestia sur un fond d'astronaute, l'astronaute devant l'horloge">
</p>
<p align="center"><sub>Effet de profondeur : la montagne et l'astronaute passent devant l'heure.</sub></p>

## Installer

Il faut **Hyprland**, **[Quickshell](https://quickshell.org) 0.3 ou plus**, **Python 3** avec **Pillow**, et les polices **Rubik** et **Material Symbols Rounded**. Le widget Agenda utilise aussi `python-icalendar` et `python-dateutil`. Les fonds animés utilisent `mpvpaper` et `ffmpeg`. Le visualiseur utilise `cava`.

```sh
git clone https://github.com/elvisali029-boop/tokimy.git
cd tokimy
./tokimy status      # vérifie ce qui manque
./tokimy installer   # Tokimy dans le menu des applications, et la commande tokimy
./tokimy edit        # ouvre l'éditeur
```

Ensuite, ouvrez **Tokimy** depuis le menu des applications. Clic droit : afficher ou masquer les widgets.

- **Effet de profondeur** : choisissez un modèle de détourage dans *Réglages › Effet de profondeur* et téléchargez-le de là, avec une barre de progression (un téléchargement coupé reprend où il en était). *Polyvalent* (171 Mo) convient à la plupart des fonds, *Anime* est fait pour les personnages d'anime, *BiRefNet* donne des contours plus fins, et des modèles légers existent pour les petits ordinateurs. Ou avec `./tokimy setup-depth [modèle]`. Tout se fait sur votre ordinateur.
- **Mises à jour** : Tokimy les cherche sur GitHub toutes les 6 h, prévient par une notification, et les installe en un clic depuis *Réglages › Tokimy*. Il n'écrase jamais des fichiers modifiés à la main.
- **Au démarrage** : activez *Démarrer avec la session* dans *Réglages* (ou lancez `tokimy autostart on`). Tokimy s'ajoute au dossier standard `~/.config/autostart`, que lancent les sessions uwsm, GNOME et KDE ; si vous lancez Hyprland sans uwsm, ajoutez plutôt `exec-once = tokimy start` à la configuration de Hyprland. Associez `tokimy basculer` à un raccourci clavier si vous voulez.
- **Retirer du menu** : `./tokimy desinstaller`. Vos réglages et thèmes sont gardés.

## Widgets

![Heure en toutes lettres, horloge à aiguilles et calendrier fait avec une commande](captures/style.jpg)

| Widget | Ce qu'il montre | D'où viennent les données |
|---|---|---|
| **Météo** | Maintenant et les 3 prochains jours | [Open-Meteo](https://open-meteo.com), [MET Norway](https://api.met.no) en secours. Sans clé d'API |
| **Système** | Processeur, mémoire, disque, température | Votre ordinateur |
| **Musique** | Ce qui joue, avec la progression et, si vous les activez, les paroles qui suivent la chanson | Tout lecteur MPRIS. Paroles de [LRCLIB](https://lrclib.net), sans compte ; le titre, l'artiste, l'album et la durée y sont envoyés. Ou les vôtres : `Artiste - Titre.lrc` dans `~/.local/share/tokimy/paroles` |
| **Visualiseur** | La musique monte du bas de l'écran, aux couleurs du fond, en dix styles : *Montagnes* translucides, *Aurore* boréale, voile de *Soie*, *Lucioles*, *Soleil* levant, *Reliefs*, et quatre plus simples en traits très fins : *Fil*, *Traits*, *Perles* et *Écho*. Il redescend quand rien ne joue | [cava](https://github.com/karlstav/cava), qui écoute la sortie du son, jamais le micro. Il ne tourne que quand un lecteur joue |
| **Agenda** | Les événements de la semaine par jour, avec « dans 25 min » pour le prochain | Adresses iCal (« adresse secrète au format iCal » de Google Agenda, Nextcloud, Proton, Outlook, `webcal://`), fichiers `.ics`, ou [khal](https://github.com/pimutils/khal) |
| **GitHub** | Vos contributions des 26 dernières semaines dans la couleur du widget, avec total, série et record | La page publique de votre profil. Sans jeton |
| **Sorties anime** | Les prochains épisodes avec le temps restant, à votre heure | [AniList](https://anilist.co) |

![Le visualiseur Traits en bas de l'écran, puis les neuf autres styles en vignettes](captures/visualiseur.jpg)

*Le visualiseur : **Traits** en grand, puis Montagnes, Aurore, Lucioles, Soleil, Reliefs, Fil, Soie, Perles et Écho.*

Les **cartes en verre** (section *Cartes en verre* dans *Widgets*) reprennent les mêmes sources : la météo d'Open-Meteo avec les cinq prochaines heures, le lecteur MPRIS et les paroles de LRCLIB si vous les activez. Le **compte à rebours** se règle avec un nom et une date : sans année (« 25/12 »), il repart chaque année. Choisissez la matière de chaque carte dans l'éditeur ; sur un fond animé, le verre n'est pas flouté mais voilé plus fort.

L'agenda gère les répétitions, les dates sautées ou déplacées et les fuseaux horaires, et garde le dernier état hors connexion. Pour l'horloge japonaise, il faut une police japonaise, par exemple Noto Sans CJK ; le thème **Otaku** de la galerie l'associe aux sorties anime.

### Vos propres widgets

Dans l'éditeur, onglet *Widgets* :

- **Texte** : ce que vous voulez, sur plusieurs lignes.
- **Image, GIF** : un fichier de l'ordinateur (GIF et WebP animés compris), ou une emote animée à fond transparent de [7TV](https://7tv.app) : cherchez-la dans l'onglet *Widgets* (champ vide pour les tendances), un clic la télécharge dans `~/.local/share/tokimy/gifs` et la pose sur le bureau. Le WebP animé demande `qt6-imageformats`.
- **Commande** : ce qu'écrit une commande, relancée de toutes les secondes à toutes les heures (`uptime -p`, `cat ~/notes.txt`, `sensors`…). Elle est arrêtée au bout de 30 secondes.
- **Conky** : vos configurations conky, redessinées par Tokimy (voir plus bas).
- **Fichier QML** : pour tout le reste. Placez-le dans `~/.config/tokimy/widgets/`, il apparaît dans l'éditeur. Nom sans espace ni accent ; les tirets s'affichent comme des espaces.

```sh
mkdir -p ~/.config/tokimy/widgets
cp exemples/Compte-a-rebours.qml ~/.config/tokimy/widgets/
```

Un widget QML est un élément visuel ordinaire qui a sa propre taille. S'il déclare `u` (échelle), `teinte` ou `police`, Tokimy les remplit avec les choix de l'éditeur. Avec `property bool interactif: true`, il reçoit les clics.

> Une commande, un conky ou un fichier QML agit avec vos droits : n'ajoutez que ce que vous comprenez.

### Conky

Avec [conky](https://github.com/brndnmtthws/conky) installé, ajoutez le widget **Conky** et choisissez une configuration de `~/.config/conky/`, `~/.conky/` ou `~/.conkyrc`. Conky fournit les informations, Tokimy les dessine : votre conky se déplace, s'agrandit, a une ombre et l'effet de profondeur comme les autres widgets. Votre fichier n'est jamais modifié.

Gérés : textes et variables, couleurs, polices, barres, graphiques, `alignr`, `alignc`, `goto`, `hr`, et l'ancienne syntaxe (avant conky 1.10). Pas encore gérés : dessins Lua/Cairo, `image`, `offset`, `voffset`. Chaque ligne prend une couleur lisible selon ce qu'il y a derrière. Les couleurs écrites dans votre fichier gardent leur teinte et ne sont éclaircies ou foncées que si elles se perdent dans le fond ; choisissez *Blanc*, *Noir* ou une couleur précise pour les garder telles quelles. Si le même conky est déjà lancé ailleurs, arrêtez-le pour ne pas le voir en double.

### Les widgets que vous avez déjà

L'onglet *Déjà là* liste les widgets Quickshell posés sur votre bureau (`~/.config/quickshell/`). Pour chacun : **Modifier** (déplacer, agrandir ou masquer chaque bloc à la souris), **Supprimer** (rien n'est effacé, **Remettre** le fait revenir) ou **Comme à l'origine**. Une copie complète est gardée dans `~/.local/share/tokimy/sauvegardes/` avant toute modification. Les mêmes actions existent en commandes : `tokimy existants`, `modifier`, `retirer`, `remettre`, `origine`.

**Le HUD de bureau de Caelestia** (horloge à profondeur, météo, à faire, paroles, lecture en cours, agenda, système, GitHub) est aussi repéré. Dans *Déjà là*, *Masquer pendant Tokimy* le masque par le mode économie de ressources de Caelestia : sa configuration n'est jamais modifiée, son détourage s'arrête aussi (plus de double détourage), et tout revient quand Tokimy se ferme.

**Le refaire dans Tokimy, en un clic.** *Déjà là* → *Reproduire ce bureau dans Tokimy* recrée le HUD avec des widgets Tokimy du même style (section *Style HUD de Caelestia* dans *Widgets*). Tout est identique :
- les places, au pixel près ;
- les couleurs et les ombres ;
- les données : `~/.config/desktop-todo.txt`, `~/.config/desktop-agenda.txt`, wttr.in, votre connexion `gh` pour GitHub, les paroles, les mascottes et le bongocat.

Rien n'est modifié dans Caelestia, et le HUD est masqué pendant ce temps. Le résultat arrive en brouillon : déplacez ce que vous voulez, puis *Appliquer*. La même disposition est dans la galerie sous le nom **Caelestia HUD**.

![L'éditeur sur un fond animé, avec les widgets du style HUD de Caelestia et la recherche 7TV dans le panneau](captures/editeur-hud.jpg)

Un widget peut maintenant être **ancré** par un coin ou un bord plutôt que par son centre : il grandit alors dans l'autre sens, comme dans le HUD. Une liste à faire s'allonge vers le bas, et le lecteur grandit vers le haut quand les paroles apparaissent.

Un autre shell dessine des widgets de bureau ? Laissez Tokimy les masquer pendant qu'il est ouvert, pour ne pas avoir deux couches l'une sur l'autre :

```sh
tokimy masquer nom-de-config autre-config   # noms utilisés avec qs -c
tokimy masquer --aucun                      # ne plus rien masquer
```

## Éditeur

![L'éditeur ouvert à droite, avec l'horloge sélectionnée](captures/editeur.jpg)

| Geste | Effet |
|---|---|
| Glisser | déplacer (aimanté au centre) |
| Molette | changer la taille |
| Flèches, Maj + flèches | déplacer de 1 ou 10 pixels |
| Suppr | supprimer |
| Ctrl + P | aperçu sans l'éditeur |
| Ctrl + S | garder en brouillon |
| Ctrl + Z | annuler |
| Échap | fermer l'éditeur |
| Ctrl + Q | quitter Tokimy |

Tout ce que vous faites dans l'éditeur est un **brouillon**. **Appliquer** le met sur le bureau. Si vous fermez sans appliquer, Tokimy demande quoi faire. L'onglet *Brouillons* garde autant de bureaux que vous voulez, en miniature, à modifier, renommer, copier ou appliquer. Un brouillon garde les widgets, mais pas les réglages (ville, agenda…).

### Couleurs et fond d'écran

Par défaut, les widgets prennent le **thème de couleurs du shell** : celui de Caelestia, ou de pywal/wallust (`~/.cache/wal/colors.json`), et le suivent quand il change. Tokimy tire aussi jusqu'à cinq teintes du fond d'écran. **Accorder au fond d'écran** applique un style à tout le bureau (*Thème Caelestia*, *Discret*, *Une couleur* ou *Multicolore*), ou choisissez une pastille pour un seul widget. Quand le fond change, les couleurs suivent, chacune éclaircie ou assombrie pour rester lisible.

Le fond d'écran est détecté avec Caelestia, awww/swww et hyprpaper. Sinon, indiquez l'image dans *Réglages*.

**Les fonds animés** (GIF ou WebP joués par Caelestia ou awww, ou une vidéo posée depuis *Fonds › Animés*) marchent aussi : les widgets restent par-dessus pendant que le fond bouge, et l'éditeur le joue aussi. L'effet de profondeur demande une image fixe : il est coupé sur un fond animé.

## Thèmes et galerie

![La galerie de thèmes](captures/galerie.jpg)

L'onglet *Thèmes* ouvre la **galerie** : chaque thème y est montré sur votre fond d'écran. **Essayer** le met dans le brouillon, Ctrl + Z l'enlève.

**Partagez le vôtre** : *Mes thèmes* › enregistrer › **Partager**. GitHub s'ouvre avec le thème déjà rempli, prêt à proposer à la galerie. Voir [galerie/](galerie/README.md). Pour échanger des fichiers : `tokimy export mon-theme.tokimy` et `tokimy import mon-theme.tokimy`.

Un thème ne contient que des réglages, jamais de code. Votre ville, votre fond d'écran, vos images, commandes, conky, widgets personnels, adresses d'agenda et nom GitHub ne sont jamais exportés.

## Vie privée

| | Ce qui sort de l'ordinateur |
|---|---|
| Météo | Rien tant qu'aucune ville n'est choisie, puis son nom et ses coordonnées (Open-Meteo, MET Norway) |
| Agenda | L'adresse d'un agenda ne part que vers son serveur. Elle reste dans `config.json`, ne s'affiche jamais en entier et n'entre jamais dans un thème |
| GitHub | Votre nom d'utilisateur, vers github.com |
| Météo style HUD | Les coordonnées de votre ville à wttr.in, ou seulement votre adresse IP si aucune ville n'est choisie (wttr.in devine alors où vous êtes) |
| GitHub style HUD | Une requête fixe via votre connexion `gh`, ou votre nom public si `gh` n'est pas configuré. L'activité récente ne montre que les projets publics, sauf si vous activez *Projets privés* |
| GIF 7TV | Vos recherches, à 7tv.io |
| Fonds d'écran | Vos recherches et filtres, vers wallhaven.cc, sans compte. Seuls les fonds tous publics (SFW) sont montrés. Les téléchargements vont dans votre dossier de fonds (celui de Caelestia, ou `Images/Wallpapers`) |
| Fonds animés | Anime : vos recherches et votre clé Pixabay, vers pixabay.com seulement. La clé reste dans `~/.config/tokimy/pixabay.key`, lisible par vous seul, et n'est plus jamais affichée. Nature : vos recherches, vers commons.wikimedia.org, sans compte. L'auteur et la licence de chaque vidéo sont gardés à côté d'elle (`Vidéos/Wallpapers/.credits.json`) |
| Sorties anime | Vos recherches et les titres suivis, vers AniList |
| Paroles | Rien tant qu'elles ne sont pas activées, puis le titre, l'artiste, l'album et la durée de ce qui joue, vers LRCLIB. Rien si vous avez votre propre fichier `.lrc` |
| Galerie et mises à jour | Téléchargées depuis GitHub. Partager un thème envoie son contenu, textes compris |
| Effet de profondeur, couleurs | Rien : tout est calculé sur votre ordinateur |

## Dépannage

- **Il manque quelque chose ?** Lancez `./tokimy status`.
- **Deux horloges l'une sur l'autre ?** Votre shell dessine ses propres widgets : masquez-les avec `tokimy masquer` (voir plus haut).
- **Plus léger ?** L'effet de profondeur est la partie la plus lourde : ne l'activez que pour les widgets qui en ont besoin.
- **Un widget reste vide ?** Ouvrez *Réglages* et vérifiez sa source (ville, adresse d'agenda, nom GitHub).

Testé pour l'instant sur CachyOS avec Hyprland et Caelestia. Les retours sur d'autres configurations sont les bienvenus.

## Idées et feuille de route

Toute aide est la bienvenue ; ouvrez d'abord une issue pour en parler :

- d'autres sources de stickers en plus de 7TV
- mieux s'intégrer aux widgets que vous avez déjà
- consommer moins de ressources
- d'autres styles d'horloge (flip, binaire…)
- d'autres langues

## Participer

Tokimy est un projet communautaire : toute contribution est la bienvenue, d'un signalement de bug à un nouveau widget, en passant par un thème ou une traduction.

- **Signaler un bug** : indiquez votre distribution, vos versions de Hyprland et de Quickshell, et le résultat de `./tokimy status`.
- **Partager un thème** : bouton *Partager* dans l'éditeur (voir [galerie/](galerie/README.md)).
- **Code** : travaillez sur une branche et ouvrez une pull request vers `main`.

Organisation :

- `shell/` : interface Quickshell. `Tokimy.qml` contient l'état, `Hote.qml` place un widget, avec un fichier par horloge ou widget. `Installation.qml` gère les mises à jour et le modèle de profondeur.
- `retouche/` : module ajouté aux widgets existants pour les modifier.
- `scripts/` : fond d'écran, détourage, météo, agenda, GitHub, anime, système, thèmes, galerie, mises à jour.
- `galerie/` : les thèmes en ligne. `index.json` est refait par GitHub Actions à chaque ajout.

**Nouveau widget intégré** : un fichier QML avec `u`, `teinte` et `police`, une ligne dans `catalogue` (`Tokimy.qml`) et son type dans `TYPES` (`scripts/theme.py`). Chaque texte visible passe par `Tokimy.tr("français", "English")`.

Gardons Tokimy respectueux des machines : rien ne change sur le bureau sans « Appliquer », rien n'est effacé sans copie de sauvegarde, et rien ne sort de l'ordinateur sans être écrit dans le tableau « Vie privée ».

## Crédits

Créé par [Iro007](https://elvisali029-boop.github.io/), avec [tous les contributeurs](https://github.com/elvisali029-boop/tokimy/graphs/contributors).

Construit avec [Quickshell](https://quickshell.org) et [Hyprland](https://hyprland.org). Modèle de détourage : IS-Net, via [rembg](https://github.com/danielgatis/rembg). Météo : [Open-Meteo](https://open-meteo.com) et [MET Norway](https://api.met.no). Anime : [AniList](https://anilist.co). Photo des captures : [Cervin au coucher du soleil](https://commons.wikimedia.org/wiki/File:Matterhorn_sunset_2016_%28Unsplash%29.jpg), CC0. Captures du style HUD de Caelestia : fonds d'écran d'Atheon (une ville la nuit, animée, et un astronaute [venu de wallhaven](https://wallhaven.cc/w/g8dm6e)) ; les droits sont à leurs artistes. Image du visualiseur : fond *Honkai: Star Rail*, droits à ses créateurs. Les tâches, l'agenda, le morceau et les paroles visibles sont inventés pour la démo.

## Licence

[GPL-3.0](LICENSE)
