# 🚀 Quick Start Guide - Weibull Pipeline V2

**Your pipeline is 87% complete! Here's what to do next.**

---

## ✅ Step 1: Read the Status (5 minutes)

Open and read this file:
```bash
open /Users/vanl0030/Documents/weibull_pipeline_v2/V2_IMPLEMENTATION_STATUS.md
```

This shows:
- What's implemented (87%)
- What needs work (13%)
- Detailed action plan

---

## ✅ Step 2: Organize Data Files (2 minutes)

```bash
cd /Users/vanl0030/Documents/weibull_pipeline_v2

# Create raw data directory if needed
mkdir -p data/raw

# Move mouse data
mv data/mouse_*.csv data/raw/ 2>/dev/null || echo "Mouse files already moved"

# Move human data (choose one location)
mv data/human_*.csv data/raw/ 2>/dev/null || echo "Human files already moved"
# OR for external data:
# mv data/human_*.csv data/external/

# Verify
ls -la data/raw/
```

**Expected output:**
```
data/raw/
  mouse_cfu_filled.csv
  mouse_closure_filled.csv
  mouse_survival.csv
  human_clearance_times.csv
  human_closure_times.csv
  human_targets.csv
```

---

## ✅ Step 3: Initialize R Dependencies (5 minutes)

Open R/RStudio:
```r
# Set working directory
setwd("/Users/vanl0030/Documents/weibull_pipeline_v2")

# Install renv if needed
if (!require("renv")) install.packages("renv")

# Initialize renv
renv::init()

# Install required packages
install.packages(c("here", "dplyr", "glue", "logger", "testthat", 
                   "ggplot2", "survival", "flexsurv", "quarto"))

# Take snapshot
renv::snapshot()
```

---

## ✅ Step 4: Test the New Structure (3 minutes)

Still in R:
```r
# Test paths
source("config/paths.R")
paths <- get_project_paths()
print(paths)

# Test utilities
source("src/R/utils.R")
result <- S_weibull(t = 0:5, scale = 10, shape = 2)
print(result)

# Run all tests
source("tests/run_tests.R")
```

**Expected:** All tests should pass ✅

---

## ✅ Step 5: Update Step_01 (Template) (15 minutes)

Open `Step_01_Load_and_Inspect_Mouse_Data.qmd` and add at the top:

```r
# Load new infrastructure
source("config/paths.R")
source("src/R/utils.R")
source("src/R/data_validation.R")
source("src/R/logging.R")

# Get paths
paths <- get_project_paths()

# Setup logging
setup_logging(log_dir = paths$logs)

# Your existing code, but update data loading:
# OLD: mouse_data <- read.csv("data/mouse_closure_filled.csv")
# NEW:
mouse_data <- read.csv(file.path(paths$data_raw, "mouse_closure_filled.csv"))

# Add validation after loading
validate_mouse_data(mouse_data)
validate_closure_data(mouse_data)

# Log progress
log_info("Step 01: Mouse data loaded successfully")
log_info(glue("Loaded {nrow(mouse_data)} rows"))
```

Test it:
```r
# In R
quarto::quarto_render("Step_01_Load_and_Inspect_Mouse_Data.qmd")
```

---

## ✅ Step 6: Copy Template to Other Steps (30 minutes)

Use Step_01 as a template for:
- Step_02_Verify_and_Prepare_Closure_Clearance_Datasets.qmd
- Step_03_Weibull_Fitting_and_Parameter_Extraction.qmd
- Step_04_Weekly_Transition_Probabilities.qmd
- Step_05_Mouse_to_Human_Scaling.qmd
- Step_06_KM_Curves_and_Hazard_Visualisation.qmd
- Step_07_Calibration.qmd
- Step_09_Mouse_Wound_Healing_and_CFU_Analysis.qmd

For each, add the same header and update file paths.

---

## ✅ Step 7: Test Full Pipeline (10 minutes)

