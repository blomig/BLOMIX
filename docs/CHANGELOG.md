# Changelog

Toutes les modifications notables du projet sont documentées ici.

Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/).  
Versions alignées sur `MARKETING_VERSION` dans Xcode.

---

## [10.3] — en review (branche `super`, `MARKETING_VERSION` 10.3, build 184, envoyé le 29/12/2026)

iPhone et Watch sont en 10.3, build 184. La review `2e20174c-d11b-4bd0-aa13-ffe7dc9847e1` a été envoyée le 29 décembre 2026 (`submittedDate` 2026-12-29T07:05:00.406Z), publication automatique à l’approbation (`AFTER_APPROVAL`). La fiche est `1418bcc7-16fe-40aa-90eb-3d3974f55f41`, le build `8bd0d7ac-160f-4184-bae1-964331b52223`. Cette soumission ne contient que la version : aucun classement nouveau. Le popup est la campagne `10.3`. Les notes App Store (6 langues) disent l’écart depuis la 10.2. La 10.2 (build 183) est en vente. Fastlane 2.238 a encore affiché l’erreur fausse `CDUploaderStateInfoResumeFilePath` après `UPLOAD SUCCEEDED`. Le build est VALID. Ne pas renvoyer 184.

### Corrigé

- **Missions du jour** : les trois missions remplies donnent **une** bombe, pas une par mission. La phrase sous les cartes disait déjà cette règle. Une partie Arcade, Zen ou Five neuve en pose toujours une seule, en B. Le stock (Salon + cette bombe) reste à côté du nom. Une sauvegarde 10.2 qui avait déjà payé une mission du jour ne redonne pas une bombe en plus.

## [10.2] — en vente (branche `super`, `MARKETING_VERSION` 10.2, build 183, envoyé le 28/12/2026)

iPhone et Watch sont en 10.2, build 183. La review `b1ecf7b4-9c2c-4523-a537-55655131d351` a été envoyée le 28 décembre 2026 (`submittedDate` 2026-12-28T17:11:52.822Z), publication automatique à l’approbation (`AFTER_APPROVAL`). La fiche est `c9719673-1c20-4c4b-82e9-55710e06c749`, le build `be64273a-45df-4a88-9386-25247f0d0157`. Cette soumission ne contient que la version : aucun classement nouveau. Le popup est la campagne `10.2`. Les notes App Store (6 langues) disent l’écart depuis la 10.1. La 10.1 (build 182) est en vente. Fastlane 2.238 a encore affiché l’erreur fausse `CDUploaderStateInfoResumeFilePath` après `UPLOAD SUCCEEDED`. Le build est VALID. Ne pas renvoyer 183.

### Ajouté

- **Missions du jour** : trois cartes entre le nom et le titre, dans le puits du skin et la police du style. Une facile, une moyenne, une dure, les mêmes pour tout le monde ce jour UTC (23 / 24 / 25, le trio ne se répète qu’au bout de 13 800 jours). La progression reste sur l’appareil (`blomix_daily_missions_v1`). Une mission remplie crédite un BOMBX, même file qu’un trophée qui atteint 3 étoiles. Une partie Arcade, Zen ou Five neuve n’en pose qu’une, en B. Le stock (Salon + missions) s’affiche à côté du nom, « B ×N », seulement s’il en reste. Sous les cartes : « Remplissez les 3 missions et gagnez une bombe ! ». Une carte de score avance aussi quand on quitte une partie sauvegardée : le meilleur score du jour, pas seulement le game over. Jusqu’à trois crédits de mission par jour. Rien au tutoriel, en Duel comme récompense posée, au Défi, ni sur une reprise. La coche est verte. La barre n’apparaît que si la cible dépasse 1. SAINTX et BOMBX ne sont que dans le lot dur.

### Changé

- **Néon, couleurs** : la proposition Alea et le message « Néon verrouillé » passent par le dialogue du jeu (`BlomixInAppDialogView`). Puits du skin, capsule et police du style courant. Plus d’alerte système.
- **Nouveautés 10.2** : la popup (campagne `10.2`) et les notes App Store (6 langues) disent l’écart depuis la 10.1 : trois missions du jour entre le nom et le titre ; chaque mission remplie ajoute un BOMBX, une partie Arcade, Five ou Zen neuve en pose un, le stock est à côté du nom ; les dialogues Néon suivent le style du jeu. Les puces 10.1 restent dans les langues et ne s’affichent plus.

## [10.1] — en vente (branche `super`, `MARKETING_VERSION` 10.1, build 182, envoyé le 20/12/2026)

iPhone et Watch sont en 10.1, build 182. La review `02a8ff81-2c85-4bf5-9b81-659b62ca5065` a été envoyée le 20 décembre 2026 (`submittedDate` 2026-12-20T08:21:28.476Z), publication automatique à l’approbation (`AFTER_APPROVAL`). La fiche est `a4609774-c819-44a7-97dd-710ccbcdb033`, le build `dcd47a3e-db70-4c6c-826b-1424a17e16cd`. Cette soumission ne contient que la version : aucun classement nouveau. Le popup est la campagne `10.1`. Les notes App Store (6 langues) disent l’écart depuis la 10.0. Elle est en vente. La 10.0 (build 181) reste en vente. La pastille 11 pt reste dans ce changelog et hors des notes joueur.

### Ajouté

- **Salon, mur Super** : juste avant Folie. Score, mêmes seuils que Zen (200, 2 000, 10 000), sur le meilleur score Super déjà en local. Énergie : bombes gagnées par un BOMBX en Défi Super (1, 3, 5), en cumulé.
- **Salon, Folie** : Damnation. Somme des chiffres des Brix encore sur la grille (50, 80, 100). Le pic est lu avant les dégâts de chaîne, donc un SAINTX recopié par un TwistX compte. Pas de réalisation Game Center.

### Changé

- **Écran Scores** : sous Normal, quatre onglets : Arcade, Five, Zen, Super. Super lit le classement déjà en vente `SuperMode` (meilleur score du Défi Super), avec les mêmes zones et les mêmes périodes que les autres records. Défi → Super garde le podium et ce record.
- **Néon, couleurs** : choisir Néon propose Alea si le skin n’est pas déjà Alea. Accepter retient l’ancien skin (`BlomixNeonSkinRestoreId`) et le remet en quittant Néon. Un autre skin choisi pendant Néon annule ce retour. Le bouton ↺ ne retire pas de couleurs tout seul et n’annule pas le retour.
- **Salon, pastille** : le point qui signale un trophée non vu passe de 9 à 11 pt. La place et la couleur ne changent pas.
- **Bannière de mise à jour** : même puits et même capsule que les boutons de l’accueil, dans les quatre styles. Le bouton dit « Mettre à jour » (police des titres). La version est la légende en dessous. Fermer est un disque avec une croix. La bande plate et son souffle disparaissent.
- **Nouveautés 10.1** : la popup (campagne `10.1`) et les notes App Store (6 langues) disent l’écart depuis la 10.0 : catégorie Super au Salon (Score, Énergie) et Damnation dans Folie ; onglet Super sous Normal ; couleurs Alea proposées en Néon, rendues en quittant Néon ; bannière de mise à jour au style des boutons. Les puces 10.0 restent dans les langues et ne s’affichent plus.

## [10.0] — en vente (branche `super`, `MARKETING_VERSION` 10.0, build 181, envoyé le 18/12/2026)

iPhone et Watch sont en 10.0, build 181, en vente au 20 décembre 2026. La review `e42ecab2-4b65-4f70-b7eb-291014c62dfa` a été envoyée le 18 décembre 2026 (`submittedDate` 2026-12-18T07:34:12.383Z), publication automatique à l’approbation (`AFTER_APPROVAL`). La fiche est `a0e1b7b2-ad49-4950-b897-fc593de83865`, le build `b19cc378-3419-44d8-87c4-ea1bdb1835cc`. Cette soumission ne contient que la version : aucun classement nouveau. Le popup est la campagne `10.0`. Les notes App Store (6 langues) disent l’écart depuis la 9.9 : Néon Arcade.

### Ajouté

- **Néon Arcade** : quatrième apparence, sombre, débloquée à 1 000 000 points cumulés. Encre, Sombre et Clair ne changent pas de rendu. Détail : `docs/DA_NEON_ARCADE.md`. Les planches `docs/design/neon-arcade/` donnent les tubes et les effets. La grille de jeu reste plate. La perspective est le fond.
- **Néon, blox** : ils remplissent la case. L’intérieur est un verre sombre transparent, le néon n’est que le bord. Les barres de côté et les diagonales ne sont pas dessinées. Classique et Encre gardent les leurs.
- **Néon, file et bombe** : la pièce à tirer, les prochains blox et la bombe (stock, pièce armée, pose) utilisent le même verre. La bombe est un disque à anneau rouge. Classique et Encre gardent le dégradé.
- **Compteur** : `blomix_total_points`, semé une fois depuis la somme Arcade `BlomixAvgTotalScore`. Les sommes Zen, Five, Super, Défi Five, Défi Super et Duel d’avant ce binaire ne sont pas reconstruites (le jeu n’en gardait que le record).

### Modifié

- **Néon, blox** : le tour est plus épais (environ 4,6 pt sur une case de 40) et le halo néon rentre dans le verre. Le centre reste sombre. La bombe, les lettres et les boutons ne changent pas.
- **Néon, verre** : le centre du tube prend la teinte du blox. Il reste sombre au milieu (luminosité ~0,18) et monte vers le bord intérieur du trait (~0,42), sous le néon. Le trait, la bombe, les lettres et les boutons ne changent pas. Classique et Encre gardent l’aplat.
- **Néon, polices** : Tilt Neon pour les titres, Orbitron pour les chiffres (case de la largeur du 0) et pour le texte courant, sans halo. Halo seulement sur Tilt Neon, plus petit si Réduire les animations. Classique et Encre gardent Changa One, Chelsea Market, Nunito et Pangolin.
- **Néon, score** : le gros score passe de 52 à 44 pt. Quatre chiffres et leur halo tiennent entre LIGNE et TEMPS. Le centre ne bouge pas. Classique et Encre restent à 52.
- **Néon, paillettes** : traînée, impact, vol vers le score, orbites, gerbes, accueil et voile sont de courts arcs électriques (halo du skin, âme blanche). Les comptes et les durées ne changent pas. Classique, Encre et la Watch gardent leurs points. Les étoiles de présence d’un Brix restent des étoiles. Le fondu agit sur l’alpha du halo et de l’âme : le mode additif ignorait l’alpha du parent et la trace restait dans la grille. Un arc encore présent après 6 s est retiré. Le trait de chaîne, le flash et la couronne partent au redessin de la grille.
- **Néon, décharge** : les arcs de la chaîne et de la bombe rampent sur le contour du blox. Ils ne jaillissent plus. Le trait, le flash, l’anneau, l’haptique et les durées restent. Classique et Encre ne changent pas.
- **Néon, surfaces** : accueil, pose, orbites, gerbes, traînée, paliers et voile record font ramper les arcs sur le contour (boutons, pastilles, lettres, blox, chiffres). Le vol vers le score garde ses grains et ses durées. Les écrans UIKit gardent des arcs montants, moitié moins, plus faibles. Classique, Sombre et Encre ne changent pas.
- **Néon, volume** : Magix et bombe gardent un arc sur le bord et ajoutent un ou deux méridiens qui traversent le disque. Le trait de chaîne est trois brins irréguliers sur le même trajet. Un groupe de 2, 3 ou 4 blox s’allume à la pose, au compactage ou à la ligne. Une chaîne de 5 garde la décharge.
- **Néon, teinte** : les arcs posés sur un blox (début de chaîne, couronne, impact, voisins d’une bombe) et le trait de chaîne prennent la couleur de ce blox. La forme et la vitesse ne changent pas.
- **Néon, sillage** : un blox, un Brix ou un Magix en vol laisse trois arcs fins de sa couleur sur une ou deux cases derrière lui. Ils s’éteignent avec l’avance. La durée du vol, les arcs sur la pièce et la bombe ne changent pas.
- **Néon, sillage et score** : les trois arcs derrière une pièce en vol sont plus longs et plus lisibles. À la disparition d’une chaîne ou d’un Brix, une mini-explosion disperse des arcs vivants de la couleur du blox, qui filent vers le score en laissant un sillage. La durée du vol et le roulement ne changent pas.
- **Néon, brins** : les arcs derrière une pièce qui monte gardent longueur, épaisseur et couleur. Chacun a une dizaine de courts segments. L’axe est vertical : le bout est aligné sous le départ, et seules les cassures partent sur le côté.
- **Néon, axe score** : pendant l’éclat radial, chaque arc qui part vers le score tourne pour aligner son axe sur la droite qui le mène au score. La traînée reste derrière la tête. La durée du vol et le roulement ne changent pas.
- **Néon, score** : le gros score n’alterne plus cyan, jaune et rouge. Tous les chiffres sont le tube cyan à cœur blanc. À l’arrivée des arcs ils prennent leur couleur le temps de l’arc, puis reviennent au cyan. Ces arcs rampent sur le contour de certains chiffres.
- **Néon, ligne** : l’aperçu en demi-case montre le haut du tube. Le masque gardait le milieu du sprite, et seuls les flancs se voyaient. La montée part de ce nouveau centre. Classique et Encre ne bougent pas.
- **Néon, sons** : une partie Néon joue la banque flipper `neon_*.wav` (`Sounds/`). Classique et Encre gardent les fichiers d’origine. Les curseurs de volume restent ceux des noms Classiques. La musique et les effets Magix procéduraux ne changent pas. La Watch n’embarque pas ces fichiers.
- **Néon, écrans** : Scores, Réglages et les autres fonds UIKit ne laissent plus passer d’éclairs. Le papier reste plat. Classique garde ses carrés, Encre ses confettis. Le voile de record garde ses arcs montants.
- **Néon, décor** : les rayons se rejoignent au même point, avec le même angle entre chacun sur tout le tour. Les bandes descendent sous ce point et montent au-dessus, en 16 s. La bande pâle ne change pas.
- **Néon, cadres** : plus d’arc autour du titre de place (jour ou mondial) ni autour du titre de stage. Les arcs qui suivent les glyphes restent. Le slam garde le tremblement et l’haptique. Classique et Encre gardent le burst de points.
- **Néon, frétillement** : une chaîne, un groupe de 2 à 4, une pose, et chaque arc de l’accueil (boutons, pastilles, icônes, lettres) jouent `neon_frizzle.wav`. Le fichier est nivelé à 0,80 (la coupe à 0,075 s ne gardait qu’une queue à 0,24). Le lecteur de la banque restait muet : le clip passe par le moteur des Magix, au douzième du volume maître, sans curseur. Le voile record reste sans ce son. Classique, Encre et la Watch ne l’embarquent pas. Crédit : danielpodlovics (Freesound 530356, CC0).
- **Néon, titres d’écran** : Salon, Scores, Réglages et la même famille sont un aplat du dégradé, sans la lèvre noire qui mangeait les tubes Tilt Neon. Le halo magenta des autres titres est là. Les contreformes restent. Le mot de l’accueil reste un tube. Classique et Encre ne changent pas.
- **Néon, arrivée d’un Magix** : la pose joue `neon_magix.wav`, Powerup/success (GabrielAraujo, Freesound 242501, CC0, 0,90 s, crête ramenée de 0,27 à 0,72). Un Magix posé juste après un autre joue le même clip. Classique et Encre gardent les accords de Repeal. Les ticks d’effet ne changent pas. La Watch ne l’embarque pas.
- **Néon, Magix dans la file** : `neon_magix_queue.wav` boucle tant qu’un Magix attend (8 s, 2:22–2:30 de Deep Territory Exploration, Unknown_Audio, Freesound 841915, CC BY 4.0, crête 0,80). 0,10 du volume maître en 3ᵉ position, 0,25 en 2ᵉ, 0,50 sur la pièce visée. Le lancer éteint la nappe, ou la baisse s’il en reste un. Pas de curseur. L’arrivée dans la grille reste `neon_magix.wav`. Classique, Encre, l’accueil et la Watch ne la jouent pas.
- **Néon, aperçu de ligne** : `neon_line_preview.wav` (la bande en bas) est deux octaves plus bas, durée gardée (~0,62 s), crête ~0,72. L’arrivée (`neon_line.wav`) reste l’esquisse. Classique et Encre gardent `line.mp3`.
- **Néon, clic de bouton** : `neon_button.wav`, caoutchouc sourd de 0,22 s qui rebondit, le curseur de `connect_E` est doublé, et le fichier culmine à 0,80 (l’esquisse reste à 0,58). Au réglage par défaut, le volume atteint le plafond. Ce clic ne remplace pas le groupe de 2. Classique et Encre ne changent pas. La Watch ne l’embarque pas.
- **Néon, groupes et chaînes** : les chimes 24 à 29 remplacent les groupes de 2, 3, 4 et les chaînes de 5, 6–8 et 9. La pose reste `neon_place`. Classique, Encre et la Watch ne changent pas.
- **Néon, disparition d’un Brix** : le cling `14` ne joue plus. Néon reprend `prix.wav`, le même fichier que Classique et Encre. Le curseur reste « Disparition Brix ».
- **Néon, pire coup** : la mini-grille, la ligne entrante et les trois blocs de la file reprennent les tubes, les cases vides sombres et les disques Magix de la partie. L’aperçu de ligne montre le haut du tube. Le voile et les textes restent ceux du sombre. Classique et Encre ne changent pas.
- **Nouveautés 10.0** : la popup (campagne `10.0`) et les notes App Store (6 langues) disent l’écart depuis la 9.9 : Néon Arcade, tubes de verre teinté, éclairs et sons, Magix en attente de plus en plus audible. Classique, Encre et Sombre ne changent pas. Les puces 9.9 restent dans les langues et ne s’affichent plus.

