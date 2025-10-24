#!/bin/bash
# Weibull Pipeline V2 - Enhanced Execution Script
# Runs all pipeline steps with error handling, logging, and validation

# ============================================================================
# CONFIGURATION
# ============================================================================

# Enable strict error handling
set -euo pipefail

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${SCRIPT_DIR}"

# Change to project root
cd "${PROJECT_ROOT}"

# Create required directories
mkdir -p outputs logs reports

# Setup logging
LOG_FILE="logs/pipeline_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "${LOG_FILE}") 2>&1

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

log_info() {
    echo "[$(date +%Y-%m-%d\ %H:%M:%S)] INFO: $*"
}

log_error() {
    echo "[$(date +%Y-%m-%d\ %H:%M:%S)] ERROR: $*" >&2
}

log_success() {
    echo "[$(date +%Y-%m-%d\ %H:%M:%S)] ✓ SUCCESS: $*"
}

cleanup_on_error() {
    log_error "Pipeline failed at step: ${CURRENT_STEP}"
    log_error "Check log file: ${LOG_FILE}"
    exit 1
}

# Set trap for errors
trap cleanup_on_error ERR

# ============================================================================
# PRE-FLIGHT CHECKS
# ============================================================================

log_info "Starting Weibull Pipeline V2"
log_info "Project root: ${PROJECT_ROOT}"
log_info "Log file: ${LOG_FILE}"
echo "============================================================================="

# Check for required files
log_info "Checking required files..."
REQUIRED_FILES=(
    "config/paths.R"
    "config/parameters.yml"
    "src/R/utils.R"
    "src/R/data_validation.R"
    "src/R/logging.R"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [[ ! -f "${file}" ]]; then
        log_error "Required file missing: ${file}"
        exit 1
    fi
done
log_success "All required files present"

# Check for data files
log_info "Checking data files..."
REQUIRED_DATA=(
    "data/raw/mouse_closure_filled.csv"
    "data/raw/mouse_cfu_filled.csv"
)

for file in "${REQUIRED_DATA[@]}"; do
    if [[ ! -f "${file}" ]]; then
        log_error "Required data file missing: ${file}"
        exit 1
    fi
done
log_success "All data files present"

# Check for R installation
if ! command -v R &> /dev/null; then
    log_error "R is not installed or not in PATH"
    exit 1
fi
log_success "R installation found"

# Check for Quarto installation
if ! command -v quarto &> /dev/null; then
    log_error "Quarto is not installed or not in PATH"
    exit 1
fi
log_success "Quarto installation found"

# ============================================================================
# ASCII PREFLIGHT (Auto-Clean Non-ASCII Characters)
# ============================================================================

CURRENT_STEP="ASCII Preflight"
log_info "Running ASCII preflight auto-clean..."

R --vanilla --slave <<'EOF'
qmd_files <- list.files(pattern = "\\.qmd$", full.names = TRUE)

clean_ascii <- function(file) {
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  bad <- grep("[^\\x00-\\x7F]", lines)
  if (length(bad) > 0) {
    message("Cleaning ", basename(file))
    lines <- gsub("[—–]", "-", lines)
    lines <- gsub("→", "->", lines)
    lines <- iconv(lines, "UTF-8", "ASCII", sub = "")
    writeLines(lines, file, useBytes = TRUE)
  }
}

invisible(lapply(qmd_files, clean_ascii))
message("ASCII preflight complete")
EOF

log_success "ASCII preflight complete"

# ============================================================================
# RUN PIPELINE STEPS
# ============================================================================

# List of steps to run
STEPS=(
    "01:Step_01_Load_and_Inspect_Mouse_Data.qmd"
    "02:Step_02_Verify_and_Prepare_Closure_Clearance_Datasets.qmd"
    "03:Step_03_Weibull_Fitting_and_Parameter_Extraction.qmd"
    "04:Step_04_Weekly_Transition_Probabilities.qmd"
    "05:Step_05_Mouse_to_Human_Scaling.qmd"
    "06:Step_06_KM_Curves_and_Hazard_Visualisation.qmd"
    "07:Step_07_Calibration.qmd"
    "09:Step_09_Mouse_Wound_Healing_and_CFU_Analysis.qmd"
)

TOTAL_STEPS=${#STEPS[@]}
COMPLETED_STEPS=0

log_info "Pipeline has ${TOTAL_STEPS} steps"
echo "============================================================================="

for step_info in "${STEPS[@]}"; do
    # Parse step number and file
    STEP_NUM="${step_info%%:*}"
    STEP_FILE="${step_info#*:}"
    
    # Check if file exists
    if [[ ! -f "${STEP_FILE}" ]]; then
        log_error "Step file not found: ${STEP_FILE}"
        continue
    fi
    
    CURRENT_STEP="Step ${STEP_NUM}"
    
    log_info "Starting ${CURRENT_STEP}: ${STEP_FILE}"
    log_info "Progress: $((COMPLETED_STEPS + 1))/${TOTAL_STEPS}"
    echo "-----------------------------------------------------------------------------"
    
    # Render to HTML
    log_info "Rendering to HTML..."
    if quarto render "${STEP_FILE}" --to html --quiet; then
        log_success "HTML render complete"
    else
        log_error "HTML render failed for ${STEP_FILE}"
        exit 1
    fi
    
    # Skip PDF rendering (requires LaTeX installation)
    # To enable PDF: install TinyTeX with: quarto install tinytex
    log_info "PDF rendering skipped (HTML output generated)"
    
    COMPLETED_STEPS=$((COMPLETED_STEPS + 1))
    log_success "Completed ${CURRENT_STEP}"
    echo "-----------------------------------------------------------------------------"
    echo ""
done

# ============================================================================
# POST-PIPELINE VALIDATION
# ============================================================================

CURRENT_STEP="Post-Pipeline Validation"
log_info "Running post-pipeline validation..."

# Check for expected output files
EXPECTED_OUTPUTS=(
    "outputs/closure_data.csv"
    "outputs/clearance_data.csv"
    "outputs/merged_data.csv"
)

MISSING_OUTPUTS=()
for output in "${EXPECTED_OUTPUTS[@]}"; do
    if [[ ! -f "${output}" ]]; then
        MISSING_OUTPUTS+=("${output}")
    fi
done

if [ ${#MISSING_OUTPUTS[@]} -eq 0 ]; then
    log_success "All expected outputs present"
else
    log_error "Missing output files:"
    for missing in "${MISSING_OUTPUTS[@]}"; do
        log_error "  - ${missing}"
    done
fi

# ============================================================================
# SUMMARY
# ============================================================================

echo "============================================================================="
log_success "PIPELINE EXECUTION COMPLETE"
echo "============================================================================="
log_info "Completed: ${COMPLETED_STEPS}/${TOTAL_STEPS} steps"
log_info "Log file: ${LOG_FILE}"
log_info "Outputs: ${PROJECT_ROOT}/outputs/"
log_info "Reports: ${PROJECT_ROOT}/reports/"
log_info "Finished: $(date)"
echo "============================================================================="

exit 0
