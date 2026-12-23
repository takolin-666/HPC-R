#' Open the template script for a new project
#'
#' Copies the template "lancer_sur_hpc.R" (settings box at the top, then
#' everything is automatic) into a folder, and opens it in RStudio.
#'
#' @param folder Where to put the copy. By default, the working
#'   directory.
#' @return The path of the copy, invisibly.
#' @export
hpc_template <- function(folder = getwd()) {
  src <- system.file("modeles", "lancer_sur_hpc.R", package = "hpcr")
  dest <- file.path(folder, "lancer_sur_hpc.R")
  if (file.exists(dest)) {
    dest <- file.path(
      folder,
      paste0("lancer_sur_hpc_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".R")
    )
  }
  file.copy(src, dest)
  .say("template", dest)
  if (requireNamespace("rstudioapi", quietly = TRUE) &&
      rstudioapi::isAvailable()) {
    rstudioapi::navigateToFile(dest)
  }
  invisible(dest)
}
