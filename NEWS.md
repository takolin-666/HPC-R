# hpcr 0.1.1 (23.12.2026)

* Correction : sous Windows, les commandes envoyées à la grappe utilisaient les guillemets de Windows, ce qui faisait échouer hpc_download(). Les guillemets sont maintenant toujours ceux de Linux.
* hpc_download() s'arrête avec un message clair si l'emballage ou la copie échoue, au lieu d'annoncer un succès.

# hpcr 0.1.0 (23.12.2026)

* Première version : configuration, connexion avec Duo, envoi, soumission Slurm, suivi, attente, rapatriement. Messages en français et en anglais britannique.