## [9.9] — en vente (branche `super`, `MARKETING_VERSION` 9.9, build 180, envoyé le 15/12/2026)

iPhone et Watch compagnon sont en 9.9, build 180, en vente au 18 décembre 2026. La review `5ec17ff7-61f8-409d-a88d-e76c5e0d0723` a été envoyée le 15 décembre 2026 (`submittedDate` 2026-12-15T14:22:18Z), publication automatique à l’approbation (`AFTER_APPROVAL`). La fiche est `d2201b1f-4181-4d48-8aaa-e28f99b1faa8`, le build `dc62f326-6e56-4d41-aeb5-83b122b3b29a`. Cette soumission ne contient que la version : aucun classement nouveau. Le popup est la campagne `9.9`. Les notes App Store disent l’écart depuis la 9.8.

### Corrigé

- **Défi, score en cours** : avant la connexion Game Center, l’identifiant est une chaîne de 64 hex et le nom est vide. La 9.7 et la 9.8 publient alors « Joueur inconnu », puis le vrai score à côté. Tout le monde voit les deux. Le hub ignore ces identifiants. L’appareil supprime ceux qu’il a créés. L’écriture attend un identifiant persistant et un nom.
- **Nouveautés 9.9** : la popup (campagne `9.9`) et les notes App Store (6 langues) disent l’écart depuis la 9.8 : un score de Défi en cours n’apparaît plus deux fois, dont une sous un joueur inconnu. Les puces 9.8 restent dans les langues et ne s’affichent plus.

## [9.8] — en vente (branche `super`, `MARKETING_VERSION` 9.8, build 177, envoyé le 13/12/2026)

iPhone et Watch compagnon sont en 9.8, build 177, en vente au 14 décembre 2026. La review `eba62255-48a2-4e1e-918a-c89a3ac1d867` a été envoyée le 13 décembre 2026 (`submittedDate` 2026-12-13T21:28:47Z), publication automatique à l’approbation (`AFTER_APPROVAL`). La fiche est `5c99ba63-22c1-46a1-94a9-266724b4b86c`, le build `d4d06fc2-d419-40cd-9f0d-5e9e88ec5d7b`. Cette soumission ne contient que la version : aucun classement nouveau. Le popup de ce binaire est la campagne `9.8`. Les notes App Store disent l’écart depuis la 9.7. La 9.7 (build 176) était la version précédente.

### Modifié

- **Écran Scores** : les lieux sont des cartes (silhouette, nom, et le rang quand la liste l’a déjà donné). Monde est ouvert en premier. Sept cartes défilent pour le record et le total. Le podium et l’Elo gardent une seule carte Monde, de la même hauteur : pas de classement régional derrière. Les portes restent une barre. Le mode est un onglet texte. Record / Total et la période tiennent sur une ligne ; s’il n’y a que la période, elle reste trois onglets. Quand la période est un menu, le panneau est celui du jeu. Une pastille seule (Record, Podium, Elo) ne s’affiche plus.
- **Nouveautés 9.8** : la popup (campagne `9.8`) et les notes App Store (6 langues) disent l’écart depuis la 9.7 : dans Scores, les lieux sont de grandes cartes, Monde en premier, le rang sur la carte. Le menu de période n’est pas une puce. Les puces 9.7 restent dans les langues et ne s’affichent plus.

## [9.7] — en vente (branche `super`, `MARKETING_VERSION` 9.7, build 176, envoyé le 13/12/2026)

iPhone et Watch compagnon sont en 9.7, build 176, en vente au 13 décembre 2026. La review `ca0f86c9-55bd-4462-80bb-2ca4c3a7e1ba` a été envoyée le 13 décembre 2026 (`submittedDate` 2026-12-13T11:44:09Z), publication automatique à l’approbation (`AFTER_APPROVAL`). La fiche est `7caabe3f-6b09-4523-a347-f38816518778`, le build `57008cd3-40fd-42b3-bfc8-5f3e087a6ee2`. Cette soumission ne contient que la version : aucun classement nouveau. Le popup de ce binaire est la campagne `9.7`. Les notes App Store disent l’écart depuis la 9.6. La 9.6 (build 175) était la version précédente.

### Ajouté

- **Défi, parties sauvegardées** : dans le classement du jour, une partie en cours est grise, avec **En cours** à côté du score (six langues). La sienne vient de l’appareil. Celles des autres viennent de CloudKit `DailyLiveScore`, en Production depuis le 13 décembre 2026. Pas de +5 / +3 / +1, pas de podium d’hier, pas de carrière, pas de jauge « À battre ». Au game over le score fini est écrit, puis le record live est retiré. Les versions déjà en vente ne lisent pas ce type.
- **Nouveautés 9.7** : la popup (campagne `9.7`) et les notes App Store (6 langues) disent ce qui change depuis la 9.6 : les parties de Défi encore en cours des autres joueurs, en gris, avec « En cours ». La coche de la sauvegarde maison n’est pas une puce. Les puces 9.6 restent dans les langues et ne s’affichent plus.

### Corrigé

- **Sauvegarde maison** : la coche verte apparaît sous « Sauvegarde de la partie… », puis l’accueil. Elle était un sprite enfant du panneau : SpriteKit la peignait derrière le fond opaque. Le texte restait visible, lui.

## [9.6] — en vente (branche `super`, `MARKETING_VERSION` 9.6, build 175, envoyé le 10/12/2026)

iPhone et Watch compagnon sont en 9.6, build 175, en vente au 13 décembre 2026. La review `c82f67b6-961e-47c6-a620-ba390102b252` a été envoyée le 10 décembre 2026 (`submittedDate` 2026-12-10T08:50:25Z), publication automatique à l’approbation (`AFTER_APPROVAL`). La fiche est `2a1f8f73-aede-43cc-ac49-eaa4d3279ed5`, le build `45e66f90-4d2e-49b8-846b-e0607b47a443`. La même soumission contenait la version et les 59 classements (zones, total Arcade, périodes). Le popup de ce binaire est la campagne `9.6`. Les notes App Store disent l’écart depuis la 9.5.

### Modifié

- **Défi Super, lancement** : la phrase de règle tient dans la même marge que les autres lancements (`largeur − 48`). Elle passe sur deux lignes, et le corps baisse s’il le faut. Le titre reste « Défi » / « Super » (et les cinq autres langues). Le hub et le sous-titre en partie restent sur une ligne. Zen, Five et le slam Arcade ne changent pas : leurs lignes tenaient déjà.
- **Conseils du jour** : onze conseils en plus, les phrases validées, dans les six langues. Même index partout.
- **Pastilles de zone** : silhouettes des côtes (monde et six continents) à la place des taches. Raster 72×72, teinté par le bouton.
- **Classements** : à l’ouverture, la liste se cale sur le score du joueur. Sans score, elle part du 1er. Tout près du haut ou du bas, le nom reste collé au bord.
- **Écran Scores** : les boutons Tous / Amis disparaissent. Les listes restent sur tous les joueurs.
- **Nouveautés 9.6** : la popup (campagne `9.6`) et les notes App Store (6 langues) disent ce qui change depuis la 9.5 : l’écran Scores (Normal, Défi, Duel, total Arcade), les zones et les périodes, et la liste qui s’ouvre sur le score du joueur. Les conseils réécrits, les pastilles de côtes et la marge du Défi Super ne sont pas des puces. Les puces 9.5 restent dans les langues et ne s’affichent plus.
- **Conseils du jour et citations de fin de partie** : réécriture EN, DE, ES, IT, PT, dans le même ordre que le français. Le conseil Duel nomme le bouton de disponibilité (« OK pour être défié » et l’équivalent dans chaque langue). Les noms de jeu restent ceux de l’écran : blox, CHROMAX, SLASHX, Duel, Défi du jour.
- **Écran Scores** : trois portes, comme l’accueil. **Normal** (Arcade, Five, Zen) affiche le record, et Arcade a aussi le **total** des points. **Défi** (Arcade, Five, Super) affiche le podium ; Super a en plus son record. **Duel** reste l’Elo. La moyenne n’est plus affichée ; elle continue d’être envoyée. Le total est un nouveau classement `BlomixArcadeTotal_v1` (somme des parties Arcade, y compris le Défi Arcade). Le record a aussi Toujours / Semaine / Aujourd’hui. Record et total ont Monde et six zones, selon le pays de l’App Store (pas le GPS). Une zone vide le dit, sans retomber sur le monde. Les podiums et l’Elo ne sont pas découpés par zone. Les classements régionaux, le total et les périodes (59 versions) sont en vente avec la 9.6. Les boards monde déjà en vente continuent. Aujourd’hui et Semaine lisent des classements à part (`_period`, monde et six zones). Ils ne reçoivent que le score d’une partie terminée. À l’ouverture, le record de toujours est copié une fois vers la zone de l’App Store, sans repasser par le classement monde ni par `_period`.

---

## [9.5] — en vente (branche `super`, `MARKETING_VERSION` 9.5, build 174, envoyé le 05/12/2026)

iPhone et Watch compagnon sont en 9.5, build 174, en vente. La review `f33c19b2-f346-4c3f-91e6-2a2daf21e22f` a été envoyée le 5 décembre 2026 (`submittedDate` 2026-12-05T08:52:58Z), publication automatique à l’approbation (`AFTER_APPROVAL`). Le popup de cette source est la campagne `9.5`.

### Modifié

- **Réglages, Apparence** : l’ordre des boutons devient Encre, Sombre, Clair. Le chrome de la ligne suit le mode déjà choisi (puits, sélection, polices).
- **Installation neuve** : le joueur découvre le jeu en Encre. Le semis a lieu une fois, au tout début du lancement, avant ScoreManager et la télémétrie. Une installation déjà là garde Sombre, Clair ou Encre. Sans clé, le repli reste le Classique sombre.
- **En partie** : le menu ☰ en haut à droite devient une maison ronde, même puits que les icônes de l’accueil. Arcade, Zen, Five et les trois défis : pause, overlay « Sauvegarde de la partie… », coche verte, retour accueil. La partie reste à reprendre. Elle n’entre pas dans la moyenne. Le tutoriel sort comme Passer, sans écrire de sauvegarde. Le Duel garde la confirmation : quitter compte comme une défaite.
- **Défi Super, intro** : le gros titre passe sur deux lignes (FR « Défi » / « Super », EN « Super » / « Challenge », DE « Super » / « Challenge », ES « Desafío » / « Super », IT « Sfida » / « Super », PT « Desafio » / « Super »). La phrase de règle reste dessous. Le hub et le sous-titre en partie restent sur une ligne.
- **Hub du défi** : une partie en pause affiche **Continuer (score)** et le nom du joueur, en gris, dans la liste du jour, à la place que ce score atteint déjà. Les +5 / +3 / +1 restent ceux des parties finies. Rien n’est envoyé à CloudKit. Arcade, Five et Super.
- **Nouveautés 9.5** : la popup (campagne `9.5`) et les notes App Store (6 langues) disent ce qui change depuis la 9.4 : la maison en partie, et le score d’un défi en pause. L’ordre Encre / Sombre / Clair, le semis Encre des nouvelles installations, et le titre du Défi Super sur deux lignes ne sont pas des puces. Les puces 9.4 restent dans les langues et ne s’affichent plus.

---

## [9.4] — en vente (branche `super`, `MARKETING_VERSION` 9.4, build 173)

iPhone et Watch compagnon sont en 9.4, build 173, en vente au 5 décembre 2026 (`READY_FOR_SALE`). La review du build 172 (`0ed971a6-b325-4a32-af14-d78fb948d9a6`) a été retirée. La review `5b365017-c91a-464b-b225-d2db5a3da1a1` a été envoyée le 28/11/2026 (`submittedDate` 2026-11-28T17:54:14Z), publication automatique à l’approbation (`AFTER_APPROVAL`). Le popup de ce binaire est la campagne `9.4`.

### Modifié

- **Accueil** : les neuf pastilles de rang disparaissent. Une bulle **Scores** (`laurel.leading`), entre Salon et Crédits, ouvre le même écran Score, sur l’onglet Arcade. Les neuf onglets restent dans cet écran. Le game over ouvre toujours l’onglet du mode en cours.
- **Accueil** : les puces Arcade / Five / Zen et Arcade / Five / Super se rapprochent de leur bouton. L’air entre le bas du bouton et le disque est coupé de moitié. Jouer, Défis et Duel ne bougent pas.
- **Accueil** : l’accroche sous le logo devient « Vise. Enchaîne. Survis. » (et les cinq autres langues). Classique : texte secondaire. Encre : Chelsea Market, encre sombre. Elle ne s’affiche qu’à l’accueil.
- **Accueil** : l’air entre le bas de l’accroche et le haut de Jouer est doublé (16 → 32 pt). Icônes, nom, portes et pastilles gardent leurs écarts. Sur un écran court, la pile descend ensemble pour garder cet air.
- **Encre, Brix** : un chiffre qui baisse s’efface en 0,12 s, puis le nouveau se trace au pinceau en 0,60 s. Même durée qu’avant, le bloc ne bouge pas, et le compactage attend toujours le changement (0,12 s). Le Classique garde le pulse ×1,30. À l’ouverture (partie neuve ou reprise), les masques 0–9 et le shader sont prêts avant le premier coup : le premier chiffre part en même temps que les suivants.
- **Nouveautés 9.4** : la popup (campagne `9.4`) et les notes App Store (6 langues) disent ce qui change depuis la 9.3 : bulle Scores, accroche sous le logo, chiffre Brix en Encre. Les puces 9.3 restent dans les langues et ne s’affichent plus. L’air sous l’accroche et le rapprochement des pastilles ne sont pas des puces.

