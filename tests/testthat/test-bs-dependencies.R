test_that("read-only scripts can be copied again when rendering a dependency", {
  skip_on_os("windows")

  dir <- withr::local_tempdir()
  script <- file.path(dir, "readonly.js")
  contents <- "window.example = true;"
  writeLines(contents, script)
  Sys.chmod(script, "0444")
  skip_if(file.access(script, 2) == 0L, "Read-only files are writable here")

  cache <- sass::sass_file_cache(dir = file.path(dir, "cache"))
  theme <- bs_theme(version = 5)
  render_dependency <- function() {
    bs_dependency(
      input = ".example { color: red; }",
      theme = theme,
      name = "readonly-script-test",
      version = "1.0",
      .dep_args = list(script = script),
      .sass_args = list(cache = cache)
    )
  }

  first <- render_dependency()
  withr::defer(unlink(first$src$file, recursive = TRUE))
  second <- render_dependency()

  expect_identical(second$src$file, first$src$file)
  expect_identical(second$script, "readonly.js")
  expect_identical(readLines(file.path(second$src$file, second$script)), contents)
})
