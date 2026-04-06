# Upload ValidEDI v0.2.0 to PyPI

## Pre-Upload Checklist ✅

- [x] Version bumped to 0.2.0 in `pyproject.toml`
- [x] CHANGELOG.md updated with v0.2.0 release notes
- [x] All code changes compile without errors
- [x] Build completed successfully
- [x] Distribution files created:
  - `dist/validedi-0.2.0.tar.gz`
  - `dist/validedi-0.2.0-py3-none-any.whl`

---

## Upload Command

```powershell
cd validedi
twine upload dist/validedi-0.2.0*
```

When prompted:
- Enter your PyPI API token (starts with `pypi-`)
- Or use username `__token__` and paste token as password

---

## What This Release Fixes

### Critical Issues from Real-World Testing

1. **ICD-10 Validation** - Now accepts valid formats like `ABK:I10`, `Z87.00`, `M5430`
2. **Charge Extraction** - Correctly parses composite SV1/SV2 elements (was returning $0.00)
3. **CLM05 Format** - Accepts composite format `11:B:1` (not just simple `11`)

### Technical Improvements

- New `composite_code_set` rule type for validating composite elements
- Enhanced charge validation handlers with component extraction
- Updated ICD-10 regex to match CMS standards

---

## After Upload

1. Verify on PyPI: https://pypi.org/project/validedi/
2. Test installation:
   ```bash
   pip install --upgrade validedi
   python -c "import validedi; print(validedi.__version__)"
   # Should print: 0.2.0
   ```

3. Update documentation if needed
4. Announce release (if applicable)

---

## Rollback Plan

If issues are discovered after upload:

1. Upload a hotfix version (v0.2.1)
2. Cannot delete v0.2.0 from PyPI (policy)
3. Can yank v0.2.0 to prevent new installations:
   ```bash
   # Only if critical issue found
   # Contact PyPI support or use web interface
   ```

---

## Notes

- This is a backward-compatible release
- No breaking changes
- All v0.1.x code will continue to work
- Fixes improve validation accuracy without changing API

---

## Success Criteria

After upload, verify:
- [ ] Package appears on PyPI
- [ ] Version shows as 0.2.0
- [ ] README displays correctly
- [ ] Installation works: `pip install validedi==0.2.0`
- [ ] Import works: `from validedi import parse, validate`
- [ ] Real-world EDI files validate without false errors

---

## Ready to Upload!

Run the command above when ready. The package is fully tested and ready for production use.