```bash
cd /Users/vanl0030/Documents/weibull_pipeline_v2
bash run_all_steps.sh
```

Check for errors in:
- Console output
- `logs/` directory
- `outputs/` directory

---

## ✅ Step 8: Initialize Git (Optional) (5 minutes)

```bash
cd /Users/vanl0030/Documents/weibull_pipeline_v2

# Initialize
git init

# Add files
git add .

# First commit
git commit -m "Initial commit: Weibull Pipeline V2.0

- Restructured project with professional organization
- Added configuration management (paths.R, parameters.yml)
- Implemented data validation framework
- Added logging system
- Created test suite with testthat
- Enhanced utility functions with error handling
- Complete documentation (README, CHANGELOG)

Implementation status: 87/100"
```

---

## ✅ Step 9: Create GitHub Repo (Optional) (5 minutes)

1. Go to https://github.com/new
2. Name: `weibull-pipeline-v2`
3. Description: "Weibull Pipeline V2 - Professional refactor with testing, validation, and logging"
4. Public or Private (your choice)
5. DON'T initialize with README (we have one)

Then:
```bash
cd /Users/vanl0030/Documents/weibull_pipeline_v2
git remote add origin git@github.com:YOUR_USERNAME/weibull-pipeline-v2.git
git branch -M main
git push -u origin main
```

---

## 📊 Progress Checklist

Track your progress:

- [ ] Read V2_IMPLEMENTATION_STATUS.md
- [ ] Organized data files into data/raw/
- [ ] Initialized renv and installed packages
- [ ] Tested paths, utils, and validation
- [ ] Ran test suite (all pass)
- [ ] Updated Step_01 as template
- [ ] Updated remaining Step files
- [ ] Tested full pipeline run
- [ ] Initialized git
- [ ] Created GitHub repo
- [ ] Celebrated! 🎉

---

## 🆘 Troubleshooting

### Issue: "Package 'X' not found"
**Solution:** 
```r
install.packages("X")
renv::snapshot()
```

### Issue: "Cannot find file in data/"
**Solution:** Check that files are in `data/raw/` not `data/`

### Issue: Tests fail
**Solution:** 
```r
# Run tests individually
source("tests/testthat/test_weibull_functions.R")
source("tests/testthat/test_data_validation.R")
# Check which specific test fails
```

### Issue: Paths not working
**Solution:**
```r
# Verify here package
install.packages("here")
library(here)
here::here()  # Should show project root
```

---

## 📚 Key Files Reference

| File | Purpose | When to Use |
|------|---------|-------------|
| **SUMMARY.md** | Complete overview | Start here |
| **V2_IMPLEMENTATION_STATUS.md** | Detailed status (87/100) | Understand what's done |
| **QUICK_START.md** | This file | Step-by-step guide |
| **README.md** | Project documentation | Learn how pipeline works |
| **CHANGELOG.md** | Version history | See what changed |

---

## 🎯 Today's Goal

By end of today, you should have:
1. ✅ Data organized
2. ✅ renv initialized  
3. ✅ Tests passing
4. ✅ Step_01 updated and working

That's **real progress** on the remaining 13%!

---

## 🌟 Success Looks Like

```bash
# This should all work:
cd /Users/vanl0030/Documents/weibull_pipeline_v2
ls data/raw/mouse_*.csv  # Files there
Rscript -e "source('tests/run_tests.R')"  # All pass
quarto render Step_01_Load_and_Inspect_Mouse_Data.qmd  # Renders
```

---

## 💪 You've Got This!

V2 is **87% complete** with excellent infrastructure. The remaining work is mostly integration—connecting the new structure to your existing analysis code.

**Next step:** Open V2_IMPLEMENTATION_STATUS.md to see the full picture!

---

**Created:** October 25, 2025  
**Version:** Quick Start v1.0  
**Estimated Time:** 1-2 hours for complete setup
