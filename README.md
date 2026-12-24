# hpcr

Faire tourner du R sur un superordinateur de l'Alliance (Fir, Nibi, Rorqual) sans quitter RStudio : connexion avec la clé SSH et Duo, envoi d'un dossier, lancement du calcul, suivi et retour des résultats.

*Run R work on an Alliance cluster (Fir, Nibi, Rorqual) without leaving RStudio: SSH key and Duo login, upload, Slurm submission, monitoring and download. English below.*

Version 0.4.0 (24.12.2026), en test. Auteur : David Jan (Université de Fribourg). Licence : CC BY-NC 4.0.

## Avant de commencer (une seule fois)

1. Un compte de l'Alliance (CCDB) et Duo activé sur votre téléphone.
2. Une clé SSH sur votre ordinateur, avec sa partie publique (`id_ed25519.pub`) inscrite dans CCDB. Une clé par ordinateur.
3. Dans R (une seule fois) :

```r
install.packages(c("remotes", "ssh"))
remotes::install_github("takolin-666/HPC-R")
```

Sous Windows, un avertissement sur Rtools peut s'afficher : il est sans importance, hpcr ne contient pas de code à compiler.

## Utilisation : depuis le menu de RStudio (le plus simple)

1. **Une seule fois** : menu **Addins**, puis **HPC : configurer**. De petites fenêtres demandent l'identifiant, la grappe, le compte Slurm et le courriel.
2. **Ouvrez votre script R**, tel quel, sans rien y changer.
3. Menu **Addins**, puis **HPC : exécuter ce script**. On vous demande la durée, la mémoire et le nombre de coeurs (les dernières valeurs sont proposées), puis Duo sur le téléphone.

Le dossier du script est envoyé sur la grappe, le script y tourne, et **tous les fichiers qu'il crée ou modifie** reviennent dans un dossier `hpc_AAAAMMJJ_HHMMSS` à côté de lui. Les paquets que le script charge (`library()`, `require()`, `pkg::`) sont installés sur la grappe s'ils manquent. Si vous fermez RStudio pendant le calcul : **Addins**, **HPC : récupérer les résultats**.

Astuce : **Tools**, **Modify Keyboard Shortcuts**, chercher « HPC » pour donner un raccourci clavier à « exécuter ce script ».

Un script de lancement `.sh` qui appelle lui-même `sbatch` (comme `submit_slurm.sh`) s'utilise de la même façon : une fenêtre demande ses arguments.

Seule condition : le script utilise des chemins relatifs à son dossier (`"donnees/fichier.csv"`), pas `C:/...`.

## Utilisation : une ligne dans votre propre script

Ajoutez ces deux lignes en haut de **votre** script R, puis lancez-le avec le bouton **Source** de RStudio (Ctrl+Maj+S) :

```r
library(hpcr)
hpc_this_script(time = "12:00:00", memory = "8G", packages = c("mirt"))

# ... la suite de votre script, inchangée ...
```

Sur votre ordinateur, cette ligne envoie le dossier du script sur la grappe, y lance le script, attend la fin, ramène le dossier `resultats` dans un dossier `hpc_AAAAMMJJ_HHMMSS` à côté du script, puis arrête le script ici. Sur la grappe, la même ligne ne fait rien : le script continue et calcule. Réglages du compte une seule fois avant : `hpc_config(user = ..., account = ..., email = ...)`.

## Utilisation : un projet qui a déjà son script Slurm

Ouvrez n'importe quel fichier du projet dans RStudio, puis dans la console :

```r
hpcr::hpc_launch(
  command = "bash submit_slurm.sh run_pilot20 20",
  results = "run_pilot20/analysis_v21",
  exclude = "run_pilot20/analysis_v21"
)
```

Le projet est le dossier du fichier ouvert. `exclude` met de côté sur la grappe (sans rien effacer) d'anciens résultats envoyés avec le projet.

## Utilisation : le plus simple

```r
hpcr::hpc_template()
```

Un script modèle s'ouvre dans RStudio. Remplissez l'encadré **VOS RÉGLAGES** en haut (identifiant, compte, dossier du projet, script R principal, durée, mémoire, paquets), puis **Ctrl+A** et **Ctrl+Entrée**. Le projet est envoyé dans un dossier daté sur la grappe, lancé, attendu, et les résultats reviennent dans le projet (`hpc_AAAAMMJJ_HHMMSS`). Si vous fermez R pendant le calcul : `library(hpcr)` puis `hpc_results()`.

Votre script R n'a besoin d'aucune modification, à une condition : utiliser des chemins relatifs au dossier du projet (`"donnees/fichier.csv"`) et écrire ses résultats dans un dossier (par défaut `resultats`).

## Utilisation : fonction par fonction

```r
library(hpcr)

# Une seule fois : vos réglages restent enregistrés sur cet ordinateur
hpc_config(
  user = "votre_identifiant",
  host = "fir.alliancecan.ca",
  account = "def-votre_groupe",
  email = "vous@universite.ch"
)

# Tout en une fois
hpc_launch("C:/mes/projets/etude", script = "analyse.R",
           time = "12:00:00", memory = "8G", packages = c("mirt"))

# Ou pas à pas
hpc_connect()
hpc_upload("C:/mes/projets/etude")
hpc_submit("sbatch calcul.sh", dir = "~/hpcr/etude")
hpc_status()
hpc_wait()
hpc_download("~/hpcr/etude/resultats", "C:/mes/projets/etude")
hpc_disconnect()
```

Autres fonctions : `hpc_run()` lance une commande quelconque sur la grappe, `hpc_jobs()` liste les tâches soumises, `hpc_language("fr")` ou `hpc_language("en")` change la langue des messages.

### Bon à savoir

- Chaque commande charge d'abord les modules (par défaut `StdEnv/2023` et `r/4.5.0`), le compte Slurm et l'adresse de courriel. Changez-les avec `hpc_config(modules = ...)`.
- Une connexion restée inactive plus de 15 minutes est rouverte (nouvelle validation Duo) plutôt que réutilisée : une connexion morte peut faire planter RStudio. Réglage : `options(hpcr.idle = 1800)`.
- Les dossiers synchronisés par OneDrive arrivent en lecture seule sur la grappe : `hpc_upload()` corrige les droits.
- Sous Windows, la clé est cherchée dans `C:/Users/<vous>/.ssh/id_ed25519`, pas dans Documents.

## Exemple : le pilote IRW sur Fir

```r
library(hpcr)
hpc_connect()
hpc_submit(
  "bash submit_slurm.sh run_pilot20 20",
  dir = "~/irw/IRW_cluster_V21"
)
hpc_wait()
hpc_download(
  "~/irw/IRW_cluster_V21/run_pilot20/analysis_v21",
  "C:/Users/moi/IRW/Pilote v01/resultats_fir"
)
```

## English

Install with `remotes::install_github("takolin-666/HPC-R")`. The easiest way: `hpcr::hpc_template()` opens a template script: fill in its settings box, then run it all (`hpc_launch()` sends, runs, waits and brings the results back). Set up once with `hpc_config(user, host, account, email)`, then `hpc_connect()` (approve Duo on your phone), `hpc_upload()`, `hpc_submit()`, `hpc_status()` or `hpc_wait()`, `hpc_download()` and `hpc_disconnect()`. Messages follow the language of the R session, or `hpc_language("en")`. A connection idle for more than 15 minutes is reopened rather than reused, because a dead connection can crash RStudio.
