accordion_headers <- function(x) {
  htmltools::tagQuery(x)$find(".accordion-header")$selectedTags()
}

tag_attrs <- function(tags, attr) {
  unname(vapply(tags, htmltools::tagGetAttribute, character(1), attr))
}

header_attr <- function(x, attr) {
  tag_attrs(accordion_headers(x), attr)
}

capture_insert_message <- function(panel, ...) {
  session <- shiny::MockShinySession$new()

  input_id <- NULL
  message <- NULL

  session$sendInputMessage <- function(inputId, message_) {
    input_id <<- inputId
    message <<- message_
  }

  accordion_panel_insert(id = "acc", panel = panel, session = session, ...)
  session$flushReact()

  list(input_id = input_id, message = message)
}

test_that("accordion_panel() header is a level 2 heading by default", {
  header <- accordion_headers(accordion_panel("A", "a"))

  expect_length(header, 1)
  expect_equal(htmltools::tagGetAttribute(header[[1]], "role"), "heading")
  expect_equal(htmltools::tagGetAttribute(header[[1]], "aria-level"), "2")
})

test_that("accordion_panel() header contains only the toggle button", {
  header <- htmltools::tagQuery(accordion_panel("A", "a", icon = "i"))$find(
    ".accordion-header"
  )

  children <- header$children()
  expect_equal(children$length(), 1)
  expect_true(children$hasClass("accordion-button"))
  expect_equal(children$selectedTags()[[1]]$name, "button")
})

test_that("accordion() panel headers are level 2 headings by default", {
  x <- accordion(
    accordion_panel("A", "a"),
    accordion_panel("B", "b")
  )

  expect_equal(header_attr(x, "role"), c("heading", "heading"))
  expect_equal(header_attr(x, "aria-level"), c("2", "2"))
})

test_that("accordion(heading_level=) sets the level on every panel header", {
  x <- accordion(
    accordion_panel("A", "a"),
    accordion_panel("B", "b"),
    accordion_panel("C", "c"),
    heading_level = 3
  )

  # Exactly one value per header, i.e., the default isn't appended to
  expect_equal(header_attr(x, "aria-level"), c("3", "3", "3"))
  expect_equal(header_attr(x, "role"), rep("heading", 3))
})

test_that("accordion(heading_level=) works with open and multiple = FALSE", {
  x <- accordion(
    accordion_panel("A", "a"),
    accordion_panel("B", "b"),
    id = "acc",
    multiple = FALSE,
    open = "B",
    heading_level = 4
  )
  tq <- htmltools::tagQuery(x)

  expect_equal(header_attr(x, "aria-level"), c("4", "4"))

  # Existing behavior is unchanged
  expect_equal(tq$find(".accordion-collapse.show")$length(), 1)
  expect_equal(tq$find(".accordion-button.collapsed")$length(), 1)
  expect_equal(
    tag_attrs(tq$find(".accordion-button")$selectedTags(), "aria-expanded"),
    c("false", "true")
  )
  expect_equal(
    tag_attrs(tq$find(".accordion-collapse")$selectedTags(), "data-bs-parent"),
    c("#acc", "#acc")
  )
})

test_that("accordion() validates heading_level", {
  panel <- accordion_panel("A", "a")

  expect_snapshot(error = TRUE, accordion(panel, heading_level = 0))
  expect_snapshot(error = TRUE, accordion(panel, heading_level = 2.5))
  expect_snapshot(error = TRUE, accordion(panel, heading_level = "2"))
  expect_snapshot(error = TRUE, accordion(panel, heading_level = 7))
})

test_that("nested accordions retain independent heading levels", {
  inner <- accordion(
    accordion_panel("Inner A", "a"),
    accordion_panel("Inner B", "b"),
    heading_level = 4
  )

  x <- accordion(
    accordion_panel("Outer A", inner),
    accordion_panel("Outer B", "b"),
    heading_level = 3
  )

  expect_equal(header_attr(x, "aria-level"), c("3", "4", "4", "3"))
})

test_that("accordion_panel_insert() uses level 2 by default", {
  result <- capture_insert_message(accordion_panel("Inserted", "Content"))

  expect_equal(result$input_id, "acc")
  expect_equal(result$message$method, "insert")
  expect_match(result$message$panel$html, 'role="heading"')
  expect_match(result$message$panel$html, 'aria-level="2"')
})

test_that("accordion_panel_insert() applies heading_level", {
  result <- capture_insert_message(
    accordion_panel("Inserted", "Content"),
    heading_level = 4
  )

  expect_match(result$message$panel$html, 'role="heading"')
  expect_match(result$message$panel$html, 'aria-level="4"')
})

test_that("accordion_panel_insert() preserves nested heading levels", {
  panel <- accordion_panel(
    "Outer",
    accordion(accordion_panel("Inner", "Content"), heading_level = 4)
  )

  result <- capture_insert_message(panel, heading_level = 3)

  html <- result$message$panel$html
  levels <- regmatches(html, gregexpr('aria-level="[0-9]+"', html))[[1]]
  expect_equal(levels, c('aria-level="3"', 'aria-level="4"'))
})

test_that("accordion_panel_insert() validates heading_level", {
  panel <- accordion_panel("A", "a")
  insert <- function(...) capture_insert_message(panel, ...)

  expect_snapshot(error = TRUE, insert(heading_level = 0))
})
