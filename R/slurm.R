# Slurm: submit, follow, wait --------------------------------------------

.pending_states <- c(
  "PENDING", "RUNNING", "REQUEUED", "CONFIGURING", "COMPLETING",
  "SUSPENDED", "RESIZING", "REQUEUE_HOLD", "REQUEUE_FED", "STAGE_OUT"
)

# Job numbers in the output of sbatch or of a submission script
.find_jobs <- function(text) {
  m <- regmatches(text, gregexpr(
    "(?i)(?:batch job|job|array)\\s*:?\\s*([0-9]{3,})",
    text, perl = TRUE
  ))[[1]]
  unique(sub("^.*?([0-9]+)$", "\\1", m, perl = TRUE))
}

#' Submit work to Slurm
#'
#' Runs a submission command on the cluster (sbatch, or a script that calls
#' sbatch) and keeps the job numbers it prints, for hpc_status() and
#' hpc_wait().
#'
#' @param command Command, for example "sbatch job.sh" or
#'   "bash submit_slurm.sh run_pilot20 20".
#' @param dir Folder on the cluster where it runs.
#' @return The job numbers, invisibly.
#' @export
hpc_submit <- function(command, dir = NULL) {
  cfg <- .get_config()
  res <- hpc_run(command, dir = dir)
  jobs <- .find_jobs(paste(res$stdout, res$stderr))
  if (length(jobs) == 0) {
    warning(.msg("no_jobs_found"), call. = FALSE)
    return(invisible(character()))
  }
  .say("submitted", paste(jobs, collapse = ", "))
  if (!is.null(cfg$email)) .say("mail", cfg$email)
  rec <- data.frame(
    job = jobs,
    submitted = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
    dir = if (is.null(dir)) "" else dir,
    command = command,
    stringsAsFactors = FALSE
  )
  .hpcr$jobs <- rbind(.hpcr$jobs, rec)
  invisible(jobs)
}

#' Jobs submitted in this R session
#'
#' @return A data frame: job number, time, folder and command.
#' @export
hpc_jobs <- function() {
  if (is.null(.hpcr$jobs)) {
    return(data.frame(job = character(), submitted = character(),
                      dir = character(), command = character()))
  }
  .hpcr$jobs
}

#' State of Slurm jobs
#'
#' @param jobs Job numbers. By default, those of the last hpc_submit().
#' @param quiet Do not print the summary line.
#' @return A data frame with one line per job or array task, invisibly.
#' @export
hpc_status <- function(jobs = NULL, quiet = FALSE) {
  if (is.null(jobs)) {
    j <- hpc_jobs()
    if (nrow(j) > 0) jobs <- j$job[j$submitted == max(j$submitted)]
  }
  if (length(jobs) == 0) stop(.msg("no_jobs"), call. = FALSE)
  res <- hpc_run(
    paste0(
      "sacct -n -X -P -j ", paste(jobs, collapse = ","),
      " --format=JobID,JobName,State,Elapsed,Start,End"
    ),
    modules = FALSE, echo = FALSE
  )
  txt <- strsplit(res$stdout, "\n", fixed = TRUE)[[1]]
  txt <- txt[nzchar(txt)]
  tab <- if (length(txt) == 0) {
    data.frame(JobID = character(), JobName = character(),
               State = character(), Elapsed = character(),
               Start = character(), End = character())
  } else {
    utils::read.table(
      text = txt, sep = "|", quote = "", colClasses = "character",
      col.names = c("JobID", "JobName", "State", "Elapsed", "Start", "End")
    )
  }
  state <- sub(" .*$", "", tab$State)
  if (!quiet) {
    .say(
      "status",
      format(Sys.time(), "%H:%M:%S"),
      sum(state == "PENDING"),
      sum(state %in% setdiff(.pending_states, "PENDING")),
      sum(state == "COMPLETED"),
      sum(!state %in% c(.pending_states, "COMPLETED"))
    )
  }
  invisible(tab)
}

#' Wait until Slurm jobs have finished
#'
#' Checks the state every few seconds. You can also stop it (Esc) and come
#' back later: the jobs keep running on the cluster.
#'
#' @param jobs Job numbers. By default, those of the last hpc_submit().
#' @param every Seconds between two checks.
#' @param timeout Maximum waiting time, in minutes.
#' @return The final state, as from hpc_status(), invisibly.
#' @export
hpc_wait <- function(jobs = NULL, every = 60, timeout = 24 * 60) {
  start <- Sys.time()
  repeat {
    tab <- hpc_status(jobs)
    state <- sub(" .*$", "", tab$State)
    if (length(state) > 0 && !any(state %in% .pending_states)) break
    if (difftime(Sys.time(), start, units = "mins") > timeout) {
      .say("wait_timeout")
      return(invisible(tab))
    }
    Sys.sleep(every)
  }
  .say("all_done")
  failed <- sum(state != "COMPLETED")
  if (failed > 0) warning(.msg("some_failed", failed), call. = FALSE)
  invisible(tab)
}
