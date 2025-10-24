# src/R/data_validation.R
# Data Validation Functions for Weibull Pipeline
# Ensures data quality and integrity throughout the pipeline

#' Validate Mouse Closure Data Structure
#' 
#' Check that input data has the required structure for analysis
#' 
#' @param df Data frame to validate
#' @param required_cols Character vector of required column names
#' @return Invisible TRUE if validation passes, stops with error otherwise
#' @export
#' 
#' @examples
#' \dontrun{
#' validate_mouse_data(data, c("mouse_id", "day", "wound_area", "treatment_group"))
#' }
validate_mouse_data <- function(df, 
                                required_cols = c("mouse_id", "day", 
                                                 "wound_area", "treatment_group")) {
  
  # Check it's a data frame
  if (!is.data.frame(df)) {
    stop("Input must be a data frame")
  }
  
  # Check for required columns
  missing <- setdiff(required_cols, names(df))
  if (length(missing) > 0) {
    stop(glue::glue(
      "Missing required columns: {paste(missing, collapse=', ')}\n",
      "Available columns: {paste(names(df), collapse=', ')}"
    ))
  }
  
  message("✓ All required columns present")
  invisible(TRUE)
}

#' Validate Closure Data Quality
#' 
#' Comprehensive quality checks for wound closure data
#' 
#' @param df Data frame with wound closure data
#' @return List with validation results
#' @export
validate_closure_data <- function(df) {
  
  checks <- list()
  all_pass <- TRUE
  
  # Check 1: No missing mouse_id
  check_name <- "No missing mouse_id"
  checks[[check_name]] <- !any(is.na(df$mouse_id))
  if (!checks[[check_name]]) {
    warning("Found missing mouse_id values")
    all_pass <- FALSE
  }
  
  # Check 2: Monotonic time within each mouse
  check_name <- "Monotonic time"
  time_check <- df %>%
    dplyr::group_by(mouse_id) %>%
    dplyr::summarise(
      monotonic = all(diff(day) > 0),
      .groups = "drop"
    ) %>%
    dplyr::pull(monotonic)
  
  checks[[check_name]] <- all(time_check)
  if (!checks[[check_name]]) {
    warning("Time is not monotonically increasing for all mice")
    all_pass <- FALSE
  }
  
  # Check 3: Positive wound areas
  check_name <- "Positive wound areas"
  checks[[check_name]] <- all(df$wound_area >= 0, na.rm = TRUE)
  if (!checks[[check_name]]) {
    warning("Found negative wound area values")
    all_pass <- FALSE
  }
  
  # Check 4: Valid treatment groups
  check_name <- "Valid treatment groups"
  checks[[check_name]] <- !any(is.na(df$treatment_group)) && 
                          all(nchar(as.character(df$treatment_group)) > 0)
  if (!checks[[check_name]]) {
    warning("Found missing or empty treatment groups")
    all_pass <- FALSE
  }
  
  # Check 5: Sufficient sample size per group
  check_name <- "Sufficient sample size"
  group_sizes <- df %>%
    dplyr::group_by(treatment_group) %>%
    dplyr::summarise(n = dplyr::n_distinct(mouse_id), .groups = "drop")
  
  min_size <- 5
  checks[[check_name]] <- all(group_sizes$n >= min_size)
  if (!checks[[check_name]]) {
    warning(glue::glue(
      "Some groups have < {min_size} subjects:\n",
      "{paste(capture.output(print(group_sizes)), collapse='\n')}"
    ))
    all_pass <- FALSE
  }
  
  # Print summary
  message("\n=== Data Validation Summary ===")
  for (check in names(checks)) {
    status <- ifelse(checks[[check]], "✓ PASS", "✗ FAIL")
    message(glue::glue("{status}: {check}"))
  }
  
  if (all_pass) {
    message("\n✓ All validation checks passed")
  } else {
    warning("\n⚠ Some validation checks failed. Review warnings above.")
  }
  
  return(invisible(list(
    checks = checks,
    all_pass = all_pass
  )))
}

