# Weibull Pipeline User Guide

## Quick Start for New Users

### Prerequisites Check

Before starting, ensure you have:

- [ ] R version 4.0 or higher installed
- [ ] RStudio (recommended) or another R IDE
- [ ] Quarto CLI installed
- [ ] Your mouse wound healing data in CSV or Excel format

### Installation Steps

1. **Navigate to project directory:**
   ```bash
   cd /Users/vanl0030/Documents/weibull_pipeline_v2
   ```

2. **Install R dependencies:**
   ```r
   # Open R or RStudio and run:
   install.packages(c(
     "tidyverse",
     "survival", 
     "flexsurv",
     "here",
     "logger",
     "glue",
     "testthat",
     "quarto"
   ))
   
   # Optional: Use renv for reproducibility
   install.packages("renv")
   renv::init()
   ```

3. **Verify installation:**
   ```r
   source("tests/run_tests.R")
   ```

## Data Preparation

### Required Data Format

Your raw data should be in CSV format with the following columns:

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `mouse_id` | Character/Numeric | Unique identifier | M001, M002, ... |
| `day` | Numeric | Time point (days) | 0, 1, 2, ..., 14 |
| `wound_area` | Numeric | Wound size measurement | 100, 85, 70, ... |
| `treatment_group` | Character | Treatment condition | Control, Phage, Antibiotic |

**Example data structure:**

```csv
mouse_id,day,wound_area,treatment_group
M001,0,100,Control
M001,1,95,Control
M001,2,88,Control
M002,0,100,Phage
M002,1,82,Phage
```

### Data Placement

1. Save your data file in: `data/raw/`
2. Update the filename in `notebooks/step_01_load_inspect.qmd` (line ~45)

## Running the Pipeline

### Option 1: Run Complete Pipeline (Recommended)

```bash
bash run_all_steps.sh
```

This will:
- Run all quality checks
- Execute all analysis steps in sequence
- Generate all outputs and reports
- Create a detailed log file in `logs/`

### Option 2: Run Individual Steps

**In RStudio/R:**

```r
# Step 1: Load and inspect
quarto::quarto_render("notebooks/step_01_load_inspect.qmd")

# Step 2: Prepare data  
quarto::quarto_render("notebooks/step_02_prepare.qmd")

# Continue with remaining steps...
```

**Via Command Line:**

```bash
quarto render notebooks/step_01_load_inspect.qmd
quarto render notebooks/step_02_prepare.qmd
# etc.
```

### Option 3: Interactive Development

Open notebooks in RStudio and run code chunks interactively:

1. Open `.qmd` file in RStudio
2. Click "Run" button for each chunk
3. Modify code and re-run as needed

## Pipeline Steps Explained

### Step 01: Load & Inspect
- **Purpose:** Import data and validate structure
- **Outputs:** Data quality report, summary statistics
- **Key checks:** Missing values, column types, temporal coverage

### Step 02: Data Preparation  
- **Purpose:** Transform wound areas to survival function S(t)
- **Outputs:** Normalized dataset ready for modeling
- **Formula:** S(t) = Wound_Area(t) / Wound_Area(0)

### Step 03: Weibull Fitting
- **Purpose:** Fit Weibull distributions to each treatment group
- **Outputs:** Shape (k) and scale (λ) parameters, goodness-of-fit diagnostics
- **Method:** Maximum likelihood estimation

### Step 04: Calculate Transitions
- **Purpose:** Convert continuous survival to discrete weekly probabilities
- **Outputs:** Transition probability matrices
- **Formula:** P(t→t+1) = 1 - S(t+1)/S(t)

### Step 05: Mouse-to-Human Scaling
- **Purpose:** Apply allometric scaling (mouse days → human weeks)
- **Outputs:** Human-scaled transition probabilities
- **Ratio:** 1 mouse day ≈ 1 human week

### Step 06: Visualization & Validation
- **Purpose:** Generate publication-ready plots and validate results
- **Outputs:** Kaplan-Meier curves, hazard plots, diagnostic figures

## Understanding Outputs

### Directory Structure After Running

```
outputs/
├── figures/
│   ├── step01_wound_area_distribution.png
│   ├── step03_km_curves_by_treatment.png
│   └── ...
├── tables/
│   ├── weibull_parameters.csv
│   ├── transition_probabilities.csv
│   └── ...
└── models/
    ├── weibull_control.rds
    ├── weibull_phage.rds
    └── ...
```

### Key Output Files

**Weibull Parameters (`weibull_parameters.csv`):**
```csv
treatment_group,shape,scale,AIC
Control,2.15,8.5,245.3
Phage,2.45,6.2,198.7
```