---

## [9.3] — en vente (branche `super`, `MARKETING_VERSION` 9.3, build 171, envoyé le 27/11/2026)

iPhone et Watch compagnon sont en 9.3, build 171, en vente. La review `9398c489-977c-4090-945a-acd165946d84` a été envoyée le 27/11/2026 (`submittedDate` 2026-11-27T06:27:34Z), publication automatique à l’approbation. Le classement `SuperMode` (version 1, meilleur score, plus haut = mieux) est dans cette soumission. Le popup d’accueil de ce binaire est la campagne `9.3` (Défi Super, puis le record Super).

### Ajouté

- **Record Super** : la ligne des scores de l’accueil a une cinquième pastille, SUPER, après Five. Elle ouvre le meilleur score du Défi Super. L’écran Score a le même onglet, sur la même ligne. S DÉFI ne change pas : c’est toujours le podium `dailywin_super`. Le score de la partie va sur `SuperMode` et sur `BlomixLocalSuperHighScore`. Il n’écrit ni `ZenMode` ni le record Zen. Au premier passage, l’appareil reprend le dernier score fini et, s’il est connecté, le plus haut des records CloudKit `super_{jour}_{joueur}` des jours déjà crédités.
- **Nouveautés 9.3** : la popup (campagne `9.3`) et les notes App Store (6 langues) disent le Défi Super, absent de la campagne `9.1` livrée avec la 9.2, et l’accès au meilleur score.

---

## [9.2] — en vente (branche `super`, `MARKETING_VERSION` 9.2, build 170, envoyé le 25/11/2026)

iPhone et Watch compagnon sont en 9.2, build 170. La review `4a52ba82-e6d8-4839-8f00-dba19b11dbfd` a été envoyée le 25/11/2026 (`submittedDate` 2026-11-25T21:05:20Z), publication automatique à l’approbation. Le classement `dailywin_super` (version 1) est dans cette soumission. Pas de schéma CloudKit poussé depuis le dépôt. Le popup d’accueil de ce binaire est encore la campagne `9.1` (pastilles vertes du Duel, pire coup en Encre) : le Défi Super n’y figure pas. La prochaine distribution embarque une campagne qui décrit sa version.

### Ajouté

- **Défi Super** : troisième puce sous DÉFIS, à côté d’Arcade et de Five. JOUER ne change pas. La partie est un Zen (pas de timer, bombe 3×3, score ×1, ligne /10) qui commence avec **0 bombe**. Les bombes gagnées en jeu marchent comme en Zen. La file est la graine du jour, sel `blomix-super-v1`, effets `blomix-super-fx-v1`. Une partie par jour UTC, slot `blomix_super_daily_save_v1`. Le titre en partie est « Défi Super ». Le score n’alimente ni `ZenMode` ni le record Zen local.
- **Déblocage** : la puce reste grisée, avec un cadenas, tant que le joueur n’a pas fini Arcade **et** Five le même jour UTC, 7 jours UTC d’affilée (`blomix_super_unlock_streak`). À 7, `blomix_super_unlocked` reste vrai même si la série casse. Un trou remet la série à 0. Un seul des deux défis ne compte pas. Un jour ne compte qu’une fois. Aujourd’hui encore ouvert ne casse pas la série si hier est complet. Appui sur la puce grisée : bulle (règle + `3/7`), pas de partie. Au déblocage : pulse de la puce et panneau « Défi Super débloqué ! », au retour accueil. Réglages DEBUG : forcer le déblocage, ou remettre la série à 0 (absent en Release).
- **Rattrapage** : au premier lancement, si les deux derniers jours finis coïncident, ce jour seul entre dans la série. L’appareil ne garde pas l’historique des jours d’avant. Les clés de progression restent locales : aucune progression BLOMIX n’est dans iCloud KVS.

### Corrigé

- **Duel vs bot, pastilles vertes** : les lignes envoyées au bot étaient déposées sur la file série de sa boucle de jeu, déjà occupée pour toute la manche. Il ne les posait donc jamais, et les quatre pastilles restaient allumées. Elles s’éteignent maintenant une par coup du bot (environ toutes les 5 s). Au-delà de quatre lignes encore en suspens, les quatre restent allumées jusqu’à ce que le surplus soit posé.
- **Infra** : même hub, fantôme, podium +5/+3/+1 après minuit UTC + 2 h, cumul Game Center `dailywin_super`. CloudKit `SuperDailyScore`, champ jour queryable `day` (minuscule). Pastille accueil **S DÉFI**, onglet carrière, trophée Salon `play_daily_super` (pas de réalisation Game Center), télémétrie `daily_super`.

---

## [9.1] — en vente (branche `9.1`, iPhone `MARKETING_VERSION` 9.1, build 169, envoyé le 22/11/2026)

La 9.0 (build 168) est en vente. La Watch reste en 8.0, build 147.

### Ajouté

- **Encre, pire coup** : depuis le game over, la mini-grille, la ligne entrante et les trois blocs de la file suivent l’Encre (papier, taches, pièces soudées, Brix, disques Magix). Le voile et les textes restent ceux du Clair. Le Classique garde ses aplats.
- **Nouveautés 9.1** : la popup d’accueil (campagne `9.1`) et les notes App Store (6 langues) disent les pastilles vertes du Duel et le pire coup en Encre. Le 22/11/2026 la review `fd422af4-565d-4dfb-8634-a0b6d1e555f5` est envoyée (`WAITING_FOR_REVIEW`, `submittedDate` 2026-11-22T15:30:18Z). Le build 169 (`feb9f015-a701-4c11-8004-4205f72c2cbd`, Valid) est sélectionné. Publication automatique à l’approbation (`AFTER_APPROVAL`).
- **Duel, pastilles vertes** : entre la barre d’envoi et TEMPS, quatre puces (même 2×2 que LIGNE, en vert) montrent les lignes envoyées et pas encore posées chez l’autre. Elles s’éteignent à la pose, ou à la fin de la manche. Cinq lignes ou plus en suspens : les quatre premières restent allumées. Le palier de 50, le tirage et les puces rouges ne changent pas. Un client 9.0 ignore le signal de pose : contre lui, les pastilles restent allumées jusqu’à la fin de la manche.

### Corrigé

- **Réalisations Game Center** : au lancement, le cache du joueur est remplacé par l’état de `loadAchievements()` (une réalisation absente vaut 0). Un cache de test à 100 % ne bloque plus l’envoi vers la production. La clé est `sandbox.blomix_gc_achievements_v1` en Debug et `release.blomix_gc_achievements_v1` en Release. L’ancienne clé sans préfixe n’est plus lue. Le Salon a un bouton « Réalisations » (6 langues), visible seulement si le joueur est connecté, qui ouvre l’écran Game Center. Identifiants, seuils, cachées à 100 %, bannière unique, debounce et absence de reset en Release ne changent pas.

---

## [9.0] — en vente (branche `9.0`, iPhone `MARKETING_VERSION` 9.0, build 168, envoyé le 21/11/2026)

Prototype de look. La fiche 9.0 est en vente (publication automatique à l’approbation). Le style Nouveau est la piste Encre (encre et aquarelle sur washi, [DA_ENCRE_WASHI.md](DA_ENCRE_WASHI.md)). En partie Encre : papier, taches, Brix aux couleurs du skin, Magix et bombe en aquarelle, Chelsea Market à la place de Changa One, Pangolin à la place de Nunito.

### Ajouté

- **Encre, boutons** : le bouton partagé (accueil, menus, navigation) est un rectangle de papier washi (`#F0E6D2`, grain de la grille). Le tour est un lavis de Blox d’épaisseur constante (2,4 pt), couleurs du skin en direct. Le mot est en Chelsea Market, gris du score. À l’appui la surface se colore depuis le doigt (0,16 s) et, au relâchement, cette couleur est aspirée vers ce point à la même vitesse. Rien ne sort du rectangle. Sombre et Clair gardent le puits et la capsule.
- **Encre, décor** : les micro-blox sont des confettis de papier déchiré. Sur la plaque ils sont un filigrane crème ; dans le liseré (et les gouttières qui révélaient déjà le blox) ils prennent la couleur du skin. L’air de la grille reprend les mêmes confettis, plus petits et plus lents. Réduire les animations coupe le mouvement comme avant, et la rotation en plus. Classique inchangé.
- **Réalisations Game Center** : les 20 identifiants déjà créés dans App Store Connect partent depuis les compteurs du Salon. Une réalisation progressive envoie sa part (2/7 jours → 28,57 %). Pacifiste et Infini ×6, cachées, ne partent qu’à 100. Le cache par joueur n’envoie que ce qui monte, en un seul lot, après 1,5 s. Au rattrapage, si plus de trois se complètent ensemble, une seule bannière : la plus haute en points. Hors ligne, le Salon garde la valeur et l’envoi part au retour. Pas de reset en Release. Les essais sandbox sur iPhone restent à faire.
- **Magix** : la première fois qu’un Magix entre dans la file, une bulle donne son nom et son effet en une phrase. Une fois par sorte, mémorisé sur l’appareil. Pas pendant le tutoriel. Classique et Encre. Six langues.
- **Première partie** : le bouton « C’est parti » de la fin du tuto lance une Arcade sans chrono, si aucune sauvegarde Arcade, Zen ou Five n’existait et que cette partie guidée n’a pas déjà été faite. Passer, ou un joueur qui a déjà une sauvegarde, revient à l’accueil. Trois bulles, une fois chacune : première ligne posée, première cascade, premier Brix à 0. Le tap ferme la bulle, le × coupe les suivantes. `first_guided_game_start` et `first_guided_game_end` partent dans `eventsJSON`. Une Arcade lancée autrement garde le chrono de 32 s.
- **Textes** : les conseils du jour et les phrases françaises encore au vouvoiement passent au tutoiement. Le Guide dit maintenant que le +500 grille vide est multiplié par le stage en Arcade, et plat en Zen et en Five (c’est ce que fait le code ; l’ancien Guide disait « hors ×stage » pour les trois).
- **Fin du tutoriel** : plus de défilé des 9 Magix. Une phrase dit qu’on montrera chaque pouvoir le moment venu, avec COLORX comme seul exemple. La fin demande « Prêt pour ta première vraie partie ? ». Six langues.
- **Tutoriel** : le texte dit qu’une chaîne de 5 compte en ligne, en L ou en diagonale, et le dessin montre cinq blox en biais. Une bulle pointe la file des deux prochains blox. Six langues.
- **Nouveautés** : une installation neuve (même critère que `is_new_install`) marque la campagne courante comme vue et n’affiche pas la popup. Une mise à jour la voit encore.
- **Télémétrie du tutoriel** : `tutorial_start`, `tutorial_step` (index et identifiant d’étape), `tutorial_end` avec `completed`, `skipped` ou `abandoned` et l’étape atteinte. L’événement part aussi quand « FIN DU TUTO » ou « Passer » ramène à l’accueil, et si l’app est tuée pendant le tuto. `first_launch` porte `is_new_install` (aucune trace locale de jeu : pas de record, pas de sauvegarde, tuto jamais vu, pas de trophée de partie). Tout est dans `eventsJSON`. Pas de nouveau champ CloudKit. Le rapport sépare les nouveaux joueurs, les mises à jour, et les lots d’avant la clé.
- **Style visuel** (Réglages, section Apparence) : segment Classique / Encre (bêta), 6 langues. Défaut Classique. Clé `BlomixVisualStyle` (`.old` / `.new`). `.new` est la piste Encre. Le choix est enregistré tout de suite et ne redessine pas la partie en cours. Il est figé au début de la partie suivante. [PLAN_9.0.md](PLAN_9.0.md), [DA_ENCRE_WASHI.md](DA_ENCRE_WASHI.md).
- **Pièces fusionnées** (Nouveau seulement) : au repos, chaque groupe de même couleur est une seule pièce. Coins extérieurs et intérieurs arrondis. Une diagonale déjà dans la pièce n’est plus un trait. Deux cases qui ne se touchent que par un coin sont reliées par un trait fin, de la largeur du trait Classique. Pendant un déplacement ou une disparition, la pièce se sépare en cases, puis se reforme. Les Brix, les deux prochains blocs et le gros bloc courant (couleur ou Brix) suivent. Classique reste le carré de 36 pt et les barres plates. La matière est l’encre (voir Modifié).

### Modifié

