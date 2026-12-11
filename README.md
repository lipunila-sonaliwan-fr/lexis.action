```
   _._   
 o|- -|o This project is licensed under CC BY-NC-SA 4.0 international license.
  ( l )  http://sonaliwan.fr - SIRET 13033319800013
    =    Author: jean-marc "jihem" quere 2026          
```
> L'usage commercial n'est pas couvert par cette licence, contactez **metalab (at) sonaliwan.fr**.

[![action](action/action.png)](https://lipunila.sonaliwan.fr)
# Action!

Scénarios d'actions écrits en Lexis+ : des **tâches** (compresser, copier, déplacer,
renommer, effacer, créer un dossier, écrire dans un fichier, afficher un message, lancer une
commande, attendre…) et des **tests** (si le fichier existe, si le dossier existe, si
confirmation, si le fichier contient, si le dossier est vide…), enchaînés selon leur
résultat : chaque action a une entrée et deux sorties, **✔ si OK** et **✖ si KO**.

![](capture.png)

## Lancement

| Lancement | Effet |
|---|---|
| `Action!` (clic sur l'icône, sans paramètre) | Accueil : créer un scénario, ouvrir un scénario existant, exécuter un scénario, récents |
| `Action! scenario.act` | Exécute le scénario dans une petite fenêtre de suivi, puis se ferme (code de sortie 0 : terminé et dernière action OK ; 1 sinon) |
| `.act` déposé sur l'icône d'Action! | Idem (Windows, Linux : le fichier arrive en paramètre ; macOS : par le Finder, voir « Génération ») |
| `.act` déposé sur une fenêtre d'Action! | Ouvre le scénario dans l'écran de conception |

En développement : `wdlexisrt principal.prg [scenario.act]`.

## Écran de conception

- **Palette** (à gauche) : un clic ajoute l'action après l'action sélectionnée, reliée à sa
  sortie OK si elle est libre (après « Début » : première action du scénario).
- **Diagramme** : tirer un lien depuis la pastille **✔ si OK** ou **✖ si KO** d'une action
  vers l'action suivante (depuis « Début » : la première action) ; une nouvelle liaison
  remplace l'ancienne. **Suppr** efface le lien ou l'action sélectionnés. Molette : zoom ;
  `0` : tout voir.
- **Paramètres** (à droite) : saisis directement (bouton `…` : choisir un fichier) ; pour une
  action de bibliothèque, le bouton **Paramètres…** appelle sa procédure `parametres()`.
  Variables : `{date}` `{heure}` `{perso}` `{temp}` `{scenario}` (dossier du `.act`) `{nom}`.
- **▶ Exécuter** (F5) devient **■ Arrêter** pendant l'exécution ; chaque nœud montre son
  état : orbe orange en cours, verte OK, rouge KO ; le journal (en bas) trace chaque étape.
- Enregistrer (Ctrl+S), Ouvrir (Ctrl+O), Nouveau (Ctrl+N), Disposer, Tout voir.

## Fichier .act

JSON, UTF-8 :

```json
{"FORMAT": "Action!", "VERSION": 1, "NOM": "sauvegarde", "PREMIER": "N1",
 "DEPART": {"X": 40, "Y": 60},
 "ACTIONS": [
   {"ID": "N1", "TYPE": "dossierexiste", "PARAMS": {"CHEMIN": "{perso}/documents"},
    "OK": "N2", "KO": "", "X": 260, "Y": 60},
   {"ID": "N2", "TYPE": "compresser",
    "PARAMS": {"SOURCE": "{perso}/documents", "ARCHIVE": "{scenario}/sauvegarde-{date}.zip"},
    "OK": "", "KO": "N3", "X": 560, "Y": 60},
   {"ID": "N3", "TYPE": "lib:message", "PARAMS": {"TEXTE": "Échec", "TITRE": "Sauvegarde"},
    "OK": "", "KO": "", "X": 860, "Y": 200}]}
```

`OK` / `KO` : action suivante selon le résultat (`""` : fin du scénario). `TYPE` : action de
base, ou `lib:<nom>` pour une action de la bibliothèque `lib/<nom>.lxb`.

## Ajouter des actions : bibliothèques `lib/<nom>.lxb`

Une action supplémentaire est une **bibliothèque Lexis+** (type de génération
« Bibliothèque Lexis+ ») déposée dans le dossier `lib` d'Action! avec son icône
`<nom>.png` (32 × 32). Procédures obligatoires :

| Procédure | Rôle |
|---|---|
| `initialiser()` | Appelée une fois par session, à la première utilisation : ouverture de l'écran de conception, ou première exécution de l'action dans un scénario (ex. : demander les informations SMTP). Renvoie `0` (erreur : action indisponible), `1` (test) ou `2` (tâche). |
| `parametres(liste)` | Saisie des paramètres, préremplie avec la liste reçue (celle enregistrée dans le nœud) ; renvoie la liste des paramètres, ou `nul` si la saisie est annulée. |
| `execute(liste)` | Effectue la tâche ou le test ; renvoie `1` (succès : sortie OK) ou `0` (échec : sortie KO). |

Facultatives : `libelle()` (nom dans la palette), `description()` (aide). Les paramètres
reçus par `execute()` ont leurs variables (`{date}`…) remplacées.

Exemple : `exemples/message` (source) → `lib/message.lxb` + `lib/message.png`.

```
wdlexisgen exemples/message --type=bibliotheque-lexis
cp exemples/message/distribution/lib/message.lxb action/lib/
```

## Génération de l'application

`.wdlexis/application.ini` :

```
type=graphique
icone=action.png
nom=Action!          # nom affiché (paquet macOS « Action!.app ») ; exécutable : action
documents=act        # macOS : documents .act associés à l'application (dépôt sur l'icône, Finder)
```

`icones/` et `lib/` sont copiés avec l'application ; les `.lxb` de `lib/` vont dans le
dossier `lib` à côté de l'exécutable (macOS : `Contents/Resources/lib`).

### Encore une chose !
Un p'tit geste qui peut - grandement - nous aider... \[La caféïne c'est important pour une équipe de neuro-atypiques : TSA, TDAH, TAG, HPI et/ou THPI (membres de **mensa.fr** et de **triplenine.org**).\]

[![Buy Me a Coffee](buymeacoffe-fre.png)](https://buymeacoffee.com/sonaliwan.fr)