- **Shape (k):** Controls hazard pattern (k>1 = accelerating healing)
- **Scale (λ):** Characteristic time scale
- **AIC:** Model fit quality (lower is better)

**Transition Probabilities (`transition_probabilities.csv`):**
```csv
treatment_group,week,prob_heal,prob_remain
Control,1,0.12,0.88
Control,2,0.15,0.85
Phage,1,0.18,0.82
Phage,2,0.20,0.80
```

## Customization

### Adjusting Parameters

Edit `config/parameters.yml` to modify:

- Weibull fitting settings (convergence criteria, optimization method)
- Scaling ratios (for sensitivity analysis)
- Visualization preferences (colors, dimensions, DPI)
- Quality check thresholds

Example:
```yaml
scaling:
  mouse_day_to_human_week:
    ratio: 7.0
    lower_bound: 5.0
    upper_bound: 9.0
```

### Adding Treatment Groups

If your data has different treatment groups:

1. Update `config/parameters.yml` under `treatment_groups` section
2. No code changes needed - pipeline adapts automatically!

### Custom Validation Rules

Modify `src/R/data_validation.R` to add experiment-specific checks:

```r
validate_my_data <- function(df) {
  # Add custom checks here
  if (any(df$wound_area < 0)) {
    stop("Negative wound areas detected!")
  }
}
```

## Troubleshooting

### Common Issues

#### "Package X not found"
```bash
# Install missing package
Rscript -e "install.packages('package_name')"
```

#### "Data file not found"
- Check file is in `data/raw/` directory
- Verify filename in Step 01 notebook matches your file
- Use absolute path if needed: `/full/path/to/data.csv`

#### "Weibull fitting failed"
Possible causes:
- Insufficient data points (need at least 5 per group)
- No variability in data (all same values)
- Negative or zero values in wound areas

Solutions:
- Check data quality with Step 01
- Remove or impute problematic observations
- Increase `maxiter` in `config/parameters.yml`

#### "Tests fail"
- Ensure all packages are installed and up-to-date
- Check for conflicts with other loaded packages
- Review test output for specific failures

### Getting Help

1. **Check logs:** `logs/pipeline_TIMESTAMP.log`
2. **Review validation output:** From Step 01
3. **Consult documentation:** `docs/methodology.md`
4. **GitHub Issues:** [Create an issue](https://github.com/yourusername/weibull_pipeline_v2/issues)

## Best Practices

### Before Running

- [ ] Review your data for quality issues
- [ ] Understand your treatment groups
- [ ] Set random seed for reproducibility
- [ ] Check Git status (if version controlling)

### During Execution

- [ ] Monitor log files for warnings
- [ ] Inspect intermediate outputs after each step
- [ ] Verify Weibull fits visually (don't just trust AIC)
- [ ] Compare results across treatment groups for plausibility

### After Completion

- [ ] Review all diagnostic plots
- [ ] Validate transition probabilities against clinical expectations
- [ ] Document any deviations or decisions
- [ ] Save session info for reproducibility

### Version Control Workflow

```bash
# Initialize Git repository
git init
git add .
git commit -m "Initial pipeline setup"

# After running pipeline
git add outputs/ logs/
git commit -m "Results from analysis YYYY-MM-DD"

# Create branches for experiments
git checkout -b experiment_high_dose
# Run analysis with modified parameters
git commit -m "High dose experiment results"
```

## Performance Tips

1. **Use parallel processing** for large datasets (set in `config/parameters.yml`)
2. **Cache intermediate results** to avoid re-computation
3. **Subset data** for testing (use first N mice) before full run
4. **Monitor memory** usage for very large datasets

## Integration with Health Economic Models

### Exporting to TreeAge/Excel

```r
# Export transition matrices
transitions <- read_csv("outputs/tables/transition_probabilities.csv")

# Reshape for TreeAge
transitions_wide <- transitions %>%
  pivot_wider(names_from = week, values_from = prob_heal)

write_csv(transitions_wide, "for_treeage.csv")
```

### Uncertainty Analysis

The pipeline generates:
- Point estimates (mean parameters)
- Confidence intervals (from bootstrap)
- Sensitivity ranges (from scaling bounds)

Use these for probabilistic sensitivity analysis in your economic model.

## Updates and Maintenance

### Updating Pipeline

```bash
# Pull latest version (if using Git)
git pull origin main

# Update R packages
Rscript -e "renv::update()"
```

### Contributing Improvements

1. Create feature branch
2. Make changes
3. Add tests for new functionality
4. Update documentation
5. Submit pull request

---

**Questions?** Contact: vanl0030@flinders.edu.au

**Documentation Version:** 2.0  
**Last Updated:** October 2025
