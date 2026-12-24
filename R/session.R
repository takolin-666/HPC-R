# Connection, with a liveness check --------------------------------------
#
# Using a dead ssh session can crash R (and RStudio). So a session that
# has been idle for longer than getOption("hpcr.idle", 900) seconds is
# never touched again: it is dropped and a new connection is opened.

.alive <- function() {
  s <- .hpcr$session
  if (is.null(s)) return(FALSE)
  idle <- as.numeric(difftime(Sys.time(), .hpcr$last_use, units = "secs"))
  if (idle > getOption("hpcr.idle", 900)) {
    .say("reconnect", round(idle / 60))
    .drop_session()
    return(FALSE)
  }
  ok <- tryCatch(
    isTRUE(ssh::ssh_info(s)$connected),
    error = function(e) FALSE
  )
  if (!ok) .drop_session()
  ok
}

# A dropped session is never touched again, not even by the garbage
# collector during the work: it is kept aside until R closes.
.drop_session <- function() {
  .hpcr$dropped <- c(.hpcr$dropped, list(.hpcr$session))
  .hpcr$session <- NULL
}

.session <- function() {
  if (!.alive()) hpc_connect()
  .hpcr$last_use <- Sys.time()
  .hpcr$session
}

#' Connect to the cluster (SSH key and Duo)
#'
#' Approve the Duo notification on your phone when it arrives. The other
#' functions connect by themselves when needed.
#'
#' @return The ssh session, invisibly.
#' @export
hpc_connect <- function() {
  cfg <- .get_config()
  if (.alive()) {
    .say("already", cfg$host)
    return(invisible(.hpcr$session))
  }
  if (!file.exists(cfg$keyfile)) {
    stop(.msg("no_key", cfg$keyfile), call. = FALSE)
  }
  if (!requireNamespace("ssh", quietly = TRUE)) {
    stop(.msg("need_ssh"), call. = FALSE)
  }
  .say("duo", cfg$host, cfg$user)
  s <- ssh::ssh_connect(
    paste0(cfg$user, "@", cfg$host, ":", cfg$port),
    keyfile = cfg$keyfile
  )
  .hpcr$session <- s
  .hpcr$last_use <- Sys.time()
  .say("connected", cfg$host)
  invisible(s)
}

#' Close the connection
#'
#' @return NULL, invisibly.
#' @export
hpc_disconnect <- function() {
  if (.alive()) {
    try(ssh::ssh_disconnect(.hpcr$session), silent = TRUE)
    .say("disconnected")
  } else {
    .say("not_connected")
  }
  .hpcr$session <- NULL
  invisible(NULL)
}

# Quoting for the cluster's shell (Linux), even when R runs on Windows:
# there, shQuote() would use Windows quoting by default.
.shq <- function(x) shQuote(x, type = "sh")

# The complete command sent to the cluster
.wrap_command <- function(lines) {
  paste("bash -l -c", .shq(paste(lines, collapse = "\n")))
}

# A path on the cluster, safe for the shell, with "~" kept working
.rpath <- function(path) {
  if (identical(path, "~")) return("\"$HOME\"")
  if (startsWith(path, "~/")) {
    return(paste0("\"$HOME\"/", .shq(substring(path, 3))))
  }
  .shq(path)
}

# The shell lines put before each command: modules, account, email
.prelude <- function(cfg, modules = TRUE) {
  out <- character()
  if (modules && length(cfg$modules) > 0) {
    out <- c(out, paste(
      "module load", paste(cfg$modules, collapse = " "), "> /dev/null 2>&1"
    ))
  }
  if (!is.null(cfg$account)) {
    a <- .shq(cfg$account)
    out <- c(out, paste0(
      "export SLURM_ACCOUNT=", a,
      " SBATCH_ACCOUNT=", a,
      " SALLOC_ACCOUNT=", a
    ))
  }
  if (!is.null(cfg$email)) {
    out <- c(out, paste0(
      "export SBATCH_MAIL_USER=", .shq(cfg$email),
      " SBATCH_MAIL_TYPE=END,FAIL"
    ))
  }
  out
}

#' Run a shell command on the cluster
#'
#' The modules, the Slurm account and the email address from hpc_config()
#' are set first.
#'
#' @param command Shell command, for example "ls -l".
#' @param dir Folder on the cluster where the command runs.
#' @param modules Load the modules first.
#' @param echo Print what the command writes.
#' @return A list with status, stdout and stderr (text), invisibly.
#' @export
hpc_run <- function(command, dir = NULL, modules = TRUE, echo = TRUE) {
  cfg <- .get_config()
  lines <- .prelude(cfg, modules)
  if (!is.null(dir)) lines <- c(lines, paste("cd", .rpath(dir)))
  lines <- c(lines, command)
  full <- .wrap_command(lines)
  s <- .session()
  res <- ssh::ssh_exec_internal(s, full, error = FALSE)
  .hpcr$last_use <- Sys.time()
  out <- list(
    status = res$status,
    stdout = rawToChar(res$stdout),
    stderr = rawToChar(res$stderr)
  )
  Encoding(out$stdout) <- "UTF-8"
  Encoding(out$stderr) <- "UTF-8"
  if (echo) {
    if (nzchar(out$stdout)) cat(out$stdout)
    if (nzchar(out$stderr)) message(sub("\n$", "", out$stderr))
  }
  if (echo && out$status != 0) warning(.msg("run_failed", out$status), call. = FALSE)
  invisible(out)
}
