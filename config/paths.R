# config/paths.R
# Centralized Path Management for Weibull Pipeline
# Uses here::here() for cross-platform compatibility

#' Get Project Paths
#' 
#' Returns a list of standardized paths for the project.
#' Uses here::here() for dynamic project root detection.
#' 
#' @return Named list of paths
#' @export
#' 
#' @examples
#' paths <- get_project_paths()
#' read.csv(file.path(paths$data_raw, "mouse_data.csv"))
get_project_paths <- function() {
  # Detect project root dynamically
  # here::here() finds the project root by looking for .Rproj, .git, or .here files
  if (!requireNamespace("here", quietly = TRUE)) {
    stop("Package 'here' is required. Install with: install.packages('here')")
  }
  
  root <- here::here()
  
  paths <- list(
    # Root
    root = root,
    
    # Configuration
    config = file.path(root, "config"),
    
    # Data directories
    data = file.path(root, "data"),
    data_raw = file.path(root, "data", "raw"),
    data_processed = file.path(root, "data", "processed"),
    data_external = file.path(root, "data", "external"),
    
    # Source code
    src = file.path(root, "src"),
    src_r = file.path(root, "src", "R"),
    src_python = file.path(root, "src", "python"),
    
    # Notebooks
    notebooks = file.path(root, "notebooks"),
    
    # Outputs
    outputs = file.path(root, "outputs"),
    figures = file.path(root, "outputs", "figures"),
    tables = file.path(root, "outputs", "tables"),
    models = file.path(root, "outputs", "models"),
    
    # Reports
    reports = file.path(root, "reports"),
    
    # Documentation
    docs = file.path(root, "docs"),
    
    # Tests
    tests = file.path(root, "tests"),
    
    # Logs
    logs = file.path(root, "logs")
  )
  
  return(paths)
}

#' Ensure Directory Exists
#' 
#' Create directory if it doesn't exist
#' 
#' @param path Character path to directory
#' @param recursive Logical, create parent directories if needed
#' @export
ensure_directory <- function(path, recursive = TRUE) {
  if (!dir.exists(path)) {
    dir.create(path, recursive = recursive, showWarnings = FALSE)
    message(sprintf("Created directory: %s", path))
  }
  invisible(path)
}

#' Initialize Project Directories
#' 
#' Ensure all project directories exist
#' 
#' @export
init_project_dirs <- function() {
  paths <- get_project_paths()
  
  # Create all directories
  lapply(paths, ensure_directory)
  
  message("✓ All project directories initialized")
  invisible(paths)
}

#' Validate Paths
#' 
#' Check that key paths exist and are accessible
#' 
#' @export
validate_paths <- function() {
  paths <- get_project_paths()
  
  required_dirs <- c("data_raw", "src_r", "notebooks", "outputs")
  
  missing <- c()
  for (dir_name in required_dirs) {
    if (!dir.exists(paths[[dir_name]])) {
      missing <- c(missing, dir_name)
    }
  }
  
  if (length(missing) > 0) {
    stop(sprintf(
      "Missing required directories: %s\nRun init_project_dirs() to create them.",
      paste(missing, collapse = ", ")
    ))
  }
  
  message("✓ All required paths exist")
  invisible(TRUE)
}

# Example usage:
# paths <- get_project_paths()
# raw_data_path <- file.path(paths$data_raw, "mouse_closure_data.csv")
# output_fig <- file.path(paths$figures, "km_curve.png")
