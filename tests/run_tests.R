# tests/run_tests.R
# Test Runner for Weibull Pipeline
# Execute all unit tests and report results

# Load required packages
if (!requireNamespace("testthat", quietly = TRUE)) {
  stop("Package 'testthat' required. Install with: install.packages('testthat')")
}

library(testthat)

# Source utility functions
source(here::here("config", "paths.R"))
source(here::here("src", "R", "utils.R"))
source(here::here("src", "R", "data_validation.R"))

# Run all tests
message("\n" %>% rep(70) %>% paste(collapse = "="))
message("Running Weibull Pipeline Test Suite")
message(Sys.time())
message("=" %>% rep(70) %>% paste(collapse = "="))

# Run tests from testthat directory
test_results <- test_dir(
  path = here::here("tests", "testthat"),
  reporter = "progress",
  stop_on_failure = FALSE
)

# Print summary
message("\n" %>% rep(70) %>% paste(collapse = "="))
message("Test Summary")
message("=" %>% rep(70) %>% paste(collapse = "="))

# Testthat 3.0+ uses different structure
if (inherits(test_results, "testthat_results")) {
  print(test_results)
} else {
  message(glue::glue("Tests completed"))
}

message("\n✓ Test suite execution complete")
