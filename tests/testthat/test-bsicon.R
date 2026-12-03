library(bsicons)
library(bslib)
library(htmltools)

bs_deps <- bs_theme_dependencies(bs_theme())

# @param name a name for the snapshot
# @param ... a collection of UI elements
expect_snapshot_html <- function(name, ...) {
  # Only do browser based snapshotting on GHA mac
  skip_if_not_on_gha_mac()

  # I would love to use servr::httd() to serve up the file, but for some reason
  # that isn't working with webshot, so use python+processx instead
  skip_if(
    Sys.which("python3") == "",
    "python3 is required to do browser based testing"
  )

  withr::with_tempdir({
    py <- processx::process$new("python3", c("-m", "http.server", "4000"))

    html <- div(id = "main_content", bs_deps, ...)
    save_html(html, "index.html")

    png <- webshot2::webshot("http://localhost:4000", selector = "#main_content")
    expect_snapshot_file(png, name = name)
  })
}

test_that("bs_icon() returns a SVG string and renders as HTML", {

  globe <- bs_icon("globe", size = "5rem")
  expect_snapshot(as.character(globe), cran = TRUE)

  rocket <- bs_icon(
    "rocket", size = "7rem",
    class = "text-success mt-1",
    title = "A rocket ship",
    border = "2px solid red"
  )
  expect_snapshot(as.character(rocket), cran = TRUE)


  expect_snapshot_html(
    name = "main-icon-test.png",
    globe, rocket,
    bs_icon("0-circle-fill", size = "5rem", class = "text-primary")
  )
})

test_that("decorative icons are hidden from assistive technologies", {
  icon <- as.character(bs_icon("search", a11y = "deco"))

  expect_match(icon, 'aria-hidden="true"', fixed = TRUE)
  expect_match(icon, 'focusable="false"', fixed = TRUE)

  expect_no_match(icon, 'role="img"', fixed = TRUE)
  expect_no_match(icon, "aria-label=", fixed = TRUE)
})

test_that("semantic icons have image semantics and an accessible name", {
  icon <- as.character(bs_icon(
    "search",
    title = "Search",
    a11y = "sem"
  ))

  expect_match(icon, 'role="img"', fixed = TRUE)
  expect_match(icon, 'aria-label="Search"', fixed = TRUE)
  expect_match(icon, "<title>Search</title>", fixed = TRUE)

  expect_no_match(icon, 'aria-hidden="true"', fixed = TRUE)
  expect_no_match(icon, 'focusable="false"', fixed = TRUE)
})

test_that("semantic icon accessible names are escaped", {
  icon <- as.character(bs_icon(
    "search",
    title = 'Search "records" & files',
    a11y = "sem"
  ))

  expect_match(
    icon,
    'aria-label="Search &quot;records&quot; &amp; files"',
    fixed = TRUE
  )

  expect_match(
    icon,
    "<title>Search \"records\" &amp; files</title>",
    fixed = TRUE
  )
})

test_that("auto resolves to decorative without a non-empty title", {
  icons <- list(
    missing = as.character(bs_icon("search")),
    empty = as.character(bs_icon("search", title = "")),
    whitespace = as.character(bs_icon("search", title = "  "))
  )

  for (icon in icons) {
    expect_match(icon, 'aria-hidden="true"', fixed = TRUE)
    expect_match(icon, 'focusable="false"', fixed = TRUE)

    expect_no_match(icon, 'role="img"', fixed = TRUE)
    expect_no_match(icon, "aria-label=", fixed = TRUE)
  }
})

test_that("auto resolves to semantic with a non-empty title", {
  icon <- as.character(bs_icon(
    "search",
    title = "Search"
  ))

  expect_match(icon, 'role="img"', fixed = TRUE)
  expect_match(icon, 'aria-label="Search"', fixed = TRUE)
  expect_match(icon, "<title>Search</title>", fixed = TRUE)

  expect_no_match(icon, 'aria-hidden="true"', fixed = TRUE)
})

test_that("semantic icons require a non-empty accessible name", {
  expect_error(
    bs_icon("search", title = "", a11y = "sem"),
    "A semantic icon must have a non-empty accessible name.",
    fixed = TRUE
  )

  expect_error(
    bs_icon("search", title = "  ", a11y = "sem"),
    "A semantic icon must have a non-empty accessible name.",
    fixed = TRUE
  )
})

test_that("a11y none adds no accessibility attributes", {
  icon <- as.character(bs_icon(
    "search",
    title = "Search",
    a11y = "none"
  ))

  expect_match(icon, "<title>Search</title>", fixed = TRUE)

  expect_no_match(icon, "aria-hidden=", fixed = TRUE)
  expect_no_match(icon, "aria-label=", fixed = TRUE)
  expect_no_match(icon, 'role="img"', fixed = TRUE)
  expect_no_match(icon, "focusable=", fixed = TRUE)
})

test_that("title must be a single non-missing string or NULL", {
  expect_no_error(bs_icon("search", title = NULL))
  expect_no_error(bs_icon("search", title = "Search"))

  expect_error(
    bs_icon("search", title = NA_character_),
    "`title` must be a single string",
    fixed = TRUE
  )

  expect_error(
    bs_icon("search", title = c("Search", "Find")),
    "`title` must be a single string",
    fixed = TRUE
  )

  expect_error(
    bs_icon("search", title = 1),
    "`title` must be a single string",
    fixed = TRUE
  )

  expect_error(
    bs_icon("search", title = TRUE),
    "`title` must be a single string",
    fixed = TRUE
  )
})

test_that("semantic icons use the icon name when title is missing", {
  icon <- as.character(bs_icon("search", a11y = "sem"))

  expect_match(icon, 'role="img"', fixed = TRUE)
  expect_match(icon, 'aria-label="search"', fixed = TRUE)
  expect_match(icon, "<title>search</title>", fixed = TRUE)
})
