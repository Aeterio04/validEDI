# ValidEDI - Project Structure Overview

This document provides a complete overview of the ValidEDI project structure with file roles and responsibilities.

## Architecture

ValidEDI follows a three-layer architecture:

1. **Library Layer** (`src/validedi/`) - Pip-installable Python package
2. **Backend Layer** (`backend/`) - FastAPI REST API
3. **Frontend Layer** (`frontend/`) - React + TypeScript web app

---

## Layer 1: Python Library (`src/validedi/`)

### Core Infrastructure (`core/`)
- `tokenizer.py` - Splits raw EDI into segments, detects delimiters
- `envelope.py` - Parses ISA/GS/ST metadata
- `detector.py` - Auto-detects transaction type (837P/837I/835/834)
- `loop_builder.py` - Builds hierarchical loop tree from flat segments
- `models.py` - Pydantic models (Segment, Loop, Envelope, ValidationError)

### Parsers (`parsers/`)
One parser per transaction type, each handles unique loop hierarchy:
- `base.py` - Abstract base class for all parsers
- `parser_837p.py` - Professional claims (physician/outpatient)
- `parser_837i.py` - Institutional claims (hospital/facility)
- `parser_835.py` - Remittance advice (payment/ERA)
- `parser_834.py` - Enrollment/eligibility

### Validators (`validators/`)
- `base.py` - Abstract base class for validators
- `validator_837p.py` - 837P validation orchestrator
- `validator_837i.py` - 837I validation orchestrator
- `validator_835.py` - 835 validation orchestrator
- `validator_834.py` - 834 validation orchestrator

#### Validation Rules (`validators/rules/`)
Pure validation logic, no I/O:
- `common.py` - Shared rules (NPI Luhn, dates, ZIP, amounts)
- `rules_837.py` - Shared 837P/837I rules
- `rules_837p.py` - Professional-specific rules
- `rules_837i.py` - Institutional-specific rules
- `rules_835.py` - Remittance-specific rules (CAS, CLP)
- `rules_834.py` - Enrollment-specific rules (INS codes, duplicates)

### Fixes (`fixes/`)
- `fix_engine.py` - Maps error patterns to suggested corrections

### Summaries (`summaries/`)
Business-readable summaries:
- `summary_835.py` - CLP loops → claim payment table
- `summary_834.py` - Loop 2000 → member enrollment table

### Reconciliation (`reconciliation/`)
Cross-file analytics:
- `reconcile_835_837.py` - Match claims by ICN/DCN, compute variances
- `delta_834.py` - Month-over-month 834 diff
- `eligibility_check.py` - Validate 837 claims against 834 roster

### Exports (`exports/`)
Output formatters:
- `json_exporter.py` - Serialize to JSON
- `csv_exporter.py` - 834 roster to CSV
- `pdf_exporter.py` - Validation report to PDF (ReportLab)
- `edi_exporter.py` - Serialize corrected structure back to X12

### Utils (`utils/`)
Shared utilities:
- `npi.py` - NPI Luhn validation + NPPES API
- `date_utils.py` - Date parsing and validation
- `format_utils.py` - ZIP, amount, phone, qualifier validation
- `code_sets.py` - CARC, RARC, qualifier lookup tables

### Other
- `exceptions.py` - Custom exception hierarchy
- `__init__.py` - Public API exports (parse, validate, summarize, reconcile, export)

---

## Layer 2: FastAPI Backend (`backend/`)

### Main
- `main.py` - FastAPI app entry point, CORS, middleware, router registration

### Routers (`routers/`)
One router per feature area:
- `upload.py` - POST /upload, POST /upload/batch
- `parse.py` - GET /parse/{file_id}
- `validate.py` - GET /validate/{file_id}
- `fix.py` - POST /fix/{file_id}
- `summary.py` - GET /summary/{file_id}
- `reconcile.py` - POST /reconcile, POST /delta, POST /eligibility
- `chat.py` - POST /chat (AI assistant)
- `export.py` - GET /export/{file_id}/{format}

### Services (`services/`)
Backend-specific logic:
- `file_service.py` - Temp file storage and lifecycle
- `session_service.py` - In-memory session state per file_id
- `ai_service.py` - Hugging Face / Llama prompt assembly + API call

### Schemas (`schemas/`)
Pydantic request/response models for API layer:
- `upload_schema.py` - UploadResponse, BatchUploadResponse
- `parse_schema.py` - ParseResponse, LoopSchema, SegmentSchema
- `validate_schema.py` - ValidationResponse, ValidationErrorSchema
- `chat_schema.py` - ChatRequest, ChatResponse
- `export_schema.py` - ExportRequest, ExportResponse

### Other
- `requirements.txt` - Backend dependencies
- `Dockerfile` - Backend container config

---

## Layer 3: React Frontend (`frontend/`)

### Entry Points
- `main.tsx` - React app mount point
- `App.tsx` - Router setup, page navigation
- `vite.config.ts` - Vite build configuration
- `tsconfig.json` - TypeScript configuration
- `package.json` - Dependencies

### Pages (`src/pages/`)
- `HomePage.tsx` - Landing page with file upload
- `ParserPage.tsx` - Main parsing/validation page (3-panel layout)
- `ReconcilePage.tsx` - Cross-file reconciliation tools

