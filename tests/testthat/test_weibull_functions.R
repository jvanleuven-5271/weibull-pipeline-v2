# tests/testthat/test_weibull_functions.R
# Unit Tests for Weibull Functions

library(testthat)

# Source the functions to test
source(here::here("src", "R", "utils.R"))

# =============================================================================
# Test Weibull Survival Function
# =============================================================================

test_that("S_weibull returns correct values", {
  # At time 0, survival should be 1
  expect_equal(S_weibull(0, scale = 1, shape = 1), 1)
  
  # Survival should decrease over time
  expect_lt(S_weibull(1, scale = 1, shape = 1), 1)
  expect_gt(S_weibull(1, scale = 1, shape = 1), 0)
  
  # At large times, survival approaches 0
  expect_lt(S_weibull(100, scale = 1, shape = 1), 0.01)
})

test_that("S_weibull validates inputs", {
  # Should error on negative time
  expect_error(S_weibull(-1, scale = 1, shape = 1))
  
  # Should error on non-positive scale
  expect_error(S_weibull(1, scale = -1, shape = 1))
  expect_error(S_weibull(1, scale = 0, shape = 1))
  
  # Should error on non-positive shape
  expect_error(S_weibull(1, scale = 1, shape = -1))
  expect_error(S_weibull(1, scale = 1, shape = 0))
  
  # Should error on non-numeric inputs
  expect_error(S_weibull("1", scale = 1, shape = 1))
  expect_error(S_weibull(1, scale = "1", shape = 1))
  expect_error(S_weibull(1, scale = 1, shape = "1"))
})

test_that("S_weibull handles vector inputs", {
  times <- c(0, 1, 2, 3)
  result <- S_weibull(times, scale = 2, shape = 1)
  
  expect_length(result, 4)
  expect_true(all(result >= 0 & result <= 1))
  # Should be monotonically decreasing
  expect_true(all(diff(result) <= 0))
})

# =============================================================================
# Test Weibull Hazard Function
# =============================================================================

test_that("h_weibull returns positive values", {
  expect_gt(h_weibull(1, scale = 1, shape = 1), 0)
  expect_gt(h_weibull(5, scale = 2, shape = 1.5), 0)
})

test_that("h_weibull shape effects", {
  # Shape < 1: decreasing hazard
  h1 <- h_weibull(1, scale = 2, shape = 0.5)
  h2 <- h_weibull(2, scale = 2, shape = 0.5)
  expect_gt(h1, h2)
  
  # Shape = 1: constant hazard (exponential)
  h1 <- h_weibull(1, scale = 2, shape = 1)
  h2 <- h_weibull(2, scale = 2, shape = 1)
  expect_equal(h1, h2, tolerance = 1e-10)
  
  # Shape > 1: increasing hazard
  h1 <- h_weibull(1, scale = 2, shape = 2)
  h2 <- h_weibull(2, scale = 2, shape = 2)
  expect_lt(h1, h2)
})

# =============================================================================
# Test Transition Probability Calculation
# =============================================================================

test_that("calc_transition_prob works correctly", {
  # If S(t+1) = S(t), no transition occurs
  expect_equal(calc_transition_prob(0.8, 0.8), 0)
  
  # If S(t+1) < S(t), transition probability > 0
  expect_gt(calc_transition_prob(0.8, 0.6), 0)
  
  # Transition probability should be between 0 and 1
  result <- calc_transition_prob(0.9, 0.5)
  expect_gte(result, 0)
  expect_lte(result, 1)
})

test_that("calc_transition_prob handles edge cases", {
  # When S(t) = 0, should warn but not crash
  expect_warning(calc_transition_prob(0, 0.5))
  
  # Result should be bounded
  result <- suppressWarnings(calc_transition_prob(0.1, 0.2))
  expect_gte(result, 0)
  expect_lte(result, 1)
})

# =============================================================================
# Test Mouse-to-Human Scaling
# =============================================================================

test_that("scale_mouse_to_human works correctly", {
  # 7 mouse days should equal 1 human week
  expect_equal(scale_mouse_to_human(7, ratio = 7), 1)
  
  # 14 mouse days should equal 2 human weeks
  expect_equal(scale_mouse_to_human(14, ratio = 7), 2)
  
  # Should handle vectors
  mouse_days <- c(7, 14, 21)
  result <- scale_mouse_to_human(mouse_days, ratio = 7)
  expect_equal(result, c(1, 2, 3))
})

test_that("scale_mouse_to_human metabolic correction", {
  # With metabolic correction, result should differ
  basic <- scale_mouse_to_human(7, ratio = 7, use_metabolic = FALSE)
  metabolic <- scale_mouse_to_human(7, ratio = 7, use_metabolic = TRUE)
  
  expect_false(basic == metabolic)
  expect_gt(metabolic, 0)
})

# =============================================================================
# Test Validation Functions
# =============================================================================

test_that("check_required_cols works", {
  good_df <- data.frame(day = 1:10, wound_area = runif(10), mouse_id = 1)
  expect_silent(check_required_cols(good_df, c("day", "wound_area")))
  
  bad_df <- data.frame(day = 1:10)
  expect_error(check_required_cols(bad_df, c("day", "wound_area")))
})

test_that("check_na_values detects NAs", {
  df_with_na <- data.frame(
    a = c(1, 2, NA, 4),
    b = c(1, 2, 3, 4)
  )
  
  result <- check_na_values(df_with_na)
  
  expect_equal(nrow(result), 2)
  expect_equal(result$na_count[result$column == "a"], 1)
  expect_equal(result$na_count[result$column == "b"], 0)
})

# =============================================================================
# Test Summary Statistics
# =============================================================================

test_that("summary_by_group calculates correctly", {
  df <- data.frame(
    value = c(1, 2, 3, 4, 5, 6),
    group = c("A", "A", "A", "B", "B", "B")
  )
  
  result <- summary_by_group(df, "value", "group")
  
  expect_equal(nrow(result), 2)
  expect_equal(result$mean[result$group == "A"], 2)
  expect_equal(result$mean[result$group == "B"], 5)
})

# =============================================================================
# Test Formatting Functions
# =============================================================================

test_that("format_decimal works", {
  expect_equal(format_decimal(1.23456, 2), "1.23")
  expect_equal(format_decimal(1.23456, 4), "1.2346")
  expect_equal(nchar(format_decimal(1.2, 3)), 4)  # "1.200"
})

message("✓ All Weibull function tests completed")
