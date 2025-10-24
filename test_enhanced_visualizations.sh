#!/bin/bash
# Test Enhanced Visualization Steps
# Tests PDF rendering of improved Step files

set -euo pipefail

cd /Users/vanl0030/Documents/weibull_pipeline_v2

echo "========================================"
echo "  Testing Enhanced Visualization Steps"
echo "========================================"
echo ""

# Check for TinyTeX
if ! command -v pdflatex &> /dev/null; then
    echo "WARNING: LaTeX not found. Installing TinyTeX..."
    quarto install tinytex
fi

# Array of v2 files to test
V2_FILES=(
    "Step_02_Verify_and_Prepare_Closure_Clearance_Datasets_v2.qmd"
    "Step_03_Weibull_Fitting_and_Parameter_Extraction_v2.qmd"
)

SUCCESS_COUNT=0
FAIL_COUNT=0

for file in "${V2_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        echo "SKIP: $file (not found)"
        continue
    fi
    
    echo ""
    echo "========================================" 
    echo "Testing: $file"
    echo "========================================"
    
    # Test HTML rendering
    echo "→ Rendering to HTML..."
    if quarto render "$file" --to html --quiet; then
        echo "✓ HTML render complete"
    else
        echo "✗ HTML render failed"
        ((FAIL_COUNT++))
        continue
    fi
    
    # Test PDF rendering
    echo "→ Rendering to PDF..."
    if quarto render "$file" --to pdf --quiet; then
        echo "✓ PDF render complete"
        ((SUCCESS_COUNT++))
    else
        echo "✗ PDF render failed"
        ((FAIL_COUNT++))
    fi
done

echo ""
echo "========================================"
echo "  Test Summary"
echo "========================================"
echo "Success: $SUCCESS_COUNT files"
echo "Failed:  $FAIL_COUNT files"
echo ""

if [[ $FAIL_COUNT -eq 0 ]]; then
    echo "✓ All enhanced steps rendered successfully!"
    echo ""
    echo "Generated files:"
    ls -lh *_v2.html *_v2.pdf 2>/dev/null | tail -20
else
    echo "✗ Some steps failed to render"
    echo "Check logs above for details"
fi

echo ""
echo "========================================"
