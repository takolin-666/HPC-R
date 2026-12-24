# Messages in French and British English --------------------------------

.hpcr <- new.env(parent = emptyenv())

.messages <- list(
  lang_set = c(
    fr = "Langue des messages : fran\u00e7ais.",
    en = "Message language: English."
  ),
  no_config = c(
    fr = "Aucune configuration. Lancez d'abord hpc_config(user = \"votre_identifiant\").",
    en = "No configuration yet. Run hpc_config(user = \"your_username\") first."
  ),
  config_saved = c(
    fr = "Configuration enregistr\u00e9e dans %s",
    en = "Configuration saved in %s"
  ),
  no_key = c(
    fr = "Cl\u00e9 SSH introuvable : %s\nCr\u00e9ez-la (ssh-keygen -t ed25519) et inscrivez la cl\u00e9 publique (.pub) dans CCDB, ou indiquez son chemin avec hpc_config(keyfile = ...).",
    en = "SSH key not found: %s\nCreate it (ssh-keygen -t ed25519) and register the public key (.pub) in CCDB, or give its path with hpc_config(keyfile = ...)."
  ),
  duo = c(
    fr = "Connexion \u00e0 %s en tant que %s.\nDuo : si on vous le demande, tapez 1 puis Entr\u00e9e, puis acceptez la notification sur votre t\u00e9l\u00e9phone.",
    en = "Connecting to %s as %s.\nDuo: if asked, type 1 then Enter, then approve the notification on your phone."
  ),
  connected = c(
    fr = "Connect\u00e9 \u00e0 %s.",
    en = "Connected to %s."
  ),
  already = c(
    fr = "D\u00e9j\u00e0 connect\u00e9 \u00e0 %s.",
    en = "Already connected to %s."
  ),
  reconnect = c(
    fr = "La connexion n'est plus active (inactive depuis %s min). Nouvelle connexion.",
    en = "The connection is no longer active (idle for %s min). Reconnecting."
  ),
  disconnected = c(
    fr = "D\u00e9connect\u00e9.",
    en = "Disconnected."
  ),
  not_connected = c(
    fr = "Pas de connexion ouverte.",
    en = "No open connection."
  ),
  upload = c(
    fr = "Envoi de %s vers %s:%s ...",
    en = "Sending %s to %s:%s ..."
  ),
  upload_done = c(
    fr = "Envoi termin\u00e9 : %s fichier(s).",
    en = "Upload finished: %s file(s)."
  ),
  no_local = c(
    fr = "Dossier ou fichier introuvable sur cet ordinateur : %s",
    en = "Folder or file not found on this computer: %s"
  ),
  run_failed = c(
    fr = "La commande s'est termin\u00e9e avec le code %s.",
    en = "The command ended with code %s."
  ),
  submitted = c(
    fr = "T\u00e2che(s) Slurm soumise(s) : %s",
    en = "Slurm job(s) submitted: %s"
  ),
  no_jobs_found = c(
    fr = "Aucun num\u00e9ro de t\u00e2che trouv\u00e9 dans la r\u00e9ponse. V\u00e9rifiez le texte ci-dessus.",
    en = "No job number found in the output. Check the text above."
  ),
  mail = c(
    fr = "Un courriel sera envoy\u00e9 \u00e0 %s \u00e0 la fin ou en cas d'\u00e9chec.",
    en = "An email will be sent to %s at the end or on failure."
  ),
  no_jobs = c(
    fr = "Aucune t\u00e2che \u00e0 suivre. Indiquez des num\u00e9ros : hpc_status(c(123, 456)).",
    en = "No job to follow. Give job numbers: hpc_status(c(123, 456))."
  ),
  status = c(
    fr = "%s : %s en attente, %s en cours, %s termin\u00e9e(s), %s en \u00e9chec.",
    en = "%s: %s pending, %s running, %s completed, %s failed."
  ),
  all_done = c(
    fr = "Toutes les t\u00e2ches sont finies.",
    en = "All jobs have finished."
  ),
  some_failed = c(
    fr = "Attention : %s t\u00e2che(s) en \u00e9chec. Voir hpc_status() et les journaux (logs).",
    en = "Warning: %s job(s) failed. See hpc_status() and the logs."
  ),
  wait_timeout = c(
    fr = "Temps d'attente d\u00e9pass\u00e9 : les t\u00e2ches continuent sur la grappe. Relancez hpc_wait() plus tard.",
    en = "Waiting time exceeded: the jobs keep running on the cluster. Run hpc_wait() again later."
  ),
  download = c(
    fr = "R\u00e9cup\u00e9ration de %s:%s ...",
    en = "Fetching %s:%s ..."
  ),
  download_done = c(
    fr = "R\u00e9sultats enregistr\u00e9s dans %s",
    en = "Results saved in %s"
  ),
  pack_failed = c(
    fr = "Impossible d'emballer %s sur la grappe :\n%s",
    en = "Could not pack %s on the cluster:\n%s"
  ),
  fetch_failed = c(
    fr = "La copie de %s vers cet ordinateur a \u00e9chou\u00e9.",
    en = "Copying %s to this computer failed."
  ),
  packages = c(
    fr = "V\u00e9rification des paquets R sur la grappe : %s",
    en = "Checking R packages on the cluster: %s"
  ),
  packages_failed = c(
    fr = "L'installation des paquets R sur la grappe a \u00e9chou\u00e9 (voir ci-dessus).",
    en = "Installing the R packages on the cluster failed (see above)."
  ),
  need_script = c(
    fr = "Indiquez le script R \u00e0 lancer (script = \"analyse.R\") ou une commande (command = ...).",
    en = "Give the R script to run (script = \"analysis.R\") or a command (command = ...)."
  ),
  no_script = c(
    fr = "Le script %s est introuvable dans %s",
    en = "Script %s not found in %s"
  ),
  need_remote = c(
    fr = "Avec upload = FALSE, indiquez le dossier du projet sur la grappe (remote = ...).",
    en = "With upload = FALSE, give the project folder on the cluster (remote = ...)."
  ),
  run_dir = c(
    fr = "Dossier du calcul sur la grappe : %s",
    en = "Folder of this run on the cluster: %s"
  ),
  later = c(
    fr = "Les calculs tournent sur la grappe (%s). R\u00e9sultats plus tard avec hpc_results().",
    en = "The work is running on the cluster (%s). Results later with hpc_results()."
  ),
  no_run = c(
    fr = "Aucun lancement enregistr\u00e9 sur cet ordinateur.",
    en = "No launch recorded on this computer."
  ),
  template = c(
    fr = "Mod\u00e8le copi\u00e9 : %s\nRemplissez l'encadr\u00e9 VOS R\u00c9GLAGES, puis Ctrl+A et Ctrl+Entr\u00e9e.",
    en = "Template copied: %s\nFill in the settings box at the top, then Ctrl+A and Ctrl+Enter."
  ),
  need_ssh = c(
    fr = "Le paquet ssh manque sur cet ordinateur : install.packages(\"ssh\")",
    en = "The ssh package is missing on this computer: install.packages(\"ssh\")"
  ),
  use_source = c(
    fr = "Lancez ce script avec le bouton Source de RStudio (Ctrl+Maj+S), pas ligne par ligne.",
    en = "Run this script with the Source button of RStudio (Ctrl+Shift+S), not line by line."
  ),
  done_here = c(
    fr = "Le script a tourn\u00e9 sur la grappe. R\u00e9sultats dans :\n%s\nArr\u00eat du script sur cet ordinateur.",
    en = "The script ran on the cluster. Results in:\n%s\nStopping the script on this computer."
  ),
  cancelled = c(
    fr = "Annul\u00e9.",
    en = "Cancelled."
  ),
  ask_user = c(
    fr = "Votre identifiant de l'Alliance (CCDB)",
    en = "Your Alliance username (CCDB)"
  ),
  ask_host = c(
    fr = "La grappe (fir, nibi ou rorqual.alliancecan.ca)",
    en = "The cluster (fir, nibi or rorqual.alliancecan.ca)"
  ),
  ask_account = c(
    fr = "Le compte Slurm de votre groupe (def-...)",
    en = "Your group's Slurm account (def-...)"
  ),
  ask_email = c(
    fr = "Courriel pour la fin des calculs (vide : aucun)",
    en = "Email for the end of the work (empty: none)"
  ),
  no_key_help = c(
    fr = "Pas de cl\u00e9 SSH dans %s. Dans un terminal : ssh-keygen -t ed25519, puis copiez le contenu du fichier .pub dans CCDB (Ma cl\u00e9 SSH).",
    en = "No SSH key in %s. In a terminal: ssh-keygen -t ed25519, then paste the content of the .pub file into CCDB (SSH keys)."
  ),
  no_open_file = c(
    fr = "Ouvrez d'abord votre script R dans RStudio (et enregistrez-le).",
    en = "First open your R script in RStudio (and save it)."
  ),
  not_r_file = c(
    fr = "%s n'est ni un script R (.R) ni un script de lancement (.sh).",
    en = "%s is neither an R script (.R) nor a launch script (.sh)."
  ),
  ask_time = c(
    fr = "Dur\u00e9e maximale (heures:minutes:secondes, au plus 7-00:00:00)",
    en = "Maximum duration (hours:minutes:seconds, up to 7-00:00:00)"
  ),
  ask_memory = c(
    fr = "M\u00e9moire (par exemple 4G, 16G)",
    en = "Memory (for example 4G, 16G)"
  ),
  ask_cores = c(
    fr = "Nombre de coeurs (1 si le script ne calcule pas en parall\u00e8le)",
    en = "Number of cores (1 if the script does not compute in parallel)"
  ),
  ask_args = c(
    fr = "Arguments pour %s (par exemple : run_pilot20 20)",
    en = "Arguments for %s (for example: run_pilot20 20)"
  ),
  no_new_files = c(
    fr = "Le calcul n'a cr\u00e9\u00e9 aucun fichier.",
    en = "The work created no file."
  ),
  no_remote = c(
    fr = "Introuvable sur la grappe : %s",
    en = "Not found on the cluster: %s"
  )
)

.lang <- function() {
  lg <- .hpcr$language
  if (is.null(lg)) lg <- getOption("hpcr.language")
  if (is.null(lg)) {
    env <- paste(
      Sys.getenv("LANGUAGE"),
      Sys.getenv("LANG"),
      Sys.getlocale("LC_COLLATE")
    )
    lg <- if (grepl("(^|[^a-z])fr|French", env, ignore.case = TRUE)) "fr" else "en"
  }
  lg
}

.msg <- function(key, ...) {
  txt <- .messages[[key]][[.lang()]]
  if (length(list(...)) > 0) txt <- sprintf(txt, ...)
  txt
}

.say <- function(key, ...) message(.msg(key, ...))

#' Choose the language of the messages
#'
#' @param language "fr" (French) or "en" (British English). Without an
#'   argument, the language of the R session is used.
#' @return The language in use, invisibly.
#' @export
hpc_language <- function(language = NULL) {
  if (!is.null(language)) {
    language <- match.arg(language, c("fr", "en"))
    .hpcr$language <- language
  }
  .say("lang_set")
  invisible(.lang())
}
