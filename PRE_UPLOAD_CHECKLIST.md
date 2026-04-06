# Pre-Upload Checklist - ValidEDI v0.1.0

**Complete these items before uploading to PyPI**

---

## ✅ Required Updates

### 1. pyproject.toml - Update Contact Info

File: `validedi/pyproject.toml`

**Line 11** - Update email:
```toml
# Current:
authors = [
    {name = "ValidEDI Team", email = "validedi@example.com"}
]

# Change to:
authors = [
    {name = "ValidEDI Team", email = "YOUR_ACTUAL_EMAIL@example.com"}
]
```

**Lines 28-32** - Update GitHub username:
```toml
# Current:
[project.urls]
Homepage = "https://github.com/yourusername/validedi"
Documentation = "https://github.com/yourusername/validedi#readme"
Repository = "https://github.com/yourusername/validedi"
Issues = "https://github.com/yourusername/validedi/issues"
Changelog = "https://github.com/yourusername/validedi/blob/main/CHANGELOG.md"

# Change "yourusername" to your actual GitHub username
```

---

### 2. README.md - Update GitHub URLs

File: `validedi/README.md`

Search and replace ALL instances of `yourusername` with your actual GitHub username.

**Locations to update:**
- Line ~200: Issues link
- Line ~202: Discussions link
- Line ~250: GitHub Issues link
- Line ~251: GitHub Discussions link

**Quick find & replace:**
- Find: `yourusername`
- Replace: `YOUR_ACTUAL_GITHUB_USERNAME`

---

## ✅ PyPI Account Setup

### 1. Create PyPI Account (if you don't have one)

Go to: https://pypi.org/account/register/

### 2. Create API Token

1. Go to: https://pypi.org/manage/account/token/
2. Click "Add API token"
3. Token name: `validedi-upload`
4. Scope: "Entire account" (for first upload)
5. Click "Add token"
6. **COPY THE TOKEN** - you won't see it again!
7. Save it securely (password manager recommended)

Token format: `pypi-AgEIcHlwaS5vcmc...` (starts with `pypi-`)

---

## ✅ Verify Build Artifacts

Check that these files exist:

```
validedi/dist/
├── validedi-0.1.0-py3-none-any.whl  ✅
└── validedi-0.1.0.tar.gz            ✅
```

If missing, rebuild:
```powershell
cd validedi
python -m build
```

---

## ✅ Pre-Upload Validation

Run these commands to verify everything is ready:

```powershell
cd validedi

# Check package metadata
twine check dist/*
```

Expected output:
```
Checking dist/validedi-0.1.0-py3-none-any.whl: PASSED
Checking dist/validedi-0.1.0.tar.gz: PASSED
```

---

## ✅ Final Checklist

Before running `twine upload dist/*`, verify:

- [ ] Updated email in `pyproject.toml`
- [ ] Updated GitHub username in `pyproject.toml` (5 locations)
- [ ] Updated GitHub username in `README.md` (all instances)
- [ ] Created PyPI account
- [ ] Created and saved API token
- [ ] Build artifacts exist in `dist/` folder
- [ ] `twine check dist/*` passes
- [ ] You have the API token ready to paste

---

## 🚀 Ready to Upload!

Once all items are checked, proceed with:

```powershell
cd validedi
twine upload dist/*
```

When prompted:
- **Username**: `__token__`
- **Password**: Paste your API token

---

## 📝 After Upload

1. Wait 1-2 minutes for PyPI to process
2. Check your package page: https://pypi.org/project/validedi/
3. Test installation: `pip install validedi`
4. Create Git tag: `git tag -a v0.1.0 -m "Release v0.1.0"`
5. Push tag: `git push origin v0.1.0`
6. Create GitHub release (see WINDOWS_RELEASE.md)

---

## ⚠️ Important Notes

### Don't Re-upload Same Version
- PyPI doesn't allow re-uploading the same version
- If upload fails, fix the issue and bump version number
- Can't delete and re-upload v0.1.0

### Keep Token Secure
- Don't commit token to Git
- Don't share token publicly
- Store in password manager
- Can revoke and create new token anytime

### Test Before Upload
- Can't undo a PyPI upload
- Make sure everything is correct
- Consider using TestPyPI first (optional)

---

## 🧪 Optional: Test on TestPyPI First

If you want to test the upload process without affecting production PyPI:

1. Create TestPyPI account: https://test.pypi.org/account/register/
2. Create API token on TestPyPI
3. Upload to TestPyPI:
   ```powershell
   twine upload --repository testpypi dist/*
   ```
4. Test install:
   ```powershell
   pip install --index-url https://test.pypi.org/simple/ validedi
   ```
5. If everything works, upload to real PyPI

---

**All set? Let's ship it! 🚀**
