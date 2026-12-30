test_that("navset_bar() warns if using deprecated args", {
  lifecycle::expect_deprecated(
    navset_bar(position = "fixed-top")
  )
  lifecycle::expect_deprecated(
    navset_bar(bg = "red")
  )
  lifecycle::expect_deprecated(
    navset_bar(inverse = TRUE)
  )
  lifecycle::expect_deprecated(
    navset_bar(collapsible = FALSE)
  )
})

test_that("navset_bar() warns if `navbar_options()` collide with direct deprecated options", {
  rlang::local_options(lifecycle_verbosity = "quiet")

  expect_warning(
    navset_bar(
      position = "fixed-top",
      navbar_options = navbar_options(position = "static-top")
    )
  )

  expect_warning(
    navset_bar(
      bg = "red",
      navbar_options = navbar_options(bg = "blue")
    )
  )

  expect_warning(
    navset_bar(
      inverse = TRUE,
      navbar_options = navbar_options(theme = "light")
    )
  )

  expect_warning(
    navset_bar(
      collapsible = FALSE,
      navbar_options = navbar_options(collapsible = TRUE)
    )
  )
})

test_that("shiny:navbarPage() is unaffected", {
  rlang::local_options(lifecycle_verbosity = "warning")

  expect_silent(
    shiny::navbarPage(title = "test")
  )

  expect_silent(
    shiny::navbarPage(
      title = "test",
      bg = "red",
      collapsible = TRUE,
      inverse = TRUE,
      position = "fixed-top"
    )
  )
})

show_navbar_markup <- function(navbar) {
  nb <- navbar[[1]]
  nb$children <- NULL
  cat(format(nb))
}

test_that("navbar markup snapshots", {
  expect_snapshot(
    show_navbar_markup(navs_bar_(theme = bs_theme(version = 3)))
  )

  expect_snapshot(
    show_navbar_markup(navs_bar_(theme = bs_theme(version = 4)))
  )

  expect_snapshot(
    show_navbar_markup(navs_bar_(theme = bs_theme(version = 5)))
  )

  expect_snapshot(
    show_navbar_markup(
      navs_bar_(
        theme = bs_theme(version = 4),
        navbar_options = navbar_options(theme = "dark")
      )
    )
  )

  expect_snapshot(
    show_navbar_markup(
      navs_bar_(
        theme = bs_theme(version = 4),
        navbar_options = navbar_options(theme = "light")
      )
    )
  )

  expect_snapshot(
    show_navbar_markup(
      navs_bar_(
        theme = bs_theme(version = 4),
        navbar_options = navbar_options(bg = "#000")
      )
    )
  )

  expect_snapshot(
    show_navbar_markup(
      navs_bar_(
        theme = bs_theme(version = 5),
        navbar_options = navbar_options(theme = "dark")
      )
    )
  )

  expect_snapshot(
    show_navbar_markup(
      navs_bar_(
        theme = bs_theme(version = 5),
        navbar_options = navbar_options(theme = "light")
      )
    )
  )

  expect_snapshot(
    show_navbar_markup(
      navs_bar_(
        theme = bs_theme(version = 5),
        navbar_options = navbar_options(bg = "#000")
      )
    )
  )

  expect_snapshot(
    show_navbar_markup(
      navs_bar_(
        theme = bs_theme(version = 5),
        navbar_options = navbar_options(
          theme = "light",
          `data-bs-theme` = "dark"
        )
      )
    )
  )

  expect_snapshot(
    show_navbar_markup(
      navs_bar_(
        theme = bs_theme(version = 5),
        navbar_options = navbar_options(class = "bg-primary", theme = "dark")
      )
    )
  )
})


# tabset ids -------------------------------------------------------------------

tabset_ids_of <- function(x) {
  html <- as.character(htmltools::renderTags(x)$html)
  matches <- regmatches(html, gregexpr('data-tabsetid="[^"]*"', html))[[1]]
  sub('^data-tabsetid="(.*)"$', "\\1", matches)
}

