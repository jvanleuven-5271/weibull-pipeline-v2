# Methodology: Weibull Pipeline for Wound Healing Analysis

## Overview

This document describes the mathematical and statistical methodology underlying the Weibull Pipeline for translating mouse wound-healing data into human-scaled transition probabilities for health economic modeling.

## Pipeline Architecture

```
Raw Mouse Data → Normalization → Weibull Fitting → Transitions → Scaling → Human Probabilities
     (Day 0-14)      S(t)         (Shape, Scale)    P(t→t+1)   (×7)      (Weekly cycles)
```

## Step-by-Step Methodology

### 1. Data Preparation

**Input:** Raw wound area measurements over time

**Transformation to Survival Function:**

The wound area at time *t* is normalized to a survival function S(t):

```
S(t) = Wound_Area(t) / Wound_Area(t=0)
```

**Properties:**
- S(0) = 1 (no healing at baseline)
- 0 ≤ S(t) ≤ 1 (bounded probability)
- S(t) is non-increasing (monotonic healing)

**Interpretation:** S(t) represents the "probability of remaining unwound" or the proportion of original wound that persists.

### 2. Weibull Distribution Fitting

**Why Weibull?**

The Weibull distribution is chosen for several reasons:

1. **Flexibility:** Can model increasing, decreasing, or constant hazard rates
2. **Biological plausibility:** Matches empirical wound healing patterns
3. **Mathematical tractability:** Closed-form survival and hazard functions
4. **Established precedent:** Widely used in survival analysis and reliability engineering

**Weibull Survival Function:**

```
S(t) = exp(-(t/λ)^k)
```

Where:
- **λ (lambda):** Scale parameter (characteristic life, time at which ~63% healed)
- **k (kappa):** Shape parameter (determines hazard pattern)

**Shape Parameter Interpretation:**
- k < 1: Decreasing hazard (early rapid healing, then slowing)
- k = 1: Constant hazard (exponential distribution, memoryless)
- k > 1: Increasing hazard (accelerating healing over time)

**Hazard Function:**

```
h(t) = (k/λ) × (t/λ)^(k-1)
```

The hazard represents the instantaneous healing rate at time *t*.

**Probability Density Function:**

```
f(t) = h(t) × S(t) = (k/λ) × (t/λ)^(k-1) × exp(-(t/λ)^k)
```

### 3. Parameter Estimation

**Method:** Maximum Likelihood Estimation (MLE)

Using the R package `flexsurv`, we estimate parameters by maximizing the log-likelihood:

```
L(k, λ | data) = Σ log[f(tᵢ)] for events + Σ log[S(tᵢ)] for censored
```

**Convergence Criteria:**
- Nelder-Mead optimization
- Relative tolerance: 1e-8
- Maximum iterations: 10,000

**Goodness-of-Fit:**
- Akaike Information Criterion (AIC)
- Visual inspection of fitted vs. empirical survival curves
- Residual analysis

### 4. Discrete Transition Probabilities

Health economic models typically use discrete time cycles (e.g., weekly). We convert continuous Weibull survival to discrete transition probabilities.

**Transition Probability from State A (unwound) to State B (healed):**

```
P(A → B | week t) = [S(t) - S(t+1)] / S(t)
                   = 1 - S(t+1) / S(t)
                   = 1 - exp(-[(t+1)/λ]^k + [t/λ]^k)
```

**Properties:**
- 0 ≤ P(t) ≤ 1 (valid probability)
- If S(t+1) = S(t), then P = 0 (no transition)
- If S(t+1) = 0, then P = 1 (certain transition)

**Complementary Probability (Remaining Unwound):**

```
P(A → A | week t) = 1 - P(A → B | week t)
                  = S(t+1) / S(t)
```

### 5. Allometric Scaling: Mouse to Human

**Challenge:** Mouse wound healing occurs on a different time scale than human wound healing.

**Scaling Relationship:**

Based on allometric principles and empirical observations in wound healing literature:

```
1 mouse day ≈ 1 human week
```

**Theoretical Foundation:**

**Kleiber's Law** relates metabolic rate to body mass:

```
Metabolic Rate ∝ Mass^(3/4)
```

For a 70 kg human vs. 0.02 kg mouse:

```
Time_scaling = (M_human / M_mouse)^(1/4)
             = (70 / 0.02)^0.25
             ≈ 7.4
```

This supports the empirical 7:1 scaling ratio.

**Application:**

```
Human_weeks = Mouse_days / 7
```

Or equivalently:

```
λ_human = λ_mouse / 7
```

The shape parameter *k* is assumed scale-invariant (i.e., the *pattern* of healing is similar, just the *rate* differs).

### 6. Sensitivity Analysis

Given uncertainty in scaling factors, we perform sensitivity analysis:

**Base case:** 7:1 ratio  
**Lower bound:** 5:1 ratio  
**Upper bound:** 9:1 ratio

This generates a range of plausible human transition probabilities for probabilistic sensitivity analysis in health economic models.

## Mathematical Notation Summary

| Symbol | Meaning |
|--------|---------|
| S(t) | Survival function (probability unwound at time t) |
| f(t) | Probability density function |
| h(t) | Hazard function (instantaneous healing rate) |
| λ (lambda) | Scale parameter |
| k (kappa) | Shape parameter |
| P(t→t+1) | Discrete transition probability from time t to t+1 |

## Assumptions and Limitations

### Assumptions

1. **Proportional wound dynamics:** Wound closure follows a consistent pattern across scales
2. **Time-homogeneous scaling:** The 7:1 ratio applies uniformly across all timepoints
3. **Independent subjects:** Each mouse/wound represents an independent observation
4. **No competing risks:** Healing is the only transition (no death, no treatment discontinuation modeled separately)

### Limitations

1. **Extrapolation uncertainty:** Scaling from mouse to human involves biological assumptions
2. **Treatment effect transferability:** Assumes treatment effects scale proportionally
3. **Single transition model:** More complex multi-state models may be needed for complications
4. **Parametric assumption:** Weibull may not perfectly capture all wound healing patterns

## Validation Approaches

1. **Internal validation:** Bootstrap resampling for parameter uncertainty
2. **External validation:** Compare scaled predictions to human clinical data when available
3. **Expert elicitation:** Consult wound care specialists on face validity of human estimates

## Software Implementation

- **R packages:** `survival`, `flexsurv`, `tidyverse`
- **Estimation:** MLE via `flexsurvreg()`
- **Diagnostics:** Visual inspection, AIC, residuals
- **Reproducibility:** All code version-controlled, seeds set for random processes

## References

1. Kaplan EL, Meier P. (1958). Nonparametric Estimation from Incomplete Observations. *Journal of the American Statistical Association*.

2. Cox DR, Oakes D. (1984). *Analysis of Survival Data*. Chapman and Hall.

3. Jackson C. (2016). flexsurv: A Platform for Parametric Survival Modeling in R. *Journal of Statistical Software*.

4. Kleiber M. (1932). Body size and metabolism. *Hilgardia*.

5. Singer AJ, Clark RA. (1999). Cutaneous Wound Healing. *New England Journal of Medicine*.

---

**Document Version:** 2.0  
**Last Updated:** October 2025  
**Authors:** Jason Van Loan
