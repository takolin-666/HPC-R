# RStudio menu (Addins): set up once, then run the open file on the cluster

.ask <- function(title, message, default = "") {
  if (requireNamespace("rstudioapi", quietly = TRUE) &&
      rstudioapi::isAvailable()) {
    x <- rstudioapi::showPrompt(title, message, default)
  } else {
    x <- readline(paste0(message, " [", default, "] : "))
    if (!nzchar(x)) x <- default
  }
  if (is.null(x)) stop(.msg("cancelled"), call. = FALSE)
  trimws(x)
}

.has_config <- function() {
  !is.null(tryCatch(.get_config(), error = function(e) NULL))
}

#' Set up hpcr in a few small windows (once)
#'
#' Asks for the username, cluster, Slurm account and email, installs the
#' ssh package if needed and checks the SSH key. Also in the RStudio menu:
#' Addins, "HPC : configurer".
#'
#' @return The configuration, invisibly.
#' @export
hpc_setup <- function() {
  if (!requireNamespace("ssh", quietly = TRUE)) utils::install.packages("ssh")
  old <- tryCatch(.get_config(), error = function(e) NULL)
  val <- function(k, d) if (!is.null(old[[k]])) old[[k]] else d
  lang <- .ask("hpcr", "Langue / Language (fr, en)", .lang())
  if (lang %in% c("fr", "en")) .hpcr$language <- lang
  user <- .ask("hpcr", .msg("ask_user"), val("user", ""))
  host <- .ask("hpcr", .msg("ask_host"), val("host", "fir.alliancecan.ca"))
  account <- .ask("hpcr", .msg("ask_account"), val("account", "def-"))
  email <- .ask("hpcr", .msg("ask_email"), val("email", ""))
  cfg <- hpc_config(
    user = user, host = host, account = account,
    email = if (nzchar(email)) email else NULL
  )
  if (!file.exists(cfg$keyfile)) .say("no_key_help", cfg$keyfile)
  invisible(cfg)
}

.active_file <- function() {
  f <- .editor_file()
  if (is.null(f)) stop(.msg("no_open_file"), call. = FALSE)
  if (!grepl("\\.([Rr]|sh)$", f)) stop(.msg("not_r_file", basename(f)),
                                       call. = FALSE)
  f
}

#' Run the R file open in RStudio on the cluster
#'
#' The file is not modified. A shell script (.sh) that submits its own
#' Slurm jobs is also accepted: a window asks for its arguments. Its folder is sent to the cluster, the file
#' runs there with Rscript, and every file it creates or changes comes
#' back into a folder hpc_AAAAMMJJ_HHMMSS next to it. Also in the RStudio
#' menu: Addins, "HPC : exécuter ce script".
#'
#' @param file R file to run. By default, the one open in RStudio.
#' @param time,memory,cores Resources. If missing, small windows ask
#'   for them (with the last values as defaults).
#' @param packages R packages the file needs on the cluster. By default,
#'   those it loads with library() or require().
#' @return The run, as from hpc_launch(), invisibly.
#' @export
hpc_run_file <- function(file = NULL, time = NULL, memory = NULL,
                         cores = NULL, packages = NULL) {
  if (!.has_config()) hpc_setup()
  if (is.null(file)) file <- .active_file()
  file <- normalizePath(file, winslash = "/")
  last <- .hpcr_last_resources()
  # A shell script that submits its own Slurm jobs (sbatch)
  if (grepl("\\.sh$", file)) {
    args <- .ask("hpcr", .msg("ask_args", basename(file)),
                 if (is.null(last$args)) "" else last$args)
    last$args <- args
    .save_resources(last$time, last$memory, last$cores, args)
    run <- hpc_launch(
      project = dirname(file),
      command = paste("bash", .shq(basename(file)), args),
      results = NULL,
      packages = if (is.null(packages)) character() else packages,
      name = tools::file_path_sans_ext(basename(file))
    )
    return(invisible(run))
  }
  if (is.null(time)) {
    time <- .ask("hpcr", .msg("ask_time"), last$time)
  }
  if (is.null(memory)) {
    memory <- .ask("hpcr", .msg("ask_memory"), last$memory)
  }
  if (is.null(cores)) {
    cores <- as.integer(.ask("hpcr", .msg("ask_cores"), last$cores))
  }
  .save_resources(time, memory, cores, last$args)
  if (is.null(packages)) packages <- .used_packages(file)
  run <- hpc_launch(
    project = dirname(file), script = basename(file), results = NULL,
    time = time, memory = memory, cores = cores, packages = packages,
    name = tools::file_path_sans_ext(basename(file))
  )
  invisible(run)
}

# Packages loaded by a script with library(), require() or pkg::
.used_packages <- function(file) {
  txt <- readLines(file, warn = FALSE, encoding = "UTF-8")
  txt <- sub("#.*$", "", txt)
  a <- regmatches(txt, gregexpr(
    "(?:library|require|requireNamespace)\\(\\s*['\"]?([A-Za-z][A-Za-z0-9.]*)",
    txt, perl = TRUE
  ))
  a <- sub("^.*\\(\\s*['\"]?", "", unlist(a))
  b <- regmatches(txt, gregexpr("([A-Za-z][A-Za-z0-9.]*)::", txt,
                                perl = TRUE))
  b <- sub("::$", "", unlist(b))
  p <- unique(c(a, b))
  base <- rownames(utils::installed.packages(priority = "base"))
  setdiff(p, c(base, "hpcr"))
}

.resources_file <- function() {
  file.path(tools::R_user_dir("hpcr", "config"), "resources.rds")
}

.hpcr_last_resources <- function() {
  if (file.exists(.resources_file())) return(readRDS(.resources_file()))
  list(time = "01:00:00", memory = "4G", cores = "1")
}

.save_resources <- function(time, memory, cores, args = NULL) {
  dir.create(dirname(.resources_file()), recursive = TRUE,
             showWarnings = FALSE)
  saveRDS(list(time = time, memory = memory, cores = as.character(cores),
               args = args),
          .resources_file())
}

# Addin entry points (no arguments)
.addin_run <- function() hpc_run_file()
.addin_setup <- function() hpc_setup()
.addin_results <- function() hpc_results()