test_that("a tabset with an id uses it as the tabset id", {
  x <- navset_tab(nav_panel("a", "a"), nav_panel("b", "b"), id = "my_tabs")
  html <- as.character(htmltools::renderTags(x)$html)

  # Both the <ul> and the <div class="tab-content"> share the id
  expect_equal(tabset_ids_of(x), c("my_tabs", "my_tabs"))
  # Tabs and panels reference each other by id.
  expect_true(grepl('id="tab-my_tabs-1-tab"', html, fixed = TRUE))
  expect_true(grepl('id="tab-my_tabs-1"', html, fixed = TRUE))
  expect_true(grepl('href="#tab-my_tabs-1"', html, fixed = TRUE))
  expect_true(grepl('aria-controls="tab-my_tabs-1"', html, fixed = TRUE))
  expect_true(grepl('aria-labelledby="tab-my_tabs-1-tab"', html, fixed = TRUE))
  # IDs and references are generated independently for subsequent tabs.
  expect_true(grepl('id="tab-my_tabs-2-tab"', html, fixed = TRUE))
  expect_true(grepl('id="tab-my_tabs-2"', html, fixed = TRUE))
  expect_true(grepl('href="#tab-my_tabs-2"', html, fixed = TRUE))
  expect_true(grepl('aria-controls="tab-my_tabs-2"', html, fixed = TRUE))
  expect_true(grepl('aria-labelledby="tab-my_tabs-2-tab"', html, fixed = TRUE))
})

test_that("a hidden tab panel retains its tab relationship", {
  x <- navset_hidden(
    id = "my_tabs",
    nav_panel_hidden("a", "a")
  )
  html <- as.character(htmltools::renderTags(x)$html)

  expect_true(grepl('id="tab-my_tabs-1-tab"', html, fixed = TRUE))
  expect_true(grepl('id="tab-my_tabs-1"', html, fixed = TRUE))
  expect_true(grepl('href="#tab-my_tabs-1"', html, fixed = TRUE))
  expect_true(grepl('aria-controls="tab-my_tabs-1"', html, fixed = TRUE))
  expect_true(grepl('aria-labelledby="tab-my_tabs-1-tab"', html, fixed = TRUE))
})

test_that("inserted tabs use a unique tab id instead of the placeholder", {
  with_private_seed()
  build_inserted_tab <- function() {
    item <- buildTabItem(
      "id",
      "tsid",
      TRUE,
      divTag = nav_panel("Dynamic", "content")
    )
    list(
      tab = as.character(htmltools::renderTags(item$liTag)$html),
      panel = as.character(htmltools::renderTags(item$divTag)$html)
    )
  }

  first <- build_inserted_tab()
  second <- build_inserted_tab()

  # The panel id and href keep their placeholders for Shiny to rewrite...
  expect_true(grepl('href="#tab-tsid-id"', first$tab, fixed = TRUE))
  expect_true(grepl('id="tab-tsid-id"', first$panel, fixed = TRUE))

  # ...but `aria-controls` is omitted: the placeholder is renamed by Shiny
  # without updating the attribute, and Shiny sets it once it finalizes the
  # tab/panel relationship (rstudio/shiny#4479).
  expect_false(grepl("aria-controls", first$tab, fixed = TRUE))
  expect_false(grepl("aria-controls", first$panel, fixed = TRUE))

  # The tab id and the panel's aria-labelledby are unique and matched
  tab_id <- sub('.*<a id="([^"]+)".*', "\\1", first$tab)
  expect_match(tab_id, "^bslib-nav-tab-[0-9]+$")
  expect_true(
    grepl(paste0('id="', tab_id, '"'), first$tab, fixed = TRUE)
  )
  expect_true(
    grepl(paste0('aria-labelledby="', tab_id, '"'), first$panel, fixed = TRUE)
  )

  # Separate inserted tabs get separate ids
  tab_id_second <- sub('.*<a id="([^"]+)".*', "\\1", second$tab)
  expect_false(identical(tab_id, tab_id_second))
})

