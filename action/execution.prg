&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Action! : exécution d'un scénario sans l'écran de conception.
&&
&& Scénario indiqué en ligne de commande (« Action! scenario.act »), ou fichier .act déposé
&& sur l'icône de l'application : une fenêtre suit la progression (orbes dans le journal),
&& [Arrêter] interrompt le scénario ; à la fin, la fenêtre se ferme d'elle-même.
&& Code de sortie (lancement par la ligne de commande ou par dépôt sur l'icône) : 0 si le
&& scénario est allé à son terme et que sa dernière action a réussi, 1 sinon.

procedure EXECUTION_OUVRIR(chemin, quitter_fin)
  globale fenx, xj, xbtn, xstat, xsc, xquitter, xcode, xcompte, xminut
  si MOTEUR_ACTIF()
    ui.alerte("Un scénario est déjà en cours d'exécution.", "information", "Action!")
    retourner
  finsi
  essayer
    xsc = SCENARIO_LIRE(chemin)
  capturer e
    ui.alerte("Exécution impossible : " + chaine(e), "stop", "Action!")
    si quitter_fin
      QUITTER(1)
    finsi
    retourner
  finessayer
  RECENT_AJOUTER(xsc.chemin)
  xquitter = quitter_fin
  xcode = 1
  si fenx <> nul
    fenx:fermer()
  finsi
  fenx = ui.fenetre{titre = "Action! — " + xsc.nom, largeur = 760, hauteur = 480, disposition = "bordure", densite = "compacte"}
  fenx.surfermeture = @EXEC_FERMETURE
  fenx.surdepot = @DEPOT
  locale haut = fenx:ajouter(ui.markdown{texte = "### ▶ " + xsc.nom + car(10) + car(10) + "`" + xsc.chemin + "`", ajuster = vrai})
  haut.ancrage = "haut"
  locale bas_ = fenx:ajouter(ui.rangee())
  bas_.ancrage = "bas"
  xstat = bas_:ajouter(ui.etiquette("Démarrage…"))
  xstat.poids = 1
  locale bc = bas_:ajouter(ui.bouton("Concevoir…", {plat = vrai}))
  bc.infobulle = "Ouvrir ce scénario dans l'écran de conception"
  bc.surclic = @EXEC_CONCEVOIR
  xbtn = bas_:ajouter(ui.bouton("■ Arrêter", {defaut = vrai}))
  xbtn.largeurfixe = 120
  xbtn.surclic = @EXEC_BOUTON
  xj = fenx:ajouter(ui.journal())
  xj.ancrage = "centre"
  si xsc.premier = "" ou xsc.actions[xsc.premier] = nul
    xj:ajouter("Le scénario n'a pas de première action (relier « Début » à une action).", "erreur")
    EXEC_FIN("erreur", nul)
    retourner
  finsi
  MOTEUR_DEMARRER(xsc, {etat = @EXEC_ETAT, journal = @EXEC_JOURNAL, fin = @EXEC_FIN})
retourner

procedure EXEC_ETAT(id_, e)
  si e = "encours"
    locale a_ = xsc.actions[id_]
    locale d_ = ACTION_DEF(a_.type)
    locale nom = sisinon(d_ = nul, a_.type, d_.libelle)
    xstat.valeur = "Étape " + chaine(moteur.nb + 1) + " : " + nom
    xj:ajouter(systeme.date("%H:%M:%S") + "  ● …   " + nom + " (" + id_ + ")", "etape")
  finsi
retourner

procedure EXEC_JOURNAL(texte, genre)
  xj:ajouter(systeme.date("%H:%M:%S") + "  " + texte, genre)
retourner

procedure EXEC_FIN(raison, dernier)
  globale xcode, xcompte, xminut
  xcode = sisinon(raison = "fin" et dernier <> faux, 0, 1)
  xbtn.libelle = "Fermer"
  xstat.valeur = sisinon(raison = "fin", sisinon(xcode = 0, "Terminé.", "Terminé (dernière action : KO)."), ;
                         sisinon(raison = "arret", "Arrêté.", "Interrompu."))
  && fermeture automatique (5 s) quand l'exécution vient de la ligne de commande ou de l'icône
  si xquitter
    xcompte = 5
    xminut = ui.minuterie(1000, @EXEC_DECOMPTE, vrai)
    EXEC_DECOMPTE(nul)
  finsi
retourner

procedure EXEC_DECOMPTE(ev)
  globale xcompte
  si fenx = nul
    retourner
  finsi
  si ev <> nul
    xcompte = xcompte - 1
  finsi
  si xcompte <= 0
    xminut:arreter()
    QUITTER(xcode)
    retourner
  finsi
  xbtn.libelle = "Fermer (" + chaine(xcompte) + ")"
retourner

procedure EXEC_BOUTON(ev)
  si MOTEUR_ACTIF()
    MOTEUR_ARRETER()
    xbtn.libelle = "… arrêt"
  sinon
    EXEC_QUITTER()
  finsi
retourner

procedure EXEC_QUITTER
  globale fenx
  si xminut <> nul
    xminut:arreter()
  finsi
  si xquitter
    QUITTER(xcode)
    retourner
  finsi
  si fenx <> nul
    fenx:fermer()
  finsi
  fenx = nul
retourner

procedure EXEC_CONCEVOIR(ev)
  globale xquitter
  locale p = xsc.chemin
  && on reste dans l'application : plus de fermeture automatique
  xquitter = faux
  si xminut <> nul
    xminut:arreter()
  finsi
  MOTEUR_ARRETER()
  CONCEPTEUR_OUVRIR(p)
retourner

procedure EXEC_FERMETURE(ev)
  globale fenx
  MOTEUR_ARRETER()
  fenx = nul
  si xquitter
    QUITTER(xcode)
  finsi
retourner

procedure QUITTER(code_)
  && ferme les fenêtres ; le programme principal termine avec ce code (après ui.executer())
  globale code_sortie
  code_sortie = code_
  ui.quitter()
retourner