### Components (`src/components/`)

#### Upload (`upload/`)
- `DropZone.tsx` - Drag-and-drop file upload
- `UploadStatus.tsx` - Upload progress indicator

#### Parser (`parser/`)
- `SegmentTree.tsx` - Collapsible hierarchical loop tree
- `SegmentNode.tsx` - Single tree node (loop or segment)
- `ElementRow.tsx` - Individual segment element display

#### Validation (`validation/`)
- `ErrorReport.tsx` - Error/warning list with filters
- `ErrorCard.tsx` - Single error card with details
- `FixSuggestion.tsx` - Fix suggestion with accept/reject

#### Summaries (`summaries/`)
- `RemittanceSummary.tsx` - 835 claim payment table
- `EnrollmentSummary.tsx` - 834 member enrollment table

#### Reconciliation (`reconciliation/`)
- `ReconcileView.tsx` - 835↔837 reconciliation results
- `DeltaReport.tsx` - 834 month-over-month diff
- `EligibilityCheck.tsx` - 837 vs 834 eligibility check

#### Chat (`chat/`)
- `ChatPanel.tsx` - AI assistant interface
- `ChatMessage.tsx` - Single message bubble
- `ChatInput.tsx` - Message input field

#### Shared (`shared/`)
- `Badge.tsx` - Reusable status badge
- `Collapsible.tsx` - Collapsible container with animation
- `ExportMenu.tsx` - Export format dropdown

### API Client (`src/api/`)
Typed API client functions:
- `upload.ts` - uploadFile(), uploadBatch()
- `parse.ts` - parseFile()
- `validate.ts` - validateFile()
- `chat.ts` - sendMessage()
- `export.ts` - exportFile()

### Hooks (`src/hooks/`)
Custom React hooks:
- `useFileUpload.ts` - File upload state management
- `useValidation.ts` - Validation state management
- `useChat.ts` - AI chat state management

### Types (`src/types/`)
TypeScript type definitions:
- `edi.ts` - TransactionType, Envelope, Loop, Segment, ParseResult
- `validation.ts` - ValidationError, ValidationResponse, Fix
- `chat.ts` - Message, ChatRequest, ChatResponse

### Styles (`src/styles/`)
- `globals.css` - Global styles, reset, typography
- `tokens.css` - Design tokens (colors, spacing, typography)

### Other
- `Dockerfile` - Frontend container config

---

## Tests (`tests/`)

### Test Files
- `conftest.py` - Pytest fixtures
- `test_tokenizer.py` - Tokenizer unit tests
- `test_envelope.py` - Envelope parser tests
- `test_detector.py` - Transaction type detector tests
- `test_parser_837p.py` - 837P parser tests
- `test_parser_837i.py` - 837I parser tests
- `test_parser_835.py` - 835 parser tests
- `test_parser_834.py` - 834 parser tests
- `test_validator_837p.py` - 837P validator tests
- `test_validator_835.py` - 835 validator tests
- `test_validator_834.py` - 834 validator tests
- `test_fix_engine.py` - Fix engine tests
- `test_summary_835.py` - 835 summary tests
- `test_summary_834.py` - 834 summary tests
- `test_reconciliation.py` - Reconciliation integration tests

### Fixtures (`tests/fixtures/`)
Sample EDI files for testing:
- `sample_837p.edi`
- `sample_837i.edi`
- `sample_835.edi`
- `sample_834.edi`

---

## Root Files

- `pyproject.toml` - Library packaging config (PEP 517/518)
- `docker-compose.yml` - Multi-service orchestration
- `README.md` - Project documentation
- `LICENSE` - Open source license
- `.env.example` - Environment variables template

---

## Key Design Principles

1. **Library Independence**: The `validedi` library has zero dependency on FastAPI or web frameworks
2. **One Parser Per Type**: Each transaction type (837P, 837I, 835, 834) has its own parser file
3. **Separation of Concerns**: Rules are separated from validators for testability and reusability
4. **Monorepo Structure**: Library, backend, and frontend in one repo for coordinated development
5. **Type Safety**: Pydantic models in Python, TypeScript in frontend

---

## Public Library API

```python
from validedi import parse, validate, summarize, reconcile, export

# Parse any X12 file (auto-detects type)
result = parse("path/to/file.edi")

# Validate
errors = validate(result)

# Get business summary
summary = summarize(result)

# Reconcile files
diff = reconcile(result_835, result_837)

# Export
export(result, format="json")
export(result, format="csv")
export(result, format="edi")
export(result, errors=errors, format="pdf")
```

---

## Development Workflow

1. **Phase 1**: Core library (tokenizer, envelope, detector, models, parser_837p, validator_837p)
2. **Phase 2**: Complete all parsers and validators (837I, 835, 834)
3. **Phase 3**: Summaries, reconciliation, exports
4. **Phase 4**: FastAPI backend
5. **Phase 5**: React frontend
6. **Phase 6**: Testing, packaging, documentation

---

## Next Steps

1. Implement core library components starting with tokenizer and envelope parser
2. Create Pydantic models for data structures
3. Build 837P parser as the first transaction type
4. Add validation rules and validator for 837P
5. Write unit tests for each component
6. Repeat for other transaction types (837I, 835, 834)
7. Build backend API layer
8. Build frontend UI
9. Integration testing and polish
