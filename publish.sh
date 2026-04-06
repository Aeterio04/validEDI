#!/bin/bash
# Quick script to publish ValidEDI to PyPI

set -e  # Exit on error

echo "=========================================="
echo "ValidEDI PyPI Publishing Script"
echo "=========================================="

# Check if build and twine are installed
echo ""
echo "[1/6] Checking dependencies..."
if ! python -c "import build" 2>/dev/null; then
    echo "Installing build..."
    pip install build
fi
if ! python -c "import twine" 2>/dev/null; then
    echo "Installing twine..."
    pip install twine
fi
echo "✓ Dependencies installed"

# Run tests
echo ""
echo "[2/6] Running tests..."
if pytest tests/ -q; then
    echo "✓ Tests passed"
else
    echo "✗ Tests failed. Fix tests before publishing."
    exit 1
fi

# Clean old builds
echo ""
echo "[3/6] Cleaning old builds..."
rm -rf dist/ build/ *.egg-info src/*.egg-info
echo "✓ Cleaned"

# Build package
echo ""
echo "[4/6] Building package..."
python -m build
echo "✓ Package built"

# Check package
echo ""
echo "[5/6] Checking package..."
python -m twine check dist/*
echo "✓ Package valid"

# Ask for confirmation
echo ""
echo "[6/6] Ready to upload to PyPI"
echo ""
ls -lh dist/
echo ""
read -p "Upload to PyPI? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    python -m twine upload dist/*
    echo ""
    echo "=========================================="
    echo "✓ Published to PyPI!"
    echo "=========================================="
    echo ""
    echo "Install with: pip install validedi"
else
    echo "Upload cancelled"
    echo ""
    echo "To upload manually:"
    echo "  python -m twine upload dist/*"
fi
