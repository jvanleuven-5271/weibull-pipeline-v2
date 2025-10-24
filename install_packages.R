#!/usr/bin/env Rscript
# Install required packages for Weibull Pipeline V2

cat("Installing required R packages...\n\n")

packages <- c(
  "tidyverse",
  "janitor", 
  "readr",
  "glue",
  "here",
  "logger",
  "ggvenn",
  "gridExtra",
  "survival",
  "flexsurv",
  "quarto"
)

for (pkg in packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    cat(sprintf("Installing %s...\n", pkg))
    install.packages(pkg, repos = "https://cloud.r-project.org")
  } else {
    cat(sprintf("✓ %s already installed\n", pkg))
  }
}

cat("\n✅ All packages installed!\n")
