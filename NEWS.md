# hpcr 0.2.0 (23.12.2026)

* hpc_launch() : tout un projet en un appel (envoi dans un dossier daté, paquets R manquants installés sur la grappe, script Slurm écrit automatiquement ou commande personnelle, attente, retour des résultats).
* hpc_results() : récupérer les résultats du dernier lancement, même après avoir fermé R.
* hpc_template() : ouvre le modèle de script avec l'encadré VOS RÉGLAGES.

# hpcr 0.1.1 (23.12.2026)

* Correction : sous Windows, les commandes envoyées à la grappe utilisaient les guillemets de Windows, ce qui faisait échouer hpc_download(). Les guillemets sont maintenant toujours ceux de Linux.
* hpc_download() s'arrête avec un message clair si l'emballage ou la copie échoue, au lieu d'annoncer un succès.

# hpcr 0.1.0 (23.12.2026)

* Première version : configuration, connexion avec Duo, envoi, soumission Slurm, suivi, attente, rapatriement. Messages en français et en anglais britannique.