- **Version 9.0** : l’iPhone est en `MARKETING_VERSION` 9.0, build 168. La Watch reste en 8.0. Ce build, Valid, est sélectionné sur la fiche à la place du 167. Les Nouveautés (6 langues) et la popup d’accueil (campagne `9.0`) disent : Encre, trois portes, bulle Magix, première partie sans chrono, réalisations Game Center. Le 21/11/2026 la review est envoyée (`submittedDate` 2026-11-21T08:22:39Z). Le même envoi contient la version et les 20 réalisations. Publication automatique à l’approbation (`AFTER_APPROVAL`). Le 22/11/2026 la version est en vente (`READY_FOR_SALE`) et cette review est `COMPLETE`.
- **Magix et bombe en Encre** : le centre du disque est le lavis des Blox (flaques, washi visible). La couronne d’encre irrégulière reste. La palette animée teinte le masque. Le glyphe reste noir. Plus de halo. Les paillettes en orbite sont celles du Classique, jusqu’à 16 pt au-delà du bord. Grille, chute, file, icône de stock, aperçu du guide. Classique garde le trait, le halo et les mêmes paillettes. Le pop et l’explosion ne changent pas.
- **SAINTX en Encre** : pendant le défilement du gros score, les chiffres restent le gris habituel. En Classique ils passent encore au blanc.
- **Tutoriel** : la bulle « prochains blox » est juste sous la file, pointe vers le haut. Elle ne recouvre plus la carte de la chaîne de 5. « Passer » descend avec elle, le temps de cette étape.
- **Magix** : la carte d’explication est au milieu de la grille, comme les cartes du tutoriel. Elle s’affiche quand le Magix est en position 2 de la file (le prochain bloc), pas dès la position 3.
- **Fin du tuto** : « C’est parti » sort du tutoriel et lance la partie. Le tap animait le bouton et posait un blox.
- **SAINTX** : le gros score défile dès le blanchiment (ease-out) et atteint le total à l’arrivée des paillettes. Le chiffre du Brix, le `+N`, les paillettes et la durée de l’animation restent les mêmes.
- **Accueil, pastilles** : le rond a la hauteur d’encre du mot (Pangolin 13, police inchangée). C’est un disque plein : couleur de la gouttière s’il est choisi, gris sinon. Plus de bouton ni de capsule au centre. Les rangées sont centrées sur l’écran, écart fixe. Jouer, Défis et Duel ne bougent pas.
- **Encre, remontée** : un blox qui monte après une chaîne, un Magix ou une bombe garde sa teinte pendant le vol. Avant, le lavis relisait la grille déjà tassée et prenait la couleur du blox écrit sur la case de départ. À l’arrivée, la couleur était déjà la bonne.
- **Accueil** : trois portes, un peu moins larges que l’ancien hero. **Jouer** lance Arcade, Five ou Zen selon la pastille du dessous (Arcade au départ). **Défis** ouvre le hub du Défi Arcade ou du Défi Five selon sa pastille. **Duel** ouvre le lobby, comme avant. Une pastille choisit, elle ne lance pas. C’est un rond : gouttière colorée sur la pastille active, piste neutre sur les autres. Le mot (Arcade, Five, Zen) est en Pangolin, en petit, à droite du rond. Le mot choisi reste encre, les autres sont gris. Sous Jouer : Continuer si la save du mode choisi existe, Découvrir si le tuto Arcade n’a pas été vu. Sous Défis : l’heure de clôture si la run est en cours, Classement si le jour est fini. Les titres des portes ne changent pas. La zone des rangs (chiffre + libellé, deux rangées) est à 80 % : mêmes proportions, le haut ne bouge pas, l’air gagné est entre ces rangs et BLOMIX. Modes, scores et saves inchangés.
- **Encre, retour au premier plan** : après un swipe vers le haut (l’app reste en mémoire), les masques aquarelle sont repeints. Avant, la pièce fusionnée devenait un rectangle plein : des blox apparaissaient dans les trous, et un Brix sous ce rectangle se lisait blox + chiffre.
- **Ligne Encre** : à la pose, le jeu ne repeint plus un lavis par case. Ce repeint, sur le fil du jeu, figeait l’image juste avant que les blox se posent. Le vol et le gonflement ne changent pas.
- **Cases Encre** : une case seule, et une case au moment où une chaîne se sépare, montrent le tampon de leur adresse. Deux cases de même couleur n’ont plus le même motif. Les 64 tampons (un par case de la grille) sont peints une fois, hors du fil, au début de la partie. Ensuite les poser ne peint rien. Le tampon de la file (sel 0) reste celui de la file, de l’aperçu et des Brix. La pièce soudée reste un seul lavis. L’aspiration ne change pas. Classique inchangé.
- **Taille des cases Encre** : poser un masque pendant un scale ne multiplie plus la case par 3 ou 4. Le pop Magix reste celui du Classique (environ ×1,4). L’aspiration vers le centre ne change pas.
- **Étoiles Brix** : à la disparition, les 3 étoiles tournantes prennent la couleur de fond du Brix (`priks` du skin), en Classique et en Encre. Le geste ne change pas.
- **Brix** : le chiffre reste `prikstext` plein à 5 et à 4. La descente vers le fond commence ensuite, un cran plus tard : 3 = 80 %, 2 = 60 %, 1 = 40 % (l’ancien rendu du 2). Classique et Encre.
- **Style visuel** : le segment « Nouveau (bêta) » s’appelle « Encre (bêta) » (EN Ink, DE Tinte, ES Tinta, IT Inchiostro, PT Tinta). `.new` est la piste encre et washi. Pas de troisième style. Classique inchangé.
- **Encre** : en partie, le fond et la grille sont un papier washi (Clair `#F3E8D4`, Sombre `#26231F`) et un filet de crayon très léger. Pas de fibres courbes. Les Blox sont des taches d’aquarelle (bord tremblé stable, granulation fine, sans grandes flaques répétées ni liseré gris). Le grain des Blox et des Brix est un cran plus discret. Même couleur voisine : une seule pièce. Diagonale seule : le même pigment, sans trait plus noir. Les Brix prennent les deux couleurs du skin, comme en Classique : fond `priks`, chiffre `prikstext` (5 et 4 pleins, puis 80 / 60 / 40 % pour 3 / 2 / 1). La pose s’étale un peu (4 %) puis revient. Une chaîne est aspirée vers le centre de chaque case, sans changer les temps de résolution. Réglages → Encre, puis une nouvelle partie.
- **Chelsea Market** (Crystal Kluge, Font Diner, SIL OFL 1.1) remplace Changa One pour les titres, boutons, score et chiffres de grille **uniquement** quand le style est Encre. Classique garde Changa One. Crédits mis à jour (6 langues). Rubik Dirt, essayée entre-temps, est retirée.
- **Pangolin** (Kevin Burke, SIL OFL 1.1) remplace Nunito pour le chrome **uniquement** en Encre. Un seul Regular : légendes, corps et semi-gras. Classique garde Nunito Regular / Medium / SemiBold.
- **SCRUMBLX en Encre** : pendant le décalage, la pièce fusionnée est retirée et chaque case glisse, comme en Classique. La pièce se reforme à la fin. Avant, elle restait en place et les chiffres des Brix passaient dessus. Le décalage de la grille ne change pas.
- **Remontée en Encre** : après une chaîne, un Magix ou une bombe, les taches qui montent sont les cases elles-mêmes (sans étirement). La pièce se reforme à l’atterrissage. L’explosion montre ces mêmes cases. Les durées ne changent pas.
- **Magix et bombe en Encre** : la couronne n’est plus un cercle régulier. Épaisseur et charge varient. Le centre est passé ensuite au lavis, et le halo a été retiré (voir plus haut). Classique garde le trait géométrique.
- **COLORX en Encre** : pendant la roulette, le Magix devient la tache de la couleur tirée, pas un aplat. Le flash sur les blox de cette couleur suit leur tache. Le Classique reste le carré uni.
- **Disparition d’une chaîne en Encre** : le centre de chaque case aspire la tache (×0,55, puis ×0,16, puis pincement ×0,02 avec le fondu). Mêmes 0,20 + 0,16 + 0,14 s, paillettes au même instant. La couleur reste saturée. Classique garde le pop ×1,30.
- **Ligne entrante en Encre** : chaque Blox et chaque Brix vole à environ 1280 pts/s sur sa propre distance, sans étirement, et se pose sur le centre de sa case. Une image est affichée à l’arrivée avant le redessin de la grille. Avant, la durée était celle de la colonne la plus longue : les cases courtes rampaient, et le redessin gardait l’image d’un cran trop bas. Le gonflement reste simultané. La résolution des chaînes attend cette image en plus (1/60 s). Classique inchangé (ease-out, étirement, vague de gonflement).
- **Stock de bombes en Encre** : l’icône du stock est le même disque aquarelle que la bombe armée dans la file. Elle était dessinée avant le gel du style, donc elle restait le cercle Classique.
- **Grille Encre, Clair** : la feuille sous les cases est `#F0E6D2`, la teinte des cases vides du Classique clair. Le pourtour de l’écran reste `#F3E8D4`. Un grain très fin couvre la feuille, en Clair et en Sombre, sous le filet de crayon. Classique inchangé.
- **Jauge** : le losange, le rose, le vert RECORD et le jaune N°1 ont le même encombrement (rayon 5, celui du jaune). Les ticks gris restent 1×4 pt. En Encre, ces quatre repères sont des taches d’aquarelle teintées. Sombre et Clair gardent l’aplat. Le chiffre de rang ne change pas.
- **Apparence** : une seule ligne dans Réglages, trois boutons Sombre, Clair et Encre (EN Dark / Light / Ink, DE Dunkel / Hell / Tinte, ES Oscuro / Claro / Tinta, IT Scuro / Chiaro / Inchiostro, PT Escuro / Claro / Tinta). Sombre et Clair sont le Classique. Encre est l’Encre clair, plus le papier sombre. Le soleil / lune de l’accueil est retiré. Le choix est enregistré tout de suite. La partie Encre en cours reste claire jusqu’au retour à l’accueil.
- **Disparitions en Encre** : un Brix à 0, les blox effacés par COLORX et ceux effacés par SAINTX sont aspirés vers le centre de la case, comme une chaîne (0,50 s). Pendant le retrait, le carré devient le cercle inscrit : les côtés restent, les coins rentrent. Le pincement final est rond. Le redessin attend la fin du geste. Le `+N` d’un Brix part avec les paillettes, à 0,20 s. Les paillettes restent les gouttes actuelles. Celles des Brix, carrées en Classique, sont des ronds du même diamètre (aussi SCRUMBLX et bombe). La bombe, la fusion et la chute depuis la file ne changent pas.
- **Aquarelle des Blox et des Brix** : le duvet fin se tait. Quelques flaques de 9 à 18 pt laissent voir le papier (opacité jusqu’à environ 0,58), même teinte. Le pigment est clippé sur les cases, les pièces et les diagonales réellement posées : le bitmap ne peut pas peindre la case d’à côté. Les 2 pt intérieurs d’une forme épaisse sont un peu plus chargés, le 1 pt extérieur s’efface. Pas de trait gris, et pas de cuvette sur la diagonale. Les teintes pâles ont une cuvette un peu plus marquée. Le centre des disques Magix et bombe reprend ce lavis. Les couleurs et le papier ne changent pas.
- **Diagonale Encre** : seul le tronçon entre les deux blox est dessiné, même épaisseur que le trait Classique, bouts coupés au contour. Le trait ne traverse plus les cases. Le lavis des cases ne change pas. Le groupement ne change pas.
- **Fluidité Encre** : la pièce fusionnée se peint hors du fil du jeu. La pose, une chaîne et un grand Magix n’attendent plus cette peinture : les cases restent visibles, la disparition part tout de suite, la pièce se colle quand elle est prête. Une très grande pièce est peinte un peu plus souple (plafond 64 000 pixels).
- **Score Encre** : le gros chiffre est le lavis, seulement à l’intérieur des glyphes. Pas de rectangle autour. Gris foncé sur le papier clair (blanc 0,30), gris moyen sur le papier sombre (blanc 0,58). À l’arrivée des paillettes, les glyphes prennent leur couleur, puis le gris revient. Les trous des chiffres restent vides. Les dix chiffres sont peints une fois : pendant leur vol, le roll réassemble ces chiffres et change seulement la couleur, il ne repeint pas le lavis. Classique : chiffre plein, sans lavis.
- **Grille** : dans tous les modes, seule la grille descend pour que l’air sous le gros score égale l’air au-dessus du bloc à lancer. Le score, la course, la bombe et ce bloc ne bougent pas.
- **Toast trophée** : au palier, le libellé revient dans un petit cadre arrondi (puits du skin + capsule). L’anneau, le point, la place et le fondu ne changent pas. Le puits s’efface avec le cadre.

### Corrigé

- **Score** : à la fin du défilement, le chiffre de la grille se pose sur le total. Avant, il restait un point en dessous, et le Game Over avait l’air d’en ajouter un. Le score enregistré ne change pas.

---

## [8.9] — en cours (local, pas de bump `MARKETING_VERSION`)

La 8.8 (build **163**) est en vente. Ce lot ne crée pas de fiche ASC.

### Ajouté

- **Trophée maxé** : un trophée qui passe à 3 étoiles (plein + 3 étoiles, pas les courbes Unique) crédite **une fois** un BOMBX. Il est le premier bloc de la prochaine partie **neuve** Arcade, Zen ou Five. Rien pour l’historique déjà maxé au premier lancement, rien en Duel, au tutoriel, au Défi (file commune), ni à la reprise. Note discrète en 6 langues. Les taux de Magix ne changent pas.

### Modifié

- **Popup accueil** : campagne `8.9b` (la 8.8 montrait encore `7.1_daily_duel`, Défi du jour + bonhomme vert ; `8.9` a pu être masquée en TestFlight). À chaque version marketing : nouvel `BlomixWhatsNew.campaignID` et puces en 6 langues, dans le même lot que `store/whats-new/`.
- **Notes 8.9** : popup en 4 puces (trophée complété, matière des coups, air dans la grille, dégradé du Salon). `store/whats-new/` réécrit en 6 langues, à la place du texte 8.8. La note du BOMBX dit « complété ».
- **Salon** : chaque trophée a sa phase de dégradé (même image, bande différente), disque + arc + étoiles ensemble. La fiche suit.
- **Point orange accueil** : il s’éteint dès qu’il ne reste plus de fiche non vue, sans reconstruire l’accueil et sans passer par une partie.
- **Matière des coups** : à la pose, les huit voisins occupés bougent de 2 pt (1 pt au compactage) : même couleur de Blox vers la case, les autres loin d’elle. Pas les blocs qui rebondissent. Haptique : pose douce, groupes de 2/3/4 de plus en plus nets, Magix medium, refus de colonne sourd, chaîne en deux coups. Bombe, ligne et game over restent lourds. Les blox et Brix restent des carrés unis. Un groupe de 4 ne fait plus varier l’opacité des jonctions. Réglages → Accessibilité → Mouvement → Réduire les animations : le coup de voisin se tait ; la pose, la chaîne, le score et les haptiques restent.
- **Cascade** : COMBO et CONNECT arrivent après le `+N`, en 40 pt, et restent sur la grille. Dès la 2ᵉ vague la dissolution se resserre et les grains grossissent ; le tremblement d’écran part avec les cases. Réduire les animations : timings de la 1ʳᵉ vague, pas de tremblement en plus, le texte reste en fondu court.
- **Ligne menaçante** : le compteur rouge tremble de ±1 pt (Five compris, au dernier cran). La bande sous la grille tremble un peu plus et chaque case respire. La grille monte de 2 pt juste avant la poussée. Réduire les animations : le rouge et la bande restent, sans tremblement, sans respiration, sans montée.
- **Fin de partie** : pendant les anneaux, le reste de la grille s’assombrit et la case qui bloque reste en couleur. Le voile ordinaire et le voile record (top 3, feux) ne changent pas. Réduire les animations : assombrissement immédiat, pas de tremblement sur ce focus. Les haptiques restent.
- **Accueil** : au lancement, le mot et le hero tiennent 0,85 s. Disques (0,07 s) et icônes (0,05 s) arrivent ensuite, puis Défi et Duel / Zen / Five. Au retour, le hero d’abord, entrée courte, disques déjà là. Nouveautés et sondage attendent la fin de cette entrée. Réduire les animations : fondu court, sans glissé ni scale.
- **Modaux** : Salon, scores, réglages, guide, crédits, sondage et hub Défi montent en 0,25 s et redescendent. Lobby, Game Center et partage restent en fondu. Réduire les animations : 0,01 s.
- **Clair** : cases vides `#F0E6D2`, barre interne 2 pt `#E4D8C2` sur la grille seulement. Ombre de contact des boutons 0,11 (0,04 à l’appui). Sombre inchangé. Le thème reste séparé des skins.
- **Arrivée Magix** : le son commun est l’accord voix court (`magix.wav`). Un Magix posé juste après un autre Magix joue l’accord long (`magix_follow.wav`). Les sons d’effet (SAINTX, SCRUMBLX, ticks procéduraux) ne changent pas. Une bombe entre les deux casse la suite ; une ligne entrante non.
- **Air de gravité** : en partie, jusqu’à 6 grains lents (couleur skin) montent dans les trous, sous les blox. Ils ne scorent pas. Absents à l’accueil, en fin de partie, et si Réduire les animations.
- **Toast trophée** : anneau, point et libellé Nunito, à la même place. Réduire les animations : fondu sans scale de l’anneau.
- **Vol** : un Magix, et tout bloc lâché après l’appui long de la colonne ghost, fait un tour sur lui-même pendant la montée (sens au hasard) et arrive droit. Tap court, ghost du timer et bombe inchangés. Réduire les animations : pas de tour.
- **Copie** : clés FR du tutoriel interactif dédoublonnées (le texte déjà effectif reste : « Tape sur une colonne… », bombe qui casse blox et Brix). Accents et « Tape » à la place de « Cliques ». Libellé son FR/EN : Brix, comme DE/ES/IT/PT. `rules.txt` (plus affiché) : Prix → Brix.
- **Tutoriel** (6 langues) : page 2 alignée sur les règles (ligne /10 ou /5, bombe ≠ coup, stock 5 ou 3 en Duel, zone 3×3 puis croix en Arcade, pas de recharge toutes les 10 chaînes). Page 3 : tutoiement en français, Duel à la place de « Player Vs Player », couleurs et sons. La phrase sur le bonus « moyenne statistique » est retirée : ce bonus n’est pas calculé (commentaire orphelin seulement). Pas de nouveau parcours.
- **Justesse** : sous le pourcentage, « Les Magix ne sont pas notés » (6 langues). Le calcul est inchangé : Magix et bombes restent hors note.
- **Mesure anonyme** : file locale et envoi groupé CloudKit public `TelemetryBatch` (premier lancement, session, fin de partie avec mode et durée, défi du jour commencé). Pas d’IDFA, pas d’identifiant Game Center, pas de SDK tiers. Hors ligne ou schéma absent : rien ne s’affiche. Schéma et étiquette : [TELEMETRY.md](TELEMETRY.md). Politique FR/EN mise à jour.
- **Mesure — durée** : `durationSec` est le temps de jeu actif (premier plan, hors pause et hors menu), repris avec la sauvegarde. `game_end` ajoute `resumed`. La reprise n’émet ni début de partie ni `daily_played`.
- **Crédits** : Repeal (sons de pose des Magix) dans la section Sons, 6 langues.
- **Tests de référence** : `swift test` (moteur Watch + `BlomixDailyRNG`, graines fixes) et cible `BlomixReferenceTests` (`BlomixMoveAnalyzer`, hébergée par l’app). `GameScene` n’est pas modifié pour ces tests. Voir [DEVELOPMENT.md](DEVELOPMENT.md).
- **Polices** : retirées du bundle et du dépôt Alfa Slab One, Bitcount, DynaPuff, Londrina Shadow et Early GameBoy (`gameboy.ttf`). Conservées, SIL OFL 1.1 (table `name` des fichiers) : Changa One Regular + Italic (Eduardo Tunni, nom réservé « Changa »), Nunito Regular / Medium / SemiBold (Vernon Adams), Google Sans Regular (enregistrée, le chrome reste Nunito). Détail : [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md).
- **Fin de partie** : la case qui bloque reste au-dessus du voile. Les barres qui ne la touchent pas n’y restent plus (diagonales du coup précédent à z ≥ 12, ou fonte à z 25).
- **Fin de partie** : les barres H et V de la case qui bloque ne restent plus non plus au-dessus du voile (elles étaient remontées à z 29). Diagonales, ponts CONNECT et points de pont partent avec elles. Une fonte, un pont planifié après la défaite, ou un redraw de la grille ne les recrée pas. La case qui bloque reste à z 30.
- **Air de gravité** : un grain dont la montée a été coupée (SCRUMBLX, retour au premier plan) repart au lieu de rester collé et de bloquer le plafond. Plafond 6, apparition un peu plus fréquente (environ +40 % de grains). Réduire les animations les retire toujours.

