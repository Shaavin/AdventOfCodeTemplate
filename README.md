# AdventOfCodeTemplate

Useful for all the mundane setup of Advent of Code input gathering, testing, and such.

## Scripts

### `new-day.ps1`

Fetches Advent of Code problem descriptions and inputs for a given day.

**Usage:**

```powershell
.\new-day.ps1 -Day 1 -Year 2025 -SessionCookie "your-session-cookie"
# Or set environment variable:
$env:AOC_SESSION = "your-session-cookie"
.\new-day.ps1 -Day 1 -Year 2025
```

**Parameters:**

- `-Day` (Required): Day number (1-25)
- `-Year` (Required): Year (2015-2099)
- `-Part` (Optional): Fetch only Part 1 or Part 2 (default: both)
- `-SessionCookie` (Optional): AOC session cookie (or use `$env:AOC_SESSION`)

**Creates:**

- `Inputs/DayX/input.txt` - Puzzle input
- `Inputs/DayX/example.txt` - Example input from problem description
- `Notes/DayX/full.txt` - Full problem description
- `Notes/DayX/part1.txt` - Part 1 description
- `Notes/DayX/part2.txt` - Part 2 description

### `setup-language.ps1`

Scaffolds a project structure for a specific programming language with solution templates, test files, and configuration files.

**Usage:**

```powershell
.\setup-language.ps1 -Language python -Year 2025
.\setup-language.ps1 -Language rust -Year 2024
```

**Supported Languages:**

- `rust` - Rust with Cargo
- `dotnet` - .NET (C#) with xUnit tests
- `javascript` - Node.js with Jest
- `typescript` - TypeScript with Jest and ts-node
- `python` - Python with pytest
- `c` - C with Makefile
- `cpp` - C++ with Makefile
- `java` - Java with Maven and JUnit 5
- `go` - Go with standard testing

**Parameters:**

- `-Language` (Required): One of the supported languages
- `-Year` (Required): Year (2015-2099)

**What it creates:**

- Project structure with source and test directories
- Solution template files with Part 1 and Part 2 stubs
- Test files configured to use example inputs
- Configuration files (package.json, Cargo.toml, Makefile, etc.)
- Language-specific README with usage instructions

**Example workflow:**

```powershell
# 1. Fetch problem and inputs
.\new-day.ps1 -Day 1 -Year 2025

# 2. Set up Python project
.\setup-language.ps1 -Language python -Year 2025

# 3. Navigate to project and install dependencies
cd python
pip install -r requirements.txt

# 4. Implement solutions in src/day1.py

# 5. Run tests
pytest tests/

# 6. Run solution
python src/day1.py
```
