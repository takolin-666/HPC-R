# Sending and fetching files ---------------------------------------------

#' Send a folder (or files) to the cluster
#'
#' @param local Folder or files on this computer.
#' @param remote_dir Folder on the cluster that receives them. By default,
#'   the remote_root of hpc_config().
#' @return The path on the cluster of what was sent, invisibly.
#' @export
hpc_upload <- function(local, remote_dir = NULL) {
  cfg <- .get_config()
  missing <- local[!file.exists(local)]
  if (length(missing) > 0) stop(.msg("no_local", missing[1]), call. = FALSE)
  if (is.null(remote_dir)) remote_dir <- cfg$remote_root
  hpc_run(paste("mkdir -p", .rpath(remote_dir)), modules = FALSE, echo = FALSE)
  # scp does not understand "~": ask the cluster for the full path
  target <- hpc_run(
    paste("cd", .rpath(remote_dir), "&& pwd"),
    modules = FALSE, echo = FALSE
  )$stdout
  target <- sub("\\s+$", "", target)
  .say("upload", paste(basename(local), collapse = ", "), cfg$host, target)
  ssh::scp_upload(.session(), files = local, to = target, verbose = FALSE)
  .hpcr$last_use <- Sys.time()
  # Folders synchronised by OneDrive are often read-only: scp keeps that
  sent <- file.path(target, basename(local))
  hpc_run(
    paste("chmod -R u+w", paste(.shq(sent), collapse = " ")),
    modules = FALSE, echo = FALSE
  )
  n <- sum(vapply(local, function(p) {
    if (dir.exists(p)) length(list.files(p, recursive = TRUE)) else 1L
  }, integer(1)))
  .say("upload_done", n)
  invisible(sent)
}

# Shell command that packs a remote folder into ~/<tarname>
.pack_command <- function(remote, tarname) {
  paste0(
    "cd \"$(dirname ", .rpath(remote), ")\" && ",
    "tar czf \"$HOME\"/", tarname,
    " \"$(basename ", .rpath(remote), ")\""
  )
}

#' Bring a folder (or file) back from the cluster
#'
#' The folder is packed on the cluster, copied in one piece, then unpacked
#' here.
#'
#' @param remote Folder or file on the cluster.
#' @param local Folder on this computer that receives it.
#' @return The local path of what was fetched, invisibly.
#' @export
hpc_download <- function(remote, local = ".") {
  cfg <- .get_config()
  dir.create(local, recursive = TRUE, showWarnings = FALSE)
  stamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  tarname <- paste0(".hpcr_", stamp, ".tar.gz")
  chk <- hpc_run(
    paste("test -e", .rpath(remote)),
    modules = FALSE, echo = FALSE
  )
  if (chk$status != 0) stop(.msg("no_remote", remote), call. = FALSE)
  .say("download", cfg$host, remote)
  packed <- hpc_run(
    .pack_command(remote, tarname),
    modules = FALSE, echo = FALSE
  )
  if (packed$status != 0) {
    stop(.msg("pack_failed", remote, packed$stderr), call. = FALSE)
  }
  home <- sub("\\s+$", "", hpc_run("echo \"$HOME\"",
                                   modules = FALSE, echo = FALSE)$stdout)
  tmp <- tempfile("hpcr_")
  dir.create(tmp)
  ssh::scp_download(
    .session(),
    files = paste0(home, "/", tarname),
    to = tmp, verbose = FALSE
  )
  .hpcr$last_use <- Sys.time()
  hpc_run(paste0("rm -f \"$HOME\"/", tarname), modules = FALSE, echo = FALSE)
  archive <- file.path(tmp, tarname)
  if (!file.exists(archive)) stop(.msg("fetch_failed", remote), call. = FALSE)
  utils::untar(archive, exdir = local, tar = "internal")
  unlink(tmp, recursive = TRUE)
  out <- normalizePath(file.path(local, basename(remote)), winslash = "/",
                       mustWork = FALSE)
  .say("download_done", out)
  invisible(out)
}
