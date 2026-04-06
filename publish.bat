@echo off
REM Quick script to publish ValidEDI to PyPI (Windows)

echo ==========================================
echo ValidEDI PyPI Publishing Script
echo ==========================================

REM Check if build and twine are installed
echo.
echo [1/6] Checking dependencies...
python -c "import build" 2>nul
if errorlevel 1 (
    echo Installing build...
    pip install build
)
python -c "import twine" 2>nul
if errorlevel 1 (
    echo Installing twine...
    pip install twine
)
echo [OK] Dependencies installed

REM Run tests
echo.
echo [2/6] Running tests...
pytest tests/ -q
if errorlevel 1 (
    echo [ERROR] Tests failed. Fix tests before publishing.
    exit /b 1
)
echo [OK] Tests passed

REM Clean old builds
echo.
echo [3/6] Cleaning old builds...
if exist dist rmdir /s /q dist
if exist build rmdir /s /q build
if exist *.egg-info rmdir /s /q *.egg-info
if exist src\*.egg-info rmdir /s /q src\*.egg-info
echo [OK] Cleaned

REM Build package
echo.
echo [4/6] Building package...
python -m build
echo [OK] Package built

REM Check package
echo.
echo [5/6] Checking package...
python -m twine check dist/*
echo [OK] Package valid

REM Ask for confirmation
echo.
echo [6/6] Ready to upload to PyPI
echo.
dir dist
echo.
set /p CONFIRM="Upload to PyPI? (y/n): "
if /i "%CONFIRM%"=="y" (
    python -m twine upload dist/*
    echo.
    echo ==========================================
    echo [OK] Published to PyPI!
    echo ==========================================
    echo.
    echo Install with: pip install validedi
) else (
    echo Upload cancelled
    echo.
    echo To upload manually:
    echo   python -m twine upload dist/*
)
