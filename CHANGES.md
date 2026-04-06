# Changes Made - File Path Support

## What Changed

Updated `parse()` and `validate()` functions to accept **file paths** in addition to raw EDI strings.

## Before (Old Way)

```python
# Had to read file yourself
with open('claim.edi', 'r') as f:
    edi_content = f.read()

result = parse(edi_content)
```

## After (New Way)

```python
# Just pass the file path
result = parse('claim.edi')

# Or still use strings
result = parse('ISA*00*...')
```

## How It Works

The library automatically detects if you passed:
1. **A file path** - Reads the file and parses it
2. **Raw EDI string** - Parses it directly

### Detection Logic:
- If file exists → treats as file path
- If ends with `.edi`, `.txt`, `.dat`, `.x12` → treats as file path
- If contains `/` or `\` → treats as file path
- If starts with `ISA` → treats as raw EDI
- Otherwise uses smart heuristics

## Examples

### Parse from File
```python
from validedi import parse

# All of these work
result = parse('claim.edi')
result = parse('/path/to/file.edi')
result = parse(Path('claim.edi'))
```

### Parse from String
```python
edi_string = """ISA*00*..."""
result = parse(edi_string)
```

### Validate from File
```python
from validedi import validate

result = validate('claim.edi')
print(f"Valid: {result.is_valid}")
```

## Error Handling

New error type:
```python
try:
    result = parse('nonexistent.edi')
except FileNotFoundError:
    print("File not found!")
```

## Files Modified

1. `src/validedi/engine/parser.py` - Added file reading logic
2. `src/validedi/engine/validator.py` - Updated to accept file paths
3. `examples/basic_usage.py` - Added file examples
4. `QUICKSTART.md` - Updated documentation

## Backward Compatible

✅ Old code still works - strings are still supported
✅ No breaking changes
✅ Just added new functionality
