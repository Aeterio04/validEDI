# ValidEDI v0.3.0 Quick Start Guide

**New in v0.3.0**: Data extraction + JSON export + Critical bug fixes

---

## Installation

```bash
pip install validedi==0.3.0
```

---

## Basic Usage (Same as Before)

```python
from validedi import parse, validate

# Parse EDI file
parsed = parse('claim.edi')
print(f"Type: {parsed.envelope.transaction_type}")

# Validate
result = validate(parsed)
if result.is_valid:
    print("✅ Valid")
else:
    print(f"❌ {result.error_count} errors")
```

---

## NEW: Extract Structured Data

### 837P/837I Claims

```python
from validedi import parse, extract_claims

parsed = parse('claim.edi')
claims = extract_claims(parsed)

for claim in claims:
    print(f"Claim: {claim['claim_id']}")
    print(f"Total: ${claim['total_charge']:.2f}")
    print(f"Patient: {claim['patient']['first_name']} {claim['patient']['last_name']}")
    
    for dx in claim['diagnoses']:
        print(f"  Diagnosis: {dx['code']} ({dx['type']})")
    
    for line in claim['service_lines']:
        print(f"  Service: {line['procedure_code']} - ${line['charge']:.2f}")
```

### 835 Payments

```python
from validedi import parse, extract_payments

parsed = parse('remittance.edi')
payment_data = extract_payments(parsed)

print(f"Total Payment: ${payment_data['payment_summary']['total_amount']:.2f}")
print(f"Payer: {payment_data['payer']['name']}")
print(f"Payee: {payment_data['payee']['name']}")

for claim in payment_data['claims']:
    print(f"\nClaim: {claim['claim_number']}")
    print(f"  Charged: ${claim['total_charged']:.2f}")
    print(f"  Paid: ${claim['total_paid']:.2f}")
    
    for service in claim['services']:
        print(f"  Service: {service['procedure_code']}")
        for adj in service['adjustments']:
            print(f"    Adjustment: {adj['group']} - ${adj['amount']:.2f}")
```

### 834 Enrollments

```python
from validedi import parse, extract_enrollments

parsed = parse('enrollment.edi')
enrollment_data = extract_enrollments(parsed)

print(f"Sponsor: {enrollment_data['sponsor']['name']}")
print(f"Insurer: {enrollment_data['insurer']['name']}")

for member in enrollment_data['members']:
    print(f"\nMember: {member['demographics']['first_name']} {member['demographics']['last_name']}")
    print(f"  Relationship: {member['relationship']}")
    print(f"  DOB: {member['demographics']['dob']}")
    print(f"  Coverage: {member['coverage']['benefit_begin']} to {member['coverage'].get('benefit_end', 'Ongoing')}")
```

---

## NEW: Export to JSON

```python
from validedi import parse, validate, export_json
import json

parsed = parse('claim.edi')
validated = validate(parsed)

# Export to JSON dict (returns dict, not string)
data = export_json(parsed, validated)

# Save to file
with open('output.json', 'w') as f:
    json.dump(data, f, indent=2, default=str)

print("✅ Exported to output.json")
```

**JSON Output Includes:**
- Transaction metadata (sender, receiver, dates)
- Validation results (errors, warnings)
- Extracted business data (claims, payments, enrollments)

---

## Complete Workflow

```python
from validedi import parse, validate, extract_claims, export_json
import json

# 1. Parse
parsed = parse('claim.edi')
print(f"✓ Parsed {parsed.envelope.transaction_type}")

# 2. Validate
validated = validate(parsed)
print(f"✓ Validation: {validated.is_valid}")

# 3. Extract
claims = extract_claims(parsed)
print(f"✓ Extracted {len(claims)} claims")

# 4. Export
data = export_json(parsed, validated)
with open('output.json', 'w') as f:
    json.dump(data, f, indent=2, default=str)
print("✓ Exported to JSON")
```

---

## What's Fixed in v0.3.0

### 1. 837I Detection
**Before**: 837I files identified as 837P ❌  
**After**: Correctly identified as 837I ✅

### 2. 834 Validation
**Before**: False errors on valid codes ❌  
**After**: Validates correctly ✅

### 3. ICD-9 Support
**Before**: Historical claims rejected ❌  
**After**: Auto-detects ICD-9 vs ICD-10 ✅

---

## Migration from v0.2.x

**No breaking changes!** All existing code works.

**New capabilities:**
```python
# Old way (still works)
parsed = parse('claim.edi')
validated = validate(parsed)

# New way (optional)
claims = extract_claims(parsed)
data = export_json(parsed, validated)
```

---

## Common Use Cases

### Database Insert
```python
claims = extract_claims(parse('claims.edi'))

for claim in claims:
    db.insert_claim(
        claim_id=claim['claim_id'],
        patient_name=f"{claim['patient']['first_name']} {claim['patient']['last_name']}",
        total_charge=claim['total_charge']
    )
```

### API Response
```python
from flask import jsonify

@app.route('/api/edi/parse', methods=['POST'])
def parse_edi():
    parsed = parse(request.data)
    validated = validate(parsed)
    return jsonify(export_json(parsed, validated))
```

### Payment Posting
```python
payment_data = extract_payments(parse('remittance.edi'))

for claim in payment_data['claims']:
    ar_system.post_payment(
        claim_number=claim['claim_number'],
        paid_amount=claim['total_paid']
    )
```

---

## Documentation

- **Full Docs**: `validedi/docs/`
- **Examples**: `validedi/examples/`
- **Release Notes**: `validedi/V0.3.0_RELEASE_NOTES.md`
- **Changelog**: `validedi/CHANGELOG.md`

---

## Support

- **Issues**: GitHub Issues
- **PyPI**: https://pypi.org/project/validedi/

---

**Happy parsing! 🎉**
