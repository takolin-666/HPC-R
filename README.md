# hpcr

Faire tourner du R sur un superordinateur de l'Alliance (Fir, Nibi, Rorqual) sans quitter RStudio : connexion avec la clé SSH et Duo, envoi d'un dossier, lancement du calcul, suivi et retour des résultats.

*Run R work on an Alliance cluster (Fir, Nibi, Rorqual) without leaving RStudio: SSH key and Duo login, upload, Slurm submission, monitoring and download. English below.*

Version 0.2.0 (23.12.2026), en test. Auteur : David Jan (Université de Fribourg). Licence : CC BY-NC 4.0.

## Avant de commencer (une seule fois)

1. Un compte de l'Alliance (CCDB) et Duo activé sur votre téléphone.
2. Une clé SSH sur votre ordinateur, avec sa partie publique (`id_ed25519.pub`) inscrite dans CCDB. Une clé par ordinateur.
3. Dans R (une seule fois) :

```r
install.packages("remotes")
remotes::install_github("takolin-666/HPC-R")
```

Sous Windows, un avertissement sur Rtools peut s'afficher : il est sans importance, hpcr ne contient pas de code à compiler.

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
