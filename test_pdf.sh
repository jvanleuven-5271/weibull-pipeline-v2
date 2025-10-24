#!/bin/bash
# Quick PDF Test - Single Step

set -euo pipefail

cd /Users/vanl0030/Documents/weibull_pipeline_v2

QUARTO="/Applications/quarto/bin/quarto"

echo "========================================"
echo "  Testing PDF Rendering: Step 01"
echo "========================================"

echo ""
echo "Rendering Step_01 to PDF..."

if $QUARTO render Step_01_Load_and_Inspect_Mouse_Data.qmd --to pdf; then
    echo ""
    echo "✓ SUCCESS! PDF generated"
    echo ""
    ls -lh Step_01_Load_and_Inspect_Mouse_Data.pdf
    echo ""
    echo "Open with: open Step_01_Load_and_Inspect_Mouse_Data.pdf"
else
    echo ""
    echo "✗ PDF rendering failed"
    echo ""
    echo "Check log file:"
    echo "  Step_01_Load_and_Inspect_Mouse_Data.log"
    echo ""
    echo "Last 30 lines of log:"
    tail -30 Step_01_Load_and_Inspect_Mouse_Data.log
    exit 1
fi
