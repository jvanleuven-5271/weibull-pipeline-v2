#!/bin/bash
# Run Steps 1-6 with PDF Output

set -euo pipefail

cd /Users/vanl0030/Documents/weibull_pipeline_v2

echo "============================================="
echo "  Running Steps 01-06 with PDF Output"
echo "============================================="

# Check for TinyTeX/LaTeX
if ! command -v pdflatex &> /dev/null; then
    echo ""
    echo "⚠️  WARNING: LaTeX not found. Installing TinyTeX..."
    echo "   This is a one-time setup (takes 5-10 minutes)"
    echo ""
    quarto install tinytex
    echo ""
    echo "✓ TinyTeX installed successfully!"
    echo ""
fi

# Steps to run
STEPS=(01 02 03 04 05 06)

for step in "${STEPS[@]}"; do
    file=$(ls Step_${step}_*.qmd 2>/dev/null | head -1)
    
    if [[ ! -f "$file" ]]; then
        echo "❌ Step $step file not found"
        continue
    fi
    
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Rendering Step ${step}: ${file}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Render to HTML
    echo "  → Generating HTML..."
    if quarto render "${file}" --to html; then
        echo "  ✓ HTML complete"
    else
        echo "  ❌ HTML failed"
        exit 1
    fi
    
    # Render to PDF
    echo "  → Generating PDF..."
    if quarto render "${file}" --to pdf; then
        echo "  ✓ PDF complete"
    else
        echo "  ❌ PDF failed"
        exit 1
    fi
    
    echo "  ✓ Step ${step} complete"
    echo ""
done

echo "============================================="
echo "✓ All steps completed!"
echo ""
echo "Output files:"
ls -lh *.html *.pdf 2>/dev/null | tail -20
echo ""
echo "Data outputs:"
ls -lh outputs/*.csv 2>/dev/null
echo "============================================="
