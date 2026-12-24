# hpcr 0.4.0 (24.12.2026)

* Menu Addins de RStudio : « HPC : configurer » (une fois, dans de petites fenêtres), « HPC : exécuter ce script » (le script ouvert, sans le modifier) et « HPC : récupérer les résultats ».
* hpc_run_file() et hpc_setup() : les mêmes fonctions, utilisables dans la console.
* Tous les fichiers créés ou modifiés par le calcul reviennent (plus besoin de dossier « resultats »). Les paquets chargés par le script sont détectés et installés sur la grappe.
* Les scripts .sh qui appellent sbatch (comme submit_slurm.sh) sont acceptés, avec leurs arguments.

# hpcr 0.3.0 (24.12.2026)

* hpc_this_script() : une ligne en haut de son propre script R l'envoie sur la grappe, le lance, attend, ramène les résultats et arrête le script ici. Sur la grappe, la ligne ne fait rien.
* hpc_launch() : par défaut, le projet est le dossier du fichier ouvert dans RStudio. Nouvelle option exclude, qui met de côté sur la grappe (sans effacer) d'anciens résultats.
* hpcr est installé automatiquement sur la grappe quand c'est nécessaire. Le paquet ssh n'est plus requis que sur l'ordinateur de l'utilisateur.

# hpcr 0.2.0 (23.12.2026)

* hpc_launch() : tout un projet en un appel (envoi dans un dossier daté, paquets R manquants installés sur la grappe, script Slurm écrit automatiquement ou commande personnelle, attente, retour des résultats).
* hpc_results() : récupérer les résultats du dernier lancement, même après avoir fermé R.
* hpc_template() : ouvre le modèle de script avec l'encadré VOS RÉGLAGES.

# hpcr 0.1.1 (23.12.2026)

* Correction : sous Windows, les commandes envoyées à la grappe utilisaient les guillemets de Windows, ce qui faisait échouer hpc_download(). Les guillemets sont maintenant toujours ceux de Linux.
* hpc_download() s'arrête avec un message clair si l'emballage ou la copie échoue, au lieu d'annoncer un succès.

# hpcr 0.1.0 (23.12.2026)

* Première version : configuration, connexion avec Duo, envoi, soumission Slurm, suivi, attente, rapatriement. Messages en français et en anglais britannique.
