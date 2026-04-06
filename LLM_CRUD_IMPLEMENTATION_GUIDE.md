# ValidEDI CRUD Operations - LLM Implementation Guide

**Version**: 0.3.3  
**Target Audience**: Large Language Models implementing CRUD operations  
**Purpose**: Complete, unambiguous guide for implementing CRUD operations on YAML configuration files

---

## Table of Contents

1. [System Overview](#system-overview)
2. [Architecture](#architecture)
3. [Data Structures](#data-structures)
4. [Implementation Patterns](#implementation-patterns)
5. [CREATE Operation](#create-operation)
6. [READ Operation](#read-operation)
7. [UPDATE Operation](#update-operation)
8. [DELETE Operation](#delete-operation)
9. [Validation Rules](#validation-rules)
10. [Error Handling](#error-handling)
11. [Testing Patterns](#testing-patterns)
12. [Common Pitfalls](#common-pitfalls)

---

## System Overview

### What This System Does

ValidEDI stores validation rules in YAML files. This CRUD system allows:
- **CREATE**: Add new rules using natural language (LLM-powered)
- **READ**: Retrieve rules by ID or filters (no LLM)
- **UPDATE**: Modify existing rules using natural language (LLM-powered)
- **DELETE**: Remove rules (no LLM)

### Critical Constraints

1. **Rule IDs MUST be globally unique** across ALL YAML files
2. **Backups MUST be created** before any write operation
3. **Cache MUST be invalidated** after any write operation
4. **YAML structure MUST be preserved** exactly
5. **Rule IDs MUST NOT change** during updates

---

## Architecture

### File Structure

```
validedi/src/validedi/
├── llm/
│   ├── __init__.py              # Exports all CRUD functions
│   ├── _validation.py           # Global ID uniqueness checks
│   ├── _exceptions.py           # RuleNotFoundError, RuleConflictError
│   ├── read.py                  # READ operations (no LLM)
│   ├── update.py                # UPDATE operations (LLM-powered)
│   ├── delete.py                # DELETE operations (no LLM)
│   └── config_updater.py        # CREATE + class interface
│
├── config/
│   └── rules/
│       ├── rules_core.yaml      # Core validation rules
│       ├── rules_834.yaml       # 834-specific rules
│       ├── rules_835.yaml       # 835-specific rules
│       └── rules_837.yaml       # 837-specific rules
```

### YAML File Structure

**CRITICAL**: All rule files follow this EXACT structure:

```yaml
rules:
  - id: 'RULE-001'
    type: 'regex'
    target: 'CLM02'
    pattern: '^[0-9]+\.[0-9]{2}$'
    severity: 'error'
    message: 'CLM02 must be in format XXXXX.XX'
    suggestion: 'Use proper monetary format'
  
  - id: 'RULE-002'
    type: 'required_segment'
    target: 'ISA'
    severity: 'error'
    message: 'ISA segment is required'
```

**Key Points**:
- Top-level key is ALWAYS `rules:`
- Value is ALWAYS a list (starts with `-`)
- Each rule is a dictionary
- Indentation is 2 spaces
- List items start at column 3 (after `rules:`)

---

## Data Structures

### ReadResult

```python
@dataclass
class ReadResult:
    rule_id: str              # The rule ID (e.g., "CLM-001")
    source_file: str          # Full path to YAML file
    raw_yaml: str             # Raw YAML text for this rule
    parsed_dict: dict         # Parsed rule as dictionary
    config_type: str          # "rule" or "code_set"
```

### UpdateResult

```python
@dataclass
class UpdateResult:
    success: bool             # True if operation succeeded
    rule_id: str              # The rule ID that was updated
    old_yaml: str             # Original YAML before update
    new_yaml: str             # New YAML after update
    source_file: str          # Path to file that was updated
    validation_errors: list[str]  # Errors if validation failed
    backup_path: Optional[str]    # Path to backup file
```

### DeleteResult

```python
@dataclass
class DeleteResult:
    success: bool             # True if operation succeeded
    rule_id: str              # The rule ID that was deleted
    deleted_yaml: str         # YAML that was deleted
    source_file: str          # Path to file that was modified
    validation_errors: list[str]  # Errors if any
    backup_path: Optional[str]    # Path to backup file
```

---

## Implementation Patterns

### Pattern 1: Global ID Scanning

**CRITICAL**: Always scan ALL YAML files for ID conflicts.

```python
def get_all_rule_ids(rules_dir: Path) -> dict[str, str]:
    """
    Scan ALL YAML files and collect ALL rule IDs.
    
    Returns: Dict mapping rule_id -> source_filename
    """
    all_ids = {}
    
    for rule_file in rules_dir.glob('*.yaml'):
        try:
            with open(rule_file, 'r', encoding='utf-8') as f:
                data = yaml.safe_load(f)
            
            for rule in data.get('rules', []):
                if 'id' in rule:
                    all_ids[rule['id']] = rule_file.name
        except Exception:
            continue  # Skip unparseable files
    
    return all_ids
```

**Usage**:
```python
# Before CREATE or UPDATE
all_ids = get_all_rule_ids(rules_dir)
if new_rule_id in all_ids:
    raise RuleConflictError(new_rule_id, all_ids[new_rule_id])
```

### Pattern 2: Backup Creation

**CRITICAL**: Always create timestamped backups before writes.

```python
def _create_backup(target_path: Path) -> str:
    """Create timestamped backup of file."""
    timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    backup_path = target_path.parent / f"{target_path.stem}_backup_{timestamp}{target_path.suffix}"
    shutil.copy2(target_path, backup_path)
    return str(backup_path)
```

**When to use**:
- Before UPDATE operation
- Before DELETE operation
- Before CREATE (if appending to existing file)

### Pattern 3: Cache Invalidation

**CRITICAL**: Always invalidate cache after writes.

```python
def invalidate_cache_after_write():
    """Invalidate config cache after any write operation."""
    try:
        from validedi.engine.config_loader import invalidate_cache
        invalidate_cache()
    except Exception:
        pass  # Cache invalidation is optional but recommended
```

### Pattern 4: YAML Parsing and Writing

**CRITICAL**: Use yaml.safe_load and yaml.dump correctly.

```python
# Reading
with open(file_path, 'r', encoding='utf-8') as f:
    data = yaml.safe_load(f)

# Writing (preserves structure)
with open(file_path, 'w', encoding='utf-8') as f:
    yaml.dump(data, f, default_flow_style=False, sort_keys=False, allow_unicode=True)
```

**Parameters explained**:
- `default_flow_style=False`: Use block style (not inline)
- `sort_keys=False`: Preserve key order
- `allow_unicode=True`: Support unicode characters

---

## CREATE Operation

### Implementation Location
`validedi/src/validedi/llm/config_updater.py` - `add_custom_config()` function

### Algorithm

```
1. Validate config_type ("rule" or "code_set")
2. Detect target file (if not specified)
3. Load existing file content
4. Extract existing IDs from target file
5. Check for global ID conflicts across ALL files
6. Generate YAML using LLM
7. Validate generated YAML:
   a. Parse YAML syntax
   b. Validate structure (required fields)
   c. Check ID uniqueness globally
8. If dry_run: return without writing
9. Create backup (if file exists)
10. Append to file using proper YAML structure
11. Invalidate cache
12. Return ConfigUpdateResult
```

### Critical Implementation Details

#### Appending to YAML File

**WRONG WAY** (causes indentation errors):
```python
# DON'T DO THIS - adds wrong indentation
with open(file, 'a') as f:
    f.write('\n  ' + generated_yaml)  # WRONG!
```

**RIGHT WAY**:
```python
# Parse and append to data structure
with open(file, 'r') as f:
    data = yaml.safe_load(f)

# Parse new rule
new_rule = yaml.safe_load(generated_yaml)
if isinstance(new_rule, list):
    data['rules'].extend(new_rule)
elif isinstance(new_rule, dict):
    data['rules'].append(new_rule)

# Write entire file
with open(file, 'w') as f:
    yaml.dump(data, f, default_flow_style=False, sort_keys=False, allow_unicode=True)
```

#### LLM Prompt for CREATE

```python
prompt = f"""You are a YAML configuration expert for ValidEDI.

Generate a validation rule based on this request:
{user_context}

REQUIREMENTS:
1. Output ONLY valid YAML
2. Use this structure:
   - id: 'UNIQUE-ID'
     type: 'regex'  # or other valid type
     target: 'ELEMENT'
     severity: 'error'  # or 'warning', 'info'
     message: 'Clear error message'
3. ID must be unique and descriptive
4. Use 2-space indentation
5. Start with "- id:" (list item)

Generate the YAML now:"""
```

---

## READ Operation

### Implementation Location
`validedi/src/validedi/llm/read.py` - `get_custom_config()` function

### Algorithm

```
1. Determine target directory (rules/ or code_sets/)
2. Scan all YAML files in directory
3. For each file:
   a. Parse YAML
   b. Extract rules from 'rules:' list
   c. Apply filters (if specified)
   d. Match rule_id (if specified)
4. Build ReadResult objects
5. Return list of results
```

### Critical Implementation Details

#### Extracting Rule YAML

**Challenge**: Extract the raw YAML text for a specific rule from file.

**Solution**:
```python
def _extract_rule_yaml(content: str, rule_id: str) -> str:
    """Extract YAML text for specific rule."""
    lines = content.split('\n')
    rule_lines = []
    in_rule = False
    indent_level = None
    
    for i, line in enumerate(lines):
        # Find the rule ID line
        if f"id: '{rule_id}'" in line or f'id: "{rule_id}"' in line:
            # Find start of rule (the "- id:" line)
            start_idx = i
            for j in range(i, max(0, i - 5), -1):
                if lines[j].strip().startswith('- id:'):
                    start_idx = j
                    break
            
            # Determine indent level
            indent_level = len(lines[start_idx]) - len(lines[start_idx].lstrip())
            in_rule = True
            
            # Add lines from start
            for j in range(start_idx, i + 1):
                rule_lines.append(lines[j])
            continue
        
        if in_rule:
            # Check if we've reached next rule
            stripped = line.strip()
            if not stripped:
                rule_lines.append(line)
                continue
            
            current_indent = len(line) - len(line.lstrip())
            
            # Next list item at same level = end of rule
            if stripped.startswith('- ') and current_indent == indent_level:
                break
            
            # Less indent = end of rule
            if current_indent <= indent_level and stripped:
                break
            
            rule_lines.append(line)
    
    return '\n'.join(rule_lines).strip()
```

#### Filtering Rules

```python
def _matches_filters(config: dict, filters: dict) -> bool:
    """Check if config matches all filters."""
    for key, value in filters.items():
        if key not in config:
            return False
        if config[key] != value:
            return False
    return True

# Usage
filtered_rules = [
    rule for rule in all_rules 
    if _matches_filters(rule.parsed_dict, {"severity": "error"})
]
```

---

## UPDATE Operation

### Implementation Location
`validedi/src/validedi/llm/update.py` - `update_custom_config()` function

### Algorithm

```
1. Locate existing rule by ID (scan all files)
2. If not found: raise RuleNotFoundError
3. Extract current rule YAML
4. Generate updated YAML using LLM:
   a. Pass existing YAML to LLM
   b. Pass user's change description
   c. Instruct LLM to preserve ID
5. Validate updated YAML:
   a. Parse YAML syntax
   b. Verify ID hasn't changed
   c. Validate structure
6. If dry_run: return without writing
7. Create backup
8. Replace rule in-place in file
9. Invalidate cache
10. Return UpdateResult
```

### Critical Implementation Details

#### LLM Prompt for UPDATE

```python
prompt = f"""You are updating a YAML configuration for ValidEDI.

EXISTING CONFIGURATION:
```yaml
{existing_yaml}
```

REQUESTED CHANGES:
{user_context}

CRITICAL REQUIREMENTS:
1. Preserve the same ID - DO NOT change it
2. Apply only the requested changes
3. Maintain the same structure
4. Output ONLY the updated YAML
5. Start with "- id:" (list item format)
6. Use 2-space indentation

Generate the updated YAML now:"""
```

#### In-Place Replacement

**CRITICAL**: Replace the rule in the data structure, not in text.

```python
def _replace_rule_in_file(source_file: Path, rule_id: str, new_yaml: str):
    """Replace rule in-place."""
    # Load file
    with open(source_file, 'r') as f:
        data = yaml.safe_load(f)
    
    # Parse new rule
    new_rule = yaml.safe_load(new_yaml)
    if isinstance(new_rule, list):
        new_rule = new_rule[0]
    
    # Find and replace in list
    rules = data.get('rules', [])
    for i, rule in enumerate(rules):
        if rule.get('id') == rule_id:
            rules[i] = new_rule
            break
    
    data['rules'] = rules
    
    # Write back
    with open(source_file, 'w') as f:
        yaml.dump(data, f, default_flow_style=False, sort_keys=False, allow_unicode=True)
```

#### Validation: ID Must Not Change

```python
def _validate_id_preserved(old_id: str, new_yaml: str) -> list[str]:
    """Ensure ID hasn't changed."""
    errors = []
    
    parsed = yaml.safe_load(new_yaml)
    if isinstance(parsed, list):
        new_id = parsed[0].get('id')
    else:
        new_id = parsed.get('id')
    
    if new_id != old_id:
        errors.append(f"ID changed from '{old_id}' to '{new_id}' - ID must remain the same")
    
    return errors
```

---

## DELETE Operation

### Implementation Location
`validedi/src/validedi/llm/delete.py` - `delete_custom_config()` function

### Algorithm

```
1. Locate rule by ID (scan all files)
2. If not found: raise RuleNotFoundError
3. Extract rule YAML (for backup/logging)
4. If dry_run: return without writing
5. Create backup
6. Remove rule from file:
   a. Load YAML
   b. Filter out rule with matching ID
   c. Write back
7. Invalidate cache
8. Return DeleteResult
```

### Critical Implementation Details

#### Removing from List

```python
def _remove_rule_from_file(source_file: Path, rule_id: str):
    """Remove rule from file."""
    # Load file
    with open(source_file, 'r') as f:
        data = yaml.safe_load(f)
    
    # Filter out the rule
    data['rules'] = [
        rule for rule in data.get('rules', [])
        if rule.get('id') != rule_id
    ]
    
    # Write back
    with open(source_file, 'w') as f:
        yaml.dump(data, f, default_flow_style=False, sort_keys=False, allow_unicode=True)
```

---

## Validation Rules

### Rule Structure Validation

**Required fields for ALL rules**:
```python
REQUIRED_FIELDS = ['id', 'type', 'severity', 'message']

def validate_rule_structure(rule: dict) -> list[str]:
    """Validate rule has required fields."""
    errors = []
    
    for field in REQUIRED_FIELDS:
        if field not in rule:
            errors.append(f"Rule missing required field: '{field}'")
    
    # Validate severity
    if rule.get('severity') not in ('error', 'warning', 'info'):
        errors.append(f"Invalid severity: '{rule.get('severity')}'")
    
    # Validate type
    VALID_TYPES = [
        'required_segment', 'element_count', 'code_set', 'regex',
        'control_number_match', 'segment_count', 'paired_segments',
        'builtin', 'numeric_validation', 'expression', 'composite_code_set'
    ]
    if rule.get('type') not in VALID_TYPES:
        errors.append(f"Invalid rule type: '{rule.get('type')}'")
    
    return errors
```

### Type-Specific Validation

```python
def validate_type_specific_fields(rule: dict) -> list[str]:
    """Validate type-specific required fields."""
    errors = []
    rule_type = rule.get('type')
    
    if rule_type == 'regex':
        if 'pattern' not in rule:
            errors.append("Regex rule missing 'pattern' field")
    
    elif rule_type == 'code_set':
        if 'allowed_values' not in rule and 'code_set_id' not in rule:
            errors.append("Code set rule missing 'allowed_values' or 'code_set_id'")
    
    elif rule_type == 'builtin':
        if 'handler' not in rule:
            errors.append("Builtin rule missing 'handler' field")
    
    return errors
```

---

## Error Handling

### Custom Exceptions

```python
class RuleNotFoundError(Exception):
    """Raised when rule ID not found."""
    def __init__(self, rule_id: str, config_type: str = "rule"):
        self.rule_id = rule_id
        self.config_type = config_type
        super().__init__(
            f"{config_type.capitalize()} with ID '{rule_id}' not found"
        )

class RuleConflictError(Exception):
    """Raised when rule ID already exists."""
    def __init__(self, rule_id: str, source_file: str):
        self.rule_id = rule_id
        self.source_file = source_file
        super().__init__(
            f"Rule ID '{rule_id}' already exists in {source_file}"
        )
```

### Error Handling Pattern

```python
def safe_operation(func):
    """Decorator for safe CRUD operations."""
    def wrapper(*args, **kwargs):
        try:
            return func(*args, **kwargs)
        except RuleNotFoundError:
            raise  # Re-raise expected errors
        except RuleConflictError:
            raise  # Re-raise expected errors
        except yaml.YAMLError as e:
            return ErrorResult(
                success=False,
                validation_errors=[f"YAML parsing error: {str(e)}"]
            )
        except Exception as e:
            return ErrorResult(
                success=False,
                validation_errors=[f"Unexpected error: {str(e)}"]
            )
    return wrapper
```

---

## Testing Patterns

### Unit Test Structure

```python
def test_create_rule():
    """Test creating a new rule."""
    # Setup
    temp_dir = create_temp_config_dir()
    
    # Execute
    result = add_custom_config(
        context="Add rule to validate NPI",
        llm=mock_llm,
        config_dir=temp_dir
    )
    
    # Assert
    assert result.success
    assert "NPI" in result.generated_yaml
    assert result.backup_path is not None
    
    # Verify file
    rules = get_custom_config(config_dir=temp_dir)
    assert any(r.rule_id == "NPI-001" for r in rules)
    
    # Cleanup
    cleanup_temp_dir(temp_dir)
```

### Integration Test Pattern

```python
def test_full_crud_cycle():
    """Test complete CRUD cycle."""
    # CREATE
    create_result = add_custom_config(...)
    assert create_result.success
    rule_id = extract_id_from_yaml(create_result.generated_yaml)
    
    # READ
    read_result = get_custom_config(rule_id=rule_id)
    assert len(read_result) == 1
    
    # UPDATE
    update_result = update_custom_config(rule_id=rule_id, ...)
    assert update_result.success
    
    # DELETE
    delete_result = delete_custom_config(rule_id=rule_id)
    assert delete_result.success
    
    # Verify deletion
    with pytest.raises(RuleNotFoundError):
        get_custom_config(rule_id=rule_id)
```

---

## Common Pitfalls

### Pitfall 1: Incorrect YAML Indentation

**WRONG**:
```python
# Appending with wrong indentation
with open(file, 'a') as f:
    f.write('\n  - id: TEST\n    type: regex')  # WRONG!
```

**RIGHT**:
```python
# Parse, modify, write
data = yaml.safe_load(file_content)
data['rules'].append(new_rule)
yaml.dump(data, file, ...)
```

### Pitfall 2: Not Checking Global ID Uniqueness

**WRONG**:
```python
# Only checking target file
if rule_id in existing_ids_from_this_file:
    raise error
```

**RIGHT**:
```python
# Check ALL files
all_ids = get_all_rule_ids(rules_dir)
if rule_id in all_ids:
    raise RuleConflictError(rule_id, all_ids[rule_id])
```

### Pitfall 3: Changing ID During Update

**WRONG**:
```python
# LLM generates new ID
new_rule = {
    'id': 'NEW-ID',  # WRONG! ID changed
    ...
}
```

**RIGHT**:
```python
# Validate ID preservation
if new_rule['id'] != old_rule['id']:
    raise ValueError("ID must not change during update")
```

### Pitfall 4: Not Creating Backups

**WRONG**:
```python
# Direct write without backup
with open(file, 'w') as f:
    yaml.dump(data, f)
```

**RIGHT**:
```python
# Always backup first
backup_path = create_backup(file)
try:
    with open(file, 'w') as f:
        yaml.dump(data, f)
except Exception:
    restore_from_backup(backup_path)
    raise
```

### Pitfall 5: Not Invalidating Cache

**WRONG**:
```python
# Write file and return
write_yaml_file(data)
return success
```

**RIGHT**:
```python
# Write and invalidate cache
write_yaml_file(data)
invalidate_cache()
return success
```

---

## Implementation Checklist

When implementing CRUD operations, verify:

### CREATE
- [ ] Global ID uniqueness check across ALL files
- [ ] LLM prompt includes structure requirements
- [ ] Generated YAML is parsed and validated
- [ ] Backup created before write
- [ ] YAML appended using parse/modify/write pattern
- [ ] Cache invalidated after write
- [ ] dry_run mode supported

### READ
- [ ] Scans all YAML files in directory
- [ ] Handles missing files gracefully
- [ ] Supports filtering by any field
- [ ] Returns structured ReadResult objects
- [ ] Extracts raw YAML correctly
- [ ] No LLM dependency

### UPDATE
- [ ] Locates rule across all files
- [ ] Raises RuleNotFoundError if not found
- [ ] LLM prompt includes existing YAML
- [ ] Validates ID hasn't changed
- [ ] Backup created before write
- [ ] In-place replacement using parse/modify/write
- [ ] Cache invalidated after write
- [ ] dry_run mode supported

### DELETE
- [ ] Locates rule across all files
- [ ] Raises RuleNotFoundError if not found
- [ ] Backup created before write
- [ ] Removes from list correctly
- [ ] Cache invalidated after write
- [ ] dry_run mode supported
- [ ] No LLM dependency

---

## Quick Reference

### Function Signatures

```python
# CREATE
def add_custom_config(
    context: str,
    llm: Callable[[str], str],
    config_type: str = "rule",
    target_file: Optional[str] = None,
    dry_run: bool = False
) -> ConfigUpdateResult

# READ
def get_custom_config(
    rule_id: Optional[str] = None,
    config_type: str = "rule",
    filters: Optional[dict] = None,
    config_dir: Optional[Path] = None
) -> list[ReadResult]

# UPDATE
def update_custom_config(
    rule_id: str,
    context: str,
    llm: Callable[[str], str],
    config_type: str = "rule",
    dry_run: bool = False,
    create_backups: bool = True,
    config_dir: Optional[Path] = None
) -> UpdateResult

# DELETE
def delete_custom_config(
    rule_id: str,
    config_type: str = "rule",
    dry_run: bool = False,
    create_backups: bool = True,
    config_dir: Optional[Path] = None
) -> DeleteResult
```

### Import Statements

```python
from validedi.llm import (
    add_custom_config,      # CREATE
    get_custom_config,      # READ
    update_custom_config,   # UPDATE
    delete_custom_config,   # DELETE
    list_rule_ids,          # LIST
    RuleNotFoundError,      # Exception
    RuleConflictError       # Exception
)
```

---

## Conclusion

This guide provides complete, unambiguous instructions for implementing CRUD operations on YAML configuration files. Follow these patterns exactly to ensure:

1. ✅ Global ID uniqueness
2. ✅ Data integrity through backups
3. ✅ Cache consistency
4. ✅ Proper YAML structure
5. ✅ Robust error handling

**Key Success Factors**:
- Always scan ALL files for ID conflicts
- Always create backups before writes
- Always use parse/modify/write pattern (never text manipulation)
- Always validate ID preservation in updates
- Always invalidate cache after writes

---

**Document Version**: 1.0  
**Last Updated**: April 5, 2026  
**Maintained By**: ValidEDI Development Team
