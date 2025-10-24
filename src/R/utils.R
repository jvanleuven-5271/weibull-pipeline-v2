# src/R/utils.R
# Core Utility Functions for Weibull Pipeline
# Mathematical functions, error handling, and common operations

# Load required packages
suppressPackageStartupMessages({
  library(dplyr)
  library(glue)
})

# =============================================================================
# WEIBULL FUNCTIONS
# =============================================================================

#' Weibull Survival Function
#' 
#' Calculate survival probability S(t) for Weibull distribution
#' 
#' @param t Numeric vector of time points
#' @param scale Scale parameter (lambda, λ > 0)
#' @param shape Shape parameter (k, k > 0)
#' @return Numeric vector of survival probabilities
#' @export
#' 
#' @details
#' The Weibull survival function is:
#' S(t) = exp(-(t/λ)^k)
#' where λ is the scale parameter and k is the shape parameter
#' 
#' @examples
#' S_weibull(t = 0:10, scale = 5, shape = 2)
S_weibull <- function(t, scale, shape) {
  # Input validation
  stopifnot(
    "t must be numeric" = is.numeric(t),
    "scale must be numeric" = is.numeric(scale),
    "shape must be numeric" = is.numeric(shape)
  )
  
  stopifnot(
    "scale must be positive" = all(scale > 0),
    "shape must be positive" = all(shape > 0),
    "time cannot be negative" = all(t >= 0)
  )
  
  # Calculate survival probability
  exp(-(t / scale)^shape)
}

#' Weibull Hazard Function
#' 
#' Calculate hazard rate h(t) for Weibull distribution
#' 
#' @param t Numeric vector of time points
#' @param scale Scale parameter (lambda)
#' @param shape Shape parameter (k)
#' @return Numeric vector of hazard rates
#' @export
#' 
#' @details
#' h(t) = (k/λ) * (t/λ)^(k-1)
h_weibull <- function(t, scale, shape) {
  stopifnot(is.numeric(t), is.numeric(scale), is.numeric(shape))
  stopifnot(all(scale > 0), all(shape > 0), all(t >= 0))
  
  (shape / scale) * (t / scale)^(shape - 1)
}

#' Weibull Probability Density Function
#' 
#' @param t Numeric vector of time points
#' @param scale Scale parameter
#' @param shape Shape parameter
#' @return Numeric vector of probability densities
#' @export
f_weibull <- function(t, scale, shape) {
  h_weibull(t, scale, shape) * S_weibull(t, scale, shape)
}

# =============================================================================
# WEIBULL FITTING WITH ERROR HANDLING
# =============================================================================

#' Fit Weibull Model with Error Handling
#' 
#' Safely fit Weibull distribution to survival data
#' 
#' @param data Data frame with survival data
#' @param time_col Name of time column
#' @param event_col Name of event/status column (1=event, 0=censored)
#' @param ... Additional arguments passed to flexsurv::flexsurvreg
#' @return flexsurvreg model object or NULL if fitting fails
#' @export
#' 
#' @examples
#' \dontrun{
#' model <- fit_weibull_safe(data, time_col = "days", event_col = "healed")
#' }
fit_weibull_safe <- function(data, 
                             time_col = "time", 
                             event_col = "status",
                             ...) {
  
  if (!requireNamespace("flexsurv", quietly = TRUE)) {
    stop("Package 'flexsurv' required. Install with: install.packages('flexsurv')")
  }
  
  tryCatch({
    # Create survival formula
    formula_str <- glue::glue("Surv({time_col}, {event_col}) ~ 1")
    formula_obj <- as.formula(formula_str)
    
    # Fit model
    model <- flexsurv::flexsurvreg(
      formula = formula_obj,
      data = data,
      dist = "weibull",
      ...
    )
    
    return(model)
    
  }, error = function(e) {
    warning(glue::glue(
      "Weibull fitting failed: {e$message}\n",
      "Data: {nrow(data)} rows, Time range: [{min(data[[time_col]])}, {max(data[[time_col]])}]"
    ))
    return(NULL)
  })
}

#' Extract Weibull Parameters
#' 
#' @param model flexsurvreg model object
#' @return Named list with shape and scale parameters
#' @export
extract_weibull_params <- function(model) {
  if (is.null(model)) {
    return(list(shape = NA, scale = NA))
  }
  
  params <- model$res.t[, "est"]
  list(
    shape = params["shape"],
    scale = params["scale"]
  )
}

# =============================================================================
# DATA PROCESSING
# =============================================================================

#' Calculate Transition Probabilities from Survival Function
#' 
#' Convert continuous survival to discrete transition probabilities
#' 
#' @param S_t Survival probability at time t
#' @param S_t1 Survival probability at time t+1
#' @return Transition probability P(t -> t+1)
#' @export
#' 
#' @details
#' P(transition) = 1 - S(t+1)/S(t)
#' Assuming S(t) > 0
calc_transition_prob <- function(S_t, S_t1) {
  # Avoid division by zero
  if (any(S_t <= 0, na.rm = TRUE)) {
    warning("S(t) contains non-positive values")
  }
  
  # Calculate transition
  P <- 1 - (S_t1 / S_t)
  
  # Bound between 0 and 1
  P <- pmax(0, pmin(1, P))
  
  return(P)
}

