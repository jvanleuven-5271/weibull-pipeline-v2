# src/R/logging.R
# Logging System for Weibull Pipeline
# Provides consistent logging across all pipeline steps

#' Setup Logging System
#' 
#' Initialize logger with file and console output
#' 
#' @param log_dir Directory for log files
#' @param log_level Log level: "DEBUG", "INFO", "WARN", "ERROR"
#' @param log_file Optional specific log file name
#' @return Invisible TRUE
#' @export
#' 
#' @examples
#' setup_logging()
#' log_info("Pipeline started")
setup_logging <- function(log_dir = "logs",
                         log_level = "INFO",
                         log_file = NULL) {
  
  if (!requireNamespace("logger", quietly = TRUE)) {
    warning("Package 'logger' not installed. Logging disabled.")
    return(invisible(FALSE))
  }
  
  # Ensure log directory exists
  if (!dir.exists(log_dir)) {
    dir.create(log_dir, recursive = TRUE)
  }
  
  # Generate log file name if not provided
  if (is.null(log_file)) {
    timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
    log_file <- file.path(log_dir, glue::glue("pipeline_{timestamp}.log"))
  } else {
    log_file <- file.path(log_dir, log_file)
  }
  
  # Set log level
  logger::log_threshold(log_level)
  
  # Setup appender (both console and file)
  logger::log_appender(logger::appender_tee(log_file))
  
  # Log session start
  logger::log_info("=" %>% rep(70) %>% paste(collapse = ""))
  logger::log_info("Weibull Pipeline Logging Started")
  logger::log_info(glue::glue("Timestamp: {Sys.time()}"))
  logger::log_info(glue::glue("Log level: {log_level}"))
  logger::log_info(glue::glue("Log file: {log_file}"))
  logger::log_info("=" %>% rep(70) %>% paste(collapse = ""))
  
  # Log system info
  logger::log_info("System Information:")
  logger::log_info(glue::glue("  R version: {R.version.string}"))
  logger::log_info(glue::glue("  Platform: {R.version$platform}"))
  logger::log_info(glue::glue("  Working directory: {getwd()}"))
  
  message(glue::glue("✓ Logging initialized: {log_file}"))
  invisible(TRUE)
}

#' Log Session Information
#' 
#' Record detailed session info including loaded packages
#' 
#' @export
log_session_info <- function() {
  if (!requireNamespace("logger", quietly = TRUE)) return(invisible(FALSE))
  
  logger::log_info("Session Information:")
  
  si <- sessionInfo()
  
  # Base packages
  logger::log_info("Base packages:")
  logger::log_info(paste("  ", paste(si$basePkgs, collapse = ", ")))
  
  # Loaded packages
  if (length(si$otherPkgs) > 0) {
    logger::log_info("Loaded packages:")
    for (pkg in names(si$otherPkgs)) {
      version <- si$otherPkgs[[pkg]]$Version
      logger::log_info(glue::glue("  {pkg} ({version})"))
    }
  }
  
  invisible(TRUE)
}

#' Log Step Start
#' 
#' @param step_number Step number (e.g., "01", "02")
#' @param step_name Step description
#' @export
log_step_start <- function(step_number, step_name) {
  if (!requireNamespace("logger", quietly = TRUE)) {
    message(glue::glue("\n=== Step {step_number}: {step_name} ==="))
    return(invisible(FALSE))
  }
  
  logger::log_info("")
  logger::log_info("=" %>% rep(70) %>% paste(collapse = ""))
  logger::log_info(glue::glue("STEP {step_number}: {step_name}"))
  logger::log_info(glue::glue("Started: {Sys.time()}"))
  logger::log_info("=" %>% rep(70) %>% paste(collapse = ""))
}

#' Log Step Complete
#' 
#' @param step_number Step number
#' @param duration Duration object or numeric (seconds)
#' @export
log_step_complete <- function(step_number, duration = NULL) {
  if (!requireNamespace("logger", quietly = TRUE)) {
    message(glue::glue("✓ Step {step_number} complete"))
    return(invisible(FALSE))
  }
  
  if (!is.null(duration)) {
    logger::log_info(glue::glue("✓ Step {step_number} completed in {round(duration, 2)} seconds"))
  } else {
    logger::log_info(glue::glue("✓ Step {step_number} completed"))
  }
  logger::log_info("")
}

