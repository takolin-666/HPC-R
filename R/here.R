# hpcr inside the user's own R files --------------------------------------

# TRUE when R runs on the cluster, inside a Slurm job
.on_cluster <- function() {
  nzchar(Sys.getenv("SLURM_JOB_ID")) || nzchar(Sys.getenv("HPCR_ON_CLUSTER"))
}

# The file being run with source() (the Source button of RStudio)
.sourced_file <- function() {
  for (f in rev(sys.frames())) {
    if (!is.null(f$ofile) && is.character(f$ofile)) {
      return(normalizePath(f$ofile, winslash = "/", mustWork = FALSE))
    }
  }
  NULL
}

# The file open in the RStudio editor (saved first)
.editor_file <- function() {
  if (!requireNamespace("rstudioapi", quietly = TRUE) ||
      !rstudioapi::isAvailable()) {
    return(NULL)
  }
  ctx <- tryCatch(rstudioapi::getSourceEditorContext(),
                  error = function(e) NULL)
  if (is.null(ctx) || !nzchar(ctx$path)) return(NULL)
  try(rstudioapi::documentSave(ctx$id), silent = TRUE)
  normalizePath(ctx$path, winslash = "/", mustWork = FALSE)
}

# The project folder: the folder of the open (or sourced) file
.current_project <- function() {
  f <- .sourced_file()
  if (is.null(f)) f <- .editor_file()
  if (is.null(f)) return(normalizePath(getwd(), winslash = "/"))
  dirname(f)
}

# hpcr must also exist on the cluster, for the hpc_this_script() line
.ensure_remote_hpcr <- function() {
  code <- paste0(
    "lib <- Sys.getenv('R_LIBS_USER'); ",
    "dir.create(lib, recursive = TRUE, showWarnings = FALSE); ",
    "if (!requireNamespace('hpcr', quietly = TRUE) || ",
    "packageVersion('hpcr') < '", utils::packageVersion("hpcr"), "') { ",
    "tf <- tempfile(fileext = '.tar.gz'); ",
    "download.file('https://github.com/takolin-666/HPC-R/archive/",
    "refs/heads/main.tar.gz', tf, quiet = TRUE); ",
    "install.packages(tf, repos = NULL, type = 'source', lib = lib, ",
    "quiet = TRUE) }; cat('hpcr OK\\n')"
  )
  res <- hpc_run(paste("Rscript -e", .shq(code)), echo = FALSE)
  if (res$status != 0) {
    message(res$stderr)
    stop(.msg("packages_failed"), call. = FALSE)
  }
  invisible(TRUE)
}

#' Run the current R script on the cluster
#'
#' Put this line near the top of your own R script, after library(hpcr),
#' then run the script with the Source button of RStudio (Ctrl+Shift+S).
#' On your computer, the line sends the script's folder to the cluster,
#' runs the script there, waits, brings back the results folder, and stops
#' the script here. On the cluster, the same line does nothing: the
#' script simply goes on and computes.
#'
#' @param time Maximum duration, "hours:minutes:seconds" (up to
#'   "7-00:00:00").
#' @param memory Memory, for example "8G".
#' @param cores Number of processor cores.
#' @param packages R packages the script needs on the cluster. Missing
#'   ones are installed there first.
#' @param results Folder, next to the script, where it writes its results.
#' @param wait Wait for the end and bring the results back. With FALSE,
#'   use hpc_results() later.
#' @param project Project folder, if it is not the script's own folder
#'   (for example when the script is in a "scripts" sub-folder).
#' @return On the cluster: FALSE, invisibly, and the script goes on. On
#'   your computer: the script is stopped once the work is done.
#' @export
hpc_this_script <- function(time = "01:00:00",
                            memory = "4G",
                            cores = 1,
                            packages = character(),
                            results = "resultats",
                            wait = TRUE,
                            project = NULL) {
  if (.on_cluster()) return(invisible(FALSE))
  file <- .sourced_file()
  if (is.null(file)) {
    stop(.msg("use_source"), call. = FALSE)
  }
  if (is.null(project)) project <- dirname(file)
  project <- normalizePath(project, winslash = "/")
  rel <- substring(file, nchar(project) + 2)
  if (!startsWith(file, project)) stop(.msg("no_script", file, project),
                                        call. = FALSE)
  .get_config()
  hpc_connect()
  .ensure_remote_hpcr()
  run <- hpc_launch(
    project = project, script = rel, results = results,
    time = time, memory = memory, cores = cores,
    packages = packages, wait = wait
  )
  if (wait) .say("done_here", run$local) else .say("later", run$remote)
  # Stop the script here: the work was done on the cluster
  invokeRestart("abort")
}