---

## [8.8] — en review (envoyée le **8 nov. 2026**, mise en ligne auto ; cible vente **18 nov.**, glissière 2 déc. ; binaire **163**)

Five + Défi Five **codés** (pas de bump `MARKETING_VERSION` tant que le mode n’est pas validé / testé). Salon des trophées : 1ʳᵉ version testable ([TROPHIES.md](TROPHIES.md)). Watch : marketing **8.0**, build **147** (remplace le 146 déjà installé ; la partie en cours reste) ; juice Zen dans le même IPA. Calendrier + actions humaines : [RELEASE_8.8.md](RELEASE_8.8.md).

### Ajouté

- **Mode Five** : solo sans timer ni stages, Magix oui, bombes 3×3 (stock 5), ligne tous les **5** coups (HUD LIGNE x/5). Slot `blomix_five_save_v1`, save v8 (`isFiveMode`, `minReadableVersion` 7). Classement `FiveMode`. +500 / SAINTX +200 plats. Auto-drop non.
- **Défi Five** : miroir du Défi Arcade, graines `blomix-five-v1` / `blomix-five-fx-v1`, slot `blomix_five_daily_save_v1`, CK `FiveDailyScore` (Production), carrière `dailywin_five`. Le score de la run va sur `FiveMode` seulement (pas Arcade, pas moyenne).
- Accueil 3 rangées : Arcade hero ; Défi Arcade | Défi Five ; Duel | Zen | Five. Pastilles **4+3**. SCORE 7 onglets. Pastille / onglet Défi Five : **5 Défi** (plus F.DÉFI).
- Salon : `maître` à 3 étoiles ; mur **Zen** ; nouveaux trophées (`zen_score`, `zen_pb`, `bomb_stock`, `magix_combo`, `color_clear` + 4 secrets). Seuils Arcade 20k, bombes 1/100/1000.
- Salon — copie 8.8 : `board_recover`, `pure_streak` (max 10/50/100), `brix_line`, `bomb_brix`, `magix_last_minute`, `magix_last_cell`, `magix_brixed_strike`, `app_store_review` (lien avis App Store, guideline 5.6.1).
- **Salon des trophées** : store local, pastilles-cibles, modal, 6ᵉ icône. Toast de palier en overlay scène (même Y qu’accueil, grille inchangée) ; apparence plus tard. Trois étoiles gouttière sous la cible à 1× / 2× / 3× le seuil III.
- **Sondage 8.8** : après 10 parties solo (Arcade, Zen, Five, Défi Arcade, Défi Five — pas Duel, pas tuto), invitation accueil Oui / Plus tard / Ne plus demander, 3 questions, réponses CloudKit Public `PlayerSurvey`. Plus tard = +10 parties. Pas une boîte « note-nous » (guideline 5.6.1).

### Modifié

- **Trophée Strike** : un BRIXED qui casse **plus de 13** Brix (seuil précédent : 24). Titre et noms de maître inchangés.
- **Salon** : plus de ligne DEBUG, plus d’appui long qui ajoute +1 à une cible.
- **Salon — point orange** : le point de l’icône accueil (blox orange du skin) se retrouve sur chaque cible dont le rang vient d’être franchi (I, II ou III) et dont la fiche n’a pas encore été ouverte. Il s’éteint à l’ouverture de cette fiche. Les étoiles ne le rallument pas.
- **Visée** : colonne et bloc fantôme restent visibles après un aller-retour sans quitter l’app, et après « Revenir à l'accueil » puis reprise. Même sprites couleur que les cases de la grille. Une texture blanche partagée restait vide jusqu’à tuer l’app.
- **Gravité** : filet si un vide reste au-dessus d’un bloc (Brix compris) au repos — tassage avant la ligne entrante, après son écriture, et au retour au premier plan si la partie est idle. Une chaîne créée par ce tassage est résolue.
- **Voile record** : s’ouvre aussi quand ce score est 1er, 2e ou 3e (mondial en Arcade / Zen / Five, rang du jour en Défi). La place est le titre, couleur du skin ; **Record personnel** passe en légende. Paillettes aux couleurs du skin jusqu’à OK. À l’ouverture, 3 feux d’artifice (200 paillettes, côté 3,2…6,8 pt, moitié haute, étalés sur 1 s ; éclat 0,6 s, pluie 2,1…3,1 s). Textes et voile suivent Sombre / Clair.
- **Duel — liste joueurs** : ne plus s’afficher soi-même (IDs GC live + cache publish + même nom).
- **Duel — visée bombe** : le timer de tour reste gelé, mais la visée est limitée à **10 s**. Au bout, pose auto (case visée, sinon centre).
- **Duel — barre d’attaque** : le puits reste à hauteur fixe ; le remplissage 0…50 est une gouttière peau (même shader que BLOMIX), plus le blanc/noir chrome.
- **Watch Zen** (marketing 8.0, build **147**, pour remplacer le 146 déjà sur les montres) : le bloc qui part au tap (P0) respire (échelle 1,0↔1,14, 0,7 s). Une chaîne s’efface case par case — y compris après un Magix, et les effacements groupés COLORX / SAINTX / BRIXED / SCRUMBLX — avant le compactage. Halo doré statique sur les Magix (disque derrière + liseré) pour les séparer des Brix. Paillettes de la couleur de la chaîne jusqu’au score ; le chiffre défile jusqu’à la dernière. Bombe armée : elle prend la place du bloc à venir dans la file (affichage seul, la file réelle ne bouge pas). Une mise à jour ne lance pas une partie neuve : même clés, pas d’écriture au milieu d’un coup. [WATCH_ZEN.md](WATCH_ZEN.md).

### Portes humaines (avant jalon)

Voir [RELEASE_8.8.md](RELEASE_8.8.md). **21 oct.** : 8.6 en vente ; GC/CK Five actifs ; TF **8.8 / 159**. **24 oct.** : TF **8.8 / 160** (groupe `Featuring`, Beta App Review). **25 oct.** : TF **8.8 / 161** (interne). **7 nov.** : TF **8.8 / 162** (interne ; Featuring reste sur 160). **8 nov.** : code gelé ; Nouveautés 6 langues ; fiche ASC **8.8 / 163** ; review lancée, mise en ligne automatique à l’approbation. Featuring reste sur **160**.

---

## [8.6] — 2026-10

Build **158**. Watch **8.0 / 146**.

### Modifié

- **CONNECT** : un trait chrome (blanc Sombre / noir Clair) suit le plus court chemin 8-connexe **dans la composante**, centres des blox du pont, extrémités = faces externes (mêmes points). Fade dans la fenêtre de dissolution de ces blox ; compactage inchangé. Les points suivent le même chrome. [VFX_AND_ANIMATIONS.md](VFX_AND_ANIMATIONS.md).
- **Magix / bombe — sillage et mort de cases** : traînée de pose Magix = palette d’orbite (plus le blanc) ; pose bombe = rouge / jaune / quasi-noir. **Toute disparition causée par un Magix** (wipe COLORX / SAINTX, Brix BRIXED / SCRUMBLX, **et** chaînes + Brix → 0 après CHROMAX / CROSSX / SLASHX / TWISTX / BOMBX, y compris cascades) gagne ~10 grains d’orbite locaux (pas vers le score) au pic. Bombe : mêmes grains sur le blast, pas sur les chaînes suivantes. Compactage / saisie n’attendent pas. [VFX_AND_ANIMATIONS.md](VFX_AND_ANIMATIONS.md).

---

## [8.5] — 2026-10

Build **157**. En vente. Watch **8.0 / 146**.

### Modifié

- **Orbites Magix / bombe** : les grains naissent dans la couronne colorée (épaisseur = 2 liserés noirs du disque), plus nombreux, mélange petit (0,4–0,8 pt) + calibre d’avant ; ils restent visibles sur le halo et s’éteignent à son bord. File, HUD, preview et chute. [VFX_AND_ANIMATIONS.md](VFX_AND_ANIMATIONS.md).
- **CONNECT** : une chaîne qui relie les deux bords latéraux rapporte **+100** (× stage Arcade) ; popup CONNECT + flash blanc sur les blox murs, calé sur le stagger de dissolution. Ghost Défi et bot Duel comptent le bonus. [RULES.md](RULES.md).
- **Noms bots Duel** : le 5 s (`bot:5`, ex-BOT5) s’affiche **BOTSUPREME** ; le 1 s (`bot:supreme`, ex-BOTSUPREME) s’affiche **BOT1**. Ids CloudKit / Elo inchangés. [BOT_DUEL.md](BOT_DUEL.md).

---

## [8.4] — 2026-10

Build **156**. Watch **8.0 / 146**.

### Modifié

- **Onglet Elo** : les lignes bots portent le badge **🤖** (plus le mot BOT). Noms BABYBOT / … inchangés. [BOT_DUEL.md](BOT_DUEL.md).
- **Défi du jour — clôture** : une run commencée le jour UTC X reste **rejouable et classée sur X** jusqu’à **minuit UTC + 2 h**. Hub / jauge / fantôme suivent la save (pas l’horloge). Deadline **locale** (chip + hub). Passé ce délai : save effacée, pas d’upsert. Grille encore ouverte : le GO reste classé. Pendant la grâce, le hub Y des autres affiche « classement d’hier encore ouvert » (sans noms ni +5). Points podium / `dailywins_arc` **uniquement après** la clôture. [DAILY_CHALLENGE.md](DAILY_CHALLENGE.md).
- **Hub Défi** : date du jour en **Changa One** centrée ; Référence BLOMIX en dessous ; sous la référence, **Défi à compléter avant hh:mm** (heure locale, toujours visible).
- **HUD Zen** : RECORD ne reprend plus le PB Arcade si un fetch Game Center lancé depuis l’accueil arrive en cours de partie (hors réseau / lent). N°1 Zen inchangé. Snapshot figé en jeu.
- **Portugais (Brésil)** : 6ᵉ langue in-app (`pt.lproj`, Watch compris) + fiche App Store `pt-BR` (nom, sous-titre, promo, Nouveautés). Polices Changa / Nunito inchangées (latin). Portugal in-app via repli `pt` ; pas de locale magasin `pt-PT` pour l’instant.

---

## [8.3] — 2026-10

Build **154**. En vente.

### Modifié

- **Jauge 0→N°1** : sillage = gouttière **3 pt** (même shader peau que le titre BLOMIX) de 0 au curseur, plus haute que la ligne grise restante (1 pt). Autres scores encore devant = **ticks** 1×4 pt (Sombre `#7A7A7A`, Clair `#5C5C5C`) ; déjà dépassés **masqués**. Prochain = point **rose** `#FF5A9A`. Au passage d’un rang : le **chiffre de place** gonfle (×1,22) et défile ±1 jusqu’à la nouvelle place, puis revient ; paillettes (12 dots, rose + chrome). Plus de `+1` flottant. Échelle linéaire inchangée. Pas en tuto / Duel.
- **Timeout visée** (Arcade / Défi / Duel) : si l’appui long est encore maintenu à 0 s, le blox/brix part **dans cette colonne** (plus un tirage au hasard). Colonne pleine → repli ghost figé / hasard.

---

## [8.2] — 2026-10

Build **153**. En vente. (152 refusé : overlay quit Duel + rangs accueil.)

### Ajouté

- **Duel vs bots** : BABYBOT (tous pire coup) / MINIBOT (tous au hasard) / BOBBOT (2/5 pire) / BOT10 (10 s, 1/2 pire) / BOT5 / BOTSUPREME (`computeOptimal`, 5 s / 1 s). Liste Duel (section Bots, 0 réseau) et fusion dans l’onglet Elo (badge BOT). Elo joueur → `elotype` ; Elo bot → CloudKit `BotEloEvent`. Isolation : Duel humain / H2H / `protocolVersion` inchangés. [BOT_DUEL.md](BOT_DUEL.md).

### Modifié

- **Référence BLOMIX** : Magix visés (CHROMAX = colonne la plus remplie ; autres = scan 8). Bombes : max de Brix dans les colonnes hautes. Lookahead Blox/Brix : `computeOptimal` avec la ligne des 10 connue. `engineVersion` 5.
- **Pastille Duel (accueil)** : rang aligné sur l’onglet Elo (filtre des comptes GC figés à 800 / 0 parties + fusion bots). Plus le `GKLeaderboard.Entry.rank` brut.
- **Quitter un Duel (☰ Accueil)** : overlay de confirmation (humain **et** bot). Confirmer = défaite, Elo mis à jour (joueur `elotype` + bot `BotEloEvent`). Annuler reprend le match (timer gelé pendant ☰ / overlay).
- **Accueil — rangs** : les 5 chiffres (Arcade → Défi) n’apparaissent plus au fil des fetches. Une fois les 5 prêts, stagger gauche → droite (0,07 s).

