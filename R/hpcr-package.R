#' hpcr: run R work on a cluster from RStudio
#'
#' Typical session:
#' \preformatted{
#' library(hpcr)
#' hpc_config(user = "your_username", account = "def-yourgroup")  # once
#' hpc_connect()                      # Duo on the phone
#' hpc_upload("C:/my/project")        # send a folder
#' hpc_submit("sbatch job.sh", dir = "~/hpcr/project")
#' hpc_wait()                         # or come back later: hpc_status()
#' hpc_download("~/hpcr/project/results", "C:/my/project")
#' hpc_disconnect()
#' }
#' Messages follow the language of the R session, or hpc_language("fr")
#' / hpc_language("en").
#'
#' Options: \code{hpcr.idle} (seconds, default 900): after this idle time,
#' the connection is opened again (one more Duo approval) rather than
#' reused, because a dead connection can crash R.
#'
#' @keywords internal
"_PACKAGE"
