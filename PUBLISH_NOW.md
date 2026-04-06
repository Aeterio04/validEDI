# 🚀 Publish ValidEDI Now - 3 Simple Steps

**Your package is ready. Follow these 3 steps to publish.**

---

## Step 1: Update 7 Placeholders (2 minutes)

### File 1: pyproject.toml

Open `validedi/pyproject.toml` in your editor.

**Change 1 - Line 13:**
```toml
# BEFORE:
{name = "ValidEDI Team", email = "validedi@example.com"}

# AFTER:
{name = "ValidEDI Team", email = "your.email@example.com"}
```

**Change 2-6 - Lines 40-44:**
```toml
# BEFORE:
[project.urls]
Homepage = "https://github.com/yourusername/validedi"
Documentation = "https://github.com/yourusername/validedi#readme"
Repository = "https://github.com/yourusername/validedi"
Issues = "https://github.com/yourusername/validedi/issues"
Changelog = "https://github.com/yourusername/validedi/blob/main/CHANGELOG.md"

# AFTER (replace "yourusername" with your GitHub username):
[project.urls]
Homepage = "https://github.com/YOUR_USERNAME/validedi"
Documentation = "https://github.com/YOUR_USERNAME/validedi#readme"
Repository = "https://github.com/YOUR_USERNAME/validedi"
Issues = "https://github.com/YOUR_USERNAME/validedi/issues"
Changelog = "https://github.com/YOUR_USERNAME/validedi/blob/main/CHANGELOG.md"
```

### File 2: README.md

Open `validedi/README.md` in your editor.

**Change 7 - Lines 456-457:**
```markdown
# BEFORE:
- **Issues**: [GitHub Issues](https://github.com/yourusername/validedi/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/validedi/discussions)

# AFTER (replace "yourusername" with your GitHub username):
- **Issues**: [GitHub Issues](https://github.com/YOUR_USERNAME/validedi/issues)
- **Discussions**: [GitHub Discussions](https://github.com/YOUR_USERNAME/validedi/discussions)
```

**✅ Done! Save both files.**

---

## Step 2: Get PyPI Token (3 minutes)

### If you don't have a PyPI account:
1. Go to: https://pypi.org/account/register/
2. Create account
3. Verify email

### Create API Token:
1. Go to: https://pypi.org/manage/account/token/
2. Click "Add API token"
3. Token name: `validedi-upload`
4. Scope: "Entire account" (for first upload)
5. Click "Add token"
6. **COPY THE TOKEN** - you won't see it again!
7. Save it somewhere safe

Token looks like: `pypi-AgEIcHlwaS5vcmc...` (starts with `pypi-`)

**✅ Done! Token saved.**

---

## Step 3: Upload to PyPI (1 minute)

Open PowerShell and run:

```powershell
# Navigate to project
cd validedi

# Verify package is ready
twine check dist/*
```

Expected output:
```
Checking dist/validedi-0.1.0-py3-none-any.whl: PASSED
Checking dist/validedi-0.1.0.tar.gz: PASSED
```

Now upload:

```powershell
twine upload dist/*
```

When prompted:
```
Enter your username: __token__
Enter your password: [paste your token here]
```

**IMPORTANT:**
- Username is literally: `__token__` (not your PyPI username)
- Password is your API token (starts with `pypi-`)

Expected output:
```
Uploading distributions to https://upload.pypi.org/legacy/
Uploading validedi-0.1.0-py3-none-any.whl
100% ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 50.0/50.0 kB
Uploading validedi-0.1.0.tar.gz
100% ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 45.0/45.0 kB

View at:
https://pypi.org/project/validedi/0.1.0/
```

**✅ Done! Package published!**

---

## Verify (2 minutes)

Wait 1-2 minutes for PyPI to process, then:

```powershell
# Check your package page
# https://pypi.org/project/validedi/

# Test installation
pip install validedi

# Test import
python -c "from validedi import parse, validate; print('✅ ValidEDI works!')"
```

**✅ Done! Package is live!**

---

## Optional: Create Git Tag

```powershell
git tag -a v0.1.0 -m "Release v0.1.0 - Initial release"
git push origin v0.1.0
```

---

## Optional: Create GitHub Release

1. Go to: `https://github.com/YOUR_USERNAME/validedi/releases/new`
2. Choose tag: `v0.1.0`
3. Title: `ValidEDI v0.1.0 - Initial Release`
4. Description:

```markdown
# ValidEDI v0.1.0 - Initial Release 🎉

First public release of ValidEDI!

## Installation
```bash
pip install validedi
```

## Features
✅ Parse and validate X12 EDI files (837P, 837I, 835, 834)
✅ 60+ validation rules with plain-English errors
✅ LLM-powered explanations (any provider)
✅ Interactive Q&A chatbot
✅ Complete documentation

## Quick Start
```python
from validedi import parse, validate
result = parse('claim.edi')
val_result = validate(result)
```

See [README](https://github.com/YOUR_USERNAME/validedi#readme) for full documentation.
```

5. Attach files from `dist/` folder
6. Click "Publish release"

---

## 🎉 Congratulations!

Your package is now live on PyPI!

**Anyone can install it:**
```bash
pip install validedi
```

**Your package page:**
```
https://pypi.org/project/validedi/
```

---

## What's Next?

### Share Your Package
- Tweet about it
- Post on Reddit (r/Python)
- Share on LinkedIn
- Tell your colleagues

### Monitor Usage
- Check downloads: https://pypistats.org/packages/validedi
- Watch for GitHub issues
- Respond to user questions

### Plan v0.2.0
- Collect feedback
- Fix bugs
- Add features
- Update docs

---

## Troubleshooting

### "Invalid credentials"
- Username MUST be: `__token__` (exactly that)
- Password MUST be your API token (starts with `pypi-`)
- Don't use your PyPI account password!

### "File already exists"
- You already uploaded v0.1.0
- Can't re-upload same version
- Bump version to 0.1.1 and rebuild

### "Package not found"
- Wait 1-2 minutes for PyPI to process
- Clear pip cache: `pip cache purge`
- Try again

### Import fails
```powershell
# Check if installed
pip list | findstr validedi

# Reinstall
pip uninstall validedi
pip install validedi
```

---

## Need More Help?

- **Simple Guide**: `START_HERE.md`
- **Windows Commands**: `WINDOWS_RELEASE.md`
- **Exact Changes**: `FIND_AND_REPLACE.md`
- **Full Guide**: `RELEASE_GUIDE.md`
- **PyPI Help**: https://pypi.org/help/

---

## Summary

**3 steps to publish:**

1. ✏️ Update 7 placeholders (2 files)
2. 🔑 Get PyPI token
3. 🚀 Run `twine upload dist/*`

**Total time: ~6 minutes**

---

**Ready? Let's do this! 🚀**

Open `pyproject.toml` and `README.md`, make the changes, and run `twine upload dist/*`!
