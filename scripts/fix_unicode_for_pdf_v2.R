#!/usr/bin/env Rscript
# Fix Unicode Characters for PDF Rendering - Enhanced Version
# Replaces problematic Unicode characters with LaTeX-compatible alternatives

library(tidyverse)

# Unicode character replacements for PDF compatibility
replacements <- tribble(
  ~unicode, ~replacement,
  "\u2550", "=",           # Box drawing double horizontal (═)
  "\u2713", "[checkmark]", # Check mark (✓)
  "\u2717", "[x]",         # Ballot X (✗)
  "\u2192", "->",          # Rightwards arrow (→)
  "\u2190", "<-",          # Leftwards arrow (←)
  "\u2264", "<=",          # Less than or equal to (≤)
  "\u2265", ">=",          # Greater than or equal to (≥)
  "\u00D7", "x",           # Multiplication sign (×)
  "\u2212", "-",           # Minus sign (−)
  "\u2260", "!=",          # Not equal to (≠)
  "\u03B1", "alpha",       # Greek alpha (α)
  "\u03BB", "lambda",      # Greek lambda (λ)
  "\u2248", "~=",          # Almost equal to (≈)
  "\u221E", "inf",         # Infinity (∞)
  "\u26A0", "[!]",         # Warning sign (⚠)
  "\u2714", "[v]",         # Heavy check mark (✔)
  "\u274C", "[X]",         # Cross mark (❌)
  "\u2705", "[OK]",        # White check mark (✅)
  "\u2796", "[-]",         # Heavy minus sign (➖)
  "\u2795", "[+]"          # Heavy plus sign (➕)
)

fix_unicode_in_file <- function(file_path) {
  cat(sprintf("Processing: %s\n", file_path))
  
  # Read file
  content <- readLines(file_path, warn = FALSE, encoding = "UTF-8")
  original_content <- content
  
  # Apply replacements
  for (i in 1:nrow(replacements)) {
    content <- gsub(replacements$unicode[i], replacements$replacement[i], content, fixed = TRUE)
  }
  
  # Additional pattern-based fixes for repeated characters
  # Replace lines of repeated = characters (often used as dividers)
  content <- gsub("^={3,}$", paste(rep("=", 60), collapse = ""), content)
  content <- gsub("^-{3,}$", paste(rep("-", 60), collapse = ""), content)
  
  # Check if changes were made
  if (!identical(content, original_content)) {
    # Write back to file
    writeLines(content, file_path, useBytes = TRUE)
    cat(sprintf("  [OK] Fixed Unicode characters in: %s\n", basename(file_path)))
    return(TRUE)
  } else {
    cat(sprintf("  - No changes needed: %s\n", basename(file_path)))
    return(FALSE)
  }
}

# Main execution
main <- function() {
  cat("=====================================\n")
  cat("Unicode Fix for PDF Rendering v2\n")
  cat("=====================================\n\n")
  
  # Find all QMD files (exclude backups)
  qmd_files <- list.files(
    path = ".",
    pattern = "^Step_\\d{2}.*\\.qmd$",
    full.names = TRUE,
    recursive = FALSE
  )
  
  qmd_files <- qmd_files[!grepl("backup", qmd_files)]
  
  cat(sprintf("Found %d Step QMD files to process\n\n", length(qmd_files)))
  
  # Process each file
  changes_made <- 0
  for (file in qmd_files) {
    if (fix_unicode_in_file(file)) {
      changes_made <- changes_made + 1
    }
  }
  
  cat("\n=====================================\n")
  cat(sprintf("Summary: Fixed %d out of %d files\n", changes_made, length(qmd_files)))
  cat("=====================================\n")
  
  if (changes_made > 0) {
    cat("\n[OK] Files updated for better PDF compatibility\n")
    cat("  Run: ./run_steps_1_to_6_with_pdf.sh\n")
    cat("  to generate PDFs\n\n")
  } else {
    cat("\n[OK] All files already PDF-compatible\n\n")
  }
}

# Run
main()