---

## [8.1] — 2026-10

Build **147**. En vente.

### Ajouté

- **Défi** : ligne **Référence BLOMIX** sous la date du hub (score Arcade d’une run fantôme seedée : Magix + bombes souples si le plateau est trop haut). Gris, hors classement CloudKit. Calcul en fond, pause dès qu’une partie commence.

### Modifié

- **Accueil** : chips Arcade / Zen gardent le **nom du mode** en Changa ; s’il y a une save, caption Nunito **Continuer** (même phrase que le Défi). Plus de titre « Continuer » qui vole le mode.
- **Jonctions** : à la dissolution d’une chaîne (y compris cascade / COMBO), les barres fondent avec le premier blox du couple (stagger 0,04 s, 0,20 s). Magix / bombe / compactage / COLORX roulette : retrait immédiat inchangé.
- **Brix** : à l’atterrissage (pose et compactage), éjection de 6–8 micro-carrés au lieu de ronds. Pas de vol HUD (la mort reste la gerbe carrée vers le score).

---

## [8.0] — 2026-10

Build **146**. En vente.

### Modifié

- **Écran SCORE** : onglets dans le même ordre que les pastilles d’accueil — Arcade, Moyenne, Zen, Duel, Défi (Duel n’est plus en 2ᵉ).
- **Brix** : le chiffre se fond vers le fond du bloc par paliers de 20 % (5 = `prikstext` plein, 1 = 20 %). n > 5 comme 5. Fill, timing −1 et disparition inchangés.
- **Jauge** : points gris des autres scores, rayon **1,5** (était 1,35).

---

## [7.9] — 2026-10

Build **145**. En vente.

### Ajouté

- **Jauge** : au passage d’un autre score (chiffre de rang qui change), petit burst radial de paillettes **couleur du losange** (blanc en Sombre, sombre en Clair) au curseur.
- **Hub défi** : boîte **Podium d’hier** au-dessus du CTA (Jouer / Continuer / Revenez demain) — jusqu’à 3 noms CloudKit du jour UTC clos, ordre du classement.

### Modifié

- **Icône d’app** : nouveau logo 1024×1024 (`AppIcon` iPhone + Watch).

---

## [7.8] — 2026-10

Build **144**. En vente.

### Ajouté

- **Jauge 0→N°1** (Arcade / Zen / Défi, pas tuto ni Duel) : ligne de la largeur de la grille, entre BLOMIX et RECORD / N°1 / À BATTRE. Snapshot figé au lancement (top 100 GC ou liste du jour) — **aucun** Game Center / CloudKit pendant la partie.
- Marqueurs : points gris très discrets (les autres), cercle vert = RECORD perso (vert live déjà utilisé), cercle jaune `#ffb200` = N°1 / À BATTRE à droite. Curseur = losange à la couleur du gros score (y compris le flash de chaîne).
- **Fusion** : au RECORD le losange devient le cercle vert qui avance ; au N°1 plus que le jaune, calé à droite. Rang live (petit chiffre) au-dessus du curseur.
- **Défi** : pas de vert si aucun score du jour ; jaune = leader CloudKit du jour.

### Modifié

- Plus de sous-titre sous BLOMIX en partie (l’accueil le garde).
- Espacements HUD : jauge 30 % plus près de BLOMIX ; RECORD / N°1 inchangés ; air chiffres RECORD ↔ gros score ÷ 2 (LIGNE / TEMPS suivent le score).

---

## [7.7] — 2026-10

Build **143**. En vente.

### Modifié

- **HUD** : tutoriel comme le Duel — plus de RECORD / À BATTRE au-dessus du gros score.
- **Arcade / Zen** : deux ghosts dans le **même** bandeau (grille, gros score, LIGNE, TEMPS, badge, bombes inchangés) — **RECORD** perso à gauche, **N°1** du board GC à droite. Vert + suivi de la run si on dépasse la cible.
- **Défi du jour** : **À BATTRE** reste centré ; le chiffre suit la run si on est en tête.
- **Accueil — pastille Défi** : le rang carrière CloudKit s’affiche tout de suite (dernier connu), puis se met à jour après le recalcul 60 jours.

---

## [7.6] — 2026-09

Build **142**. En vente.

### Modifié

- **Saves** : trois slots indépendants — Arcade (`blomix_solo_save_v2`), Zen (`blomix_zen_save_v1`), Défi du jour. Hero = Arcade ou Continuer Arcade ; chip Zen = Zen ou Continuer Zen. Plus de « Nouvelle partie » ni dialog d’accueil : un bouton n’écrase jamais un autre mode. Une Zen 7.5 encore dans `v2` est migrée.
- **Brix** : à 0, 3 petites étoiles tournantes dans la case (blanc / noir selon le thème). Carrés HUD inchangés. Même rendu sur bombe (cases Brix du blast).
- **Arcade / Défi** : overlay de stage en glyphe (`L1`…`L★` + `16s · ×2`), slam + burst. Stage 1 conservé. Zen / tuto inchangés.

---

## [7.5] — 2026-09

Build **141**. En vente.

### Magasin (ASO)

- **Nom de fiche** (icône iPhone inchangé : BLOMIX) : FR `BLOMIX - Puzzle de blocs` · EN `BLOMIX - Block Puzzle` · DE `BLOMIX - Blockpuzzle` · ES `BLOMIX - Puzzle de bloques` · IT `BLOMIX - Puzzle di blocchi`. Source : `store/name/`.
- **Sous-titre** : chaînes de 5 + gratuit sans pub (5 langues, ≤ 30 car.). Source : `store/subtitle/`. Mots-clés inchangés. Captures : overlay FR+EN, upload manuel ASC (6.5" + 6.9").

### Modifié

- **Score** : le `+N` se brise en paillettes vers le gros score ; les chaînes et Brix à 0 aussi. COLORX et bombe envoient la même pluie. Compactage / pose n’attendent pas le HUD.
- **Magix** : gerbe palette à l’arrivée ; le disque **mue** (CHROMAX / CROSSX / SLASHX / BOMBX / BRIXED) ou **s’efface** (COLORX / TWISTX / SCRUMBLX).
- **Saves** : Arcade/Zen et Défi du jour en parallèle. Duel depuis l’accueil = lobby, sans effacer Continuer. Un défi reçu en partie sauve toujours le slot en cours.
- **Conseils du jour** : 4 phrases (Défi, Duel 50 pts, CHROMAX, SLASHX) en FR+EN+DE+ES+IT.

---

## [7.4] — 2026-09

Build **140**. En vente.

### Ajouté
- **Apple Watch** : compagnon Zen light (`Watch/`). Grille 8×8, compactage glissé, pose et ligne animées, bombes 3×3, **9 Magix**. Icône Watch (B). Score haut-gauche ; barre Home · file · bombe. Maison sauve / Continuer. Pont Watch → iPhone Zen (`transferUserInfo`). `GameScene.swift` inchangé.

---

## [7.3] — 2026-09

Build **138**. En vente.

### Corrigé
- **Accueil — pastille Défi** : le rang est celui de l’onglet (CloudKit carrière), plus le board Game Center (1er parmi ceux qui ont soumis).
- **CloudKit ⌘R** : environnement **Production** (même Public DB que le magasin). Une partie défi depuis Xcode écrit en prod.
- **Défi — Continuer** : plus de flash « 32s » (timer Stage 1) avant la grille ; le compteur reprend le reste du coup.
- **Défi — Duel** : un défi accepté en cours de run sauve le slot **défi** (Arcade/Zen intact) ; au retour, reprise de la même partie seedée.

### Modifié
- **Défi — HUD** : au-dessus du gros score, **À battre** + meilleur score du jour (CloudKit), plus le record Arcade. Mis à jour à la reprise et au retour au premier plan.
- **Chaîne** : paillettes de dissolution (et dots t0) volent vers le gros score ; le chiffre roule jusqu’à la dernière arrivée. Compactage / pose suivante inchangés. Vol des paillettes à **vitesse** (~820 pt/s, 0,25 s centre→score).
- **Compactage** : stretch de vol pendant la remontée **0,20 s** ; bounce + paillettes d’impact à l’arrivée, hors file de jeu. Vague **haut → bas** dans la colonne (le blox près du trou part le premier) ; fenêtre 0,20 s inchangée.
- **Accueil** : mention « Nouvelle partie » sous Duel et sous Zen (save en cours).

---

## [7.2] — 2026-09

Build **136**. En vente.

### Modifié
- **Accueil** : Arcade au-dessus du Défi du jour (même chips).
- **Hub défi** : CTA « Revenez demain » nettement grisé (non cliquable). Podium 1/2/3 en Changa One (1er plus grand) ; **+5 / +3 / +1** en gouttière (même trou que les titres).
- **Duel** : le chip Accueil ouvre directement **Joueurs disponibles** (titre gouttière). Local + toggle « OK pour être défié » en bas. Plus d’écran Multijoueur à 3 boutons, ni En ligne / Adversaire récent depuis l’accueil. `protocolVersion` inchangé. Toggle off : le slot du nom reste vide (Local ne bouge pas).

### Corrigé
- **Défi — classement carrière** : l’onglet in-app **recalcule** les podiums CloudKit (jours clos) — lecture seule, pas de cumul si un autre joueur ouvre l’app. 1 attribution / joueur / jour. GC = submit local seulement.

---

## [7.1] — 2026-09

Build **134**. En vente.

### Ajouté
- **Défi du jour** : même Arcade pour tout le monde (file + Magix + lignes seedées UTC). Chip sous BLOMIX → hub (liste du jour + Défi ! / Continuer / Revenez demain). 1 run / jour. GO court (score + rang live). Le score compte aussi en Arcade (highscore + moyenne). Hub : **+5 / +3 / +1** (Changa One) à droite des 3 premiers. Points podium crédités au lendemain UTC, cumul Game Center `dailywins_arc`. 5ᵉ disque accueil = carrière. Slot save séparé.
- **Accueil — Duel** : pastille bonhomme verte (respiration lente) si la liste **Joueurs disponibles** n’est pas vide (même query CloudKit, y compris `inMatch`). Poll 8 s sur l’accueil seulement.
- **Popup in-app 7.1** : Défi du jour + pastille Duel (`7.1_daily_duel`).

---

## [7.0] — 2026-09

Build **132**. En vente. Binaire 131 retiré (jetsam chrome GPU).

### Modifié
- **Arcade** : le bonus grille vide (+500) passe par le multiplicateur de stage (comme SAINTX).
- **Duel** : toggle « OK pour être défié » en gouttière (dégradé skin allumé, `progressTrack` éteint).
- **Duel** : plus de liseré bleu autour de « Joueurs disponibles ».
- **Score / Multijoueur** : titres en trou gouttière, comme Réglages / Guide / Crédits.
- **Palette Alea** : couleurs plus vives (sat haute, jaune/orange plus clairs) ; chiffre Brix contrasté (luminance WCAG ≥ 4,5).
- **Ghost visée Arcade** : masqué à l’ouverture ☰ / overlay quitter / accueil ; réaffiché si le timer est encore ≤ 2 s.
- **Accueil — poinçon BLOMIX** : B et L à cadence régulière, puis accélération légère ; paillettes à chaque lettre (comme l’atterrissage blox).
- **Chrome GPU** : un shader puits / Magix (phase en `SKAttribute`) ; masques sprite ; échos gouttière bornés au puits (plus de cible plein écran dans le `SKCropNode`). Corrige le jetsam `highwater` ~2 Go à l’apparition des boutons / au retour ☰ (iPhone 13).

---

## [6.10] — 2026-09

Build **130** — même code que 129, retampé `6.10` (Apple n’attache pas un IPA `CFBundleShortVersionString` 6.9 à une fiche magasin 6.10).

Livraison commerciale du lot 6.9 : la fiche ASC **6.9** est sortie avec le binaire **128** (6.8) après un `fastlane release` lancé pendant la review.

### Modifié
- **Accueil — gouttières** : copie carrée du blox dans le puits, α **0,90** (plus de tache ronde).
- **Accueil — layout** : +24 pt de marge au-dessus des icônes ; nom + rangs descendent d’autant.
- **Réglages / Guide / Crédits** : titres en trou gouttière (dégradé skin + ombre interne), comme BLOMIX.

---

## [6.9] — 2026-09 (fiche ASC, binaire 128)

Build **129** uploadé TestFlight (code 6.9). Non vendu : `deliver` a renommé la fiche 6.8 en review → 6.9 **sans** re-sélectionner le binaire. 6.9 `READY_FOR_SALE` = build **128**.

### Modifié (dans 129 / 130, pas dans le 6.9 magasin)
- **Accueil — gouttières** : copie carrée du blox dans le puits, α **0,90** (plus de tache ronde).
- **Accueil — layout** : +24 pt de marge au-dessus des icônes ; nom + rangs descendent d’autant.
- **Réglages / Guide / Crédits** : titres en trou gouttière (dégradé skin + ombre interne), comme BLOMIX.

---

## [6.8] — 2026-09

Build **128**. Soumission commerciale (6.7 était en vente).

### Modifié
- **Accueil — rangs** : plus de pastilles-boutons ; chiffre (sans `#`, ×2) et libellé 3 lettres en trou gouttière, toujours cliquables.
- **Accueil — intro BLOMIX** : plus de machine à sous. Cold launch : six poinçons L→R (son `place`), puis seulement après le reste de l’accueil. Retours ☰ / GO inchangés (trou + chrome court).
- **Réglages — Sons / Musique** : tirettes en gouttière 6 pt (puits dégradé skin à gauche du curseur, `progressTrack` à droite, ombre interne).
- **Réglages — palettes** : les carrés de la peau sélectionnée sont en gouttière (même couleur, ombre interne).
- **Accueil — blox ambiants** : fantômes sur la plaque ; ils se voient vraiment en traversant les gouttières (boutons, BLOMIX, rangs). Autres écrans inchangés.
- **Accueil — Continuer / Crédits / icônes** : plus de dialog « tu vas perdre la save » (échos ambiants hors masque restaient cliquables et gonflaient Duel/Zen).
- **SAINTX** : devient un Brix(0) dès l’atterrissage ; le chiffre défile jusqu’à N au moment où le reste de la grille explose.
- **Accueil — rangs** : écart chiffre / Arc. Moy. Zen Duel réduit de moitié (libellés remontés, chiffres fixes).
- **Menu ☰ en jeu** : les boutons passent au-dessus du liseré de la grille (z menu 80 > outline ~51).
- **Accueil — layout** : icônes en haut, puis nom + rangs, BLOMIX + tagline au centre ; Duel/Zen/hero/conseils inchangés.
- **Blox ambiants** : même transparence fantôme (α 0,20) sur tous les écrans hors grille.

---

## [6.7] — 2026-09

Build **127**. Soumission commerciale (6.5 était en vente).

### Modifié
- **Chrome tactile** : boutons, icônes, menu ☰, pastilles de rang et overlays — puits en dégradé du skin joueur + capsule chrome. L’appui n’enfonce que la face intérieure. Police des boutons : **Changa One**. Icônes et pastilles **rondes** (sans halo ni respiration). Titres de rubriques (réglages, guide, crédits) en Changa. Wordmark **BLOMIX** (accueil + grille) en trou skin. Magix **ronds** (disque inscrit + liseré noir type bombe) ; blox/Brix inchangés.
- **Crédits** : Floridezic ajouté aux beta-testeurs.

