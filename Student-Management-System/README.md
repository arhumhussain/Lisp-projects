# Common Lisp Student Management System

A production-grade, secure, console-based **Student Management System** developed in Common Lisp. This system uses a clean 4-tier architecture, Common Lisp Object System (CLOS) for student models, S-expression serialization for persistence, and strict input validation rules.

---

## Table of Contents
1. [Project Architecture](#project-architecture)
2. [File Descriptions](#file-descriptions)
3. [Installation Guide](#installation-guide)
4. [Usage Guide](#usage-guide)
5. [Function Documentation](#function-documentation)
6. [Testing Suite](#testing-suite)

---

## Project Architecture

This application is built using a modular, decoupled **4-tier architecture** to maintain separation of concerns and enable testability:

```mermaid
graph TD
    Presentation[Presentation Layer: menu.lisp, main.lisp] --> Business[Business Layer: student.lisp, validation.lisp, database.lisp]
    Business --> Data[Data Layer: file.lisp]
    Business --> Utilities[Utility & Logger Layer: utils.lisp, logger.lisp]
    Data --> Utilities
    Presentation --> Utilities
```

### Key Design Decisions
* **Object-Oriented Modeling (CLOS)**: Students are modeled using CLOS (`defclass`), providing type constraints, automatic accessors, and standard method dispatch.
* **S-Expression Serialization**: Rather than using custom parsing engines, we store database records directly as native Lisp Symbolic Expressions (plists).
* **Security & Sandboxing**: To counter arbitrary code execution vulnerabilities when reading files from disk, the system sets `*read-eval*` to `nil` during load and save operations, disabling evaluation macros like `#.` inside the files.
* **Pure Operations**: Core operations like list sorting are kept pure by performing copies of lists (`copy-list`) before destructive sorting is run (`stable-sort`).
* **Interrupt Safety**: System traps SBCL termination signals (`Ctrl+C`) to exit cleanly instead of throwing a raw compiler debugging screen.

---

## File Descriptions

* **`student-system.asd`**: ASDF system definition file containing project metadata, file compiling hierarchies, and testing performance targets.
* **`run-tests.lisp`**: Helper script to run the test suite cleanly without escaping command line quotes.
* **`src/packages.lisp`**: System namespace configuration file separating internal packages and exports.
* **`src/logger.lisp`**: Event logger writing formatted timestamps and diagnostic entries to `logs/app.log`.
* **`src/utils.lisp`**: Standard terminal prompts, character trimming, and safe integer/float parsing.
* **`src/validation.lisp`**: Validation rules for age, semester, CGPA, name presence, and character-scan-based email checks.
* **`src/student.lisp`**: The Student CLOS model definition, constructor, and details printing.
* **`src/database.lisp`**: In-memory registry containing adding, deleting, updating, case-insensitive searching, filtering, and sorting routines.
* **`src/file.lisp`**: S-expression disk reader/writer featuring corrupt line skipping and safe Lisp parsing.
* **`src/menu.lisp`**: Interactive CLI loop, workflows, and tabular report drawings.
* **`src/main.lisp`**: Main executable startup wrapper.
* **`tests/tests.lisp`**: Custom unit testing assertion framework containing 95 tests.

---

## Installation Guide

### Prerequisites
You need **Steel Bank Common Lisp (SBCL)** installed in your environment.
* **Windows**: Download the MSI installer from [sbcl.org](http://www.sbcl.org/platform-table.html). Make sure `sbcl` is added to your system `PATH`.
* **macOS**: Install via Homebrew: `brew install sbcl`.
* **Linux**: Install via apt: `sudo apt install sbcl`.

---

## Usage Guide

### Running the Application
Launch the interactive terminal interface directly from your shell:

```bash
sbcl --load load-app.lisp
```
*(See Lisp Startup scripts section below to configure `load-app.lisp`).*

### Interacting with the Console Menu
Upon startup, the system will look for a database file in `data/students.db`. If missing, it will initialize an empty database.

```text
========================================
       STUDENT MANAGEMENT SYSTEM        
========================================
1. Add Student
2. Delete Student
3. Update Student
4. Search Student
5. List Students / Query Menu
6. Save Data
7. Exit
========================================
```

1. **Add Student**: Prompts for ID, Name, Age, Department, Semester, CGPA, and Email, enforcing validation.
2. **Delete Student**: Prompts for ID, displays student details, and deletes upon confirmation.
3. **Update Student**: Prompts for ID, then displays current slot values. Press `[Enter]` on any field to keep its current value, or type a new value to update it.
4. **Search Student**: Query records by ID or by case-insensitive name substring.
5. **List Students**: Displays a grid of all students. Opens a sub-menu for dynamic sorting (ascending/descending on ID, Name, Age, CGPA), filtering (by Department or Semester), or calculating the Average CGPA.
6. **Save Data**: Writes in-memory records to disk immediately.
7. **Exit**: Gracefully exits. If you have unsaved changes, the system prompts you to save before quitting.

---

## Function Documentation

### 1. Utility Layer (`student-system.utils`)

#### `prompt-read (prompt-string)`
* **Purpose**: Displays a prompt, flushes output buffer, and reads a line of trimmed text.
* **Inputs**: `prompt-string` (string)
* **Outputs**: Trimmed input string.

#### `prompt-read-number (prompt-string &key min max)`
* **Purpose**: Repeatedly prompts user until a valid integer within the bounds is provided.
* **Inputs**: `prompt-string` (string), `min` (optional integer), `max` (optional integer)
* **Outputs**: Integer.

---

### 2. Validation Layer (`student-system.validation`)

#### `valid-name-p (name)`
* **Purpose**: Checks if string is a valid non-empty student name.
* **Inputs**: `name` (any value)
* **Outputs**: Boolean.

#### `valid-age-p (age)`
* **Purpose**: Verifies that age is an integer between 15 and 100.
* **Inputs**: `age` (any value)
* **Outputs**: Boolean.

#### `valid-cgpa-p (cgpa)`
* **Purpose**: Verifies that CGPA is a float between 0.0 and 4.0.
* **Inputs**: `cgpa` (any value)
* **Outputs**: Boolean.

#### `valid-email-p (email)`
* **Purpose**: Validates email format via single-pass character scanning.
* **Inputs**: `email` (any value)
* **Outputs**: Boolean.

---

### 3. Domain Layer (`student-system.student`)

#### `make-student (&key id name age department semester cgpa email)`
* **Purpose**: Constructor factory creating a student object instance.
* **Inputs**: Keyword arguments matching slot fields.
* **Outputs**: CLOS student instance.

#### `print-student-details (student)`
* **Purpose**: Print details of a student record formatted to stdout.
* **Inputs**: `student` (CLOS instance)
* **Outputs**: NIL (prints details).

---

### 4. Database Layer (`student-system.database`)

#### `add-student (student)`
* **Purpose**: Inserts a student CLOS object. Signals error if ID is duplicate.
* **Inputs**: `student` (CLOS instance)
* **Outputs**: Student instance or signals error.

#### `update-student (id &key name age department semester cgpa email)`
* **Purpose**: Updates fields of a student by ID in-place. Passing `NIL` to key values keeps them unchanged.
* **Inputs**: `id` (integer), optional field updates.
* **Outputs**: Updated student instance or NIL.

#### `sort-students-by (field &key (ascending t))`
* **Purpose**: Returns a sorted copy of the database. Does *not* mutate the database.
* **Inputs**: `field` (`:id`, `:name`, `:age`, `:cgpa`), `ascending` (boolean)
* **Outputs**: Sorted list of students.

#### `calculate-average-cgpa ()`
* **Purpose**: Computes average CGPA of all students in registry.
* **Inputs**: None.
* **Outputs**: Float (0.0 if empty).

---

### 5. Persistence Layer (`student-system.file`)

#### `save-database-to-file (filename)`
* **Purpose**: Writes current database state to disk as S-expression property lists.
* **Inputs**: `filename` (string)
* **Outputs**: T if successful, NIL on write error.

#### `load-database-from-file (filename)`
* **Purpose**: Clears memory, reads S-expressions from disk, validates each line, skips corrupt lines, and populates memory.
* **Inputs**: `filename` (string)
* **Outputs**: Plist `(:loaded X :skipped Y)` or NIL on read error.

---

## Testing Suite

The testing suite contains **95 assertions** spanning all layers of the application, including the new logging validation tests.

### Running Tests
You can run the tests using either of the following methods:

#### Method 1: Using the helper script (Recommended)
```bash
sbcl --non-interactive --load run-tests.lisp
```

#### Method 2: Via ASDF command line
```bash
sbcl --non-interactive --eval "(require :asdf)" --eval "(asdf:load-asd (truename \"student-system.asd\"))" --eval "(asdf:test-system :student-system)"
```
This loads the testing subsystem, executes the test runners, reports passes and failures, and exits cleanly.
