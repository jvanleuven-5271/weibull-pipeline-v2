#!/usr/bin/env Rscript
# Update Step Files to Use V2 Infrastructure
# This script updates all Step QMD files to use the new path system

library(stringr)

# Get list of Step files
step_files <- list.files(
  path = "/Users/vanl0030/Documents/weibull_pipeline_v2",
  pattern = "^Step_.*\\.qmd$",
  full.names = TRUE
)

# Skip Step_01 as it's already done
step_files <- step_files[!grepl("Step_01", step_files)]

cat("Found", length(step_files), "Step files to update\n\n")

for (file_path in step_files) {
  cat("Processing:", basename(file_path), "\n")
  
  # Read file
  content <- readLines(file_path, warn = FALSE)
  
  # Find the first ```{r} block
  first_chunk <- which(str_detect(content, "^```\\{r"))[1]
  
  if (is.na(first_chunk)) {
    cat("  ⚠ No R chunks found, skipping\n")
    next
  }
  
  # Create setup chunk
  setup_chunk <- c(
    "```{r setup_infrastructure}",
    "# Load V2 Infrastructure",
    "source(\"config/paths.R\")",
    "source(\"src/R/utils.R\")",
    "source(\"src/R/data_validation.R\")",
    "source(\"src/R/logging.R\")",
    "",
    "# Get standardized paths",
    "paths <- get_project_paths()",
    "",
    "# Setup logging",
    "setup_logging(log_dir = paths$logs, log_level = \"INFO\")",
    "",
    "# Load required packages",
    "suppressPackageStartupMessages({",
    "  library(tidyverse)",
    "  library(glue)",
    "})",
    "",
    paste0("log_info(\"=\", paste(rep(\"=\", 69), collapse = \"\"))"),
    paste0("log_info(\"", str_replace(basename(file_path), "\\.qmd", ""), "\")"),
    paste0("log_info(\"=\", paste(rep(\"=\", 69), collapse = \"\"))"),
    "```",
    "",
    "------------------------------------------------------------------------",
    ""
  )
  
  # Insert setup chunk before first R chunk
  new_content <- c(
    content[1:(first_chunk - 1)],
    "",
    setup_chunk,
    content[first_chunk:length(content)]
  )
  
  # Replace hardcoded paths
  new_content <- str_replace_all(
    new_content,
    'base_path\\s*<-\\s*"[^"]*weibull_pipeline[^"]*"',
    '# Using paths from get_project_paths()'
  )
  
  new_content <- str_replace_all(
    new_content,
    'data_path\\s*<-\\s*file\\.path\\(base_path,\\s*"data"\\)',
    '# data_path replaced by paths$data_raw'
  )
  
  new_content <- str_replace_all(
    new_content,
    'output_path\\s*<-\\s*file\\.path\\(base_path,\\s*"outputs"\\)',
    '# output_path replaced by paths$outputs'
  )
  
  # Replace file.path(data_path, ...) with file.path(paths$data_raw, ...)
  new_content <- str_replace_all(
    new_content,
    'file\\.path\\(data_path,',
    'file.path(paths$data_raw,'
  )
  
  # Replace file.path(output_path, ...) with file.path(paths$outputs, ...)
  new_content <- str_replace_all(
    new_content,
    'file\\.path\\(output_path,',
    'file.path(paths$outputs,'
  )
  
  # Update date
  new_content <- str_replace(
    new_content,
    'date:\\s*"[^"]*"',
    'date: "2025-10-25"'
  )
  
  # Write updated content
  backup_path <- str_replace(file_path, "\\.qmd$", "_backup_v1.qmd")
  file.copy(file_path, backup_path, overwrite = TRUE)
  
  writeLines(new_content, file_path)
  
  cat("  ✓ Updated successfully\n")
  cat("  ✓ Backup saved:", basename(backup_path), "\n\n")
}

cat("\n✅ All Step files updated!\n")
cat("   Backups saved with _backup_v1.qmd extension\n")
cat("   Test by running: quarto render Step_02_*.qmd\n\n")
