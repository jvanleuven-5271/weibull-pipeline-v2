# ================================================================
# Utility: Ensure placeholder images exist for LaTeX / Quarto builds
# ================================================================
ensure_placeholder_images <- function() {
  # Define the expected image paths
  img_paths <- c(
    "outputs/pipeline_diagram_placeholder.png",
    "outputs/flinders_logo.png"
  )
  
  for (path in img_paths) {
    if (!file.exists(path)) {
      dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
      message("⚠️  Creating missing placeholder image: ", path)
      
      # Use base R graphics to create a visible placeholder
      png(path, width = 600, height = 300, bg = "gray90")
      plot.new()
      text(0.5, 0.5, labels = basename(path), cex = 1.2)
      dev.off()
    }
  }
}
# Auto-run when sourced
ensure_placeholder_images()


# functions.R — shared helper functions
S_weibull <- function(t, scale, shape) exp(-(t/scale)^shape)
p_weibull <- function(t, scale, shape) 1 - S_weibull(t+1,scale,shape)/S_weibull(t,scale,shape)
hazard_to_prob <- function(h) 1 - exp(-h)