---

## [6.6] — 2026-08 (TestFlight)

Build **126**. 6.5 est en vente. **Pas de soumission commerciale.**

### Corrigé
- **COLORX** : jonctions H/V/D retirées avant les overlays blancs (plus de barres visibles pendant la roulette)
- **Duel** : si aucune ligne n’est affichée au tap, pas de strip ni d’injection pendant le vol ; preview tremblotante pour le blox suivant
- **Arcade** : overlay de Stage avant de relâcher la saisie (plus d’affichage au lancement du blox suivant)
- **H2H** : lecture cloud complète + pending vides = vérité d’affichage (le plancher local n’empêche plus de redescendre) ; snapshot handshake **sans MAX** sur l’historique ; juge **1 vague** à l’ouverture Elo (idle, ≤ 4 duos, 0 CloudKit en match / scroll)
- **H2H (122)** : le juge queryait 3 `pairKey` par ordre alphabet (`T:_` vides) → `cloud=0-0` alors que l’historique est sous `A:_`×`A:_` ; désormais `A:_` d’abord, filet `winnerID` si vide (`loserID` n’est pas queryable)
- **H2H (123)** : un CLOUD-JUDGE ne laisse plus la grâce 24 h / le plancher gonfler l’Elo (`max(75-69, cloud)`) ; filet `winnerID` si la pairKey ne matche pas ce duo
- **H2H (124)** : le cumul affiché = dernier snapshot CloudKit (+ Δ de la série en cours seulement). Plus de max entre clés / plancher / grâce ; le lock de série n’écrit plus le total gonflé dans le cache. Juge : toujours inclure les IDs match du dernier adversaire (`A:_`)
- **H2H (125)** : récap fin de série — « Total historique » = snapshot cloud (comme l’Elo), plus snapshot + série (la série est déjà au-dessus)
- **H2H (126)** : après un bon cumul cloud (32–42), l’Elo de l’adversaire ne peut plus retomber sur un cache `A:_` gonflé (70–75). Stamp = dernier juge CloudKit ; plus de préférence `A:_` ; l’affichage ignore une `live.baseline` périmée ; fin de série clear live sync
- **Game Over record** : le rang affiché (« tu es 2ᵉ ») se calcule avec le **nouveau** score face aux autres joueurs, plus le rang GC d’avant le submit (ex. 2ᵉ → 1ᵉʳ en Zen)

---

## [6.5] — 2026-08

Build **120**. En vente. Cahier joueur : `store/whats-new/` (textes 6.5).

### Ajouté
- **SLASHX** (X) : diagonales repeintes d’une couleur, même juice que CROSSX ; spawn 1/432 (½ de l’ancien budget CROSSX)

### Modifié
- Guide : textes Magix et cartes Blox / Brix / Ligne / Bombes / Score / Duel (5 langues)
- CROSSX spawn 1/216 → **1/432** (cumul Magix toujours ≈ 2,9 %)
- TWISTX glyphe **X → §** (Changa One n’a pas de double flèche)
- Game Over : XX % / justesse / « Hors Magix et bombes » remontés (~10 pt) ; justesse plus grande, même couleur que le %
- Icône App Store : plus de marge blanche (`AppIcon.appiconset/icon_blomix.png`)
- Accueil : popup « Changement dans cette version » (TWISTX §, SLASHX) après le splash ; Ok = session, Ne plus montrer = définitif

### Outils
- Pipeline Fastlane local (`validate` / `metadata` / `beta` / `release` / `submit`) ; entitlements Release = APS production

---

## [6.4] — 2026-08

Build **119**. Cahier : [SPEC_6.4.md](SPEC_6.4.md).

### Ajouté
- **Guide** règles + Magix (modal chrome) ; icône livre et ☰ Tutoriel ; Rejouer le tuto
- Accueil : hero **Continuer** + mode / **Découvrir** / Arcade ; lien **Nouvelle partie**
- HUD Duel caption **attaque** ; légende RECORD au-dessus du best ; justesse « hors Magix et bombes »
- Ghost auto-drop figé à ≤ 2 s ; flash Brix −1 ; visée bombe HUD ≥ 44 pt
- Poll roster Récents / Elo (peer déjà connected) ; bannière défi plus visible

### Modifié
- Plus de saut auto dans une save au lancement
- Reprise Arcade : timer = secondes restantes
- Gel bombe Duel **affiché** (caption visée)

### Modifié (119)
- Accueil : Zen / Duel avec une save Arcade ou Zen → dialog « Tu vas perdre la partie sauvegardée »

### Ajouté (119)
- Demande d’avis App Store : prompt système au GO (≥ 3 parties Arcade/Zen, 1× par version) ; bouton chrome **Laisser un avis** dans Crédits

### Outils
- Pipeline Fastlane (`validate` / `metadata` / `beta` / `release` / `submit`) : Nouveautés + texte promo 5 langues, archive TestFlight / ASC
- Entitlements Release : `aps-environment` **production** (`BlomixRelease.entitlements`) ; Debug reste `development`

### Version
- Marketing **6.4**, build **119**

---

## [6.3] — 2026-08

Build **117**.

### Corrigé (117)
- **CloudKit Public** : robinet unique (503 / Retry-After) partagé H2H + lobby ; plus de juge H2H au `didBecomeActive` ; juge = ≤3 `pairKey`, 1 flush ; poll défis saute si throttle — l’appariement n’était pas réécrit, il était affamé

### Corrigé (116)
- **H2H** : affichage = historique + Δ de série (plus de `max` qui avalait 2–1 derrière 50–49) ; seed fusionne IDs match/Elo/nom ; juge cloud ne remplace plus un gros plancher par un 33–32

### Corrigé
- **H2H** : une formule d’affichage (récap = Elo) ; lock ne rajoute plus la série ; nouveau Duel lobby reset les Δ ; gagnant **et** perdant écrivent un `PvPH2HEvent` (`matchId` + `reporterId`) ; juge cloud = 1 point / `matchId`, lecture complète sans le `+2` ; 0 CloudKit en manche

### Documenté
- **Passe d’alignement doc ↔ binaire** (aucun changement de jeu) : BRIXED = wipe des autres Brix ; bombe Arcade croix nuke par stage ; +500 grille vide ; SAINTX +200 × stage ; COMBO dès la 1re cascade ; bombe ≠ coup LIGNE ; timer Duel gelé en visée bombe ; reprise Arcade = timer plein du stage ; probabilités de file (Magix d’abord) ; justesse ignore Magix/bombes. PVP_MATCHING : `chfrom_*`, Partie rapide branchée sans skill Elo, overlay série ≥ 1.

### Version
- Marketing **6.3**, build **117**

---

## [6.2] — 2026-08

Build **114** (TestFlight).

### Corrigé (113)
- **COLORX** : overlays blancs de la roulette calés sur la taille des blox (`cell.size`, plus le débord de 40 pt vs 36 pt)
- **Tutoriel** : l’overlay Magix de fin montre **tous** les Magix, plus seulement les 4 premiers

### Corrigé (112)
- **Duel pile** : largeur ≈ un digit du gros score (plus la barre qui s’étirait jusqu’à TEMPS)

### Corrigé (111)
- **Duel pile** : plus de bande de couleur qui fuyait au-dessus des cases (`yScale` sur sprite) ; une **barre continue** 0…50, clipée, hauteur = mètre (lisible même petite)

### Modifié (110)
- **Duel** : le gros score HUD et le score adverse montrent `score % 50` (0…49) ; à l’envoi le chiffre monte à 50 puis pose le reste. Total interne et envoi inchangés ; plus d’explosions 100/1000 en Duel
- **Duel pile** : à droite du gros score, largeur ×2, fill continu (15 pts = 1 + ½) calé sur le roll des `+N` ; couleur = chiffre (`primaryText` + flash chaîne) ; case en cours un peu plus large, stagger si plusieurs cases

### Ajouté (109)
- **Puces LIGNE** : 4 points 2×2 à droite de LIGNE / X/10 (hauteur calée sur les deux lignes) ; allumage rouge = lignes en file ; une puce s’éteint à chaque départ
- **Duel pile d’attaque** : 5 segments à gauche de TEMPS / Xs (même écart que les puces) ; 10 pts / case, vert = `score % 50` ; flash 5/5 à l’envoi puis reste (ex. 80 → 3). HUD seul, calcul d’envoi inchangé

### Modifié (109)
- **Duel** : bande tremblotante = première ligne arrivée (chrono) ; les suivantes s’empilent (puces), plus de remplacement par la dernière attaque
- **Arcade LX** : reste visible pendant l’overlay ; grow ×2 / swap du chiffre au pic / retour 1,0 calés sur pop-in 0,45 + pause 1,0 + fade 0,35 (plus de hide ni petit pulse)

### Corrigé
- **Classement Duel** : `X - Y` pour **tous** les adversaires déjà joués (pont nom / récents), pas seulement le dernier match — toujours 0 CloudKit au scroll

### Version
- Marketing **6.2**, builds 109–114

---

## [6.1] — 2026-08

### Corrigé (108)
- **Duel / accueil** : plus de reprise Arcade fantôme (grille de prép sauvée) ; Duel depuis le menu → retour accueil
- **Classement Duel** : `X - Y` rétabli (précalcul 1 fois + alias en mémoire, 0 CloudKit au scroll)
- **H2H** : même lecture récap / Duel ; juge cloud hors tableau

### Modifié (106)
- Lexique joueur : **Arcade** (badge / onglet **Arc.**) à la place de Solo ; **Duel** à la place de P vs P
- Accueil : plus de ligne Elo ; **4ᵉ disque** Duel (rang Elo) à droite de Zen
- Overlay de connexion et onglet classement : **Duel**

Build **105** (TestFlight).

### Ajouté
- **Rejouer** sur le game over Solo / Zen (même mode, sans passer par l’accueil)
- **Écran record personnel** (titre + score + rang GC si dispo, OK → game over)
- Thème Sombre / Clair dans **Réglages**
- Interrupteur chrome custom « OK pour être défié » (lobby)

### Modifié
- Accueil compressé : nom + Elo sur une ligne, rangée d’icônes SF, Solo pleine largeur
- Slot-machine du titre uniquement à froid (splash)
- Menu ☰ : Accueil · Scores · Réglages ; pause du timer Solo (reprise du reste)
- Lobby : hero **Joueurs disponibles**, En ligne + Local sur l’écran, plus de bouton Adversaires récents
- Tutoriel uniquement depuis l’accueil
- Typo figée : Changa (display + grille) / Nunito (chrome : Regular / Medium / SemiBold)
- LIGNE Zen alignée sur Solo (haut gauche)
- Pulse du badge de stage au passage de palier
- Launch storyboard noir ; ambiants plus calmes sur les écrans texte

### Retiré
- Picker de polices (Alfa Slab, Dyna Puff hors jeu)
- Hint UI / ghost hint (l’analyse et le pire coup restent)
- Overlay tutoriel paginé du chemin joueur

