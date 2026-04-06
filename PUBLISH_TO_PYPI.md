# How to Publish ValidEDI to PyPI

## Prerequisites

1. **PyPI Account**: Create account at https://pypi.org/account/register/
2. **TestPyPI Account** (optional but recommended): https://test.pypi.org/account/register/
3. **API Token**: Generate at https://pypi.org/manage/account/token/

## Step 1: Install Build Tools

```bash
pip install build twine
```

## Step 2: Update Package Metadata

Make sure `pyproject.toml` has correct info:
- Package name (must be unique on PyPI)
- Version number
- Author info
- Description
- License

## Step 3: Build the Package

```bash
cd validedi
python -m build
```

This creates two files in `dist/`:
- `validedi-0.1.0.tar.gz` (source distribution)
- `validedi-0.1.0-py3-none-any.whl` (wheel)

## Step 4: Test on TestPyPI (Recommended)

```bash
# Upload to TestPyPI
python -m twine upload --repository testpypi dist/*

# Test install from TestPyPI
pip install --index-url https://test.pypi.org/simple/ validedi
```

## Step 5: Upload to Real PyPI

```bash
python -m twine upload dist/*
```

You'll be prompted for:
- Username: `__token__`
- Password: Your API token (starts with `pypi-`)

## Step 6: Verify

```bash
pip install validedi
```

---

## Complete Commands (Copy-Paste)

```bash
# 1. Install tools
pip install build twine

# 2. Build package
cd validedi
python -m build

# 3. Upload to PyPI
python -m twine upload dist/*

# 4. Test install
pip install validedi
```

---

## Using API Token (Recommended)

Create `~/.pypirc`:

```ini
[pypi]
username = __token__
password = pypi-YOUR_TOKEN_HERE

[testpypi]
username = __token__
password = pypi-YOUR_TEST_TOKEN_HERE
```

Then upload without prompts:
```bash
python -m twine upload dist/*
```

---

## Updating the Package

1. Update version in `pyproject.toml` (e.g., `0.1.0` → `0.1.1`)
2. Delete old builds: `rm -rf dist/ build/ *.egg-info`
3. Build again: `python -m build`
4. Upload: `python -m twine upload dist/*`

---

## Common Issues

### "File already exists"
- You can't re-upload the same version
- Increment version number in `pyproject.toml`

### "Invalid distribution"
- Make sure `pyproject.toml` is valid
- Check that `src/validedi/__init__.py` exists

### "Package name already taken"
- Choose a different name in `pyproject.toml`
- Try: `validedi-parser`, `validedi-lib`, etc.

---

## Before Publishing Checklist

- [ ] All tests pass (`pytest tests/`)
- [ ] Version number updated
- [ ] README.md is complete
- [ ] LICENSE file exists
- [ ] Dependencies are correct in `pyproject.toml`
- [ ] Package name is unique (search on pypi.org)
- [ ] Tested locally with `pip install -e .`

---

## Quick Reference

```bash
# Build
python -m build

# Upload to TestPyPI
twine upload --repository testpypi dist/*

# Upload to PyPI
twine upload dist/*

# Install from PyPI
pip install validedi
```

That's it! Your package will be live at `https://pypi.org/project/validedi/`
