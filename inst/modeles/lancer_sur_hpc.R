# =====================================================================
# Lancer un projet R sur un superordinateur de l'Alliance, avec hpcr
# Modèle de script, version 0.2.0 (23.12.2026)
#
# 1. Remplir l'encadré VOS RÉGLAGES (et seulement lui).
# 2. Dans RStudio : Ctrl+A, puis Ctrl+Entrée.
# 3. Duo : taper 1 dans la petite fenêtre, puis accepter sur le
#    téléphone.
#
# Le projet est envoyé dans un nouveau dossier daté, lancé, attendu,
# puis les résultats reviennent dans le projet, dans un dossier
# hpc_AAAAMMJJ_HHMMSS. On peut relancer autant de fois que voulu.
# Si on ferme RStudio pendant le calcul : relancer plus tard
# seulement les deux lignes « library(hpcr) » et « hpc_results() ».
# =====================================================================


# #####################################################################
# ##                                                                 ##
# ##   VOS RÉGLAGES                                                  ##
# ##                                                                 ##
# #####################################################################

# --- Votre compte (une fois pour toutes) ------------------------------

identifiant <- "votre_identifiant"     # identifiant CCDB
grappe      <- "fir.alliancecan.ca"    # ou nibi / rorqual.alliancecan.ca
compte      <- "def-votre_groupe"      # compte Slurm du groupe
courriel    <- "vous@universite.ch"    # courriel de fin de calcul
langue      <- "fr"                    # messages : "fr" ou "en"

# --- Votre projet -----------------------------------------------------

# Dossier du projet sur cet ordinateur (scripts et données).
# NA : une fenêtre s'ouvre pour le choisir.
projet <- NA

# Script R principal, dans ce dossier. Il est lancé depuis le dossier
# du projet : utiliser des chemins relatifs ("donnees/fichier.csv").
script <- "analyse.R"

# Dossier où le script écrit ses résultats (ramené à la fin)
resultats <- "resultats"

# Paquets R dont le script a besoin (installés sur la grappe s'ils
# manquent). Exemple : c("mirt", "lavaan")
paquets <- c()

# --- Ressources demandées ---------------------------------------------

duree   <- "01:00:00"   # heures:minutes:secondes, au plus "7-00:00:00"
memoire <- "4G"         # mémoire
coeurs  <- 1            # coeurs de calcul (plus que 1 si le script
                        # calcule en parallèle)

# --- Avancé : votre propre commande de lancement (sinon NA) ----------
# Pour un projet qui a déjà son script Slurm. Exemple, pilote IRW :
# commande  <- "bash submit_slurm.sh run_pilot20 20"
# resultats <- "run_pilot20/analysis_v21"
commande <- NA

# #####################################################################
# ##   FIN DES RÉGLAGES : rien à modifier en dessous                 ##
# #####################################################################


# Installer ou mettre à jour hpcr ------------------------------------------
if (!requireNamespace("hpcr", quietly = TRUE) ||
    packageVersion("hpcr") < "0.2.0") {
  if (!requireNamespace("remotes", quietly = TRUE)) {
    install.packages("remotes")
  }
  if ("hpcr" %in% loadedNamespaces()) unloadNamespace("hpcr")
  remotes::install_github("takolin-666/HPC-R", upgrade = "never")
}
if (packageVersion("hpcr") < "0.2.0") {
  stop("Ancienne version de hpcr encore en place. ",
       "Menu Session > Restart R, puis relancer ce script.")
}
library(hpcr)

# Choisir le dossier du projet --------------------------------------------
if (is.na(projet)) {
  if (!requireNamespace("rstudioapi", quietly = TRUE)) {
    install.packages("rstudioapi")
  }
  projet <- if (rstudioapi::isAvailable()) {
    rstudioapi::selectDirectory("Dossier du projet")
  } else if (.Platform$OS.type == "windows") {
    utils::choose.dir(caption = "Dossier du projet")
  } else {
    readline("Chemin du dossier du projet : ")
  }
}

# Réglages, connexion (Duo) et lancement ----------------------------------
hpc_language(langue)
hpc_config(
  user = identifiant,
  host = grappe,
  account = compte,
  email = courriel
)
hpc_connect()

lancement <- hpc_launch(
  project = projet,
  script = if (is.na(commande)) script else NULL,
  command = if (is.na(commande)) NULL else commande,
  results = resultats,
  time = duree,
  memory = memoire,
  cores = coeurs,
  packages = paquets
)

hpc_disconnect()
cat("\nTERMINE. Résultats dans :\n", lancement$local, "\n")
