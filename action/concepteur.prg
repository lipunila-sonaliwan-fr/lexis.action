&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Action! : écran de conception des scénarios.
&&
&& Palette des actions à gauche (icônes), diagramme au centre (nœud « Début », une action
&& par nœud avec deux sorties : « ✔ si OK » et « ✖ si KO »), paramètres de l'action choisie
&& à droite, journal d'exécution en bas.
&&
&& Diagramme : tirer un lien depuis la pastille d'une sortie vers une autre action ;
&& Suppr efface le lien ou l'action sélectionnés ; glisser un nœud le déplace ; un clic dans
&& la palette ajoute l'action après celle qui est sélectionnée (reliée à sa sortie OK).

procedure CONCEPTEUR_OUVRIR(chemin)
  && chemin : scénario .act à ouvrir, ou nul pour un nouveau scénario
  globale sc, etats
  si fenc <> nul et sc <> nul et sc.modifie
    si non ui.confirmer("Le scénario « " + sc.nom + " » a été modifié. Abandonner les modifications ?", "attention")
      retourner
    finsi
  finsi
  locale nouveau = SCENARIO_NOUVEAU()
  si chemin <> nul
    essayer
      nouveau = SCENARIO_LIRE(chemin)
      RECENT_AJOUTER(nouveau.chemin)
    capturer e
      ui.alerte("Ouverture impossible : " + chaine(e), "stop", "Action!")
      retourner
    finessayer
  finsi
  si MOTEUR_ACTIF()
    MOTEUR_ARRETER()
  finsi
  si fenc = nul
    CONCEPTEUR_CREER()
  finsi
  sc = nouveau
  etats = {}
  cj:vider()
  PROPS_VIDER()
  DIA_RECONSTRUIRE()
  dia:ajuster(55)
  TITRE_MAJ()
  si chemin = nul
    PROPS_DEBUT()
    cj:ajouter("Nouveau scénario : cliquez une action de la palette pour l'ajouter après l'action sélectionnée.", "commande")
  sinon
    cj:ajouter("Ouvert : " + sc.chemin, "commande")
  finsi
  ACCUEIL_FERMER()
retourner

procedure OUTIL(barre, libelle, proc_, bulle)
  locale b = barre:ajouter(ui.bouton(libelle, {plat = vrai}))
  b.surclic = proc_
  b.infobulle = bulle
retourner

