# hpcr

Faire tourner du R sur un superordinateur de l'Alliance (Fir, Nibi, Rorqual) sans quitter RStudio : connexion avec la clé SSH et Duo, envoi d'un dossier, lancement du calcul, suivi et retour des résultats.

*Run R work on an Alliance cluster (Fir, Nibi, Rorqual) without leaving RStudio: SSH key and Duo login, upload, Slurm submission, monitoring and download. English below.*

Version 0.1.1 (23.12.2026), en test. Auteur : David Jan (Université de Fribourg). Licence : CC BY-NC 4.0.

## Avant de commencer (une seule fois)

1. Un compte de l'Alliance (CCDB) et Duo activé sur votre téléphone.
2. Une clé SSH sur votre ordinateur, avec sa partie publique (`id_ed25519.pub`) inscrite dans CCDB. Une clé par ordinateur.
3. Dans R (une seule fois) :

```r
install.packages("remotes")
remotes::install_github("takolin-666/HPC-R")
```

Sous Windows, un avertissement sur Rtools peut s'afficher : il est sans importance, hpcr ne contient pas de code à compiler.

## Utilisation

```r
library(hpcr)

# Une seule fois : vos réglages restent enregistrés sur cet ordinateur
hpc_config(
  user = "votre_identifiant",
  host = "fir.alliancecan.ca",
  account = "def-votre_groupe",
  email = "vous@universite.ch"
)

# Connexion : acceptez la notification Duo sur votre téléphone
hpc_connect()

# Envoyer un dossier (il arrive dans ~/hpcr/ sur la grappe)
hpc_upload("C:/mes/projets/etude")

# Lancer le calcul
hpc_submit("sbatch calcul.sh", dir = "~/hpcr/etude")

# Suivre, ou attendre la fin (un courriel arrive aussi à la fin)
hpc_status()
hpc_wait()

# Récupérer les résultats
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

Install with `remotes::install_github("takolin-666/HPC-R")`. Set up once with `hpc_config(user, host, account, email)`, then `hpc_connect()` (approve Duo on your phone), `hpc_upload()`, `hpc_submit()`, `hpc_status()` or `hpc_wait()`, `hpc_download()` and `hpc_disconnect()`. Messages follow the language of the R session, or `hpc_language("en")`. A connection idle for more than 15 minutes is reopened rather than reused, because a dead connection can crash RStudio.
