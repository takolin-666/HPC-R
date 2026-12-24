# hpcr : votre script R sur un superordinateur, en un clic

*Run your own R script on an Alliance supercomputer with one click from RStudio. [English below](#english).*

Version 0.4.0 (24.12.2026), en test · Windows, macOS et Linux · Licence CC BY-NC 4.0

---

## 1. Ce que fait hpcr

Un calcul R qui prend des jours sur votre ordinateur peut prendre quelques heures sur un superordinateur de l'Alliance de recherche numérique du Canada (Fir, Nibi, Rorqual). D'habitude, il faut pour cela apprendre un terminal Linux et des commandes de connexion, de transfert et de file d'attente.

**hpcr supprime tout cela.** Vous ouvrez votre script R dans RStudio, vous cliquez sur **Addins**, puis **HPC : exécuter ce script**. Le script part sur le superordinateur, y tourne, et ses résultats reviennent à côté de lui sur votre ordinateur. **Votre script n'est pas modifié** : il marche toujours aussi chez vous.

<picture><img src="man/figures/schema.svg" alt="Votre ordinateur envoie le dossier au superordinateur, qui renvoie les résultats"></picture>

Ce que hpcr fait à votre place :

- la connexion sécurisée (clé SSH et validation Duo sur le téléphone),
- l'envoi du dossier du script et de ses données,
- l'installation des paquets R dont le script a besoin,
- la mise en file d'attente du calcul et son suivi,
- un courriel à la fin du calcul,
- le retour de **tous les fichiers créés ou modifiés** par le script.

---

## 2. Installer et utiliser

### Ce qu'il vous faut (une seule fois)

1. **Un compte de l'Alliance** (sur [ccdb.alliancecan.ca](https://ccdb.alliancecan.ca)), rattaché au groupe d'un chercheur principal, avec **Duo** activé sur votre téléphone.
2. **Une clé SSH** inscrite dans votre compte. Dans un terminal (PowerShell sous Windows, Terminal sous macOS) :
   ```
   ssh-keygen -t ed25519
   ```
   Appuyez trois fois sur Entrée. Ouvrez ensuite le fichier `id_ed25519.pub` (dans le dossier `.ssh` de votre dossier personnel), copiez son contenu, et collez-le dans CCDB, rubrique des clés SSH. Comptez une heure avant qu'elle soit active.
3. **R et RStudio** à jour.

### Étape 1 : installer hpcr (une seule fois)

Collez ces deux lignes dans la **Console** de RStudio, puis appuyez sur Entrée :

```r
install.packages(c("remotes", "ssh"))
remotes::install_github("takolin-666/HPC-R")
```

Un message sur **Rtools** peut s'afficher : ignorez-le. L'installation se termine par `DONE (hpcr)`. **Redémarrez RStudio.**

### Étape 2 : configurer (une seule fois)

Cliquez sur **Addins**, puis **HPC : configurer**.

<picture><img src="man/figures/addins.svg" alt="Le menu Addins de RStudio et ses trois lignes HPC"></picture>

De petites fenêtres demandent, l'une après l'autre :

| Fenêtre | Exemple |
|---|---|
| Langue | `fr` ou `en` |
| Identifiant de l'Alliance | `jdupont` |
| Grappe | `fir.alliancecan.ca` |
| Compte Slurm du groupe | `def-nomduchercheur` |
| Courriel de fin de calcul | `prenom.nom@universite.ch` |

C'est enregistré sur votre ordinateur. Pour changer plus tard, relancez **HPC : configurer** : vos valeurs actuelles sont proposées.

### Étape 3 : exécuter un script (à chaque fois)

1. Ouvrez votre script R dans RStudio.
2. **Addins**, puis **HPC : exécuter ce script**.
3. Trois fenêtres demandent la **durée maximale**, la **mémoire** et le **nombre de coeurs**. Les dernières valeurs sont proposées : souvent, Entrée suffit.

   <picture><img src="man/figures/fenetre.svg" alt="Une des petites fenêtres : la durée maximale"></picture>

4. Validez **Duo** sur votre téléphone.
5. La Console affiche l'avancement toutes les 30 secondes. À la fin, les résultats sont dans un dossier `hpc_` daté, à côté du script :

<picture><img src="man/figures/resultats.svg" alt="Les résultats arrivent dans un dossier hpc_ daté, à côté du script"></picture>

### Bon à savoir

- **Chemins** : le script doit lire ses fichiers par des chemins relatifs à son dossier (`"donnees/reponses.csv"`), pas `"C:/Users/..."`.
- **Combien demander ?** Une durée trop courte arrête le calcul, une durée trop longue le fait attendre plus longtemps dans la file. Pour commencer, doublez la durée observée sur votre ordinateur. Plusieurs coeurs ne servent que si le script calcule en parallèle (`parallel`, `future`, `foreach`...).
- **RStudio fermé pendant le calcul ?** Le calcul continue. Rouvrez RStudio, puis **Addins**, **HPC : récupérer les résultats**.
- **Raccourci clavier** : **Tools**, **Modify Keyboard Shortcuts**, cherchez « HPC ».
- **Un projet avec son propre script de lancement `.sh`** (qui appelle `sbatch`) : ouvrez ce fichier `.sh` et faites de même. Une fenêtre demande ses arguments.
- **Le superordinateur ne répond pas** (`Timeout connecting`) : il est peut-être en maintenance. Vérifiez sur [status.alliancecan.ca](https://status.alliancecan.ca).

---

## 3. La technique (pour les curieux)

Tout ce qui précède s'appuie sur des fonctions R, utilisables aussi dans la console ou dans un script.

| Fonction | Rôle |
|---|---|
| `hpc_setup()` | La configuration en petites fenêtres (menu Addins). |
| `hpc_config(user, host, account, email, modules, keyfile)` | La même chose, en une ligne. |
| `hpc_run_file(file, time, memory, cores)` | Exécute un script sur la grappe (menu Addins). |
| `hpc_this_script(time, memory, packages)` | En haut d'un script : il part sur la grappe quand on clique sur **Source**, et ne fait rien une fois sur la grappe. |
| `hpc_launch(project, script, command, results, exclude)` | Envoi, soumission, attente et retour d'un projet entier. |
| `hpc_results()` | Ramène les résultats du dernier calcul lancé. |
| `hpc_template()` | Ouvre un script modèle à remplir (ancienne méthode). |
| `hpc_connect()`, `hpc_disconnect()` | Ouvre ou ferme la connexion (clé SSH et Duo). |
| `hpc_upload()`, `hpc_download()` | Transfert de dossiers. |
| `hpc_submit()`, `hpc_status()`, `hpc_wait()`, `hpc_jobs()` | Soumission et suivi des tâches Slurm. |
| `hpc_run()` | Lance une commande quelconque sur la grappe. |
| `hpc_language("fr")` | Langue des messages (`fr` ou `en`). |

Comment ça marche :

- La connexion utilise le paquet R `ssh` (libssh), avec la clé `~/.ssh/id_ed25519` (sous Windows : `C:/Users/<vous>/.ssh`) et le dialogue Duo. Une connexion inactive depuis plus de 15 minutes est rouverte plutôt que réutilisée, car une connexion morte peut faire planter RStudio (`options(hpcr.idle = 1800)` pour changer ce délai).
- Le dossier du script est copié dans `~/hpcr/<nom>_<date>` sur la grappe. Un script Slurm (`hpcr_job.sh`) charge les modules (par défaut `StdEnv/2023` et `r/4.5.0`) et lance `Rscript`. Le compte Slurm et le courriel passent par `SBATCH_ACCOUNT` et `SBATCH_MAIL_USER`.
- Les paquets appelés par `library()`, `require()` ou `paquet::` sont installés dans la bibliothèque personnelle de la grappe, depuis le nœud de connexion (les nœuds de calcul n'ont pas Internet).
- Au retour, tous les fichiers plus récents que le début du calcul sont empaquetés (`tar`), téléchargés et décompressés dans `hpc_<date>`. Rien n'est effacé, ni sur la grappe ni chez vous.
- Les dossiers synchronisés par OneDrive arrivent en lecture seule sur la grappe : hpcr corrige les droits.
- Code testé automatiquement sous Windows, macOS et Linux (GitHub Actions). Historique des versions : [NEWS.md](NEWS.md).

Exemple, le pilote IRW (20 matrices de réponses, sur Fir), lancé depuis la console :

```r
hpcr::hpc_launch(
  project = "C:/Users/moi/IRW/IRW_cluster_V21",
  command = "bash submit_slurm.sh run_pilot20 20",
  results = "run_pilot20/analysis_v21",
  exclude = "run_pilot20/analysis_v21"
)
```

---

## 4. Contact

**David Jan**
Université de Fribourg, PLEMOS Lab
[david.jan@unifr.ch](mailto:david.jan@unifr.ch)

Une question, un problème ? Écrivez-moi, ou ouvrez une [issue](https://github.com/takolin-666/HPC-R/issues) sur ce dépôt.

---

## English

**What it does.** hpcr runs your own R script on a Digital Research Alliance of Canada supercomputer (Fir, Nibi, Rorqual) from RStudio, with one click, and brings every file it creates back next to the script. Your script is left unchanged.

**Install once.** You need an Alliance account with Duo, and an SSH key registered in CCDB (`ssh-keygen -t ed25519`, then paste the `.pub` file into CCDB). In the RStudio console:

```r
install.packages(c("remotes", "ssh"))
remotes::install_github("takolin-666/HPC-R")
```

Restart RStudio, then **Addins**, **HPC : configurer** (username, cluster, Slurm account, email).

**Use.** Open your R script, then **Addins**, **HPC : exécuter ce script**. Give the maximum duration, memory and number of cores, approve Duo on your phone, and wait. Results arrive in a dated `hpc_` folder next to the script. If RStudio was closed in the meantime: **Addins**, **HPC : récupérer les résultats**. The script must use paths relative to its own folder. Messages follow the language of the R session, or `hpc_language("en")`.

**Contact.** David Jan, University of Fribourg, PLEMOS Lab, [david.jan@unifr.ch](mailto:david.jan@unifr.ch).