procedure CONCEPTEUR_CREER
  globale fenc, dia, cj, cprops, cbtn, cnom, cetape, palette_btns
  LIBS_INITIALISER()
  fenc = ui.fenetre{titre = "Action!", largeur = 1360, hauteur = 860, disposition = "bordure", densite = "compacte"}
  fenc.surfermeture = @CONC_FERMETURE
  fenc.surdepot = @DEPOT
  fenc.surtouchebas = @CONC_TOUCHE
  && barre d'outils
  locale barre = fenc:ajouter(ui.rangee())
  barre.ancrage = "haut"
  OUTIL(barre, "Nouveau", @CONC_NOUVEAU, "Nouveau scénario (Ctrl+N)")
  OUTIL(barre, "Ouvrir…", @CONC_OUVRIR, "Ouvrir un scénario .act (Ctrl+O)")
  OUTIL(barre, "Enregistrer", @CONC_ENREGISTRER, "Enregistrer le scénario (Ctrl+S)")
  OUTIL(barre, "Enregistrer sous…", @CONC_ENREGISTRER_SOUS, "Enregistrer dans un autre fichier .act")
  barre:ajouter(ui.etiquette("   "))
  cbtn = barre:ajouter(ui.bouton("▶ Exécuter", {defaut = faux}))
  cbtn.surclic = @CONC_EXECUTER
  cbtn.infobulle = "Exécute le scénario depuis « Début » (F5) ; pendant l'exécution : l'arrêter"
  cbtn.largeurfixe = 120
  barre:ajouter(ui.etiquette("   "))
  OUTIL(barre, "Disposer", @CONC_DISPOSER, "Range les actions de gauche à droite")
  OUTIL(barre, "Tout voir", @CONC_AJUSTER, "Ajuste le zoom pour voir tout le scénario (0)")
  cetape = barre:ajouter(ui.etiquette(""))
  cetape.poids = 1
  cnom = barre:ajouter(ui.etiquette("", "droite"))
  cnom.largeurfixe = 360
  && palette
  locale pal = fenc:ajouter(ui.panneau{disposition = "vertical", defilement = "vertical"})
  pal.ancrage = "gauche"
  pal.largeurfixe = 250
  palette_btns = {}
  locale c = CATALOGUE()
  locale ct = pal:ajouter(ui.cadre("Tâches", "vertical"))
  locale cx = pal:ajouter(ui.cadre("Tests", "vertical"))
  pour chaque d_ dans c.liste
    PALETTE_ENTREE(sisinon(d_.nature = "test", cx, ct), d_)
  suivant
  && actions des bibliothèques : avec les tâches ou les tests selon initialiser()
  locale indispo = {}
  pour chaque d_ dans LIBS().liste
    si d_.nature = "tache"
      PALETTE_ENTREE(ct, d_)
    sinonsi d_.nature = "test"
      PALETTE_ENTREE(cx, d_)
    sinon
      inserer(indispo, d_)
    finsi
  suivant
  si #indispo > 0
    locale cl = pal:ajouter(ui.cadre("Bibliothèques indisponibles", "vertical"))
    pour chaque d_ dans indispo
      PALETTE_ENTREE(cl, d_)
    suivant
  finsi
  locale info = pal:ajouter(ui.markdown{texte = "Autres actions : déposez `<nom>.lxb` et `<nom>.png` (32 × 32) dans le dossier **lib** d'Action!.", ajuster = vrai})
  && paramètres de l'action sélectionnée
  cprops = fenc:ajouter(ui.panneau{disposition = "vertical", defilement = "vertical"})
  cprops.ancrage = "droite"
  cprops.largeurfixe = 360
  && journal
  cj = fenc:ajouter(ui.journal())
  cj.ancrage = "bas"
  cj.hauteurfixe = 150
  && diagramme
  dia = fenc:ajouter(ui.diagramme{modifiable = vrai, direction = "droite"})
  dia.ancrage = "centre"
  dia.surselection = @DIA_SEL
  dia.surchangement = @DIA_CHANGE
retourner

procedure PALETTE_ENTREE(conteneur, d_)
  locale r = conteneur:ajouter(ui.rangee())
  r.marge = 0
  si d_.icone <> nul et d_.icone <> "" et fichier.estfichier(d_.icone)
    locale img = r:ajouter(ui.image(d_.icone))
    img.largeurfixe = 32
    img.hauteurfixe = 32
  sinon
    locale g = r:ajouter(ui.etiquette(d_.glyphe, "centre"))
    g.largeurfixe = 32
  finsi
  locale b = r:ajouter(ui.bouton(d_.libelle, {plat = vrai}))
  b.poids = 1
  b.surclic = @PALETTE_CLIC
  si d_.nature = "erreur"
    b.actif = faux
    b.infobulle = "Indisponible : " + d_.message
  sinon
    b.infobulle = d_.aide
  finsi
  inserer(palette_btns, {ctl = b, id = d_.id})
retourner

procedure PALETTE_CLIC(ev)
  locale type_ = nul
  pour chaque x dans palette_btns
    si ev.id = x.ctl
      type_ = x.id
    finsi
  suivant
  si type_ = nul
    retourner
  finsi
  && après l'action sélectionnée (ou le départ), reliée à sa sortie OK si elle est libre
  locale s_ = dia:selection()
  locale apres = nul
  si s_.genre = "noeud"
    apres = s_.id
  finsi
  locale x = sc.dx + 240
  locale y = sc.dy
  si apres = "DEBUT"
    x = sc.dx + 240
    y = sc.dy
  sinonsi apres <> nul et sc.actions[apres] <> nul
    x = sc.actions[apres].x + 300
    y = sc.actions[apres].y
  sinon
    && à droite de l'action la plus à droite
    pour chaque k, a_ dans sc.actions
      si a_.x + 300 > x
        x = a_.x + 300
        y = a_.y
      finsi
    suivant
  finsi
  && place libre
  locale tours = 0
  tantque POSITION_OCCUPEE(x, y) et tours < 40
    y = y + 130
    tours = tours + 1
  fintantque
  locale id_ = SCENARIO_AJOUTER(sc, type_, x, y)
  si apres = "DEBUT"
    sc.premier = id_
  sinonsi apres <> nul et sc.actions[apres] <> nul et sc.actions[apres].ok = ""
    sc.actions[apres].ok = id_
  finsi
  DIA_RECONSTRUIRE()
  dia:selectionner(id_)
  PROPS_AFFICHER(id_)
  TITRE_MAJ()
  && le clavier revient au diagramme (Suppr, + / - / 0)
  dia:focus()