test_that("the required Shiny version still predates shiny#4479", {
  # buildNavItem()/liTag() work around Shiny not finalizing the tab/panel ARIA
  # ids when it inserts a tab (rstudio/shiny#4476). rstudio/shiny#4479 sets
  # the tab id and `aria-controls`, and restores the panel's
  # `aria-labelledby`, so the workaround can go once bslib requires a Shiny
  # that includes it (expected in Shiny 1.17.0).
  #
  # If this test fails, bslib's minimum shiny version (in DESCRIPTION) is newer
  # than the last release without #4479. Either the new minimum includes the
  # fix -- then remove the `placeholder` branch in buildNavItem()/liTag() and
  # delete this test -- or it doesn't, in which case update
  # `shiny_release_without_fix` below.
  shiny_release_without_fix <- "1.16.1"

  # `system.file()` also works under R CMD check, where the tests run against
  # the installed package rather than the source tree. Installed DESCRIPTION
  # fields may be wrapped, so collapse whitespace before matching.
  desc <- read.dcf(system.file("DESCRIPTION", package = "bslib"))
  deps <- desc[1, intersect(c("Imports", "Suggests"), colnames(desc))]
  deps <- gsub("[[:space:]]+", " ", paste(deps, collapse = ","))
  shiny_import <- grep(
    "^shiny\\b",
    strsplit(deps, ", ")[[1]],
    value = TRUE
  )
  shiny_required <- if (length(shiny_import) && grepl(">=", shiny_import)) {
    version <- regmatches(
      shiny_import,
      regexpr("[0-9]+(\\.[0-9]+)+", shiny_import)
    )
    package_version(version)
  } else {
    package_version("0.0.0")
  }

  if (shiny_required > package_version(shiny_release_without_fix)) {
    fail(paste0(
      "bslib now requires shiny >= ",
      shiny_required,
      ", which is newer than the Shiny release without ",
      "rstudio/shiny#4479 (",
      shiny_release_without_fix,
      ").\n",
      "If the new minimum includes #4479, remove the `placeholder` branch in ",
      "buildNavItem()/liTag() and delete this test."
    ))
  } else {
    succeed()
  }
})

test_that("a tabset with an id renders identically every time", {
  render_once <- function() {
    as.character(
      htmltools::renderTags(
        navset_tab(nav_panel("a", "a"), nav_panel("b", "b"), id = "my_tabs")
      )$html
    )
  }

  expect_identical(render_once(), render_once())
})

test_that("a tabset without an id still gets a random tabset id", {
  first <- tabset_ids_of(navset_tab(nav_panel("a", "a")))
  second <- tabset_ids_of(navset_tab(nav_panel("a", "a")))

  expect_length(first, 2)
  expect_equal(first[[1]], first[[2]])
  expect_match(first[[1]], "^[0-9]+$")
  # ...but separate renders do not agree, since there is no id to key off
  expect_false(identical(first[[1]], second[[1]]))
})

test_that("a nav_menu() keeps its own random tabset id", {
  ids <- tabset_ids_of(
    navset_tab(
      nav_panel("a", "a"),
      nav_menu("Menu", nav_panel("c", "c")),
      id = "my_tabs"
    )
  )

  # <ul>, the dropdown <ul>, and the tab content <div>
  expect_equal(ids[[1]], "my_tabs")
  expect_match(ids[[2]], "^[0-9]+$")
  expect_equal(ids[[3]], "my_tabs")
})

test_that("a module-namespaced id is used as-is", {
  ids <- tabset_ids_of(
    navset_tab(nav_panel("a", "a"), id = shiny::NS("mod")("tabs"))
  )

  expect_equal(ids[[1]], "mod-tabs")
})
