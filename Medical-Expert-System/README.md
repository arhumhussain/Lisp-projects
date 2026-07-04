# Medical Expert System

A professional, rule-based Medical Expert System built in Common Lisp, featuring a dynamic knowledge base, forward-chaining logical matcher, certainty factor scorer inspired by the MYCIN algorithm, and a robust command-line interactive diagnostics wizard.

## System Features

- **Recursive Prefix Matcher:** Matches complex boolean premises (`and`, `or`, `not`) with threshold symptom severity checks (e.g. severity 1 to 10).
- **Evidence scoring:** Combines confirming and conflicting evidence using standard MYCIN Certainty Factor algebra.
- **Portability:** Resolves workspace data directories dynamically relative to the loaded system root.
- **Persistence Layer:** Reads and writes symptoms databases, rule systems, and disease catalogs using native Common Lisp S-expression configurations.
- **Interactive Console UI:** Loop-driven terminal UI for registering patient demographics, recording symptom charts, executing diagnostic queries, and exporting clinical text summaries.

---

## Directory Architecture

```text
Medical-Expert-System/
├── medical-expert-system.asd   ; ASDF System Definition
├── README.md                   ; Documentation overview
├── LICENSE                     ; MIT license
├── CHANGELOG.md                ; History of modifications
├── .gitignore                  ; VCS filters
├── src/                        ; Source code files
│   ├── package.lisp            ; Export interfaces
│   ├── config.lisp             ; Global configuration overrides
│   ├── main.lisp               ; Bootstrapper entry points
│   ├── core/                   ; CLOS domain models (patient, symptom, disease, etc.)
│   ├── knowledge/              ; In-memory schemas and KB catalogs
│   ├── engine/                 ; Matching and certainty combines
│   ├── persistence/            ; S-expression Disk serialization
│   ├── utils/                  ; Validators and logging helpers
│   └── exceptions/             ; Condition signals and macros
├── data/                       ; Database S-expression stores
├── tests/                      ; Unit testing modules
└── docs/                       ; Architectural and user documentation
```

---

## Getting Started

### Prerequisites

You need a Common Lisp environment (e.g. [SBCL](https://www.sbcl.org/)) and [Quicklisp](https://www.quicklisp.org/beta/) loaded.

### Installation

Clone the system inside your local quicklisp local-projects directory (or add its path to `asdf:*central-registry*`):

```lisp
(push #p"e:/Fiverr/Coding-Projects/Lisp/Medical-Expert-System/" asdf:*central-registry*)
```

Load the system using Quicklisp:

```lisp
(ql:quickload :medical-expert-system)
```

---

## Running the Application

To launch the interactive dashboard console:

```lisp
(medical-expert-system:main)
```

This starts the main menu which automatically attempts to load default database files from the `/data/` subdirectory.

---

## Executing Unit Tests

To load and execute the unit testing suites:

1. Load the test files in your REPL (these are registered in the system):
   ```lisp
   (load "tests/test-engine.lisp")
   (load "tests/test-rules.lisp")
   (load "tests/test-validation.lisp")
   (load "tests/test-ui.lisp")
   ```
2. Execute the test runner:
   ```lisp
   (medical-expert-system-tests:run-all-tests)
   ```

---

## License

Distributed under the MIT License. See [LICENSE](LICENSE) for details.