retourner

fonction POSITION_OCCUPEE(x, y)
  pour chaque k, a_ dans sc.actions
    si abs(a_.x - x) < 200 et abs(a_.y - y) < 110
      retourner vrai
    finsi
  suivant
retourner faux

&&
&& Diagramme
&&

fonction ETAT_TEXTE(e)
  faire cas
  cas e = "encours"
    retourner "● en cours"
  cas e = "ok"
    retourner "● OK"
  cas e = "ko"
    retourner "● KO"
  fincas
retourner ""

fonction NOEUD_SPEC(a_)
  locale d_ = ACTION_DEF(a_.type)
  locale lib_ = a_.type + " (inconnue)"
  locale gl = "◆"
  locale nat = "erreur"
  si d_ <> nul
    lib_ = d_.libelle
    gl = d_.glyphe
    nat = d_.nature
  finsi
  locale et = etats[a_.id]
  locale coul = COULEUR_ETAT(et)
  si coul = nul
    coul = COULEUR_NATURE(nat)
  finsi
  locale past = ETAT_TEXTE(et)
  si past = ""
    past = sisinon(nat = "test", "test", sisinon(nat = "tache", "tâche", "?"))
  finsi
  locale st = RESUME_PARAMS(a_)
  si st = ""
    st = "(paramètres à saisir)"
  finsi
retourner {id = a_.id, titre = gl + "  " + lib_, soustitre = st, lignes = {"✔ si OK", "✖ si KO"}, ;
           couleur = coul, pastille = past, x = a_.x, y = a_.y}

procedure DIA_RECONSTRUIRE
  locale sel = dia:selection()
  locale noeuds_ = {{id = "DEBUT", titre = "▶  Début", forme = "boite", couleur = "#475569", x = sc.dx, y = sc.dy}}
  locale liens_ = {}
  si sc.premier <> "" et sc.actions[sc.premier] <> nul
    inserer(liens_, {id = "L|DEBUT|ok", de = "DEBUT", a = sc.premier, couleur = "#94A3B8", epaisseur = 2})
  finsi
  pour chaque id_ dans SCENARIO_IDS(sc)
    locale a_ = sc.actions[id_]
    inserer(noeuds_, NOEUD_SPEC(a_))
    si a_.ok <> "" et sc.actions[a_.ok] <> nul
      inserer(liens_, {id = "L|" + id_ + "|ok", de = id_, a = a_.ok, deligne = 1, libelle = "OK", couleur = "#16A34A", epaisseur = 2})
    finsi
    si a_.ko <> "" et sc.actions[a_.ko] <> nul
      inserer(liens_, {id = "L|" + id_ + "|ko", de = id_, a = a_.ko, deligne = 2, libelle = "KO", couleur = "#DC2626", epaisseur = 2})
    finsi
  suivant
  dia:vider()
  dia:noeuds(noeuds_)
  dia:liens(liens_)
  si sel.genre = "noeud" et (sel.id = "DEBUT" ou sc.actions[sel.id] <> nul)
    dia:selectionner(sel.id)
  finsi
retourner

procedure DIA_SEL(ev)
  locale id_ = ev.texte
  si id_ = nul ou id_ = ""
    PROPS_VIDER()
    PROPS_AIDE()
  sinonsi commencepar(id_, "lien:")
    PROPS_VIDER()
    PROPS_AJ(ui.markdown{texte = "### Lien" + car(10) + car(10) + "**Suppr** : supprimer ce lien." + car(10) + car(10) + ;
                         "Pour le remplacer, tirez un nouveau lien depuis la même sortie.", ajuster = vrai})
  sinonsi id_ = "DEBUT"
    PROPS_DEBUT()
  sinonsi props.id <> id_
    PROPS_AFFICHER(id_)
  finsi
