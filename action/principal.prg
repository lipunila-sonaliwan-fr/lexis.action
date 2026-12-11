&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Action! : scénarios d'actions (tâches et tests reliés par leurs sorties OK / KO).
&&
&&   Action! [scenario.act]
&&
&& Sans paramètre : accueil (créer un scénario, ouvrir un scénario existant, récents), puis
&& écran de conception. Avec un fichier .act en paramètre, ou un fichier .act déposé sur
&& l'icône de l'application : exécution du scénario, puis fin du programme.
&& Un .act déposé sur une fenêtre d'Action! s'ouvre dans l'écran de conception.
&&
&& Fichiers :
&&   principal.prg    démarrage, accueil, dépôt de fichiers
&&   catalogue.prg    actions de base, bibliothèques lib/<nom>.lxb, exécution d'une action
&&   scenario.prg     scénario et fichier .act, récents
&&   moteur.prg       exécution pas à pas d'un scénario
&&   concepteur.prg   écran de conception (palette, diagramme, paramètres, journal)
&&   execution.prg    exécution sans l'écran de conception (ligne de commande, icône)
&&   icones/          icônes 32 × 32 des actions de base
&&   lib/             bibliothèques d'actions supplémentaires (<nom>.lxb + <nom>.png)

ui = paquet("interface")

demarrage = systeme.horloge()
sc = nul                    && scénario de l'écran de conception
etats = {}                  && états d'exécution des nœuds (encours, ok, ko)
props = {id = nul, ctls = {}, champs = {}}
moteur = nul
fenacc = nul                && accueil
fenc = nul                  && écran de conception
fenx = nul                  && exécution seule
xminut = nul
xquitter = faux
accueil_touche = faux       && l'utilisateur a agi dans l'accueil
code_sortie = nul           && code de sortie (exécution par la ligne de commande ou par l'icône)

essayer
  ui.icone(fichier.joindre(systeme.dossierprogramme(), "action.png"))
capturer e
finessayer

&& un .act en paramètre : exécution
scenario_arg = nul
pour chaque k, v dans systeme.args
  si k > 0 et type(v) = "chaine" et finitpar(minuscule(v), ".act")
    scenario_arg = v
  finsi
suivant

si scenario_arg <> nul
  EXECUTION_OUVRIR(scenario_arg, vrai)
sinon
  ACCUEIL()
finsi
ui.executer()
si code_sortie <> nul
  systeme.quitter(code_sortie)
finsi

&&
&& Accueil
&&

procedure ACCUEIL
  globale fenacc, acc_liste, acc_recents
  fenacc = ui.fenetre{titre = "Action!", largeur = 620, hauteur = 520, disposition = "bordure", densité="compacte"}
  fenacc.surfermeture = @ACCUEIL_FERME
  fenacc.surdepot = @DEPOT
  locale haut = fenacc:ajouter(ui.rangee())
  haut.ancrage = "haut"
  locale chemin_logo = fichier.joindre(systeme.dossierprogramme(), "icones", "action_64.png")
  si fichier.estfichier(chemin_logo)
    locale logo = haut:ajouter(ui.image(chemin_logo))
    logo.largeurfixe = 72
    logo.hauteurfixe = 72
  finsi
  locale titre_ = haut:ajouter(ui.markdown{texte = "# Action!" + car(10) + car(10) + ;
    "Scénarios de tâches et de tests, enchaînés selon leur résultat (OK / KO).\\" + car(10) +
    "Tous droits réservés 2026 - Jean-Marc QUÉRÉ\\" + car(10) +
    "⛶ https://sonaliwan.fr  ✉ metalab(at)sonaliwan.fr\\" + car(10) +
    "SIRET 13033319800013"
   , ajuster = vrai})

  titre_.poids = 1
  locale boutons = fenacc:ajouter(ui.colonne())
  boutons.ancrage = "haut"
  locale b1 = boutons:ajouter(ui.bouton("✚  Créer un nouveau scénario", {defaut = vrai}))
  b1.surclic = @ACCUEIL_NOUVEAU
  locale b2 = boutons:ajouter(ui.bouton("Ouvrir un scénario existant…"))
  b2.surclic = @ACCUEIL_OUVRIR
  locale b3 = boutons:ajouter(ui.bouton("Exécuter un scénario…"))
  b3.surclic = @ACCUEIL_EXECUTER
  locale bas_ = fenacc:ajouter(ui.etiquette("Astuce : déposez un fichier .act sur l'icône d'Action! pour l'exécuter."))
  bas_.ancrage = "bas"
  locale cr = fenacc:ajouter(ui.cadre("Scénarios récents (double-clic : ouvrir)", "bordure"))
  cr.ancrage = "centre"
  acc_liste = cr:ajouter(ui.liste())
  acc_liste.ancrage = "centre"
  acc_liste.surdoubleclic = @ACCUEIL_RECENT
  acc_recents = {}
  pour chaque c dans REGLAGES().recents
    si fichier.estfichier(c)
      inserer(acc_recents, c)
      acc_liste:ajouter(fichier.nom(c) + "   —   " + fichier.dossier(c))
    finsi
  suivant
  si #acc_recents = 0
    acc_liste:ajouter("(aucun)")
  finsi
retourner

procedure ACCUEIL_NOUVEAU(ev)
  globale accueil_touche
  accueil_touche = vrai
  CONCEPTEUR_OUVRIR(nul)
retourner

procedure ACCUEIL_OUVRIR(ev)
  globale accueil_touche
  accueil_touche = vrai
  locale p = ui.ouvrirfichier{titre = "Ouvrir un scénario", filtre = "Scénarios Action!|*.act"}
  si p <> nul et p <> ""
    CONCEPTEUR_OUVRIR(p)
  finsi
retourner

procedure ACCUEIL_EXECUTER(ev)
  globale accueil_touche
  accueil_touche = vrai
  locale p = ui.ouvrirfichier{titre = "Exécuter un scénario", filtre = "Scénarios Action!|*.act"}
  si p <> nul et p <> ""
    EXECUTION_OUVRIR(p, faux)
  finsi
retourner

procedure ACCUEIL_RECENT(ev)
  globale accueil_touche
  accueil_touche = vrai
  locale i = acc_liste:selection()
  si i <> nul et i >= 1 et i <= #acc_recents
    CONCEPTEUR_OUVRIR(acc_recents[i])
  finsi
retourner

procedure ACCUEIL_FERMER
  globale fenacc
  si fenacc <> nul
    locale f = fenacc
    fenacc = nul
    f:fermer()
  finsi
retourner

procedure ACCUEIL_FERME(ev)
  globale fenacc
  fenacc = nul
retourner

&&
&& Fichier déposé : sur l'icône (ou ouvert par le système) → exécution ;
&& sur une fenêtre → écran de conception
&&

procedure DEPOT(ev)
  locale p = ev.texte
  si p = nul ou non finitpar(minuscule(p), ".act")
    ui.alerte("Action! ouvre les scénarios .act : « " + fichier.nom(chaine(p)) + " » n'en est pas un.", "information", "Action!")
    retourner
  finsi
  si ev.index = 1
    CONCEPTEUR_OUVRIR(p)
    retourner
  finsi
  && application lancée par le dépôt sur son icône : exécuter, puis quitter
  locale lancement = fenacc <> nul et fenc = nul et fenx = nul et non accueil_touche et systeme.horloge() - demarrage < 5
  EXECUTION_OUVRIR(p, lancement)
  si lancement
    ACCUEIL_FERMER()
  finsi
retourner
