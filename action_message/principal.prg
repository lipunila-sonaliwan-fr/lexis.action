&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Bibliothèque d'action « message » pour Action! (exemple).
&&
&& Générée avec le type « Bibliothèque Lexis+ » : distribution/lib/message.lxb, à copier
&& avec message.png (icône 32 × 32) dans le dossier lib d'Action!.
&&
&& Procédures attendues par Action! :
&&   INITIALISER()       0 : erreur, 1 : test, 2 : tâche (appelée une fois par session)
&&   PARAMETRES(liste)   saisie des paramètres ; renvoie la liste (nul : annulé)
&&   EXECUTE(liste)      1 : succès (sortie OK), 0 : échec (sortie KO)
&& et, facultatives : LIBELLE() (nom dans la palette), DESCRIPTION() (aide).

fonction INITIALISER()
  && ici, une bibliothèque d'envoi de courriel demanderait par exemple le serveur SMTP
  && une fois pour toute la session
retourner 2

fonction LIBELLE()
retourner "Message (bibliothèque)"

fonction DESCRIPTION()
retourner "Exemple de bibliothèque lib/message.lxb : affiche un message ; KO si le texte est vide."

fonction PARAMETRES(liste)
  locale ui_ = paquet("interface")
  locale texte = ui_.demander("Texte du message :", sisinon(liste = nul ou liste.texte = nul, "", liste.texte))
  si texte = nul
    retourner nul
  finsi
  locale titre = ui_.demander("Titre de la fenêtre :", sisinon(liste = nul ou liste.titre = nul, "Action!", liste.titre))
  si titre = nul
    retourner nul
  finsi
retourner {texte = texte, titre = titre}

fonction EXECUTE(liste)
  si liste = nul ou liste.texte = nul ou liste.texte = ""
    retourner 0
  finsi
  paquet("interface").alerte(liste.texte, "information", sisinon(liste.titre = nul, "Action!", liste.titre))
retourner 1