### Corrigé
- **PvP invitations croisées** (bannière Récents + défi Elo) : un seul lancement de match, `targetPlayerID` sur l’Elo, pas de double dismiss
- **PvP défi (103)** : le 2ᵉ `beginPvP` (poll roster / delegate) ne `disconnect` plus le même `GKMatch` — plus de « Connexion perdue » ~10 s après l’overlay de préparation
- **H2H** : lecture CloudKit d’un seul duo après retour à l’accueil ; **105** : le cloud l’emporte si plus de pending et lecture plausible (plus de 34–33 vs 34–34 bloqué par le plancher)
- **H2H (106)** : une vérité d’affichage (récap = Duel = max live/cache/plancher) ; un cloud 28–30 n’écrase plus un 34–34 ; lancement Duel pose l’overlay P vs P avant de fermer les modales (plus de flash accueil)
- **H2H Elo** : plus de CloudKit / alias par cellule (serpent + scroll figés) ; précalcul O(1) ; juge 1 duo au foreground, pas à l’ouverture Duel ; dernier adversaire persisté (le perdant rattrape 34–35 après relance)
- **Défi CloudKit** : Refuser ne réaffiche plus la bannière 8 s plus tard ; badge « En match » lit `inMatch` en Int64
- **Accueil** : Elo et rangs des disques (#n) de nouveau après connexion Game Center (lookup du nom dans la ligne compressée)

### Version
- Marketing **6.1**, builds 102–108

---

## [6.0] — 2026-08

Build **101** (TestFlight).

### Ajouté
- **Serpentard d’attente** (`BlomixPvPSearchBlocksView`) : grille **10×10**, blox 11 / gap 1, serpent long. 16, tick/fade 0,10 s — lobby, listes, classements, overlay « P vs P », écrans résultat
- **BOMBX** : SFX procédural `playBombxStain` calé sur les vagues R0…R3

### Modifié
- **Overlay « P vs P »** : serpent UIKit bridge ; stack titre → serpent → phrases ; fade après dismiss lobby
- **Écran résultat PvP** : serpent pendant attente ; Elo **cache local** (~0,35 s) puis boutons libres ; GC en fire-and-forget ; Revanche grisée, Accueil libre ; boutons ancrés bas d’écran
- **Récap série** : dès **1** partie ; empilé sur le résultat ; present d’abord, flush CloudKit H2H après
- **Reprise solo après PvP** : snapshot mémoire figé à l’entrée (grille, score, file, bombes, stage, Zen…)

### Corrigé
- **H2H freeze 20–25 s** en fin de match / Accueil→récap : expansion d’alias plafonnée (≤ 8), writes UserDefaults différées (plus de `keys=82` monstre sur MainActor)
- **Récap qui rebondit** vers le résultat à la déco peer : pas de dismiss résultat si récap déjà empilé
- **Grille solo vide** après PvP : une seule capture, non écrasée par la prep

### Version
- Marketing **6.0**, build **101**

---

## [5.9] — 2026-08

Build **95** (TestFlight).

### Corrigé
- **Freeze 1er blox** : snapshot H2H différé (~0,4 s après boards ready), plus au markHandshakeComplete
- **Cumul qui se re-casse** : LOCK fin de série absorbe les Δ (baseline = total figé) ; seed nouvelle série = max(cache, committed) ; pas de double comptage baseline+série
- **Flash solo/grille** : Accueil depuis résultat → enchaîne l’écran fin de série **sans** dismiss préalable (garde l’overlay résultat)

### (94)
- Snapshot max-merge + forfait déco compté
- Version marketing **5.9** (build **95**)

---

## [5.8] — 2026-08

Build **79** (TestFlight).

### Ajouté
- **PvP H2H (total victoires)** : juge CloudKit Public `PvPH2HEvent` (1 point = 1 manche gagnée) ; cache + pending locaux ; affichage **Total historique** en fin de série de revanches
  - Module isolé `BlomixPvPH2HManager` — échec cloud = ligne total absente/stale **uniquement** (match / Elo / reconnexion intacts)
  - Writer = vainqueur (record `h2h_{uuid}`) ; lecture query `pairKey` ; flush au foreground

### Modifié
- **Écran résultat PvP** : score de la **série** en cours (entre Elo et boutons Revanche / Accueil)
- **Fin de série** : total H2H sous le bouton OK, libellé **Total historique**
- **`ITSAppUsesNonExemptEncryption` = false** dans `Info.plist` — plus de questionnaire Export Compliance à chaque upload ASC / TestFlight
- Version marketing **5.8** (build **79**)

---

## [5.7] — 2026-08

Build **76** (TestFlight).

### Ajouté
- **PvP — série de revanches** : compteur de victoires session (local only) ; HUD `ABC  X  ·  Y  DEF` après lancement d’une revanche ; overlay fin de série si ≥ 2 parties (Accueil / timeout / déco) — online + Multipeer ; Elo inchangé par partie
- **Crédits en cartes** : `BlomixCreditsViewController` (header BLOMIX + tagline + version, sections Studio/Code/Polices/Sons/Musique/Palette/Beta, accent skin, Jour/Nuit)

### Modifié
- **Game Center Solo/Zen** : sync `max(local, pending)` ; pending effacé seulement après submit OK ; réconciliation **local > GC** (auth + foreground) — récupère un hiscore Zen offline non poussé
- **Overlay défi Elo** : fond thème chrome (plus de noir fixe en mode Jour)
- **Timer Solo** : affiche tout de suite 32 s au lancement (plus de flash 4 s/8 s d’un stage précédent)
- **SCRUMBLX** : fin d’animation robuste (attente = max sur toutes les lignes + snapshot + token)
- **Blox ambiants** : UIKit aligné SK ; densité ×2 ; taille aléatoire 9…18 pt
- Version marketing **5.7** (build **76**)

---

## [5.6] — 2026-08

Build **74**.

### Ajouté
- **Accueil — lien Crédits** : « Réglages · Tutoriel · **Crédits** » ; modal `BlomixPlainTextModalViewController` (thème Sombre/Clair, police joueur, bouton Fermer) alimentée par `credits.txt` (FR/EN)

### Modifié
- **PvP Local (Multipeer) — reconnexion mid-match** :
  - Découverte maintenue pendant le match ; relance effective advertiser/browser après drop
  - Rebuild de `MCSession` + re-invite déterministe (anti-zombie / `notConnected` sans récupération)
  - Silence peer local → `forceTransportReset` ; callback `onTransportRestored` annule grace + keepAlive + rejoue critiques
  - Grace locale ~45 s, debounce overlay ~12 s ; logs `local_session_rebuild` / `local_peer_reconnected` / …
- Indicateur scroll modal texte (crédits) adapté au thème chrome (Sombre/Clair)
- Version marketing **5.6** (build **74**)

---

## [5.5] — 2026-08

Build **71**.

### Ajouté
- **PvP Local** (Partie rapide → **Local** / **En ligne**) :
  - MultipeerConnectivity (Bluetooth + Wi‑Fi local, **sans Internet**)
  - Prérequis : cache identité Game Center (auth au moins une fois sur l’appareil)
  - Handshake identité + profil Elo ; même `BlomixPvPMatchCoordinator` (canal dual GK / local)
  - Elo toujours calculé ; pending submit si GC offline (comme Solo/Zen)
  - UI choix + alertes en **dialogue in-app BLOMIX** (`BlomixInAppDialogView`, thèmes Sombre/Clair) — plus d’action sheet système
  - l10n FR/EN/DE/ES/IT ; `NSLocalNetworkUsageDescription` + Bonjour `_blomix-pvp`
  - Module `BlomixPvPLocalSession.swift`

### Modifié
- **Game Center offline** : files d’attente séparées Solo (`BlomixPendingGCScore`) / Zen (`BlomixPendingZenGCScore`) ; flush au succès d’auth vers le bon leaderboard ; resync **moyenne** locale (`BlomixAverageScore_v1`) à chaque auth — même robustesse Solo / Zen / moyenne
- **Elo offline** : pending profil + identité GC en cache pour le Local
- Version marketing **5.5** (build **71**)

---

## [5.4] — 2026-07

Build **70**.

### Ajouté
- **BOMBX** (Magix `B`) : tâche 3 rangs sur cases déjà occupées ; chaînes ; dots couleur → HUD bombes (1 salve, +1 garanti à l’arrivée, aussi si 0 clear) ; en plus des dots score ; rareté ≈ SAINTX. Solo/Zen (pas de Magix en PvP).

### Modifié
- **HUD bombe** : à stock 0 (et bombe non armée), arrêt du halo et des particules orbitales
- **Tutoriel** : pas de Brix dans les lignes entrantes (remplacement couleur pure)
- **Icône d’app** : nouveau logo (`AppIcon` / `icon_blomix.png`)
- Version marketing **5.4** (build **70**)

---

## [5.3] — 2026-07

Build **69**.

### Ajouté
- **Partage BLOMIX** (accueil + game over Solo/Zen) :
  - Chip **Partager** sur l’accueil (icône avion en papier custom + libellé) sous le toggle Sombre/Clair
  - Bouton **Partager** au game over (3ᵉ sous Classement) avec **carte image 1:1** (grille finale, skin + thème chrome, score, bandeau « Nouveau record » si PB)
  - Share sheet système (`UIActivityViewController`) : texte challenge + URL App Store `id6762053543` ; image au GO uniquement
  - Messages localisés FR/EN/DE/ES/IT (`share.*`) ; score accueil = best Solo sinon Zen sinon invitation sans score
  - Module `BlomixShareComposer` + `BlomixAppearance.shareButtonTexture`

### Modifié
- **Quitter la partie (Zen)** : message adapté — « Ton score ne sera pas sauvegardé » (plus de mention de la moyenne Solo) ; titre et boutons inchangés
- Version marketing **5.3** (build **69**)

---

## [5.2] — 2026-07

Build **67** (fonctionnelle).

### Ajouté
- **`AGENTS.md`** à la racine — brief opérationnel pour agents / contributeurs (architecture, conventions, boucle de clôture l10n / doc / git)
- **PvP robustesse (vagues 1–3)** :
  - `protocolVersion` au handshake + message d’update si incompatible
  - File d’envoi + ack pour messages critiques (`iLost`, attaques, revanche…)
  - Heartbeat + grace déco mid-game (4 s) avec overlay « Reconnexion… »
  - Ack de fin de partie (`ackVictory`)
  - `attackId` anti-doublon sur les lignes d’attaque
  - Lobby : bouton **Partie rapide** (auto-match)
  - Détection défi croisé CloudKit ; logs structurés `[PvP]`
  - Copy mode A : invitation in-app, adversaire doit avoir l’app ouverte
- **Classement Elo multipage** : charge jusqu’à N pages GC, filtre les entrées « jamais joué » (800/0), plus d’init GC 800/0 qui polluait le top
- **Dialogs in-app BLOMIX** : erreurs / timeouts PvP et défis unifiés (`BlomixInAppDialogView`) à la place des `UIAlertController` système

### Modifié
- **Transitions** (stage / Zen / PvP / **tutoriel**) : fill orange skin + contour thématisé **sans halo** (lisibilité par le contour seul)
- **Tutoriel** : même pipeline sticker + pop-in central (plus de slide latéral ni voile) ; lancement **sur la grille** (accueil masqué avant l’overlay)
- **PvP** : plus de fallback RNG local (anti-désync) ; reset défensif `isInActiveMatch` au `didBecomeActive`
- **PvP lancement** : overlay « P vs P » sur **grille vide** (plus sur l’accueil) ; si peer déjà connecté, check immédiat + poll roster (évite handshake qui tourne dans le vide)
- **Sauvegarde solo** : légalisation gravité/chaînes **toujours** avant persist **et** à la reprise (plus de blocs « flottants » après restore mid-vague)
- Game over : libellé **justesse** (FR) / placement / … (plus « optimalité ») — l10n FR/EN/DE/ES/IT
- **Hygiène Swift 6 / Xcode 26** : `findMatch` async, observers MainActor, completions Sendable, `contentEdgeInsets` → `blomixContentInsets`, police via `CTFontManagerRegisterFontsForURL`, assets `.png`/`.jpg`, settings projet (`LastUpgradeCheck` 2620, `DEAD_CODE_STRIPPING`)
- Version marketing **5.2** (build **67**)

---

## [5.1] — 2026-07

Build **63**.

### Ajouté
- **Thème chrome Sombre / Clair** (`BlomixAppearance`) — orthogonal aux skins de couleurs des blox (`color_skins.json`)
- Toggle soleil / lune sur l’écran d’accueil uniquement (manuel in-app ; ne suit pas le mode système) ; défaut = **Sombre** (look historique)
- Tokens UI pour fonds, textes, chips inversés, cases vides, voiles, panneaux, halos Magix/bombes/disques, colonnes ghost, popups de score
- Tokens **ombre chips** (`chipShadowColor`) et **transitions** (`transitionOutlineColor` / `transitionHaloColor`)

### Modifié
- Chrome gameplay, modales UIKit (réglages, PvP, classement, tutoriel) et boutons SK/UIKit branchés sur les tokens
- **Game over** et **pire coup** : voile beige `#F5EEDF` @ 0,94 + textes foncés en Clair ; Sombre inchangé (voile noir, textes clairs) ; accents d’optimalité inchangés
- Splash studio : fond toujours noir (logo néon) ; thème appliqué après le splash
- Pastilles radio réglages (police / set de couleurs) : gris moyen (`tertiaryText`) pour la lisibilité en Clair
- **Ombre des chips** en Sombre : gris clair (lisible sur noir) ; Clair inchangé (ombre noire)
- **Transitions stage / Zen / PvP** : fill orange skin inchangé ; contour et halo thématisés (Sombre : blanc + halo gris clair ; Clair : contour foncé + halo noir)
- Version marketing **5.1** (build 63)

---

## [5.0] — 2026-07

Build **61**.

### Modifié
- **Écran d'accueil** : refonte layout — carte joueur (nom, Elo cliquable, 3 disques SOLO/MOY./ZEN), liens « Réglages · Tutoriel », zone de jeu hero **Solo** + **PvP / Zen** côte à côte ; boutons Scores et Crédits retirés (accès classement via disques et ligne Elo)
- **Bouton Solo hero** : accent dynamique skin (1re couleur blox, bordure 2 pt) + fond `#232323` teinté à 22 % (`applyHeroAccent`)
- **Disques de rang** : libellé `#rang` rendu au-dessus du crop shader (sibling dans `discsContainer`) ; fetch GC avec repli `loadEntries(for: [localPlayer])`
- **LeaderboardViewController** : onglet initial `.elo` pour la ligne Elo de l'accueil
- **Animations Brix** : profil de mouvement distinct des blox couleur — stretch en vol plus discret (`BrixFlightStretch`), bounce à l'atterrissage moins marqué (`BrixLandingBounce`), vitesse et traîne inchangées
- **Disparition Brix** : pop blanc + implosion (remplace le spin 360°) ; paillettes **carrées** colorées (11–15 + 15 micro-carrés, même timing que dissolution blox)
- **Transitions stage / Zen / PvP** : texte **orange skin** + contour blanc + halo sombre (label fantôme) — remplace le sticker rasterisé (meilleur alignement, moins de code)
- Version marketing **5.0** (build 61)

---

## [4.9] — 2026-07

Build **60** — en revue App Store Connect.

### Ajouté
- Documentation **[PVP_MATCHING.md](PVP_MATCHING.md)** : appariement, défis CloudKit, invites GameKit, déconnexion et revanche
- Chaînes i18n déconnexion neutre et échec de connexion PvP (`pvp.disconnect.neutral_message`, `pvp.connection_failed.*`)

### Modifié
- Transitions **stage solo**, **Zen** et **préparation PvP** : pop-in central avec rebond (0,45 s), sans voile noir ; textes entourés d’un **halo blanc** (15 pt / 18 pt sur les grands titres)
- Overlay **tutoriel** inchangé (slide latéral + fond semi-transparent)
- **Défis joueurs disponibles** : record CloudKit `chfrom_{challenger}` (permissions Public DB) à la place de `chal_{défié}` qui provoquait `WRITE operation not permitted`
- **Revanche PvP** : overlay de connexion, retry réseau (2 s), timeout 45 s, `helloSeed` après `expectedPlayerCount == 0`, annulation explicite (`rematchCancel`)
- **Déconnexion PvP** : fermeture de l’écran résultat avant l’overlay, messages adaptés (partie en cours / écran résultat / échec handshake)
- Version marketing **4.9** (build 60)

### Corrigé
- **SCRUMBLX** : les cases vidées (−1 Brix → 0, case d’atterrissage) restent en **gris fond de grille** et participent au décalage horizontal (plus de « trous noirs »)
- **Sauvegarde solo** : prise en compte des poses, lignes injectées et chaînes en cours de dissolution avant écriture du fichier
- **Lobby PvP — défis** : échec CloudKit remonté à l’UI (plus de faux « Invitation envoyée »), upsert robuste, lecture `Int64` pour `matchPlayerGroup`
- **Revanche** : UI « Lancement… » synchronisée avec le coordinateur (plus de blocage asymétrique entre joueurs)
- **Handshake PvP** : échec silencieux remplacé par overlay « Connexion perdue »

---

## [4.8] — 2026-07

### Ajouté
- Localisation in-app **Allemand**, **Espagnol**, **Italien** (`de` / `es` / `it` : `Localizable.strings`, tips, citations, `InfoPlist.strings`)
- ~28 clés `BlomixL10n` (HUD, game over, PvP Game Center, overlays stage/Zen, disques classement)

### Modifié
- Extraction des chaînes UI encore codées en dur (FR/EN) vers `BlomixL10n`
- Taglines FR/EN alignées ASO ; bouton tutoriel « Skip » redimensionné dynamiquement
- `CFBundleLocalizations` étendu à 5 langues ; version marketing **4.8** (build 56)
- Documentation localisation et contexte projet mises à jour

---

## [4.7] — 2026-07

### Ajouté
- Documentation complète dans `docs/` (règles, contexte technique, VFX, évaluation, glossaire, dev, localisation)
- Spécification Juice Spec / VFX Bible ([VFX_AND_ANIMATIONS.md](VFX_AND_ANIMATIONS.md))
- `.gitignore` pour fichiers locaux Xcode et macOS

### Modifié
- Équilibrage audio global et simplification de l'UI des réglages sonores
- Documentation alignée sur le code v4.7 (modes stagé/Zen, hints, scoring, PvP)

---

## [4.4] — 2026

### Modifié
- Améliorations PvP (matchmaking, synchronisation, UI lobby)
- Animations blox améliorées (placement, suppression, feedback visuel)

---

## [4.0] — 2026

### Ajouté
- Mode PvP Game Center (1 vs 1, RNG partagé, attaques par paliers)
- Système Elo PvP (`BlomixEloManager`)
- Défis CloudKit asynchrones

### Modifié
- Refonte audio (sons procéduraux Magix, mix par stage)

---

## [3.0] — 2025

### Ajouté
- Mode Zen (sans timer ni stages)
- Tutoriel interactif au premier lancement
- Moteur d'évaluation v2 (`BlomixMoveAnalyzer`) et système de hints
- Sauvegarde solo v7 (reprise de partie)
- Localisation FR/EN structurée (`BlomixL10n`)
- Skins de couleurs personnalisables (`color_skins.json`)

### Modifié
- Système de stages solo (6 paliers, multiplicateur progressif)
- HUD SpriteKit (score animé, timer, file P0/P1/P2)

---

## [1.2] — 2025

### Ajouté
- Version iOS native (migration depuis la version web)
- Grille 8×8, chaînes 8-connexes, Brix, blocs Magix
- Lignes entrantes et bombes
- Game Center (classements solo)

### Notes
- Tag `v1.2 pre-bevel` : état avant ajout des effets lumière/ombre sur les blox

---

## [Non publié]

### Documentation
- Index `docs/README.md`, guide contribution, politique de confidentialité HTML
