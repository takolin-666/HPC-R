test_that("job numbers are found in sbatch and script outputs", {
  out <- paste(
    "Submitted batch job 12755407",
    "PFS array: 12755408 (20 tasks)",
    "Collection job: 12755409",
    "Results directory: /home/x/run_2026",
    sep = "\n"
  )
  expect_equal(
    hpcr:::.find_jobs(out),
    c("12755407", "12755408", "12755409")
  )
  expect_length(hpcr:::.find_jobs("nothing here"), 0)
})

test_that("commands for the cluster are identical on every system", {
  # Exact strings: they must not depend on Windows, macOS or Linux
  expect_equal(hpcr:::.rpath("~"), "\"$HOME\"")
  expect_equal(hpcr:::.rpath("~/a b"), "\"$HOME\"/'a b'")
  expect_equal(hpcr:::.shq("a \"b\""), "'a \"b\"'")
  expect_equal(
    hpcr:::.wrap_command(c("cd \"$HOME\"/'x y'", "ls")),
    "bash -l -c \"cd \\\"\\$HOME\\\"/'x y'\nls\""
  )
  expect_equal(
    hpcr:::.pack_command("~/a b/c", "t.tar.gz"),
    paste0(
      "cd \"$(dirname \"$HOME\"/'a b/c')\" && ",
      "tar czf \"$HOME\"/t.tar.gz \"$(basename \"$HOME\"/'a b/c')\""
    )
  )
})

test_that("the packing command really works in a Unix shell", {
  skip_on_os("windows")
  skip_if(Sys.which("bash") == "" || Sys.which("tar") == "")
  home <- tempfile("home ")
  dir.create(file.path(home, "dossier test", "sous dossier"),
             recursive = TRUE)
  writeLines("x", file.path(home, "dossier test", "sous dossier", "a.txt"))
  cmd <- hpcr:::.wrap_command(c(
    paste0("export HOME=", hpcr:::.shq(home)),
    hpcr:::.pack_command("~/dossier test/sous dossier", "t.tar.gz")
  ))
  script <- tempfile(fileext = ".sh")
  writeLines(cmd, script)
  expect_equal(system2("bash", script), 0)
  archive <- file.path(home, "t.tar.gz")
  expect_true(file.exists(archive))
  out <- tempfile()
  utils::untar(archive, exdir = out, tar = "internal")
  expect_true(file.exists(file.path(out, "sous dossier", "a.txt")))
})

test_that("messages exist in both languages", {
  for (k in names(hpcr:::.messages)) {
    expect_true(all(c("fr", "en") %in% names(hpcr:::.messages[[k]])), info = k)
  }
  old <- hpcr:::.hpcr$language
  on.exit(assign("language", old, envir = hpcr:::.hpcr))
  assign("language", "en", envir = hpcr:::.hpcr)
  expect_equal(hpcr:::.msg("connected", "fir"), "Connected to fir.")
})

test_that("the prelude sets modules, account and email", {
  cfg <- list(modules = c("StdEnv/2023", "r/4.5.0"),
              account = "def-x", email = "a@b.org")
  p <- hpcr:::.prelude(cfg)
  expect_match(p[1], "module load StdEnv/2023 r/4.5.0")
  expect_match(p[2], "SBATCH_ACCOUNT='def-x'")
  expect_match(p[3], "SBATCH_MAIL_TYPE=END,FAIL")
  expect_length(hpcr:::.prelude(cfg, modules = FALSE), 2)
})

test_that("the default key is in the user folder, not in Documents", {
  key <- hpcr:::.default_key()
  expect_match(key, "[/\\\\]\\.ssh[/\\\\]id_ed25519$")
  if (.Platform$OS.type == "windows") {
    expect_false(grepl("Documents", key))
  }
})

test_that("packages used by a script are found", {
  f <- tempfile(fileext = ".R")
  writeLines(c(
    "library(mirt)", "require('lavaan')", "x <- psych::alpha(d)",
    "# library(commentaire)", "library(stats)", "library(hpcr)"
  ), f)
  expect_setequal(hpcr:::.used_packages(f), c("mirt", "lavaan", "psych"))
})

test_that("the job script for a plain R script is complete", {
  job <- hpcr:::.job_script("mon analyse.R", "proj", "02:00:00", "8G", 4,
                            c("StdEnv/2023", "r/4.5.0"))
  expect_equal(job[1], "#!/bin/bash")
  expect_true("#SBATCH --time=02:00:00" %in% job)
  expect_true("#SBATCH --mem=8G" %in% job)
  expect_true("#SBATCH --cpus-per-task=4" %in% job)
  expect_true("module load StdEnv/2023 r/4.5.0" %in% job)
  expect_equal(job[length(job)], "Rscript --vanilla 'mon analyse.R'")
})

test_that("the template script ships with the package and parses", {
  f <- system.file("modeles", "lancer_sur_hpc.R", package = "hpcr")
  expect_true(file.exists(f))
  expect_silent(parse(f, encoding = "UTF-8"))
})

test_that("hpcr knows when it runs inside a Slurm job", {
  withr_set <- function(v) Sys.setenv(SLURM_JOB_ID = v)
  old <- Sys.getenv("SLURM_JOB_ID", unset = NA)
  on.exit(if (is.na(old)) Sys.unsetenv("SLURM_JOB_ID") else withr_set(old))
  Sys.unsetenv("SLURM_JOB_ID")
  if (!nzchar(Sys.getenv("HPCR_ON_CLUSTER"))) {
    expect_false(hpcr:::.on_cluster())
  }
  withr_set("123")
  expect_true(hpcr:::.on_cluster())
  expect_false(hpc_this_script())
})