#' Detect Outliers Using IQR Method
#' 
#' @param x Numeric vector
#' @param threshold IQR multiplier (default: 3.0)
#' @return Logical vector indicating outliers
#' @export
detect_outliers_iqr <- function(x, threshold = 3.0) {
  q <- quantile(x, probs = c(0.25, 0.75), na.rm = TRUE)
  iqr <- q[2] - q[1]
  
  lower_bound <- q[1] - threshold * iqr
  upper_bound <- q[2] + threshold * iqr
  
  outliers <- x < lower_bound | x > upper_bound
  outliers[is.na(outliers)] <- FALSE
  
  return(outliers)
}

#' Validate Survival Data Format
#' 
#' Check data is ready for survival analysis
#' 
#' @param df Data frame with survival data
#' @param time_col Name of time column
#' @param event_col Name of event column
#' @return Invisible TRUE or error
#' @export
validate_survival_format <- function(df, time_col = "time", event_col = "status") {
  
  # Check columns exist
  if (!time_col %in% names(df)) {
    stop(glue::glue("Time column '{time_col}' not found"))
  }
  if (!event_col %in% names(df)) {
    stop(glue::glue("Event column '{event_col}' not found"))
  }
  
  # Check time is numeric and positive
  if (!is.numeric(df[[time_col]])) {
    stop(glue::glue("Time column '{time_col}' must be numeric"))
  }
  if (any(df[[time_col]] < 0, na.rm = TRUE)) {
    stop("Time values cannot be negative")
  }
  
  # Check event is binary (0/1)
  unique_events <- unique(df[[event_col]][!is.na(df[[event_col]])])
  if (!all(unique_events %in% c(0, 1))) {
    stop(glue::glue(
      "Event column '{event_col}' must be binary (0/1)\n",
      "Found values: {paste(unique_events, collapse=', ')}"
    ))
  }
  
  # Check for NA values
  if (any(is.na(df[[time_col]]))) {
    stop(glue::glue("Time column '{time_col}' contains NA values"))
  }
  if (any(is.na(df[[event_col]]))) {
    stop(glue::glue("Event column '{event_col}' contains NA values"))
  }
  
  message("✓ Survival data format validated")
  invisible(TRUE)
}

#' Check Data Completeness
#' 
#' Assess missing data patterns
#' 
#' @param df Data frame to check
#' @param threshold Maximum acceptable proportion of missing data (default: 0.1)
#' @return Data frame with missingness summary
#' @export
check_completeness <- function(df, threshold = 0.1) {
  
  na_summary <- data.frame(
    column = names(df),
    n_missing = sapply(df, function(x) sum(is.na(x))),
    pct_missing = sapply(df, function(x) mean(is.na(x)) * 100),
    stringsAsFactors = FALSE
  )
  
  na_summary$status <- ifelse(
    na_summary$pct_missing > threshold * 100,
    "⚠ HIGH",
    "✓ OK"
  )
  
  # Sort by missingness
  na_summary <- na_summary[order(-na_summary$pct_missing), ]
  
  # Print summary
  message("\n=== Completeness Check ===")
  message(glue::glue("Threshold: {threshold * 100}% missing"))
  print(na_summary, row.names = FALSE)
  
  # Warn about high missingness
  high_missing <- na_summary[na_summary$pct_missing > threshold * 100, ]
  if (nrow(high_missing) > 0) {
    warning(glue::glue(
      "High missingness in: {paste(high_missing$column, collapse=', ')}"
    ))
  }
  
  return(invisible(na_summary))
}

#' Validate Weibull Parameters
#' 
#' Check that fitted parameters are reasonable
#' 
#' @param shape Shape parameter (k)
#' @param scale Scale parameter (lambda)
#' @return Invisible TRUE or warning
#' @export
validate_weibull_params <- function(shape, scale) {
  
  valid <- TRUE
  
  # Check positivity
  if (shape <= 0) {
    warning(glue::glue("Invalid shape parameter: {shape} (must be > 0)"))
    valid <- FALSE
  }
  if (scale <= 0) {
    warning(glue::glue("Invalid scale parameter: {scale} (must be > 0)"))
    valid <- FALSE
  }
  
  # Check for extreme values
  if (shape > 10) {
    warning(glue::glue("Shape parameter very large: {shape} (typical range: 0.5-5)"))
    valid <- FALSE
  }
  if (shape < 0.1) {
    warning(glue::glue("Shape parameter very small: {shape} (typical range: 0.5-5)"))
    valid <- FALSE
  }
  
  if (valid) {
    message("✓ Weibull parameters validated")
  }
  
  invisible(valid)
}
