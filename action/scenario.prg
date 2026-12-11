&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Action! : scénario (étapes, relations, paramètres) et fichier .act.
&&
&& Fichier .act (JSON, UTF-8) :
&&   {FORMAT = "Action!", VERSION = 1, NOM, PREMIER = id de la première action ("" : aucune),
&&    DEPART = {X, Y} (nœud « Début »),
&&    ACTIONS = [{ID, TYPE, PARAMS = {...}, OK = id suivant si succès ("" : fin),
&&                KO = id suivant si échec ("" : fin), X, Y}]}
&& TYPE : une action de base (compresser, copier, fichierexiste…) ou « lib:<nom> » pour
&& une action de la bibliothèque lib/<nom>.lxb.

fonction SCENARIO_NOUVEAU()
retourner {nom = "Nouveau scénario", chemin = "", premier = "", dx = 40, dy = 60, actions = {}, compteur = 0, modifie = faux}

fonction SCENARIO_AJOUTER(scn, type_, x, y)
  scn.compteur = scn.compteur + 1
  locale id_ = "N" + chaine(scn.compteur)
  tantque scn.actions[id_] <> nul
    scn.compteur = scn.compteur + 1
    id_ = "N" + chaine(scn.compteur)
  fintantque
  locale params = {}
  locale d_ = ACTION_DEF(type_)
  si d_ <> nul
    pour chaque p dans d_.params
      params[p.nom] = p.defaut
    suivant
  finsi
  scn.actions[id_] = {id = id_, type = type_, params = params, ok = "", ko = "", x = x, y = y}
  && première action ajoutée : reliée au départ
  si scn.premier = ""
    scn.premier = id_
  finsi
  scn.modifie = vrai
retourner id_

procedure SCENARIO_RETIRER(scn, id_)
  scn.actions[id_] = nul
  si scn.premier = id_
    scn.premier = ""
  finsi
  pour chaque k, a_ dans scn.actions
    si a_.ok = id_
      a_.ok = ""
    finsi
    si a_.ko = id_
      a_.ko = ""
    finsi
  suivant
  scn.modifie = vrai
retourner

fonction SCENARIO_IDS(scn)
  && identifiants des actions, triés (N1, N2… dans l'ordre de création)
  locale l_ = {}
  pour chaque k, a_ dans scn.actions
    inserer(l_, a_.id)
  suivant
  trier(l_, @ORDRE_ID)
retourner l_

fonction ORDRE_ID(x, y)
  locale nx = nombre(souschaine(x, 2))
  locale ny = nombre(souschaine(y, 2))
  si nx <> nul et ny <> nul
    retourner nx < ny
  finsi
retourner x < y

procedure SCENARIO_ENREGISTRER(scn, chemin)
  locale l_ = {}
  pour chaque id_ dans SCENARIO_IDS(scn)
    locale a_ = scn.actions[id_]
    inserer(l_, {id = a_.id, type = a_.type, params = a_.params, ok = a_.ok, ko = a_.ko, x = a_.x, y = a_.y})
  suivant
  locale doc = {format = "Action!", version = 1, nom = scn.nom, premier = scn.premier, ;
                depart = {x = scn.dx, y = scn.dy}, actions = l_}
  fichier.ecrire(chemin, json(doc))
  scn.chemin = chemin
  scn.modifie = faux
retourner

fonction SCENARIO_LIRE(chemin)
  && scénario lu dans un fichier .act ; erreur Lexis+ si le fichier n'en est pas un
  locale doc = dejson(fichier.lire(chemin))
  si doc = nul ou doc.format <> "Action!"
    erreur "« " + fichier.nom(chemin) + " » n'est pas un scénario Action! (.act)"
  finsi
  locale scn = SCENARIO_NOUVEAU()
  scn.nom = sisinon(doc.nom = nul, fichier.nom(chemin), doc.nom)
  scn.chemin = fichier.absolu(chemin)
  scn.premier = sisinon(doc.premier = nul, "", doc.premier)
  si doc.depart <> nul
    scn.dx = doc.depart.x
    scn.dy = doc.depart.y
  finsi
  pour chaque a_ dans sisinon(doc.actions = nul, {}, doc.actions)
    locale id_ = chaine(a_.id)
    scn.actions[id_] = {id = id_, type = a_.type, params = sisinon(a_.params = nul, {}, a_.params), ;
                       ok = sisinon(a_.ok = nul, "", a_.ok), ko = sisinon(a_.ko = nul, "", a_.ko), ;
                       x = sisinon(a_.x = nul, 0, a_.x), y = sisinon(a_.y = nul, 0, a_.y)}
    locale n = nombre(souschaine(id_, 2))
    si n <> nul et n > scn.compteur
      scn.compteur = n
    finsi
  suivant
  scn.modifie = faux
retourner scn

fonction RESUME_PARAMS(act)
  && sous-titre d'un nœud : premières valeurs des paramètres
  locale d_ = ACTION_DEF(act.type)
  locale morceaux = {}
  si d_ <> nul et d_.lib = nul
    pour chaque p dans d_.params
      locale v = act.params[p.nom]
      si v <> nul et chaine(v) <> ""
        inserer(morceaux, chaine(v))
      finsi
    suivant
  sinon
    pour chaque k, v dans act.params
      si type(v) <> "table" et chaine(v) <> ""
        inserer(morceaux, chaine(v))
      finsi
    suivant
  finsi
  locale s = joindre(morceaux, " · ")
  s = remplacertexte(s, car(10), " ")
  si longueur(s) > 38
    s = gauche(s, 37) + "…"
  finsi
retourner s

&&
&& Réglages : scénarios récents (dossier personnel, .action/reglages.json)
&&

fonction FICHIER_REGLAGES()
retourner fichier.joindre(fichier.dossierperso(), ".action", "reglages.json")

fonction REGLAGES()
  globale reglages_
  si reglages_ = nul
    reglages_ = {recents = {}}
    essayer
      locale r = dejson(fichier.lire(FICHIER_REGLAGES()))
      si r <> nul et r.recents <> nul
        reglages_.recents = r.recents
      finsi
    capturer e
    finessayer
  finsi
retourner reglages_

procedure RECENT_AJOUTER(chemin)
  locale r = REGLAGES()
  locale l_ = {chemin}
  pour chaque c dans r.recents
    si c <> chemin et #l_ < 10
      inserer(l_, c)
    finsi
  suivant
  r.recents = l_
  essayer
    fichier.creerdossier(fichier.dossier(FICHIER_REGLAGES()))
    fichier.ecrire(FICHIER_REGLAGES(), json(r))
  capturer e
  finessayer
retourner
