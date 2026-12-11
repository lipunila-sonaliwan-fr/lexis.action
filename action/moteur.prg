&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Action! : moteur d'exécution d'un scénario.
&&
&& Une action par pas de minuterie, pour que l'interface reste à jour : un pas marque
&& l'action « en cours » (orbe orange), le suivant l'exécute (orbe verte si OK, rouge si
&& KO) et passe à l'action reliée à la sortie OK ou KO ; sans action reliée, le scénario
&& est terminé. MOTEUR_ARRETER() l'interrompt entre deux actions.
&&
&& rappels : {etat = @PROC(id, etat), journal = @PROC(texte, genre), fin = @PROC(raison, dernier)}
&&   etat    : "encours", "ok", "ko" ; raison : "fin", "arret", "erreur" ; dernier : résultat
&&             de la dernière action exécutée (vrai, faux, ou nul si aucune)

fonction MOTEUR_ACTIF()
retourner moteur <> nul et moteur.actif

procedure MOTEUR_DEMARRER(scn, rappels)
  globale moteur
  si MOTEUR_ACTIF()
    retourner
  finsi
  moteur = {scen = scn, courant = scn.premier, phase = 0, actif = vrai, arret = faux, occupe = faux, ;
            nb = 0, rappels = rappels, dernier = nul, ctx = CONTEXTE(scn), depart_ = systeme.horloge()}
  rappels.journal("▶ Scénario « " + scn.nom + " »", "etape")
  moteur.minut = ui.minuterie(60, @MOTEUR_PAS, vrai)
retourner

procedure MOTEUR_ARRETER
  si MOTEUR_ACTIF()
    moteur.arret = vrai
  finsi
retourner

procedure MOTEUR_FINIR(raison)
  globale moteur
  si moteur = nul ou non moteur.actif
    retourner
  finsi
  moteur.actif = faux
  essayer
    moteur.minut:arreter()
  capturer e
  finessayer
  locale duree = arrondi(systeme.horloge() - moteur.depart_, 1)
  faire cas
  cas raison = "arret"
    moteur.rappels.journal("■ Arrêté par l'utilisateur après " + chaine(moteur.nb) + " action(s), " + chaine(duree) + " s", "avertissement")
  cas raison = "erreur"
    moteur.rappels.journal("✖ Scénario interrompu après " + chaine(moteur.nb) + " action(s)", "erreur")
  autrement
    moteur.rappels.journal("■ Terminé : " + chaine(moteur.nb) + " action(s), " + chaine(duree) + " s" + ;
                           sisinon(moteur.dernier = faux, " (dernière action : KO)", ""), sisinon(moteur.dernier = faux, "avertissement", "ok"))
  fincas
  moteur.rappels.fin(raison, moteur.dernier)
retourner

procedure MOTEUR_PAS(ev)
  si moteur = nul ou non moteur.actif ou moteur.occupe
    retourner
  finsi
  si moteur.arret
    MOTEUR_FINIR("arret")
    retourner
  finsi
  locale id_ = moteur.courant
  si id_ = nul ou id_ = ""
    MOTEUR_FINIR("fin")
    retourner
  finsi
  locale act = moteur.scen.actions[id_]
  si act = nul
    moteur.rappels.journal("Action « " + id_ + " » introuvable", "erreur")
    MOTEUR_FINIR("erreur")
    retourner
  finsi
  si moteur.phase = 0
    && bibliothèque : initialiser() à sa première utilisation (libellé, nature)
    locale d0 = ACTION_DEF(act.type)
    si d0 <> nul et d0.lib <> nul
      LIB_INITIALISER(d0)
    finsi
    moteur.rappels.etat(id_, "encours")
    moteur.phase = 1
    retourner
  finsi
  moteur.phase = 0
  moteur.nb = moteur.nb + 1
  si moteur.nb > 100000
    moteur.rappels.journal("Plus de 100 000 actions : boucle sans fin ?", "erreur")
    MOTEUR_FINIR("erreur")
    retourner
  finsi
  moteur.occupe = vrai
  locale res = ACTION_EXECUTER(act, moteur.ctx)
  moteur.occupe = faux
  si non MOTEUR_ACTIF()
    retourner
  finsi
  locale d_ = ACTION_DEF(act.type)
  locale nom = sisinon(d_ = nul, act.type, d_.libelle)
  moteur.dernier = res.ok
  moteur.rappels.etat(id_, sisinon(res.ok, "ok", "ko"))
  moteur.rappels.journal(sisinon(res.ok, "● OK  ", "● KO  ") + nom + sisinon(NON_VIDE(res.message), " — " + chaine(res.message), ""), ;
                         sisinon(res.ok, "ok", "erreur"))
  moteur.courant = sisinon(res.ok, act.ok, act.ko)
retourner
