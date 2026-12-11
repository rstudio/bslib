test_that("themer_code() formats bs_theme() code", {
  expect_equal(
    themer_code(list(primary = "#007bff")),
    'bs_theme_update(theme, primary = "#007bff")'
  )
  expect_equal(
    themer_code(list(preset = "darkly", font_scale = 1.2)),
    'bs_theme_update(theme, preset = "darkly", font_scale = 1.2)'
  )
  expect_equal(
    themer_code(list(base_font = rlang::expr(font_google("Roboto")))),
    'bs_theme_update(theme, base_font = font_google("Roboto"))'
  )
})

test_that("themer_code() formats Rmd theme yaml", {
  expect_equal(
    themer_code(list(primary = "#007bff", font_scale = 1.2), rmd = TRUE),
    '    theme:\n      primary: "#007bff"\n      font_scale: 1.2'
  )
  expect_equal(
    themer_code(
      list(base_font = rlang::expr(font_google("Roboto"))),
      rmd = TRUE
    ),
    '    theme:\n      base_font: !expr font_google("Roboto")'
  )
})

test_that("themer UI has a theme code display area", {
  theme <- bs_theme()
  themer_opts <- opts_metadata(theme)
  themer_vars <- unlist(unname(lapply(themer_opts, names)))
  sass_vars <- setdiff(themer_vars, c("preset", "dark-mode"))
  themer_vals <- as.list(get_themer_vals(theme, sass_vars))
  themer_vals$preset <- theme_preset_info(theme)$name
  ui <- bs_themer_ui(themer_opts, themer_vals, theme)
  html <- as.character(ui)
  expect_true(grepl('id="bsthemerCode"', html, fixed = TRUE))
})