retourner

procedure DIA_CHANGE(ev)
  locale ac = dia:action()
  faire cas
  cas ac.action = "deplace"
    si ac.id = "DEBUT"
      sc.dx = ac.x
      sc.dy = ac.y
    sinonsi sc.actions[ac.id] <> nul
      sc.actions[ac.id].x = ac.x
      sc.actions[ac.id].y = ac.y
    finsi
    sc.modifie = vrai
  cas ac.action = "lien"
    LIEN_CREER(ac.de, ac.a, ac.deligne)
  cas ac.action = "supprimer"
    si commencepar(ac.id, "L|")
      locale morceaux = decouper(ac.id, "|")
      si morceaux[2] = "DEBUT"
        sc.premier = ""
      sinonsi sc.actions[morceaux[2]] <> nul
        sc.actions[morceaux[2]][majuscule(morceaux[3])] = ""
      finsi
      sc.modifie = vrai
      DIA_RECONSTRUIRE()
    sinonsi ac.id <> "DEBUT" et sc.actions[ac.id] <> nul
      SCENARIO_RETIRER(sc, ac.id)
      etats[ac.id] = nul
      PROPS_VIDER()
      PROPS_AIDE()
      DIA_RECONSTRUIRE()
    finsi
  fincas
  TITRE_MAJ()
retourner

procedure LIEN_CREER(de, vers, ligne)
  si vers = "DEBUT" ou sc.actions[vers] = nul
    retourner
  finsi
  si de = "DEBUT"
    sc.premier = vers
  sinonsi sc.actions[de] <> nul
    && ligne 2 : sortie KO ; ligne 1 ou titre : sortie OK
    si ligne = 2
      sc.actions[de].ko = vers
    sinon
      sc.actions[de].ok = vers
    finsi
  finsi
  sc.modifie = vrai
  DIA_RECONSTRUIRE()
retourner

&&
&& Paramètres de l'action sélectionnée (panneau de droite)
&&

procedure PROPS_VIDER
  globale props
  pour chaque c dans props.ctls
    essayer
      c:detruire()
    capturer e
    finessayer
  suivant
  props = {id = nul, ctls = {}, champs = {}}
retourner

fonction PROPS_AJ(c)
  cprops:ajouter(c)
  inserer(props.ctls, c)
retourner c

procedure PROPS_AIDE
  PROPS_AJ(ui.markdown{texte = "### Action!" + car(10) + car(10) + ;
    "- Cliquez une action de la **palette** : elle s'ajoute après l'action sélectionnée, reliée à sa sortie **OK**." + car(10) + ;
    "- Tirez un lien depuis la pastille **✔ si OK** ou **✖ si KO** d'une action vers l'action suivante." + car(10) + ;
    "- **Suppr** efface le lien ou l'action sélectionnés." + car(10) + ;
    "- **▶ Exécuter** (F5) : orbe orange en cours, verte OK, rouge KO." + car(10) + car(10) + ;
    "Variables utilisables dans les paramètres : `{date}` `{heure}` `{perso}` `{temp}` `{scenario}` (dossier du .act) `{nom}`.", ajuster = vrai})
retourner

procedure PROPS_DEBUT
  globale props
  PROPS_VIDER()
  props.id = "DEBUT"
  PROPS_AJ(ui.markdown{texte = "### ▶ Début" + car(10) + car(10) + "Le scénario commence par l'action reliée à ce nœud.", ajuster = vrai})
  PROPS_AJ(ui.etiquette("Nom du scénario"))
  locale s_ = PROPS_AJ(ui.saisie{texte = sc.nom})
  s_.surchangement = @PROPS_NOM
  PROPS_AIDE()
retourner

procedure PROPS_NOM(ev)
  sc.nom = ev.id.valeur
  sc.modifie = vrai
  TITRE_MAJ()
retourner

fonction OPTIONS_CHOIX(genre)
retourner decouper(souschaine(genre, 7), "|")

