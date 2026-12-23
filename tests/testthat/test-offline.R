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

test_that("remote paths keep ~ and survive spaces and quotes", {
  expect_equal(hpcr:::.rpath("~"), "\"$HOME\"")
  expect_equal(hpcr:::.rpath("~/a b"), "\"$HOME\"/'a b'")
  expect_equal(hpcr:::.rpath("/x/it's"), shQuote("/x/it's"))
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
