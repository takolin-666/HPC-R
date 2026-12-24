# One call: send a project, run it, wait, bring the results back ---------

.runs_file <- function() {
  file.path(tools::R_user_dir("hpcr", "config"), "runs.rds")
}

.save_run <- function(run) {
  runs <- if (file.exists(.runs_file())) readRDS(.runs_file()) else list()
  runs[[length(runs) + 1]] <- run
  saveRDS(runs, .runs_file())
}

# The Slurm job script written for a plain R script
.job_script <- function(script, name, time, mem, cpus, modules) {
  c(
    "#!/bin/bash",
    paste0("#SBATCH --job-name=", name),
    paste0("#SBATCH --time=", time),
    paste0("#SBATCH --mem=", mem),
    paste0("#SBATCH --cpus-per-task=", cpus),
    "#SBATCH --output=hpcr_%j.log",
    if (length(modules) > 0) {
      paste("module load", paste(modules, collapse = " "))
    },
    "export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK HPCR_ON_CLUSTER=1",
    paste("Rscript --vanilla", .shq(script))
  )
}

# Installs on the cluster the R packages that are missing there.
# Login nodes have Internet access, compute nodes do not.
.install_remote_packages <- function(packages) {
  if (length(packages) == 0) return(invisible(TRUE))
  .say("packages", paste(packages, collapse = ", "))
  code <- paste0(
    "p <- c(", paste(.shq(packages), collapse = ", "), "); ",
    "lib <- Sys.getenv('R_LIBS_USER'); ",
    "dir.create(lib, recursive = TRUE, showWarnings = FALSE); ",
    "m <- p[!vapply(p, requireNamespace, logical(1), quietly = TRUE)]; ",
    "if (length(m)) install.packages(m, lib = lib, ",
    "repos = 'https://cloud.r-project.org'); ",
    "cat('OK', length(m), '\\n')"
  )
  res <- hpc_run(paste("Rscript -e", .shq(code)), echo = FALSE)
  if (res$status != 0) {
    message(res$stderr)
    stop(.msg("packages_failed"), call. = FALSE)
  }
  invisible(TRUE)
}

#' Run an R project on the cluster, from start to finish
#'
#' Sends the project folder, starts the work with Slurm, waits for the
#' end, then brings the results back into the project folder. Each launch
#' gets its own dated folder on the cluster, so nothing is overwritten.
#'
#' @param project Project folder on this computer (scripts and data). By
#'   default, the folder of the file open in RStudio.
#' @param script Main R script of the project, run with Rscript on the
#'   cluster, from the project folder. Use relative paths in it.
#' @param results Folder, inside the project, where the script writes its
#'   results. It is brought back at the end. NULL: every file created or
#'   changed by the work is brought back.
#' @param time Maximum duration, "hours:minutes:seconds" (up to 7 days on
#'   Fir, Nibi and Rorqual: "7-00:00:00").
#' @param memory Memory, for example "4G".
#' @param cores Number of processor cores for the script.
#' @param packages R packages the script needs. Missing ones are
#'   installed on the cluster first.
#' @param command Instead of script: your own submission command, for
#'   example "bash submit_slurm.sh run_pilot20 20" (it must call sbatch).
#' @param upload Send the project folder. FALSE if it is already there.
#' @param remote Project folder on the cluster, when upload = FALSE.
#' @param wait Wait for the end and bring the results back.
#' @param name Short name of the work (letters, digits, - and _).
#' @param exclude Paths, inside the project, to set aside on the cluster
#'   before the work starts (moved into .hpcr_exclus, never deleted), for
#'   example old results that would be mistaken for new ones.
#' @return A list describing the run (folders and job numbers),
#'   invisibly.
#' @export
hpc_launch <- function(project = NULL,
                       script = NULL,
                       results = "resultats",
                       time = "01:00:00",
                       memory = "4G",
                       cores = 1,
                       packages = character(),
                       command = NULL,
                       upload = TRUE,
                       remote = NULL,
                       wait = TRUE,
                       name = NULL,
                       exclude = character()) {
  cfg <- .get_config()
  if (is.null(project)) project <- .current_project()
  if (is.null(script) && is.null(command)) {
    stop(.msg("need_script"), call. = FALSE)
  }
  if (is.null(name)) name <- gsub("[^A-Za-z0-9_-]", "_", basename(project))
  stamp <- format(Sys.time(), "%Y%m%d_%H%M%S")

  # 1. The project on the cluster, in a dated folder
  if (upload) {
    if (!dir.exists(project)) stop(.msg("no_local", project), call. = FALSE)
    if (!is.null(script) && !file.exists(file.path(project, script))) {
      stop(.msg("no_script", script, project), call. = FALSE)
    }
    run_dir <- paste0(cfg$remote_root, "/", name, "_", stamp)
    hpc_run(paste("mkdir -p", .rpath(run_dir)), modules = FALSE, echo = FALSE)
    # Everything in the project, except results brought back earlier
    items <- list.files(project, full.names = TRUE, no.. = TRUE)
    items <- items[!grepl("^hpc_[0-9]{8}_[0-9]{6}$", basename(items))]
    hpc_upload(items, run_dir)
  } else {
    if (is.null(remote)) stop(.msg("need_remote"), call. = FALSE)
    run_dir <- remote
  }
  .say("run_dir", run_dir)
  for (x in exclude) {
    hpc_run(
      paste0("if [ -e ", .shq(x), " ]; then mkdir -p .hpcr_exclus/",
             .shq(dirname(x)), " && mv ", .shq(x), " .hpcr_exclus/",
             .shq(x), "; fi"),
      dir = run_dir, modules = FALSE, echo = FALSE
    )
  }

  # Marker: files newer than this one are results
  hpc_run("touch .hpcr_debut", dir = run_dir, modules = FALSE, echo = FALSE)

  # 2. R packages needed on the cluster
  .install_remote_packages(packages)

  # 3. Submission
  if (is.null(command)) {
    job <- .job_script(script, name, time, memory, cores, cfg$modules)
    hpc_run(
      paste0("printf '%s\\n' ", paste(.shq(job), collapse = " "),
             " > hpcr_job.sh"),
      dir = run_dir, modules = FALSE, echo = FALSE
    )
    command <- "sbatch hpcr_job.sh"
  }
  jobs <- hpc_submit(command, dir = run_dir)
  run <- list(
    name = name, started = stamp, host = cfg$host, remote = run_dir,
    project = normalizePath(project, winslash = "/", mustWork = FALSE),
    results = results, jobs = jobs
  )
  .save_run(run)
  if (length(jobs) == 0 || !wait) {
    .say("later", run_dir)
    return(invisible(run))
  }

  # 4. Wait, then bring the results back
  hpc_wait(jobs, every = 30)
  run$local <- hpc_results(run)
  invisible(run)
}