procedure PROPS_AFFICHER(id_)
  globale props
  PROPS_VIDER()
  locale a_ = sc.actions[id_]
  si a_ = nul
    retourner
  finsi
  props.id = id_
  locale d_ = ACTION_DEF(a_.type)
  si d_ = nul
    PROPS_AJ(ui.markdown{texte = "### Action inconnue" + car(10) + car(10) + "`" + a_.type + "` : bibliothèque absente du dossier lib ?", ajuster = vrai})
  sinon
    locale nat = sisinon(d_.nature = "test", "test", sisinon(d_.nature = "tache", "tâche", "indisponible"))
    PROPS_AJ(ui.markdown{texte = "### " + d_.glyphe + "  " + d_.libelle + car(10) + car(10) + "*" + nat + "* · " + d_.aide, ajuster = vrai})
    si d_.lib = nul
      PROPS_CHAMPS(a_, d_)
    sinon
      PROPS_LIB(a_, d_)
    finsi
  finsi
  && sorties
  PROPS_AJ(ui.etiquette(""))
  PROPS_AJ(ui.etiquette("✔ si OK  →  " + NOM_ACTION(a_.ok)))
  PROPS_AJ(ui.etiquette("✖ si KO  →  " + NOM_ACTION(a_.ko)))
  locale r = PROPS_AJ(ui.rangee())
  locale b1 = r:ajouter(ui.bouton("▶ Commencer ici"))
  b1.infobulle = "Relie « Début » à cette action"
  b1.surclic = @PROPS_DEPART
  locale b2 = r:ajouter(ui.bouton("Supprimer l'action"))
  b2.surclic = @PROPS_SUPPRIMER
retourner

fonction NOM_ACTION(id_)
  si id_ = nul ou id_ = "" ou sc.actions[id_] = nul
    retourner "fin du scénario"
  finsi
  locale d_ = ACTION_DEF(sc.actions[id_].type)
retourner sisinon(d_ = nul, id_, d_.libelle + " (" + id_ + ")")

procedure PROPS_CHAMPS(a_, d_)
  pour chaque p dans d_.params
    PROPS_AJ(ui.etiquette(p.libelle + sisinon(p.aide <> "", " (" + p.aide + ")", "")))
    locale v = a_.params[p.nom]
    si v = nul
      v = ""
    finsi
    locale ch = {nom = p.nom, genre = p.genre, ctl = nul, bouton = nul, options = nul}
    si commencepar(p.genre, "choix:")
      ch.options = OPTIONS_CHOIX(p.genre)
      ch.ctl = PROPS_AJ(ui.combo())
      locale pos_ = 1
      locale nopt = #ch.options
      pour i = 1 a nopt
        ch.ctl:ajouter(ch.options[i])
        si ch.options[i] = v
          pos_ = i
        finsi
      suivant
      ch.ctl:selectionner(pos_)
      ch.ctl.surselection = @PROPS_CHANGE
    sinonsi p.genre = "multiligne"
      ch.ctl = PROPS_AJ(ui.saisie{texte = chaine(v), multiligne = vrai})
      ch.ctl.hauteurfixe = 80
      ch.ctl.surchangement = @PROPS_CHANGE
    sinon
      locale r = PROPS_AJ(ui.rangee())
      r.marge = 0
      ch.ctl = r:ajouter(ui.saisie{texte = chaine(v), indication = sisinon(p.genre = "dossier", "/chemin/du/dossier", "")})
      ch.ctl.poids = 1
      ch.ctl.surchangement = @PROPS_CHANGE
      si p.genre = "fichier" ou p.genre = "chemin" ou p.genre = "enregistrer"
        ch.bouton = r:ajouter(ui.bouton("…"))
        ch.bouton.largeurfixe = 34
        ch.bouton.infobulle = "Choisir un fichier"
        ch.bouton.surclic = @PROPS_PARCOURIR
      finsi
    finsi
    inserer(props.champs, ch)
  suivant
retourner

