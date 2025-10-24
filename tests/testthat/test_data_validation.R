# tests/testthat/test_data_validation.R
# Unit Tests for Data Validation Functions

library(testthat)
library(dplyr)

# Source the functions to test
source(here::here("src", "R", "data_validation.R"))

# =============================================================================
# Test Data Structure Validation
# =============================================================================

test_that("validate_mouse_data accepts valid data", {
  valid_df <- data.frame(
    mouse_id = rep(1:3, each = 5),
    day = rep(0:4, 3),
    wound_area = runif(15, 0, 100),
    treatment_group = rep(c("Control", "Phage"), length.out = 15)
  )
  
  expect_silent(
    validate_mouse_data(valid_df, c("mouse_id", "day", "wound_area", "treatment_group"))
  )
})

test_that("validate_mouse_data rejects invalid data", {
  # Missing column
  bad_df <- data.frame(
    mouse_id = 1:10,
    day = 0:9
    # missing wound_area and treatment_group
  )
  
  expect_error(
    validate_mouse_data(bad_df, c("mouse_id", "day", "wound_area", "treatment_group"))
  )
})

test_that("validate_mouse_data rejects non-data.frame", {
  expect_error(validate_mouse_data(c(1, 2, 3)))
  expect_error(validate_mouse_data(matrix(1:10, ncol = 2)))
})

# =============================================================================
# Test Outlier Detection
# =============================================================================

test_that("detect_outliers_iqr identifies outliers", {
  # Normal data with one extreme outlier
  x <- c(rnorm(100, mean = 10, sd = 2), 100)
  
  outliers <- detect_outliers_iqr(x, threshold = 3)
  
  expect_true(outliers[101])  # The outlier
  expect_lt(sum(outliers), 5)  # Not many false positives
})

test_that("detect_outliers_iqr handles NA values", {
  x <- c(1, 2, 3, NA, 5, 100)
  
  outliers <- detect_outliers_iqr(x)
  
  expect_false(outliers[4])  # NA should not be marked as outlier
  expect_true(outliers[6])   # 100 is outlier
})

# =============================================================================
# Test Survival Data Validation
# =============================================================================

test_that("validate_survival_format accepts valid data", {
  valid_df <- data.frame(
    time = c(1, 2, 3, 4, 5),
    status = c(1, 0, 1, 1, 0)
  )
  
  expect_silent(validate_survival_format(valid_df, "time", "status"))
})

test_that("validate_survival_format rejects negative times", {
  bad_df <- data.frame(
    time = c(-1, 2, 3),
    status = c(1, 0, 1)
  )
  
  expect_error(validate_survival_format(bad_df, "time", "status"))
})

test_that("validate_survival_format rejects non-binary status", {
  bad_df <- data.frame(
    time = c(1, 2, 3),
    status = c(1, 2, 3)  # Should be 0/1
  )
  
  expect_error(validate_survival_format(bad_df, "time", "status"))
})

test_that("validate_survival_format rejects NA values", {
  bad_df <- data.frame(
    time = c(1, 2, NA),
    status = c(1, 0, 1)
  )
  
  expect_error(validate_survival_format(bad_df, "time", "status"))
})

# =============================================================================
# Test Completeness Check
# =============================================================================

test_that("check_completeness identifies missing data", {
  df_with_missing <- data.frame(
    a = c(1, 2, NA, 4, NA),
    b = c(1, 2, 3, 4, 5),
    c = c(NA, NA, NA, 4, 5)
  )
  
  result <- check_completeness(df_with_missing, threshold = 0.3)
  
  expect_equal(nrow(result), 3)
  expect_equal(result$n_missing[result$column == "a"], 2)
  expect_equal(result$n_missing[result$column == "b"], 0)
  expect_equal(result$n_missing[result$column == "c"], 3)
})

# =============================================================================
# Test Weibull Parameter Validation
# =============================================================================

test_that("validate_weibull_params accepts valid parameters", {
  expect_silent(validate_weibull_params(shape = 2, scale = 5))
  expect_silent(validate_weibull_params(shape = 0.5, scale = 10))
  expect_true(validate_weibull_params(shape = 1.5, scale = 3))
})

test_that("validate_weibull_params warns on invalid parameters", {
  # Negative parameters
  expect_warning(validate_weibull_params(shape = -1, scale = 5))
  expect_warning(validate_weibull_params(shape = 2, scale = -5))
  
  # Zero parameters
  expect_warning(validate_weibull_params(shape = 0, scale = 5))
  expect_warning(validate_weibull_params(shape = 2, scale = 0))
})

test_that("validate_weibull_params warns on extreme parameters", {
  # Shape too large
  expect_warning(validate_weibull_params(shape = 15, scale = 5))
  
  # Shape too small
  expect_warning(validate_weibull_params(shape = 0.05, scale = 5))
})

# =============================================================================
# Test Closure Data Validation
# =============================================================================

test_that("validate_closure_data detects issues", {
  # Create test data with some issues
  test_df <- data.frame(
    mouse_id = c(1, 1, 2, 2, 3, 3),
    day = c(0, 1, 0, 1, 0, 1),
    wound_area = c(100, 50, 100, -10, 100, 50),  # One negative
    treatment_group = c("Control", "Control", "Phage", "Phage", "Control", "Control")
  )
  
  # Should warn about negative wound area
  expect_warning(
    validate_closure_data(test_df)
  )
})

message("✓ All data validation tests completed")
