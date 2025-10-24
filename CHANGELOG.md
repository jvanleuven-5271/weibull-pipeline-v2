# Changelog

All notable changes to the Weibull Pipeline project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2025-10-24

### Added
- Complete project restructure with best practices
- Centralized configuration management (`config/paths.R`, `config/parameters.yml`)
- Comprehensive test suite in `tests/` directory
- Data validation framework (`src/R/data_validation.R`)
- Logging system (`src/R/logging.R`)
- Improved utility functions with error handling
- `.gitignore` for proper version control
- GitHub Actions CI/CD workflow
- Comprehensive README.md with quick start guide
- `run_all_steps.sh` with error handling and logging

### Changed
- Reorganized directory structure (data/, src/, notebooks/, outputs/, etc.)
- Migrated from hardcoded paths to `here::here()` based system
- Enhanced shell scripts with proper error handling
- Improved function documentation with roxygen2 style

### Deprecated
- Direct use of hardcoded paths (use `get_project_paths()` instead)

### Removed
- Mixed concerns from root directory
- Inconsistent file naming patterns

### Fixed
- Cross-platform path compatibility issues
- Missing error handling in Weibull fitting
- Lack of input validation

### Security
- Added `.gitignore` to prevent committing sensitive data
- Separated raw data from processed outputs

## [1.0.0] - 2024-XX-XX (Annotated Version)

### Added
- Initial pipeline with Steps 01-06 and 09
- Basic Quarto notebooks
- Mathematical foundations documentation
- Manual Weibull fitting procedures

### Known Issues
- Mixed file organization in root directory
- Hardcoded paths throughout scripts
- Missing Steps 07-08
- Limited error handling
- No automated testing
- Inconsistent naming conventions

---

## Version Numbering

- **Major version** (X.0.0): Breaking changes, major restructuring
- **Minor version** (0.X.0): New features, backwards compatible
- **Patch version** (0.0.X): Bug fixes, minor improvements

## Future Roadmap

### [2.1.0] - Planned
- [ ] Add parallel processing for Weibull fitting
- [ ] Implement caching of intermediate results
- [ ] Add interactive Shiny dashboard for results
- [ ] Expand test coverage to >80%

### [2.2.0] - Planned
- [ ] Add support for additional survival distributions (Gamma, Log-logistic)
- [ ] Implement Bayesian Weibull fitting option
- [ ] Add sensitivity analysis framework

### [3.0.0] - Future
- [ ] Complete Python port for cross-language compatibility
- [ ] Add Docker containerization
- [ ] Create R package from pipeline