#' Mouse Days to Human Weeks Scaling
#' 
#' Convert mouse timepoints to human timepoints using allometric scaling
#' 
#' @param mouse_days Numeric vector of mouse days
#' @param ratio Scaling ratio (default: 7, one mouse day ≈ one human week)
#' @param use_metabolic Logical, apply metabolic rate correction
#' @return Numeric vector of human weeks
#' @export
#' 
#' @details
#' Basic scaling: human_weeks = mouse_days / 7
#' With metabolic correction: Accounts for body mass differences
scale_mouse_to_human <- function(mouse_days, 
                                  ratio = 7,
                                  use_metabolic = FALSE) {
  
  human_weeks <- mouse_days / ratio
  
  if (use_metabolic) {
    # Kleiber's Law: metabolic rate ~ mass^0.75
    mass_ratio <- 3500  # 70kg human / 0.02kg mouse
    metabolic_factor <- mass_ratio^0.75
    human_weeks <- human_weeks * (1 / metabolic_factor)
  }
  
  return(human_weeks)
}

# =============================================================================
# VALIDATION HELPERS
# =============================================================================

#' Check for Required Columns
#' 
#' @param df Data frame to check
#' @param required_cols Character vector of required column names
#' @return Logical, TRUE if all columns present
#' @export
check_required_cols <- function(df, required_cols) {
  missing <- setdiff(required_cols, names(df))
  
  if (length(missing) > 0) {
    stop(glue::glue(
      "Missing required columns: {paste(missing, collapse=', ')}\n",
      "Available columns: {paste(names(df), collapse=', ')}"
    ))
  }
  
  invisible(TRUE)
}

#' Check for NA Values
#' 
#' @param df Data frame to check
#' @param cols Columns to check (default: all)
#' @return Data frame summary of NA counts
#' @export
check_na_values <- function(df, cols = NULL) {
  if (is.null(cols)) {
    cols <- names(df)
  }
  
  na_summary <- sapply(df[cols], function(x) sum(is.na(x)))
  na_df <- data.frame(
    column = names(na_summary),
    na_count = as.numeric(na_summary),
    na_proportion = as.numeric(na_summary) / nrow(df),
    stringsAsFactors = FALSE
  )
  
  return(na_df)
}

# =============================================================================
# SUMMARY STATISTICS
# =============================================================================

#' Calculate Summary Statistics by Group
#' 
#' @param df Data frame
#' @param value_col Column with values
#' @param group_col Column with grouping variable
#' @return Data frame with summary statistics
#' @export
summary_by_group <- function(df, value_col, group_col = NULL) {
  if (is.null(group_col)) {
    # Overall summary
    df %>%
      summarise(
        n = n(),
        mean = mean(.data[[value_col]], na.rm = TRUE),
        sd = sd(.data[[value_col]], na.rm = TRUE),
        median = median(.data[[value_col]], na.rm = TRUE),
        min = min(.data[[value_col]], na.rm = TRUE),
        max = max(.data[[value_col]], na.rm = TRUE),
        .groups = "drop"
      )
  } else {
    # Grouped summary
    df %>%
      group_by(.data[[group_col]]) %>%
      summarise(
        n = n(),
        mean = mean(.data[[value_col]], na.rm = TRUE),
        sd = sd(.data[[value_col]], na.rm = TRUE),
        median = median(.data[[value_col]], na.rm = TRUE),
        min = min(.data[[value_col]], na.rm = TRUE),
        max = max(.data[[value_col]], na.rm = TRUE),
        .groups = "drop"
      )
  }
}

# =============================================================================
# PRINTING AND FORMATTING
# =============================================================================

#' Format Number with Specified Decimals
#' 
#' @param x Numeric value
#' @param digits Number of decimal places
#' @return Character string
#' @export
format_decimal <- function(x, digits = 3) {
  format(round(x, digits), nsmall = digits)
}

#' Print Weibull Parameters
#' 
#' @param shape Shape parameter
#' @param scale Scale parameter
#' @export
print_weibull_params <- function(shape, scale) {
  cat(glue::glue(
    "Weibull Parameters:\n",
    "  Shape (k): {format_decimal(shape, 4)}\n",
    "  Scale (λ): {format_decimal(scale, 4)}\n"
  ))
}

# =============================================================================
# FILE I/O HELPERS
# =============================================================================

#' Save Plot with Standard Settings
#' 
#' @param plot ggplot object
#' @param filename Output filename
#' @param path Output directory path
#' @param width Width in inches (default: 10)
#' @param height Height in inches (default: 6)
#' @param dpi Resolution (default: 300)
#' @export
save_plot <- function(plot, filename, path, 
                     width = 10, height = 6, dpi = 300) {
  
  if (!dir.exists(path)) {
    dir.create(path, recursive = TRUE)
  }
  
  filepath <- file.path(path, filename)
  
  ggplot2::ggsave(
    filename = filepath,
    plot = plot,
    width = width,
    height = height,
    dpi = dpi
  )
  
  message(glue::glue("✓ Saved plot: {filepath}"))
  invisible(filepath)
}

#' Save Data with Standard Settings
#' 
#' @param data Data frame to save
#' @param filename Output filename
#' @param path Output directory path
#' @export
save_data <- function(data, filename, path) {
  if (!dir.exists(path)) {
    dir.create(path, recursive = TRUE)
  }
  
  filepath <- file.path(path, filename)
  
  if (grepl("\\.csv$", filename)) {
    write.csv(data, filepath, row.names = FALSE)
  } else if (grepl("\\.rds$", filename)) {
    saveRDS(data, filepath)
  } else {
    stop("Unsupported file format. Use .csv or .rds")
  }
  
  message(glue::glue("✓ Saved data: {filepath}"))
  invisible(filepath)
}
