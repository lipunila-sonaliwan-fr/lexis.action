&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Action! : catalogue des actions.
&&
&& Actions de base (tâches et tests) et actions ajoutées par les bibliothèques Lexis+
&& déposées dans le dossier lib de l'application (<nom>.lxb, avec <nom>.png : icône 32 x 32).
&&
&& Une bibliothèque d'action déclare obligatoirement :
&&   initialiser()        appelée une fois, à la première utilisation (ouverture de l'écran de
&&                        conception, ou première exécution de l'action dans un scénario) ;
&&                        renvoie 0 (erreur : action indisponible), 1 (test) ou 2 (tâche)
&&   parametres(liste)    affiche la saisie des paramètres, préremplie avec la liste reçue ;
&&                        renvoie la liste des paramètres (nul : saisie annulée)
&&   execute(liste)       effectue la tâche ou le test ; renvoie 1 (succès : sortie OK)
&&                        ou 0 (échec : sortie KO)
&& et peut déclarer libelle() (nom affiché) et description() (aide).
&&
&& Paramètres des actions de base : clés en majuscules (comme les identifiants Lexis+),
&& pour qu'un scénario relu (JSON) les retrouve à l'identique.

fonction PARAM(nom, libelle, genre, defaut, aide)
retourner {nom = majuscule(nom), libelle = libelle, genre = genre, defaut = sisinon(defaut = nul, "", defaut), ;
           aide = sisinon(aide = nul, "", aide)}

procedure ACT_DEF(c, id_, nature, libelle, glyphe, aide, params)
  locale d_ = {id = id_, nature = nature, libelle = libelle, glyphe = glyphe, aide = aide, params = params, ;
               icone = fichier.joindre(systeme.dossierprogramme(), "icones", id_ + ".png"), lib = nul}
  inserer(c.liste, d_)
  c.par[id_] = d_
retourner

fonction CATALOGUE()
  globale catalogue_
  si catalogue_ <> nul
    retourner catalogue_
  finsi
  locale c = {liste = {}, par = {}}
  && tâches
  ACT_DEF(c, "compresser", "tache", "Compresser", "⊞", ;
    "Crée une archive (.zip, .tar.gz, .tgz, .tar) d'un fichier ou d'un dossier. KO si la source est introuvable.", ;
    {PARAM("source", "Fichier ou dossier à compresser", "chemin"), PARAM("archive", "Archive à créer", "enregistrer", "", ".zip, .tar.gz…")})
  ACT_DEF(c, "decompresser", "tache", "Décompresser", "⊟", ;
    "Extrait une archive (.zip, .tar, .tar.gz, .gz) dans un dossier (créé au besoin).", ;
    {PARAM("archive", "Archive", "fichier"), PARAM("dossier", "Dossier de destination", "dossier")})
  ACT_DEF(c, "copier", "tache", "Copier", "❐", ;
    "Copie un fichier ou un dossier (récursivement). Si la destination est un dossier existant, la copie y est placée.", ;
    {PARAM("source", "Fichier ou dossier", "chemin"), PARAM("destination", "Destination", "chemin")})
  ACT_DEF(c, "deplacer", "tache", "Déplacer", "➜", ;
    "Déplace un fichier ou un dossier. Si la destination est un dossier existant, l'élément y est placé.", ;
    {PARAM("source", "Fichier ou dossier", "chemin"), PARAM("destination", "Destination", "chemin")})
  ACT_DEF(c, "renommer", "tache", "Renommer", "✎", ;
    "Renomme un fichier ou un dossier, sans le changer de dossier.", ;
    {PARAM("chemin", "Fichier ou dossier", "chemin"), PARAM("nom", "Nouveau nom", "texte")})
  ACT_DEF(c, "supprimer", "tache", "Effacer", "✖", ;
    "Efface un fichier ou un dossier (avec son contenu). KO s'il n'existe pas.", ;
    {PARAM("chemin", "Fichier ou dossier", "chemin")})
  ACT_DEF(c, "creerdossier", "tache", "Créer un dossier", "⊕", ;
    "Crée un dossier (et ses dossiers parents).", ;
    {PARAM("dossier", "Dossier", "dossier")})
  ACT_DEF(c, "ecrire", "tache", "Écrire dans un fichier", "✍", ;
    "Écrit un texte dans un fichier : le remplace, ou l'ajoute à la fin.", ;
    {PARAM("fichier", "Fichier", "enregistrer"), PARAM("texte", "Texte", "multiligne"), PARAM("mode", "Mode", "choix:remplacer|ajouter", "remplacer")})
  ACT_DEF(c, "message", "tache", "Afficher un message", "✉", ;
    "Affiche un message et attend sa fermeture.", ;
    {PARAM("texte", "Message", "multiligne"), PARAM("titre", "Titre", "texte", "Action!"), ;
     PARAM("icone", "Icône", "choix:information|attention|stop|question", "information")})
  ACT_DEF(c, "commande", "tache", "Lancer une commande", "›", ;
    "Exécute une commande du système ; OK si son code de retour est 0.", ;
    {PARAM("commande", "Commande", "texte")})
  ACT_DEF(c, "attendre", "tache", "Attendre", "◷", ;
    "Attend le nombre de secondes indiqué (la fenêtre reste réactive).", ;
    {PARAM("secondes", "Secondes", "nombre", "1")})
  && tests
  ACT_DEF(c, "fichierexiste", "test", "Si le fichier existe", "?", ;
    "OK si le fichier existe, KO sinon.", {PARAM("chemin", "Fichier", "fichier")})
  ACT_DEF(c, "dossierexiste", "test", "Si le dossier existe", "▭", ;
    "OK si le dossier existe, KO sinon.", {PARAM("chemin", "Dossier", "dossier")})
  ACT_DEF(c, "confirmation", "test", "Si confirmation", "✔", ;
    "Pose une question : OK si l'utilisateur confirme, KO s'il annule.", ;
    {PARAM("question", "Question", "multiligne", "Continuer ?")})
  ACT_DEF(c, "fichiercontient", "test", "Si le fichier contient", "∋", ;
    "OK si le fichier contient le texte (sans distinction de casse si demandé).", ;
    {PARAM("fichier", "Fichier", "fichier"), PARAM("texte", "Texte cherché", "texte"), ;
     PARAM("casse", "Casse", "choix:indifférente|respectée", "indifférente")})
  ACT_DEF(c, "dossiervide", "test", "Si le dossier est vide", "∅", ;
    "OK si le dossier existe et ne contient rien, KO sinon.", {PARAM("dossier", "Dossier", "dossier")})
  catalogue_ = c
retourner c

fonction ACTION_DEF(type_)
  locale c = CATALOGUE()
  locale d_ = c.par[type_]
  si d_ = nul et commencepar(type_, "lib:")
    d_ = LIB_ENTREE(souschaine(type_, 5))
  finsi
retourner d_

fonction COULEUR_NATURE(nature)
  faire cas
  cas nature = "test"
    retourner "#8B5CF6"
  cas nature = "tache"
    retourner "#3B82F6"
  cas nature = "erreur"
    retourner "#6B7280"
  fincas
retourner "#0EA5A4"

fonction COULEUR_ETAT(etat_)
  faire cas
  cas etat_ = "encours"
    retourner "#F59E0B"
  cas etat_ = "ok"
    retourner "#16A34A"
  cas etat_ = "ko"
    retourner "#DC2626"
  fincas
retourner nul

&&
&& Bibliothèques d'actions (lib/<nom>.lxb)
&&

fonction LIBS()
  && {nom -> entrée} ; la liste des fichiers est lue une fois par session
  globale libs_
  si libs_ = nul
    libs_ = {liste = {}, par = {}}
    locale l_ = {}
    essayer
      l_ = bibliotheques()
    capturer e
      l_ = {}
    finessayer
    pour chaque b dans l_
      locale d_ = {id = "lib:" + minuscule(b.nom), nature = "?", libelle = b.nom, glyphe = "◆", ;
                   aide = "Action ajoutée par la bibliothèque " + b.nom + ".lxb.", params = {}, ;
                   icone = b.icone, lib = b.nom, chemin = b.chemin, init = nul, paquet_ = nul, message = ""}
      inserer(libs_.liste, d_)
      libs_.par[minuscule(b.nom)] = d_
    suivant
  finsi
retourner libs_

fonction LIB_ENTREE(nom)
retourner LIBS().par[minuscule(nom)]

fonction LIB_INITIALISER(d_)
  && Appelle initialiser() une fois par session ; renvoie vrai si l'action est utilisable.
  si d_.init <> nul
    retourner d_.nature = "tache" ou d_.nature = "test"
  finsi
  d_.init = vrai
  essayer
    d_.paquet_ = paquet(d_.lib)
    locale r = d_.paquet_.initialiser()
    faire cas
    cas r = 1
      d_.nature = "test"
    cas r = 2
      d_.nature = "tache"
    autrement
      d_.nature = "erreur"
      d_.message = "initialiser() a renvoyé " + chaine(r)
    fincas
    essayer
      locale lib_ = d_.paquet_.libelle()
      si lib_ <> nul et lib_ <> ""
        d_.libelle = lib_
      finsi
    capturer e2
    finessayer
    essayer
      locale aide_ = d_.paquet_.description()
      si aide_ <> nul et aide_ <> ""
        d_.aide = aide_
      finsi
    capturer e3
    finessayer
  capturer e
    d_.nature = "erreur"
    d_.message = chaine(e)
  finessayer
retourner d_.nature = "tache" ou d_.nature = "test"

procedure LIBS_INITIALISER
  && ouverture de l'écran de conception : toutes les bibliothèques (nature pour la palette)
  pour chaque d_ dans LIBS().liste
    LIB_INITIALISER(d_)
  suivant
retourner

fonction LIB_PARAMETRES(d_, params)
  && saisie des paramètres par la bibliothèque ; nul si annulée ou impossible
  si non LIB_INITIALISER(d_)
    ui.alerte("La bibliothèque « " + d_.lib + " » n'est pas utilisable : " + d_.message, "attention", "Action!")
    retourner nul
  finsi
  locale r = nul
  essayer
    r = d_.paquet_.parametres(copier(params))
  capturer e
    ui.alerte("parametres() de « " + d_.lib + " » : " + chaine(e), "attention", "Action!")
    retourner nul
  finessayer
retourner r

fonction LIB_EXECUTER(d_, params)
  si non LIB_INITIALISER(d_)
    retourner {ok = faux, message = "bibliothèque « " + d_.lib + " » indisponible : " + d_.message}
  finsi
  locale r = d_.paquet_.execute(params)
locale reussi = faux
  si type(r) = type(1)
    reussi = r = 1
  sinonsi r = vrai
    reussi = vrai
  finsi
retourner {ok = reussi, message = "execute() = " + chaine(r)}

&&
&& Variables des paramètres : {date} {heure} {perso} {temp} {scenario} {nom}
&&

fonction CONTEXTE(scn)
  locale dossier_ = sisinon(scn.chemin = nul ou scn.chemin = "", fichier.courant(), fichier.dossier(scn.chemin))
retourner {date_ = systeme.date("%Y-%m-%d"), heure_ = systeme.date("%H-%M-%S"), perso = fichier.dossierperso(), ;
           temp = fichier.dossiertemp(), scenario = dossier_, nom = scn.nom}

fonction SUBST(v, ctx)
  si type(v) <> "chaine" ou non contient(v, "{")
    retourner v
  finsi
  locale s = v
  s = remplacertexte(s, "{date}", ctx.date_)
  s = remplacertexte(s, "{heure}", ctx.heure_)
  s = remplacertexte(s, "{perso}", ctx.perso)
  s = remplacertexte(s, "{temp}", ctx.temp)
  s = remplacertexte(s, "{scenario}", ctx.scenario)
  s = remplacertexte(s, "{nom}", ctx.nom)
retourner s

fonction PARAMS_RESOLUS(params, ctx)
  locale r = {}
  si params = nul
    retourner r
  finsi
  pour chaque k, v dans params
    r[k] = SUBST(v, ctx)
  suivant
retourner r

&&
&& Exécution d'une action : {ok, message}
&&

fonction ACTION_EXECUTER(act, ctx)
  locale d_ = ACTION_DEF(act.type)
  si d_ = nul
    retourner {ok = faux, message = "action inconnue : " + act.type}
  finsi
  locale pr = PARAMS_RESOLUS(act.params, ctx)
  locale res = nul
  essayer
    si d_.lib <> nul
      res = LIB_EXECUTER(d_, pr)
    sinon
      res = BASE_EXECUTER(act.type, pr)
    finsi
  capturer e
    res = {ok = faux, message = chaine(e)}
  finessayer
retourner res

fonction VERS_DOSSIER(source, destination)
  && destination dans un dossier existant : on y place l'élément sous son nom
  si fichier.estdossier(destination)
    retourner fichier.joindre(destination, fichier.nom(source))
  finsi
retourner destination

fonction NON_VIDE(v)
retourner v <> nul et rogner(chaine(v)) <> ""

fonction BASE_EXECUTER(t, pr)
  faire cas
  cas t = "compresser"
    si non fichier.existe(pr.source)
      retourner {ok = faux, message = "introuvable : " + pr.source}
    finsi
    locale n = archive.compresser(pr.source, pr.archive)
    retourner {ok = fichier.existe(pr.archive), message = chaine(n) + " élément(s) → " + pr.archive}
  cas t = "decompresser"
    si non fichier.estfichier(pr.archive)
      retourner {ok = faux, message = "archive introuvable : " + pr.archive}
    finsi
    fichier.creerdossier(pr.dossier)
    locale l_ = archive.extraire(pr.archive, pr.dossier)
    retourner {ok = vrai, message = chaine(#l_) + " fichier(s) extrait(s) dans " + pr.dossier}
  cas t = "copier"
    si non fichier.existe(pr.source)
      retourner {ok = faux, message = "introuvable : " + pr.source}
    finsi
    locale dst = VERS_DOSSIER(pr.source, pr.destination)
    fichier.copier(pr.source, dst)
    retourner {ok = fichier.existe(dst), message = pr.source + " → " + dst}
  cas t = "deplacer"
    si non fichier.existe(pr.source)
      retourner {ok = faux, message = "introuvable : " + pr.source}
    finsi
    locale dst2 = VERS_DOSSIER(pr.source, pr.destination)
    fichier.deplacer(pr.source, dst2)
    retourner {ok = fichier.existe(dst2), message = pr.source + " → " + dst2}
  cas t = "renommer"
    si non fichier.existe(pr.chemin) ou non NON_VIDE(pr.nom)
      retourner {ok = faux, message = "introuvable ou nom vide : " + pr.chemin}
    finsi
    locale dst3 = fichier.joindre(fichier.dossier(pr.chemin), pr.nom)
    fichier.deplacer(pr.chemin, dst3)
    retourner {ok = fichier.existe(dst3), message = pr.chemin + " → " + dst3}
  cas t = "supprimer"
    si non NON_VIDE(pr.chemin) ou non fichier.existe(pr.chemin)
      retourner {ok = faux, message = "introuvable : " + pr.chemin}
    finsi
    fichier.supprimer(pr.chemin)
    retourner {ok = non fichier.existe(pr.chemin), message = "effacé : " + pr.chemin}
  cas t = "creerdossier"
    fichier.creerdossier(pr.dossier)
    retourner {ok = fichier.estdossier(pr.dossier), message = pr.dossier}
  cas t = "ecrire"
    locale txt = sisinon(pr.texte = nul, "", pr.texte)
    si pr.mode = "ajouter"
      fichier.ajouter(pr.fichier, txt + car(10))
    sinon
      fichier.ecrire(pr.fichier, txt)
    finsi
    retourner {ok = vrai, message = pr.fichier}
  cas t = "message"
    ui.alerte(sisinon(pr.texte = nul, "", pr.texte), sisinon(NON_VIDE(pr.icone), pr.icone, "information"), ;
              sisinon(NON_VIDE(pr.titre), pr.titre, "Action!"))
    retourner {ok = vrai, message = "message affiché"}
  cas t = "commande"
    locale code_ = systeme.executer(pr.commande)
    retourner {ok = code_ = 0, message = "code de retour " + chaine(code_)}
  cas t = "attendre"
    locale sec = nombre(pr.secondes)
    si sec = nul
      sec = 1
    finsi
    systeme.attendre(sec)
    retourner {ok = vrai, message = chaine(sec) + " s"}
  cas t = "fichierexiste"
    retourner {ok = fichier.estfichier(pr.chemin), message = pr.chemin}
  cas t = "dossierexiste"
    retourner {ok = fichier.estdossier(pr.chemin), message = pr.chemin}
  cas t = "confirmation"
    retourner {ok = ui.confirmer(sisinon(pr.question = nul, "Continuer ?", pr.question), "question"), message = "réponse"}
  cas t = "fichiercontient"
    si non fichier.estfichier(pr.fichier)
      retourner {ok = faux, message = "introuvable : " + pr.fichier}
    finsi
    locale contenu = fichier.lire(pr.fichier)
    locale cherche = sisinon(pr.texte = nul, "", pr.texte)
    si pr.casse <> "respectée"
      contenu = minuscule(contenu)
      cherche = minuscule(cherche)
    finsi
    retourner {ok = contient(contenu, cherche), message = pr.fichier}
  cas t = "dossiervide"
    si non fichier.estdossier(pr.dossier)
      retourner {ok = faux, message = "dossier introuvable : " + pr.dossier}
    finsi
    locale contenu2 = fichier.liste(pr.dossier)
    retourner {ok = #contenu2 = 0, message = pr.dossier}
  fincas
retourner {ok = faux, message = "action inconnue : " + t}
