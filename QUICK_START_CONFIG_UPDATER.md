# Quick Start: LLM Config Updater

## 30-Second Setup

```python
from validedi.llm import add_custom_config

# Setup your LLM (example with Groq - fast and free)
from groq import Groq
client = Groq(api_key="your-api-key")

def llm(prompt: str) -> str:
    return client.chat.completions.create(
        model="llama-3.1-70b-versatile",
        messages=[{"role": "user", "content": prompt}],
        temperature=0.1
    ).choices[0].message.content

# Add a custom rule using natural language
result = add_custom_config(
    context="Add a rule to check that NPI numbers are exactly 10 digits",
    llm=llm,
    config_type="rule"
)

print(result)
```

## Common Use Cases

### 1. Add Validation Rule

```python
result = add_custom_config(
    context="""
    Add a validation rule that checks if claim amounts exceed $50,000.
    Rule ID: CLM-AMOUNT-HIGH
    Severity: warning
    Message: "High-value claim requires manual review"
    """,
    llm=llm,
    config_type="rule"
)
```

### 2. Add Code Set

```python
result = add_custom_config(
    context="""
    Create a code set for our internal provider types:
    - HOSP: Hospital
    - CLINIC: Clinic
    - ER: Emergency Room
    
    Code set ID: internal_provider_types
    """,
    llm=llm,
    config_type="code_set"
)
```

### 3. Preview Before Applying

```python
from validedi.llm import LLMConfigUpdater

updater = LLMConfigUpdater(llm=llm)

# Preview
preview = updater.preview_config(
    context="Add a rule to validate date format",
    config_type="rule"
)
print(preview)

# Apply if satisfied
result = updater.add_custom_config(
    context="Add a rule to validate date format",
    config_type="rule"
)
```

### 4. Safe Testing (Dry Run)

```python
updater = LLMConfigUpdater(llm=llm, dry_run=True)

result = updater.add_custom_config(
    context="Add a test rule",
    config_type="rule"
)

# No files modified, but full validation performed
print(f"Would add to: {result.target_file}")
print(f"Generated:\n{result.generated_yaml}")
```

## LLM Provider Setup

### Groq (Fast & Free)

```python
from groq import Groq

client = Groq(api_key="your-api-key")

def llm(prompt: str) -> str:
    return client.chat.completions.create(
        model="llama-3.1-70b-versatile",
        messages=[{"role": "user", "content": prompt}],
        temperature=0.1
    ).choices[0].message.content
```

### OpenAI

```python
from openai import OpenAI

client = OpenAI(api_key="your-api-key")

def llm(prompt: str) -> str:
    return client.chat.completions.create(
        model="gpt-4",
        messages=[{"role": "user", "content": prompt}],
        temperature=0.1
    ).choices[0].message.content
```

### Anthropic (Claude)

```python
from anthropic import Anthropic

client = Anthropic(api_key="your-api-key")

def llm(prompt: str) -> str:
    return client.messages.create(
        model="claude-3-opus-20240229",
        max_tokens=2000,
        messages=[{"role": "user", "content": prompt}]
    ).content[0].text
```

## Best Practices

### ✅ DO

```python
# Be specific
context = """
Add a rule to validate NPI format.
Rule ID: ORG-NPI-001
Severity: error
Message: "NPI must be exactly 10 digits"
"""

# Preview first
preview = updater.preview_config(context, "rule")
print(preview)

# Use dry run for testing
updater = LLMConfigUpdater(llm=llm, dry_run=True)
```

### ❌ DON'T

```python
# Too vague
context = "Add a rule for claims"

# No preview
result = updater.add_custom_config(context)  # Risky!

# Disable backups in production
updater = LLMConfigUpdater(llm=llm, create_backups=False)  # Bad!
```

## Error Handling

```python
result = add_custom_config(context, llm=llm)

if result.success:
    print(f"✅ Success! Added to {result.target_file}")
    print(f"\nGenerated YAML:\n{result.generated_yaml}")
else:
    print(f"❌ Failed!")
    for error in result.validation_errors:
        print(f"  - {error}")
```

## Configuration Types

- `"rule"` - Validation rules
- `"code_set"` - Code sets (lists of valid values)
- `"auto"` - Let LLM decide (default)

## Safety Features

- ✅ Dry run mode (test without modifying files)
- ✅ Automatic backups (created before modifications)
- ✅ Multi-layer validation (5 layers)
- ✅ Config cache invalidation (automatic)

## Quick Reference

```python
# Convenience function
from validedi.llm import add_custom_config

result = add_custom_config(
    context="Your natural language description",
    llm=your_llm_callable,
    config_type="auto",  # or "rule", "code_set"
    target_file=None,    # auto-detected if None
    dry_run=False        # True to test without writing
)

# Class interface
from validedi.llm import LLMConfigUpdater

updater = LLMConfigUpdater(
    llm=your_llm_callable,
    create_backups=True,  # Create backups before modifying
    dry_run=False         # True to test without writing
)

result = updater.add_custom_config(context, config_type="auto")
preview = updater.preview_config(context, config_type="auto")
```

## Examples

See `validedi/examples/llm_config_update.py` for 6 comprehensive examples.

## Documentation

- Full Guide: `validedi/docs/LLM_CONFIG_UPDATER.md`
- LLM Guide: `validedi/docs/LLM_GUIDE.md`
- Implementation: `validedi/V0.3.2_LLM_CONFIG_UPDATER_IMPLEMENTATION.md`

## Support

- GitHub: [validedi/issues](https://github.com/yourusername/validedi/issues)
- Docs: [validedi.readthedocs.io](https://validedi.readthedocs.io)

---

**That's it!** You're ready to add custom configurations using natural language.
