# Quick Start: CRUD Operations

Fast reference for ValidEDI custom rule CRUD operations.

## Setup

```python
from validedi.llm import (
    add_custom_config,      # Create
    get_custom_config,      # Read
    update_custom_config,   # Update
    delete_custom_config,   # Delete
    list_rule_ids           # List
)

# Your LLM function
def my_llm(prompt: str) -> str:
    # OpenAI, Anthropic, or any LLM
    return response
```

## Create

```python
result = add_custom_config(
    context="Add a rule to validate NPI numbers are 10 digits",
    llm=my_llm,
    config_type="rule"
)

if result.success:
    print(f"✅ Added to {result.target_file}")
else:
    print(f"❌ {result.validation_errors}")
```

## Read

```python
# Get specific rule
rule = get_custom_config(rule_id="CLM-001")[0]
print(f"Rule: {rule.parsed_dict}")

# Get all rules
all_rules = get_custom_config()

# Get with filters
errors = get_custom_config(filters={"severity": "error"})

# List IDs
ids = list_rule_ids()
for rule_id, file in ids:
    print(f"{rule_id} in {file}")
```

## Update

```python
result = update_custom_config(
    rule_id="CLM-001",
    context="Change severity to warning",
    llm=my_llm
)

if result.success:
    print(f"✅ Updated")
    print(f"Old: {result.old_yaml}")
    print(f"New: {result.new_yaml}")
```

## Delete

```python
result = delete_custom_config(rule_id="CLM-001")

if result.success:
    print(f"✅ Deleted from {result.source_file}")
```

## Class-Based Interface

```python
from validedi.llm import LLMConfigUpdater

updater = LLMConfigUpdater(llm=my_llm)

# Create
updater.add_custom_config(context="...")

# Read
updater.get(rule_id="CLM-001")
updater.list()

# Update
updater.update(rule_id="CLM-001", context="...")

# Delete
updater.delete(rule_id="CLM-001")
```

## Dry Run (Test First)

```python
# Test without modifying files
result = update_custom_config(
    rule_id="CLM-001",
    context="...",
    llm=my_llm,
    dry_run=True  # No files modified
)

print(f"Would update to:\n{result.new_yaml}")
```

## Error Handling

```python
from validedi.llm import RuleNotFoundError

try:
    result = update_custom_config(
        rule_id="NONEXISTENT",
        context="...",
        llm=my_llm
    )
except RuleNotFoundError as e:
    print(f"Rule not found: {e.rule_id}")
```

## Common Patterns

### Update Multiple Rules

```python
# Get all error rules
errors = get_custom_config(filters={"severity": "error"})

# Update each to warning
for rule in errors:
    update_custom_config(
        rule_id=rule.rule_id,
        context="Change to warning",
        llm=my_llm
    )
```

### Safe Delete

```python
# Check what you're deleting
rule = get_custom_config(rule_id="CLM-001")[0]
print(f"About to delete: {rule.parsed_dict}")

# Delete with backup
result = delete_custom_config(
    rule_id="CLM-001",
    create_backups=True
)
print(f"Backup: {result.backup_path}")
```

### Preview Changes

```python
# See what would be generated
updater = LLMConfigUpdater(llm=my_llm, dry_run=True)

result = updater.update(
    rule_id="CLM-001",
    context="Make message more friendly"
)

print(f"Current:\n{result.old_yaml}")
print(f"\nWould become:\n{result.new_yaml}")

# If looks good, do it for real
updater.dry_run = False
result = updater.update(rule_id="CLM-001", context="...")
```

## Tips

1. **Always use dry_run first** to preview changes
2. **Keep backups enabled** (default: True)
3. **Check result.success** before assuming operation worked
4. **Use filters** to work with subsets of rules
5. **List before delete** to verify what you're removing

## Full Example

```python
from validedi.llm import LLMConfigUpdater

updater = LLMConfigUpdater(llm=my_llm, create_backups=True)

# Create
result = updater.add_custom_config(
    context="Add NPI validation rule"
)
rule_id = "NPI-001"  # Extract from result

# Read
rule = updater.get(rule_id=rule_id)[0]
print(f"Created: {rule.parsed_dict}")

# Update
result = updater.update(
    rule_id=rule_id,
    context="Change to warning"
)
print(f"Updated, backup: {result.backup_path}")

# Delete
result = updater.delete(rule_id=rule_id)
print(f"Deleted, backup: {result.backup_path}")
```

## See Also

- Full documentation: `validedi/docs/CRUD_OPERATIONS.md`
- Complete examples: `validedi/examples/crud_example.py`
- Tests: `validedi/tests/test_crud_operations.py`