#' Log Data Summary
#' 
#' @param data Data frame to summarize
#' @param name Name of the dataset
#' @export
log_data_summary <- function(data, name = "Dataset") {
  if (!requireNamespace("logger", quietly = TRUE)) {
    message(glue::glue("{name}: {nrow(data)} rows × {ncol(data)} columns"))
    return(invisible(FALSE))
  }
  
  logger::log_info(glue::glue("{name} summary:"))
  logger::log_info(glue::glue("  Rows: {nrow(data)}"))
  logger::log_info(glue::glue("  Columns: {ncol(data)}"))
  logger::log_info(glue::glue("  Columns: {paste(names(data), collapse=', ')}"))
}

#' Log Model Fit
#' 
#' @param model Model object
#' @param group_name Name of the group/treatment
#' @export
log_model_fit <- function(model, group_name = "Model") {
  if (!requireNamespace("logger", quietly = TRUE)) return(invisible(FALSE))
  
  if (is.null(model)) {
    logger::log_warn(glue::glue("{group_name}: Fitting failed"))
    return(invisible(FALSE))
  }
  
  # Extract parameters if it's a Weibull model
  if (inherits(model, "flexsurvreg")) {
    params <- model$res.t[, "est"]
    logger::log_info(glue::glue("{group_name} fitted:"))
    logger::log_info(glue::glue("  Shape (k): {round(params['shape'], 4)}"))
    logger::log_info(glue::glue("  Scale (λ): {round(params['scale'], 4)}"))
    logger::log_info(glue::glue("  AIC: {round(model$AIC, 2)}"))
  } else {
    logger::log_info(glue::glue("{group_name}: Model fitted successfully"))
  }
}

#' Log Warning with Context
#' 
#' @param message Warning message
#' @param context Additional context
#' @export
log_warning <- function(message, context = NULL) {
  if (!requireNamespace("logger", quietly = TRUE)) {
    warning(message)
    return(invisible(FALSE))
  }
  
  logger::log_warn(message)
  if (!is.null(context)) {
    logger::log_warn(glue::glue("  Context: {context}"))
  }
}

#' Log Error with Context
#' 
#' @param message Error message
#' @param context Additional context
#' @export
log_error <- function(message, context = NULL) {
  if (!requireNamespace("logger", quietly = TRUE)) {
    stop(message)
  }
  
  logger::log_error(message)
  if (!is.null(context)) {
    logger::log_error(glue::glue("  Context: {context}"))
  }
}

#' Wrapper Functions for Standard logger
#' Make logging more convenient
#' @export
log_debug <- function(...) {
  if (requireNamespace("logger", quietly = TRUE)) {
    logger::log_debug(...)
  }
}

#' @export
log_info <- function(...) {
  if (requireNamespace("logger", quietly = TRUE)) {
    logger::log_info(...)
  } else {
    message(...)
  }
}

#' @export
log_warn <- function(...) {
  if (requireNamespace("logger", quietly = TRUE)) {
    logger::log_warn(...)
  } else {
    warning(...)
  }
}

#' Save Log Summary
#' 
#' Create a summary report of the log file
#' 
#' @param log_file Path to log file
#' @export
save_log_summary <- function(log_file) {
  if (!file.exists(log_file)) {
    warning(glue::glue("Log file not found: {log_file}"))
    return(invisible(FALSE))
  }
  
  lines <- readLines(log_file)
  
  summary <- list(
    total_lines = length(lines),
    info_count = sum(grepl("INFO", lines)),
    warn_count = sum(grepl("WARN", lines)),
    error_count = sum(grepl("ERROR", lines)),
    start_time = NA,
    end_time = NA
  )
  
  # Extract timestamps
  timestamps <- grep("\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}:\\d{2}", lines, value = TRUE)
  if (length(timestamps) > 0) {
    summary$start_time <- timestamps[1]
    summary$end_time <- timestamps[length(timestamps)]
  }
  
  return(summary)
}