# Brings back every file created or changed since the marker
.download_new <- function(remote, dest) {
  tarname <- paste0(".hpcr_new_", format(Sys.time(), "%Y%m%d_%H%M%S"),
                    ".tar.gz")
  res <- hpc_run(
    paste0(
      "find . -type f -newer .hpcr_debut ! -name '.hpcr_*' ",
      "! -name 'hpcr_job.sh' ",
      "! -path './.hpcr_exclus/*' > .hpcr_liste; ",
      "n=$(wc -l < .hpcr_liste); echo $n; ",
      "if [ $n -gt 0 ]; then tar czf \"$HOME\"/", tarname,
      " -T .hpcr_liste; fi"
    ),
    dir = remote, modules = FALSE, echo = FALSE
  )
  n <- suppressWarnings(as.integer(strsplit(res$stdout, "\n")[[1]][1]))
  if (is.na(n) || n == 0) {
    .say("no_new_files")
    return(invisible(NULL))
  }
  home <- sub("\\s+$", "", hpc_run("echo \"$HOME\"",
                                   modules = FALSE, echo = FALSE)$stdout)
  tmp <- tempfile("hpcr_")
  dir.create(tmp)
  ssh::scp_download(.session(), files = paste0(home, "/", tarname),
                    to = tmp, verbose = FALSE)
  .hpcr$last_use <- Sys.time()
  hpc_run(paste0("rm -f \"$HOME\"/", tarname), modules = FALSE,
          echo = FALSE)
  archive <- file.path(tmp, tarname)
  if (!file.exists(archive)) stop(.msg("fetch_failed", remote), call. = FALSE)
  dir.create(dest, recursive = TRUE, showWarnings = FALSE)
  utils::untar(archive, exdir = dest, tar = "internal")
  unlink(tmp, recursive = TRUE)
  invisible(dest)
}

#' Bring back the results of a launch
#'
#' Useful after closing R while the work was running: hpc_results() brings
#' back the results of the last launch.
#'
#' @param run A launch, as returned by hpc_launch(). By default, the last
#'   one made on this computer.
#' @return The local folder of the results, invisibly.
#' @export
hpc_results <- function(run = NULL) {
  if (is.null(run)) {
    if (!file.exists(.runs_file())) stop(.msg("no_run"), call. = FALSE)
    runs <- readRDS(.runs_file())
    run <- runs[[length(runs)]]
  }
  dest <- file.path(run$project, paste0("hpc_", run$started))
  if (is.null(run$results)) {
    .download_new(run$remote, dest)
    .say("download_done", dest)
    return(invisible(dest))
  }
  for (what in c(run$results, "hpcr_*.log")) {
    found <- hpc_run(
      paste("ls -d", what, "2> /dev/null"),
      dir = run$remote, modules = FALSE, echo = FALSE
    )$stdout
    for (f in strsplit(found, "\n", fixed = TRUE)[[1]]) {
      if (nzchar(f)) hpc_download(paste0(run$remote, "/", f), dest)
    }
  }
  invisible(dest)
}