procedure PROPS_LIB(a_, d_)
  locale lignes_ = {}
  pour chaque k, v dans a_.params
    inserer(lignes_, "- **" + minuscule(chaine(k)) + "** : " + chaine(v))
  suivant
  si #lignes_ = 0
    inserer(lignes_, "*Aucun paramètre saisi.*")
  finsi
  si d_.nature = "erreur"
    inserer(lignes_, "")
    inserer(lignes_, "**Indisponible** : " + d_.message)
  finsi
  PROPS_AJ(ui.markdown{texte = joindre(lignes_, car(10)), ajuster = vrai})
  locale b = PROPS_AJ(ui.bouton("Paramètres…"))
  b.surclic = @PROPS_LIB_PARAMETRES
retourner

procedure PROPS_LIB_PARAMETRES(ev)
  locale a_ = sc.actions[props.id]
  si a_ = nul
    retourner
  finsi
  locale r = LIB_PARAMETRES(ACTION_DEF(a_.type), a_.params)
  si r <> nul
    a_.params = r
    sc.modifie = vrai
    dia:noeud(NOEUD_SPEC(a_))
    PROPS_AFFICHER(a_.id)
    TITRE_MAJ()
  finsi
retourner

fonction CHAMP_DE(ctl)
  pour chaque ch dans props.champs
    si ch.ctl = ctl ou (ch.bouton <> nul et ch.bouton = ctl)
      retourner ch
    finsi
  suivant
retourner nul

procedure PARAM_FIXER(ch, v)
  locale a_ = sc.actions[props.id]
  si a_ = nul
    retourner
  finsi
  a_.params[ch.nom] = v
  sc.modifie = vrai
  dia:noeud{id = a_.id, soustitre = sisinon(RESUME_PARAMS(a_) = "", "(paramètres à saisir)", RESUME_PARAMS(a_))}
  TITRE_MAJ()
retourner

procedure PROPS_CHANGE(ev)
  locale ch = CHAMP_DE(ev.id)
  si ch = nul
    retourner
  finsi
  si ch.options <> nul
    locale i = ch.ctl:selection()
    si i <> nul et i >= 1 et i <= #ch.options
      PARAM_FIXER(ch, ch.options[i])
    finsi
  sinon
    PARAM_FIXER(ch, ch.ctl.valeur)
  finsi
retourner

procedure PROPS_PARCOURIR(ev)
  locale ch = CHAMP_DE(ev.id)
  si ch = nul
    retourner
  finsi
  locale p = nul
  si ch.genre = "enregistrer"
    p = ui.enregistrerfichier{titre = "Fichier", nom = fichier.nom(chaine(ch.ctl.valeur))}
  sinon
    p = ui.ouvrirfichier{titre = "Fichier"}
  finsi
  si p <> nul et p <> ""
    ch.ctl.valeur = p
    PARAM_FIXER(ch, p)
  finsi
retourner

procedure PROPS_DEPART(ev)
  si props.id <> nul et sc.actions[props.id] <> nul
    sc.premier = props.id
    sc.modifie = vrai
    DIA_RECONSTRUIRE()
    TITRE_MAJ()
  finsi
retourner

procedure PROPS_SUPPRIMER(ev)
  locale id_ = props.id
  si id_ = nul ou sc.actions[id_] = nul
    retourner
  finsi
  SCENARIO_RETIRER(sc, id_)
  PROPS_VIDER()
  PROPS_AIDE()
  DIA_RECONSTRUIRE()
  TITRE_MAJ()
retourner

&&
&& Commandes
&&

procedure TITRE_MAJ
  locale n = sisinon(sc.chemin = "", sc.nom, fichier.nom(sc.chemin))
  fenc.titre = "Action! — " + n + sisinon(sc.modifie, " •", "")
  cnom.valeur = sisinon(sc.chemin = "", "(non enregistré)", sc.chemin)
retourner

procedure CONC_NOUVEAU(ev)
  CONCEPTEUR_OUVRIR(nul)
retourner

procedure CONC_OUVRIR(ev)
  locale p = ui.ouvrirfichier{titre = "Ouvrir un scénario", filtre = "Scénarios Action!|*.act"}
  si p <> nul et p <> ""
    CONCEPTEUR_OUVRIR(p)
  finsi
retourner

procedure CONC_ENREGISTRER(ev)
  si sc.chemin = ""
    CONC_ENREGISTRER_SOUS(ev)
    retourner
  finsi
  ENREGISTRER_VERS(sc.chemin)
retourner

