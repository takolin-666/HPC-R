# Configuration, kept between R sessions ----------------------------------

.config_file <- function() {
  file.path(tools::R_user_dir("hpcr", "config"), "config.rds")
}

.default_key <- function() {
  home <- if (.Platform$OS.type == "windows") {
    # On Windows, "~" in R is the Documents folder, not the user folder
    Sys.getenv("USERPROFILE")
  } else {
    path.expand("~")
  }
  file.path(home, ".ssh", "id_ed25519")
}

.get_config <- function() {
  cfg <- .hpcr$config
  if (is.null(cfg) && file.exists(.config_file())) {
    cfg <- readRDS(.config_file())
    .hpcr$config <- cfg
  }
  if (is.null(cfg)) stop(.msg("no_config"), call. = FALSE)
  cfg
}

#' Set up the connection to the cluster
#'
#' Run once. The values are saved on this computer and reused in later R
#' sessions. Run again with only the values to change.
#'
#' @param user Username on the cluster (CCDB).
#' @param host Cluster address, for example "fir.alliancecan.ca".
#' @param keyfile Private SSH key on this computer. Its public part (.pub)
#'   must be registered in CCDB.
#' @param account Slurm account, for example "def-yourgroup".
#' @param email Address for the end-of-job emails (optional).
#' @param modules Modules loaded before each command on the cluster.
#' @param remote_root Folder on the cluster where projects are sent.
#' @param port SSH port.
#' @return The configuration, invisibly.
#' @export
hpc_config <- function(user = NULL,
                       host = NULL,
                       keyfile = NULL,
                       account = NULL,
                       email = NULL,
                       modules = NULL,
                       remote_root = NULL,
                       port = NULL) {
  old <- tryCatch(.get_config(), error = function(e) NULL)
  cfg <- if (is.null(old)) {
    list(
      user = NULL,
      host = "fir.alliancecan.ca",
      port = 22L,
      keyfile = .default_key(),
      account = NULL,
      email = NULL,
      modules = c("StdEnv/2023", "r/4.5.0"),
      remote_root = "~/hpcr"
    )
  } else {
    old
  }
  new <- list(
    user = user, host = host, port = port, keyfile = keyfile,
    account = account, email = email, modules = modules,
    remote_root = remote_root
  )
  for (k in names(new)) if (!is.null(new[[k]])) cfg[[k]] <- new[[k]]
  if (is.null(cfg$user)) stop(.msg("no_config"), call. = FALSE)
  cfg$port <- as.integer(cfg$port)
  cfg$keyfile <- normalizePath(cfg$keyfile, winslash = "/", mustWork = FALSE)
  if (!file.exists(cfg$keyfile)) {
    warning(.msg("no_key", cfg$keyfile), call. = FALSE)
  }
  dir.create(dirname(.config_file()), recursive = TRUE, showWarnings = FALSE)
  saveRDS(cfg, .config_file())
  .hpcr$config <- cfg
  .say("config_saved", .config_file())
  print_cfg <- cfg[c("user", "host", "port", "keyfile", "account",
                     "email", "modules", "remote_root")]
  utils::str(print_cfg, no.list = TRUE, give.head = FALSE)
  invisible(cfg)
}
