# ValidEDI Complete Guide for LLMs

**Version**: 0.3.2  
**Purpose**: Complete reference for LLMs to master ValidEDI usage  
**Audience**: AI assistants, LLMs, automated systems

---

## Table of Contents

1. [Package Overview](#package-overview)
2. [Installation](#installation)
3. [Core Concepts](#core-concepts)
4. [Basic Usage - Parsing](#basic-usage---parsing)
5. [Validation](#validation)
6. [Data Extraction](#data-extraction)
7. [Export Formats](#export-formats)
8. [LLM Integration - Explanations](#llm-integration---explanations)
9. [LLM Integration - Custom Rules](#llm-integration---custom-rules)
10. [Complete Workflow Examples](#complete-workflow-examples)
11. [Error Handling](#error-handling)
12. [Best Practices](#best-practices)

---

## Package Overview

ValidEDI is a Python package for parsing, validating, and explaining healthcare EDI (Electronic Data Interchange) files in X12 format.

### Supported Transaction Types
- **837P**: Professional Claims
- **837I**: Institutional Claims  
- **835**: Payment/Remittance Advice
- **834**: Benefit Enrollment and Maintenance

### Key Features
- ✅ Parse EDI files (`.edi`, `.txt`, `.x12`, `.dat`)
- ✅ Validate against HIPAA 5010 rules
- ✅ Extract structured business data
- ✅ Export to JSON/CSV
- ✅ LLM-powered plain-English explanations
- ✅ LLM-powered custom rule generation

---

## Installation

```bash
pip install validedi
```

### Optional Dependencies

```bash
# For LLM features
pip install groq  # or openai, anthropic, etc.
```

---

## Core Concepts

### 1. EDI Structure

```
ISA (Interchange)
  └─ GS (Functional Group)
      └─ ST (Transaction Set)
          └─ Segments (Data)
          └─ Loops (Hierarchical structures)
      └─ SE (Transaction End)
  └─ GE (Group End)
└─ IEA (Interchange End)
```

### 2. Segments

Segments are lines of data separated by `*`:
```
NM1*IL*1*DOE*JOHN****MI*123456789~
│   │  │ │   │        │  └─ Element 9
│   │  │ │   └──────────── Element 4
│   │  │ └──────────────── Element 3
│   │  └─────────────────── Element 2
│   └────────────────────── Element 1
└────────────────────────── Segment ID
```

### 3. Loops

Loops are hierarchical groupings of segments:
- `2000A`: Billing Provider
- `2010AA`: Billing Provider Name
- `2300`: Claim Information
- `2400`: Service Line

---

## Basic Usage - Parsing

### Parse an EDI File

```python
from validedi import parse

# Parse from file path
result = parse("claim.edi")

# Parse from string
edi_content = "ISA*00*..."
result = parse(edi_content)

# Access parsed data
print(result.envelope.transaction_type)  # '837p'
print(result.envelope.sender_id)         # 'SENDER123'
print(result.envelope.receiver_id)       # 'RECEIVER456'

# Access segments
for segment in result.segments:
    print(f"{segment.segment_id}: {segment.elements}")

# Access loops
for loop in result.loops:
    print(f"Loop {loop.loop_id}: {len(loop.segments)} segments")
```

### Parse Result Structure

```python
ParsedEDI:
  ├─ envelope: Envelope information (ISA/GS/ST)
  ├─ segments: List of all segments
  ├─ loops: Hierarchical loop structure
  └─ raw_content: Original EDI content
```

---

## Validation

### Basic Validation

```python
from validedi import parse, validate

# Parse and validate
parsed = parse("claim.edi")
result = validate(parsed)

# Check results
print(f"Valid: {result.is_valid}")
print(f"Errors: {result.error_count}")
print(f"Warnings: {result.warning_count}")

# Iterate through issues
for error in result.errors:
    print(f"[{error.severity}] {error.code}")
    print(f"  Segment: {error.segment}")
    print(f"  Message: {error.message}")
    if hasattr(error, 'suggestion'):
        print(f"  Fix: {error.suggestion}")
```

### Validation Rules

ValidEDI validates:
- ✅ Required segments (ISA, GS, ST, SE, GE, IEA)
- ✅ Control number matching
- ✅ Segment counts
- ✅ Element counts
- ✅ Format validation (dates, NPIs, amounts)
- ✅ Code set validation
- ✅ NPI Luhn check
- ✅ Custom rules (via LLM or manual YAML)

---

## Data Extraction

### Extract Structured Business Data

```python
from validedi import parse
from validedi.extractors import extract_claims, extract_payments, extract_enrollments

# Parse file
parsed = parse("claim_837p.edi")

# Extract claims (837P/837I)
claims = extract_claims(parsed)
for claim in claims:
    print(f"Claim ID: {claim['claim_id']}")
    print(f"Patient: {claim['patient']['name']}")
    print(f"Total Charge: {claim['total_charge']}")
    print(f"Diagnosis Codes: {claim['diagnosis_codes']}")
    
    for service in claim['service_lines']:
        print(f"  Service: {service['procedure_code']}")
        print(f"  Charge: {service['charge_amount']}")

# Extract payments (835)
parsed_835 = parse("payment_835.edi")
payments = extract_payments(parsed_835)
for payment in payments:
    print(f"Check Number: {payment['check_number']}")
    print(f"Total Payment: {payment['total_payment']}")
    
    for claim in payment['claims']:
        print(f"  Claim: {claim['claim_id']}")
        print(f"  Paid: {claim['paid_amount']}")

# Extract enrollments (834)
parsed_834 = parse("enrollment_834.edi")
enrollments = extract_enrollments(parsed_834)
for member in enrollments:
    print(f"Member: {member['name']}")
    print(f"Coverage: {member['coverage_level']}")
```

---

## Export Formats

### Export to JSON

```python
from validedi import parse
from validedi.exporters import export_to_json

parsed = parse("claim.edi")

# Export to JSON string
json_str = export_to_json(parsed)

# Export to file
export_to_json(parsed, output_file="claim.json")

# Pretty print
export_to_json(parsed, output_file="claim.json", indent=2)
```

### Export to CSV

```python
from validedi.exporters import export_to_csv

# Export segments to CSV
export_to_csv(parsed, output_file="segments.csv")
```

---

## LLM Integration - Explanations

### Setup LLM

ValidEDI works with ANY LLM provider. You just need a callable that takes a prompt and returns a response.

#### Groq (Fast & Free)

```python
from groq import Groq

client = Groq(api_key="your-api-key")

def llm(prompt: str) -> str:
    response = client.chat.completions.create(
        model="llama-3.3-70b-versatile",
        messages=[{"role": "user", "content": prompt}],
        temperature=0.1
    )
    return response.choices[0].message.content
```

#### OpenAI

```python
from openai import OpenAI

client = OpenAI(api_key="your-api-key")

def llm(prompt: str) -> str:
    response = client.chat.completions.create(
        model="gpt-4",
        messages=[{"role": "user", "content": prompt}],
        temperature=0.1
    )
    return response.choices[0].message.content
```

#### Anthropic (Claude)

```python
from anthropic import Anthropic

client = Anthropic(api_key="your-api-key")

def llm(prompt: str) -> str:
    response = client.messages.create(
        model="claude-3-opus-20240229",
        max_tokens=2000,
        messages=[{"role": "user", "content": prompt}]
    )
    return response.content[0].text
```

### Generate Plain-English Explanations

```python
from validedi import parse, validate
from validedi.llm import explain

# Parse and validate
parsed = parse("claim.edi")
validated = validate(parsed)

# Get LLM explanation
result = explain(parsed, validated, llm=llm)

# Print the report
print(result.report)
```

### Explanation Output

The LLM generates a structured report with:
1. **OVERVIEW**: What the file is and its purpose
2. **KEY PARTIES**: Sender, receiver, billing provider, payer
3. **FINANCIAL SUMMARY**: Amounts, dates, claim counts
4. **VALIDATION STATUS**: Plain-language explanation of errors/warnings
5. **ACTION ITEMS**: What to do next

### Interactive Q&A

```python
from validedi.llm import ask_followup

# Ask follow-up questions
answer = ask_followup(
    "What is the total billed amount?",
    parsed,
    validated,
    llm=llm
)
print(answer)

# Ask about specific issues
answer = ask_followup(
    "How do I fix the NPI validation error?",
    parsed,
    validated,
    llm=llm
)
print(answer)
```

### Without LLM (Rule-Based Fallback)

```python
# Works without LLM - uses template-based reports
result = explain(parsed, validated)  # No llm parameter
print(result.report)
```

---

## LLM Integration - Custom Rules

### Add Custom Validation Rules

Use natural language to add custom validation rules to the system.

```python
from validedi.llm import add_custom_config

# Add a custom rule
result = add_custom_config(
    context="""
    Add a validation rule for provider taxonomy codes in PRV03.
    
    Requirements:
    - Rule ID: ORG-TAXONOMY-001
    - Type: regex
    - Target: PRV03
    - Pattern: Must be exactly 10 characters
    - Severity: error
    - Message: "Provider taxonomy code {value} is invalid - must be 10 characters"
    - Suggestion: "Verify the taxonomy code follows NUCC format"
    """,
    llm=llm,
    config_type="rule"
)

if result.success:
    print(f"✅ Rule added to {result.target_file}")
    print(result.generated_yaml)
else:
    print(f"❌ Errors: {result.validation_errors}")
```

### Add Custom Code Sets

```python
result = add_custom_config(
    context="""
    Create a code set for internal provider types:
    - HOSP: Hospital
    - CLINIC: Outpatient Clinic
    - ER: Emergency Room
    - URGENT: Urgent Care
    
    Code set ID: internal_provider_types
    """,
    llm=llm,
    config_type="code_set"
)
```

### Preview Before Adding

```python
from validedi.llm import LLMConfigUpdater

updater = LLMConfigUpdater(llm=llm)

# Preview what will be generated
preview = updater.preview_config(
    context="Add a rule to validate claim amounts don't exceed $50,000",
    config_type="rule"
)
print(preview)

# Apply if satisfied
result = updater.add_custom_config(
    context="Add a rule to validate claim amounts don't exceed $50,000",
    config_type="rule"
)
```

### Auto-Detection

```python
# Let LLM determine config type automatically
result = add_custom_config(
    context="Make sure all NPI numbers are exactly 10 digits",
    llm=llm,
    config_type="auto"  # LLM will detect this is a "rule"
)
```

### Safety Features

- ✅ **Dry Run Mode**: Test without modifying files
- ✅ **Automatic Backups**: Created before modifications
- ✅ **Multi-Layer Validation**: YAML syntax, schema, ID conflicts
- ✅ **Config Cache Invalidation**: Automatic

```python
# Dry run (no files modified)
updater = LLMConfigUpdater(llm=llm, dry_run=True)
result = updater.add_custom_config(context, config_type="rule")

# With backups (default)
updater = LLMConfigUpdater(llm=llm, create_backups=True)
```

---

## Complete Workflow Examples

### Example 1: Parse, Validate, Explain

```python
from validedi import parse, validate
from validedi.llm import explain
from groq import Groq

# Setup LLM
client = Groq(api_key="your-api-key")
llm = lambda p: client.chat.completions.create(
    model="llama-3.3-70b-versatile",
    messages=[{"role": "user", "content": p}]
).choices[0].message.content

# Parse EDI file
parsed = parse("claim_837p.edi")
print(f"Transaction: {parsed.envelope.transaction_type}")

# Validate
validated = validate(parsed)
print(f"Valid: {validated.is_valid}")
print(f"Errors: {validated.error_count}")

# Get LLM explanation
explanation = explain(parsed, validated, llm=llm)
print("\n" + "="*80)
print(explanation.report)
print("="*80)
```

### Example 2: Extract Data and Export

```python
from validedi import parse
from validedi.extractors import extract_claims
from validedi.exporters import export_to_json

# Parse and extract
parsed = parse("claim_837p.edi")
claims = extract_claims(parsed)

# Export to JSON
export_to_json(parsed, output_file="claim_data.json", indent=2)

# Process claims
for claim in claims:
    print(f"Claim {claim['claim_id']}: ${claim['total_charge']}")
```

### Example 3: Validation Error Workflow

```python
from validedi import parse, validate
from validedi.llm import explain, add_custom_config

# Parse and validate
parsed = parse("claim.edi")
validated = validate(parsed)

if not validated.is_valid:
    # Get LLM explanation of errors
    explanation = explain(parsed, validated, llm=llm)
    print(explanation.report)
    
    # If we need a new validation rule
    result = add_custom_config(
        context="""
        Add a rule to validate that claim amounts in CLM02 
        don't exceed $100,000 (our organization limit).
        Rule ID: ORG-CLAIM-LIMIT
        Severity: error
        """,
        llm=llm,
        config_type="rule"
    )
    
    if result.success:
        print("✅ New rule added!")
        
        # Re-validate with new rule
        from validedi.engine.config_loader import invalidate_cache
        invalidate_cache()
        
        validated_again = validate(parsed)
        print(f"Re-validation: {validated_again.is_valid}")
```

### Example 4: Batch Processing

```python
from pathlib import Path
from validedi import parse, validate
from validedi.llm import explain

# Process multiple files
edi_files = Path("edi_files").glob("*.edi")

for file_path in edi_files:
    print(f"\nProcessing: {file_path.name}")
    
    try:
        # Parse and validate
        parsed = parse(str(file_path))
        validated = validate(parsed)
        
        # Get explanation
        explanation = explain(parsed, validated, llm=llm)
        
        # Save report
        report_path = file_path.with_suffix('.txt')
        report_path.write_text(explanation.report)
        
        print(f"✅ Valid: {validated.is_valid}")
        print(f"📄 Report saved: {report_path}")
        
    except Exception as e:
        print(f"❌ Error: {e}")
```

---

## Error Handling

### Common Exceptions

```python
from validedi import parse, validate
from validedi.utils.exceptions import (
    ParseError,
    ValidationError,
    BadConfigError
)

try:
    parsed = parse("file.edi")
    validated = validate(parsed)
    
except ParseError as e:
    print(f"Parse error: {e}")
    # File format is invalid
    
except ValidationError as e:
    print(f"Validation error: {e}")
    # Validation rules failed
    
except BadConfigError as e:
    print(f"Config error: {e}")
    # Configuration file issue
    
except FileNotFoundError:
    print("File not found")
    
except Exception as e:
    print(f"Unexpected error: {e}")
```

### Graceful Degradation

```python
# LLM explanation with fallback
try:
    explanation = explain(parsed, validated, llm=llm)
except Exception as e:
    print(f"LLM failed: {e}")
    # Fall back to rule-based
    explanation = explain(parsed, validated)  # No LLM

print(explanation.report)
```

---

## Best Practices

### 1. Always Validate After Parsing

```python
# ✅ Good
parsed = parse("file.edi")
validated = validate(parsed)
if validated.is_valid:
    # Process data
    pass

# ❌ Bad
parsed = parse("file.edi")
# Skipping validation - might have errors!
```

### 2. Use LLM for User-Facing Explanations

```python
# ✅ Good - LLM for end users
explanation = explain(parsed, validated, llm=llm)
send_to_user(explanation.report)

# ✅ Good - Structured data for systems
for error in validated.errors:
    log_error(error.code, error.message)
```

### 3. Preview Custom Rules Before Adding

```python
# ✅ Good
updater = LLMConfigUpdater(llm=llm, dry_run=True)
result = updater.add_custom_config(context, config_type="rule")
print(result.generated_yaml)  # Review first

# Then apply
updater = LLMConfigUpdater(llm=llm, dry_run=False)
result = updater.add_custom_config(context, config_type="rule")

# ❌ Bad - No preview
result = add_custom_config(context, llm=llm)  # Applied immediately
```

### 4. Use Low Temperature for Config Generation

```python
# ✅ Good - Consistent config generation
def llm(prompt: str) -> str:
    return client.chat.completions.create(
        model="llama-3.3-70b-versatile",
        messages=[{"role": "user", "content": prompt}],
        temperature=0.1  # Low for consistency
    ).choices[0].message.content

# ❌ Bad - High temperature
temperature=0.9  # Too creative for config generation
```

### 5. Handle Element Numbering Correctly

```python
# ✅ Good - Correct element reference
"""
PRV*BI*PXC*207Q00000X~
     │   │   └─ PRV03 (taxonomy code)
     │   └───── PRV02 (qualifier)
     └───────── PRV01 (provider code)

Target PRV03 for taxonomy validation
"""

# ❌ Bad - Wrong element
"Target PRV02"  # This is the qualifier, not the code!
```

### 6. Specify Rule IDs with Organization Prefix

```python
# ✅ Good
context = """
Add a rule...
Rule ID: ORG-CUSTOM-001
"""

# ❌ Bad - Generic ID might conflict
context = """
Add a rule...
Rule ID: RULE-001
"""
```

### 7. Keep Backups Enabled

```python
# ✅ Good
updater = LLMConfigUpdater(llm=llm, create_backups=True)

# ❌ Bad - No backups in production
updater = LLMConfigUpdater(llm=llm, create_backups=False)
```

---

## Quick Reference

### Import Statements

```python
# Core functions
from validedi import parse, validate

# Extractors
from validedi.extractors import extract_claims, extract_payments, extract_enrollments

# Exporters
from validedi.exporters import export_to_json, export_to_csv

# LLM features
from validedi.llm import explain, ask_followup, add_custom_config, LLMConfigUpdater

# Exceptions
from validedi.utils.exceptions import ParseError, ValidationError, BadConfigError

# Config management
from validedi.engine.config_loader import invalidate_cache
```

### Common Patterns

```python
# Parse → Validate → Explain
parsed = parse("file.edi")
validated = validate(parsed)
explanation = explain(parsed, validated, llm=llm)

# Parse → Extract → Export
parsed = parse("file.edi")
claims = extract_claims(parsed)
export_to_json(parsed, "output.json")

# Validate → Add Rule → Re-validate
validated = validate(parsed)
add_custom_config(context, llm=llm, config_type="rule")
invalidate_cache()
validated_again = validate(parsed)
```

---

## Summary

ValidEDI provides a complete solution for EDI processing:

1. **Parse** EDI files into structured data
2. **Validate** against HIPAA 5010 rules
3. **Extract** business data (claims, payments, enrollments)
4. **Export** to JSON/CSV
5. **Explain** with LLM-powered plain-English reports
6. **Extend** with LLM-generated custom validation rules

All features work together seamlessly, with LLM integration being optional but powerful for user-facing applications.

---

**End of Guide**