procedure CONC_ENREGISTRER_SOUS(ev)
  locale p = ui.enregistrerfichier{titre = "Enregistrer le scénario", nom = sc.nom + ".act", filtre = "Scénarios Action!|*.act"}
  si p = nul ou p = ""
    retourner
  finsi
  si non finitpar(minuscule(p), ".act")
    p = p + ".act"
  finsi
  si sc.nom = "Nouveau scénario"
    sc.nom = gauche(fichier.nom(p), longueur(fichier.nom(p)) - 4)
  finsi
  ENREGISTRER_VERS(p)
retourner

procedure ENREGISTRER_VERS(p)
  essayer
    SCENARIO_ENREGISTRER(sc, p)
    sc.chemin = fichier.absolu(p)
    RECENT_AJOUTER(sc.chemin)
    cj:ajouter("Enregistré : " + sc.chemin, "ok")
  capturer e
    ui.alerte("Enregistrement impossible : " + chaine(e), "stop", "Action!")
  finessayer
  TITRE_MAJ()
retourner

procedure CONC_DISPOSER(ev)
  dia:disposer("droite")
  pour chaque n dans dia:noeuds()
    si n.id = "DEBUT"
      sc.dx = n.x
      sc.dy = n.y
    sinonsi sc.actions[n.id] <> nul
      sc.actions[n.id].x = n.x
      sc.actions[n.id].y = n.y
    finsi
  suivant
  sc.modifie = vrai
  dia:ajuster(55)
  TITRE_MAJ()
retourner

procedure CONC_AJUSTER(ev)
  dia:ajuster(55)
retourner

procedure CONC_TOUCHE(ev)
  locale ctrl = ev.modificateurs <> nul et (ev.modificateurs % 256) >= 64
  locale cmd = ev.modificateurs <> nul et (ev.modificateurs % 2048) >= 1024
  faire cas
  cas ev.touche = 1073741886            && F5
    CONC_EXECUTER(nul)
  cas (ctrl ou cmd) et (ev.touche = 115 ou ev.touche = 83)
    CONC_ENREGISTRER(nul)
  cas (ctrl ou cmd) et (ev.touche = 111 ou ev.touche = 79)
    CONC_OUVRIR(nul)
  cas (ctrl ou cmd) et (ev.touche = 110 ou ev.touche = 78)
    CONC_NOUVEAU(nul)
  fincas
retourner

procedure CONC_FERMETURE(ev)
  globale fenc
  MOTEUR_ARRETER()
  fenc = nul
retourner

&&
&& Exécution depuis l'écran de conception
&&

procedure CONC_EXECUTER(ev)
  globale etats
  si MOTEUR_ACTIF()
    MOTEUR_ARRETER()
    cbtn.libelle = "… arrêt"
    retourner
  finsi
  si sc.premier = "" ou sc.actions[sc.premier] = nul
    ui.alerte("Reliez « Début » à la première action du scénario.", "information", "Action!")
    retourner
  finsi
  etats = {}
  DIA_RECONSTRUIRE()
  cj:vider()
  cbtn.libelle = "■ Arrêter"
  cetape.valeur = ""
  MOTEUR_DEMARRER(sc, {etat = @CONC_ETAT, journal = @CONC_JOURNAL, fin = @CONC_FIN})
retourner

procedure CONC_ETAT(id_, e)
  etats[id_] = e
  locale a_ = sc.actions[id_]
  si a_ <> nul
    dia:noeud(NOEUD_SPEC(a_))
    si e = "encours"
      && suivre l'action en cours (amenée dans la vue)
      dia:selectionner(id_)
      locale d_ = ACTION_DEF(a_.type)
      cetape.valeur = "Étape " + chaine(moteur.nb + 1) + " : " + sisinon(d_ = nul, a_.type, d_.libelle) + " (" + id_ + ")"
    finsi
  finsi
retourner

procedure CONC_JOURNAL(texte, genre)
  cj:ajouter(systeme.date("%H:%M:%S") + "  " + texte, genre)
retourner

procedure CONC_FIN(raison, dernier)
  cbtn.libelle = "▶ Exécuter"
  cetape.valeur = sisinon(raison = "fin", "Terminé", sisinon(raison = "arret", "Arrêté", "Interrompu"))
retourner
