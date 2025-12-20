param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("rust", "dotnet", "javascript", "typescript", "python", "c", "cpp", "java", "go")]
    [string]$Language,
    
    [Parameter(Mandatory=$true)]
    [ValidateRange(2015, 2099)]
    [int]$Year
)

$ErrorActionPreference = "Stop"

# Language-specific configuration
$languageConfigs = @{
    dotnet = @{
        Name = ".NET"
        ConfigFile = "AdventOfCode$Year.csproj"
        RunCommand = 'dotnet run <day> <part> [example]'
        TestCommand = "dotnet test"
        ExtraFiles = @{
            "AdventOfCode$Year.csproj" = @"
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>

</Project>
"@
            "Program.cs" = @"
using System;
using System.IO;
using System.Collections.Generic;

class Program
{
    private static readonly Dictionary<int, IDay> Days = new Dictionary<int, IDay>
    {
        { 1, new Day01() }
        // Add more days here as you implement them
    };

    static void Main(string[] args)
    {
        if (args.Length < 2)
        {
            Console.WriteLine("Usage: dotnet run <day> <part> [example]");
            Console.WriteLine("  day: Day number (1-25)");
            Console.WriteLine("  part: Part number (1 or 2)");
            Console.WriteLine("  example: Optional flag to use example input");
            return;
        }

        int day = int.Parse(args[0]);
        int part = int.Parse(args[1]);
        bool useExample = args.Length > 2 && args[2].ToLower() == "example";

        string dayStr = day.ToString("D2");
        string inputFile = useExample ? $"Inputs/Day{dayStr}/example.txt" : $"Inputs/Day{dayStr}/input.txt";

        if (!File.Exists(inputFile))
        {
            Console.WriteLine($"Error: Input file not found: {inputFile}");
            return;
        }

        string input = File.ReadAllText(inputFile).TrimEnd();

        if (!Days.ContainsKey(day))
        {
            Console.WriteLine($"Error: Day{dayStr} not implemented yet. Create Days/Day{dayStr}.cs and register it in Program.cs.");
            return;
        }

        IDay dayInstance = Days[day];
        string result = part == 1 ? dayInstance.SolvePart1(input) : dayInstance.SolvePart2(input);
        Console.WriteLine($"Day {day}, Part {part}: {result}");
    }
}
"@
            "Days/IDay.cs" = @"
public interface IDay
{
    string SolvePart1(string input);
    string SolvePart2(string input);
}
"@
            "Days/Day01.cs" = @"
public sealed class Day01 : IDay
{
    public string SolvePart1(string input)
    {
        // TODO: Implement Part 1 solution
        return "0";
    }

    public string SolvePart2(string input)
    {
        // TODO: Implement Part 2 solution
        return "0";
    }
}
"@
            "Tests/Tests.csproj" = @"
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
    <IsPackable>false</IsPackable>
  </PropertyGroup>

  <ItemGroup>
    <PackageReference Include="Microsoft.NET.Test.Sdk" Version="17.8.0" />
    <PackageReference Include="xunit" Version="2.6.1" />
    <PackageReference Include="xunit.runner.visualstudio" Version="2.5.3" />
  </ItemGroup>

  <ItemGroup>
    <ProjectReference Include="..\AdventOfCode$Year.csproj" />
  </ItemGroup>

</Project>
"@
            "Tests/Day01Tests.cs" = @"
using Xunit;

public class Day01Tests
{
    private readonly Day01 _day = new Day01();

    [Fact(Skip = "Add example input and expected output")]
    public void Part1_Example()
    {
        string input = System.IO.File.ReadAllText("TestData/Day01/part1.example.input.txt");
        string expected = System.IO.File.ReadAllText("TestData/Day01/part1.example.expected.txt").Trim();
        string result = _day.SolvePart1(input);
        Assert.Equal(expected, result);
    }

    [Fact(Skip = "Add example input and expected output")]
    public void Part2_Example()
    {
        string input = System.IO.File.ReadAllText("TestData/Day01/part2.example.input.txt");
        string expected = System.IO.File.ReadAllText("TestData/Day01/part2.example.expected.txt").Trim();
        string result = _day.SolvePart2(input);
        Assert.Equal(expected, result);
    }
}
"@
        }
        DirectoryStructure = @("Days", "Tests", "Tests/TestData/Day01")
    }
    
    rust = @{
        Name = "Rust"
        ConfigFile = "Cargo.toml"
        RunCommand = 'cargo run -- <day> <part> [example]'
        TestCommand = "cargo test"
        ExtraFiles = @{
            "Cargo.toml" = @"
[package]
name = "advent-of-code-$Year"
version = "0.1.0"
edition = "2021"

[[bin]]
name = "advent-of-code"
path = "src/main.rs"

[lib]
name = "advent_of_code_$Year"
path = "src/lib.rs"

[dependencies]

"@
            "src/lib.rs" = @"
pub mod days;
"@
            "src/main.rs" = @"
use std::fs;
use std::env;
use advent_of_code_$Year::days;

fn main() {
    let args: Vec<String> = env::args().collect();
    
    if args.len() < 3 {
        println!("Usage: cargo run -- <day> <part> [example]");
        println!("  day: Day number (1-25)");
        println!("  part: Part number (1 or 2)");
        println!("  example: Optional flag to use example input");
        return;
    }

    let day: u8 = args[1].parse().expect("Day must be a number");
    let part: u8 = args[2].parse().expect("Part must be a number");
    let use_example = args.len() > 3 && args[3].to_lowercase() == "example";

    let day_str = format!("{:02}", day);
    let input_file = if use_example {
        format!("Inputs/Day{}/example.txt", day)
    } else {
        format!("Inputs/Day{}/input.txt", day)
    };

    let input = fs::read_to_string(&input_file)
        .expect(&format!("Failed to read input file: {}", input_file));

    let result = match (day, part) {
        (1, 1) => days::day01::solve_part1(&input),
        (1, 2) => days::day01::solve_part2(&input),
        _ => {
            println!("Day {} not implemented yet", day);
            return;
        }
    };

    println!("Day {}, Part {}: {}", day, part, result);
}
"@
            "src/days/mod.rs" = @"
pub mod day01;
"@
            "src/days/day01.rs" = @"
pub fn solve_part1(input: &str) -> String {
    // TODO: Implement Part 1 solution
    "0".to_string()
}

pub fn solve_part2(input: &str) -> String {
    // TODO: Implement Part 2 solution
    "0".to_string()
}
"@
            "tests/day01_test.rs" = @"
use advent_of_code_$Year::days::day01;
use std::fs;

#[test]
#[ignore]
fn test_part1_example() {
    let input = fs::read_to_string("../Inputs/Day01/example.txt")
        .expect("Failed to read example file");
    let expected = fs::read_to_string("test_data/Day01/part1.example.expected.txt")
        .expect("Failed to read expected file")
        .trim()
        .to_string();
    assert_eq!(day01::solve_part1(&input), expected);
}

#[test]
#[ignore]
fn test_part2_example() {
    let input = fs::read_to_string("../Inputs/Day01/example.txt")
        .expect("Failed to read example file");
    let expected = fs::read_to_string("test_data/Day01/part2.example.expected.txt")
        .expect("Failed to read expected file")
        .trim()
        .to_string();
    assert_eq!(day01::solve_part2(&input), expected);
}
"@
        }
        DirectoryStructure = @("src/days", "tests", "tests/test_data/Day01")
    }
    
    javascript = @{
        Name = "JavaScript"
        ConfigFile = "package.json"
        RunCommand = 'npm start -- <day> <part> [example]'
        TestCommand = "npm test"
        ExtraFiles = @{
            "package.json" = @"
{
  "name": "advent-of-code-$Year",
  "version": "1.0.0",
  "description": "Advent of Code $Year Solutions",
  "main": "src/index.js",
  "scripts": {
    "test": "jest",
    "start": "node src/index.js"
  },
  "keywords": [],
  "author": "",
  "license": "ISC",
  "devDependencies": {
    "jest": "^29.7.0"
  }
}
"@
            "src/index.js" = @"
const fs = require('fs');
const path = require('path');

const days = {
    1: require('./days/day01')
};

function main() {
    const args = process.argv.slice(2);
    
    if (args.length < 2) {
        console.log('Usage: npm start -- <day> <part> [example]');
        console.log('  day: Day number (1-25)');
        console.log('  part: Part number (1 or 2)');
        console.log('  example: Optional flag to use example input');
        return;
    }

    const day = parseInt(args[0]);
    const part = parseInt(args[1]);
    const useExample = args.length > 2 && args[2].toLowerCase() === 'example';

    const dayStr = day.toString().padStart(2, '0');
    const inputFile = useExample 
        ? path.join(__dirname, `../../Inputs/Day${dayStr}/example.txt`)
        : path.join(__dirname, `../../Inputs/Day${dayStr}/input.txt`);

    if (!fs.existsSync(inputFile)) {
        console.error(`Error: Input file not found: ${inputFile}`);
        return;
    }

    const input = fs.readFileSync(inputFile, 'utf-8').trim();

    if (!days[day]) {
        console.error(`Error: Day${dayStr} not implemented yet. Create src/days/day${dayStr}.js first.`);
        return;
    }

    const result = part === 1 
        ? days[day].solvePart1(input)
        : days[day].solvePart2(input);

    console.log(`Day ${day}, Part ${part}: ${result}`);
}

if (require.main === module) {
    main();
}
"@
            "src/days/day01.js" = @"
function solvePart1(input) {
    // TODO: Implement Part 1 solution
    return '0';
}

function solvePart2(input) {
    // TODO: Implement Part 2 solution
    return '0';
}

module.exports = { solvePart1, solvePart2 };
"@
            "tests/day01.test.js" = @"
const { solvePart1, solvePart2 } = require('../src/days/day01');
const fs = require('fs');
const path = require('path');

describe('Day 01', () => {
    let part1Input, part1Expected, part2Input, part2Expected;

    beforeAll(() => {
        const testDataDir = path.join(__dirname, 'test_data/Day01');
        part1Input = fs.readFileSync(path.join(testDataDir, 'part1.example.input.txt'), 'utf-8').trim();
        part1Expected = fs.readFileSync(path.join(testDataDir, 'part1.example.expected.txt'), 'utf-8').trim();
        part2Input = fs.readFileSync(path.join(testDataDir, 'part2.example.input.txt'), 'utf-8').trim();
        part2Expected = fs.readFileSync(path.join(testDataDir, 'part2.example.expected.txt'), 'utf-8').trim();
    });

    test.skip('Part 1 example', () => {
        const result = solvePart1(part1Input);
        expect(result).toBe(part1Expected);
    });

    test.skip('Part 2 example', () => {
        const result = solvePart2(part2Input);
        expect(result).toBe(part2Expected);
    });
});
"@
            ".gitignore" = @"
node_modules/
*.log
"@
        }
        DirectoryStructure = @("src/days", "tests", "tests/test_data/Day01")
    }
    
    typescript = @{
        Name = "TypeScript"
        ConfigFile = "tsconfig.json"
        RunCommand = 'npm start -- <day> <part> [example]'
        TestCommand = "npm test"
        ExtraFiles = @{
            "package.json" = @"
{
  "name": "advent-of-code-$Year",
  "version": "1.0.0",
  "description": "Advent of Code $Year Solutions",
  "main": "src/index.ts",
  "scripts": {
    "test": "jest",
    "start": "ts-node src/index.ts",
    "build": "tsc"
  },
  "keywords": [],
  "author": "",
  "license": "ISC",
  "devDependencies": {
    "@types/jest": "^29.5.8",
    "@types/node": "^20.9.0",
    "jest": "^29.7.0",
    "ts-jest": "^29.1.1",
    "ts-node": "^10.9.1",
    "typescript": "^5.2.2"
  }
}
"@
            "tsconfig.json" = @"
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "commonjs",
    "lib": ["ES2020"],
    "outDir": "./dist",
    "rootDir": "./src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist", "tests"]
}
"@
            "jest.config.js" = @"
module.exports = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  roots: ['<rootDir>/tests'],
  testMatch: ['**/*.test.ts'],
  moduleFileExtensions: ['ts', 'js'],
  collectCoverageFrom: ['src/**/*.ts'],
  coverageDirectory: 'coverage'
};
"@
            "src/index.ts" = @"
import * as fs from 'fs';
import * as path from 'path';
import * as day01 from './days/day01';

const days: { [key: number]: { solvePart1: (input: string) => string; solvePart2: (input: string) => string } } = {
    1: day01
};

function main(): void {
    const args = process.argv.slice(2);
    
    if (args.length < 2) {
        console.log('Usage: npm start -- <day> <part> [example]');
        console.log('  day: Day number (1-25)');
        console.log('  part: Part number (1 or 2)');
        console.log('  example: Optional flag to use example input');
        return;
    }

    const day = parseInt(args[0]);
    const part = parseInt(args[1]);
    const useExample = args.length > 2 && args[2].toLowerCase() === 'example';

    const dayStr = day.toString().padStart(2, '0');
    const inputFile = useExample 
        ? path.join(__dirname, `../../Inputs/Day${dayStr}/example.txt`)
        : path.join(__dirname, `../../Inputs/Day${dayStr}/input.txt`);

    if (!fs.existsSync(inputFile)) {
        console.error(`Error: Input file not found: ${inputFile}`);
        return;
    }

    const input = fs.readFileSync(inputFile, 'utf-8').trim();

    if (!days[day]) {
        console.error(`Error: Day${dayStr} not implemented yet. Create src/days/day${dayStr}.ts first.`);
        return;
    }

    const result = part === 1 
        ? days[day].solvePart1(input)
        : days[day].solvePart2(input);

    console.log(`Day ${day}, Part ${part}: ${result}`);
}

if (require.main === module) {
    main();
}
"@
            "src/days/day01.ts" = @"
export function solvePart1(input: string): string {
    // TODO: Implement Part 1 solution
    return '0';
}

export function solvePart2(input: string): string {
    // TODO: Implement Part 2 solution
    return '0';
}
"@
            "tests/day01.test.ts" = @"
import { solvePart1, solvePart2 } from '../src/days/day01';
import * as fs from 'fs';
import * as path from 'path';

describe('Day 01', () => {
    let part1Input: string, part1Expected: string, part2Input: string, part2Expected: string;

    beforeAll(() => {
        const testDataDir = path.join(__dirname, 'test_data/Day01');
        part1Input = fs.readFileSync(path.join(testDataDir, 'part1.example.input.txt'), 'utf-8').trim();
        part1Expected = fs.readFileSync(path.join(testDataDir, 'part1.example.expected.txt'), 'utf-8').trim();
        part2Input = fs.readFileSync(path.join(testDataDir, 'part2.example.input.txt'), 'utf-8').trim();
        part2Expected = fs.readFileSync(path.join(testDataDir, 'part2.example.expected.txt'), 'utf-8').trim();
    });

    test.skip('Part 1 example', () => {
        const result = solvePart1(part1Input);
        expect(result).toBe(part1Expected);
    });

    test.skip('Part 2 example', () => {
        const result = solvePart2(part2Input);
        expect(result).toBe(part2Expected);
    });
});
"@
            ".gitignore" = @"
node_modules/
dist/
*.log
*.js.map
"@
        }
        DirectoryStructure = @("src/days", "tests", "tests/test_data/Day01")
    }
    
    python = @{
        Name = "Python"
        ConfigFile = "requirements.txt"
        RunCommand = 'python src/main.py <day> <part> [example]'
        TestCommand = "pytest tests/"
        ExtraFiles = @{
            "requirements.txt" = @"
pytest>=7.4.0
"@
            "src/main.py" = @"
import sys
import os
from pathlib import Path

# Import day modules
from days import day01

DAYS = {
    1: day01
}

def main():
    if len(sys.argv) < 3:
        print("Usage: python src/main.py <day> <part> [example]")
        print("  day: Day number (1-25)")
        print("  part: Part number (1 or 2)")
        print("  example: Optional flag to use example input")
        return

    day = int(sys.argv[1])
    part = int(sys.argv[2])
    use_example = len(sys.argv) > 3 and sys.argv[3].lower() == "example"

    day_str = f"{day:02d}"
    input_file = Path(__file__).parent.parent / "Inputs" / f"Day{day_str}" / ("example.txt" if use_example else "input.txt")

    if not input_file.exists():
        print(f"Error: Input file not found: {input_file}")
        return

    input_text = input_file.read_text().strip()

    if day not in DAYS:
        print(f"Error: Day{day_str} not implemented yet. Create src/days/day{day_str}.py first.")
        return

    day_module = DAYS[day]
    result = day_module.solve_part1(input_text) if part == 1 else day_module.solve_part2(input_text)

    print(f"Day {day}, Part {part}: {result}")

if __name__ == '__main__':
    main()
"@
            "src/days/__init__.py" = @"
# Days package
"@
            "src/days/day01.py" = @"
def solve_part1(input_text: str) -> str:
    \"\"\"Solve Part 1 of Day 1.\"\"\"
    # TODO: Implement Part 1 solution
    return "0"

def solve_part2(input_text: str) -> str:
    \"\"\"Solve Part 2 of Day 1.\"\"\"
    # TODO: Implement Part 2 solution
    return "0"
"@
            "tests/test_day01.py" = @"
import pytest
from pathlib import Path
from src.days import day01

def test_part1_example():
    test_data_dir = Path(__file__).parent / "test_data" / "Day01"
    input_file = test_data_dir / "part1.example.input.txt"
    expected_file = test_data_dir / "part1.example.expected.txt"
    
    if not input_file.exists() or not expected_file.exists():
        pytest.skip("Test data files not found")
    
    input_text = input_file.read_text().strip()
    expected = expected_file.read_text().strip()
    
    result = day01.solve_part1(input_text)
    assert result == expected

def test_part2_example():
    test_data_dir = Path(__file__).parent / "test_data" / "Day01"
    input_file = test_data_dir / "part2.example.input.txt"
    expected_file = test_data_dir / "part2.example.expected.txt"
    
    if not input_file.exists() or not expected_file.exists():
        pytest.skip("Test data files not found")
    
    input_text = input_file.read_text().strip()
    expected = expected_file.read_text().strip()
    
    result = day01.solve_part2(input_text)
    assert result == expected
"@
            ".gitignore" = @"
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
env/
venv/
.venv/
.pytest_cache/
"@
        }
        DirectoryStructure = @("src/days", "tests", "tests/test_data/Day01")
    }
    
    c = @{
        Name = "C"
        ConfigFile = "Makefile"
        RunCommand = 'make run DAY=<day> PART=<part> [EXAMPLE=1]'
        TestCommand = "make test"
        ExtraFiles = @{
            "Makefile" = @"
CC = gcc
CFLAGS = -Wall -Wextra -std=c11 -g
SRC_DIR = src/days
TEST_DIR = tests
TARGET = advent-of-code
TEST_TARGET = test-runner

SRCS = `$(wildcard `$(SRC_DIR)/*.c) src/main.c
TEST_SRCS = `$(wildcard `$(TEST_DIR)/*.c) `$(SRCS)

.PHONY: all clean run test

all: `$(TARGET)

`$(TARGET): `$(SRCS)
	`$(CC) `$(CFLAGS) -o `$(TARGET) `$(SRCS)

run: `$(TARGET)
	@if [ -z "`$(DAY)" ] || [ -z "`$(PART)" ]; then \
		echo "Usage: make run DAY=<day> PART=<part> [EXAMPLE=1]"; \
		exit 1; \
	fi
	@if [ "`$(EXAMPLE)" = "1" ]; then \
		./`$(TARGET) `$(DAY) `$(PART) example; \
	else \
		./`$(TARGET) `$(DAY) `$(PART); \
	fi

test: `$(TEST_TARGET)
	./`$(TEST_TARGET)

`$(TEST_TARGET): `$(TEST_SRCS)
	`$(CC) `$(CFLAGS) -o `$(TEST_TARGET) `$(TEST_SRCS) -DTEST_MODE

clean:
	rm -f `$(TARGET) `$(TEST_TARGET)

"@
            "src/main.c" = @"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern char* solve_part1_day01(const char* input);
extern char* solve_part2_day01(const char* input);

char* read_file(const char* path) {
    FILE* file = fopen(path, "r");
    if (!file) return NULL;
    
    fseek(file, 0, SEEK_END);
    long length = ftell(file);
    fseek(file, 0, SEEK_SET);
    
    char* buffer = malloc(length + 1);
    if (!buffer) {
        fclose(file);
        return NULL;
    }
    
    fread(buffer, 1, length, file);
    buffer[length] = '\0';
    fclose(file);
    return buffer;
}

int main(int argc, char* argv[]) {
    if (argc < 3) {
        printf("Usage: %s <day> <part> [example]\n", argv[0]);
        printf("  day: Day number (1-25)\n");
        printf("  part: Part number (1 or 2)\n");
        printf("  example: Optional flag to use example input\n");
        return 1;
    }

    int day = atoi(argv[1]);
    int part = atoi(argv[2]);
    int use_example = argc > 3 && strcmp(argv[3], "example") == 0;

    char input_path[256];
    snprintf(input_path, sizeof(input_path), "Inputs/Day%02d/%s.txt", 
             day, use_example ? "example" : "input");

    char* input = read_file(input_path);
    if (!input) {
        fprintf(stderr, "Error: Could not read input file: %s\n", input_path);
        return 1;
    }

    char* result = NULL;
    if (day == 1) {
        result = part == 1 ? solve_part1_day01(input) : solve_part2_day01(input);
    } else {
        fprintf(stderr, "Error: Day%02d not implemented yet\n", day);
        free(input);
        return 1;
    }

    printf("Day %d, Part %d: %s\n", day, part, result);
    
    free(input);
    free(result);
    return 0;
}
"@
            "src/days/day01.c" = @"
#include <stdlib.h>
#include <string.h>

char* solve_part1_day01(const char* input) {
    // TODO: Implement Part 1 solution
    char* result = malloc(2);
    strcpy(result, "0");
    return result;
}

char* solve_part2_day01(const char* input) {
    // TODO: Implement Part 2 solution
    char* result = malloc(2);
    strcpy(result, "0");
    return result;
}
"@
            "src/days/day01.h" = @"
#ifndef DAY01_H
#define DAY01_H

char* solve_part1_day01(const char* input);
char* solve_part2_day01(const char* input);

#endif
"@
            "tests/day01_test.c" = @"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../src/days/day01.h"

char* read_file(const char* path) {
    FILE* file = fopen(path, "r");
    if (!file) return NULL;
    
    fseek(file, 0, SEEK_END);
    long length = ftell(file);
    fseek(file, 0, SEEK_SET);
    
    char* buffer = malloc(length + 1);
    if (!buffer) {
        fclose(file);
        return NULL;
    }
    
    fread(buffer, 1, length, file);
    buffer[length] = '\0';
    fclose(file);
    return buffer;
}

void trim_string(char* str) {
    char* end = str + strlen(str) - 1;
    while (end > str && (*end == '\n' || *end == '\r' || *end == ' ')) {
        *end = '\0';
        end--;
    }
}

int test_part1_example() {
    char* input = read_file("../Inputs/Day01/example.txt");
    if (!input) {
        printf("SKIP: test_part1_example - input file not found\n");
        return 0;
    }
    
    char* expected = read_file("test_data/Day01/part1.example.expected.txt");
    if (!expected) {
        printf("SKIP: test_part1_example - expected file not found\n");
        free(input);
        return 0;
    }
    
    trim_string(input);
    trim_string(expected);
    
    char* result = solve_part1_day01(input);
    int passed = (result && strcmp(result, expected) == 0);
    
    if (!passed) {
        printf("FAIL: test_part1_example\n");
        printf("  Expected: %s\n", expected);
        printf("  Got:      %s\n", result ? result : "(null)");
    } else {
        printf("PASS: test_part1_example\n");
    }
    
    free(input);
    free(expected);
    if (result) free(result);
    return passed ? 1 : 0;
}

int test_part2_example() {
    char* input = read_file("../Inputs/Day01/example.txt");
    if (!input) {
        printf("SKIP: test_part2_example - input file not found\n");
        return 0;
    }
    
    char* expected = read_file("test_data/Day01/part2.example.expected.txt");
    if (!expected) {
        printf("SKIP: test_part2_example - expected file not found\n");
        free(input);
        return 0;
    }
    
    trim_string(input);
    trim_string(expected);
    
    char* result = solve_part2_day01(input);
    int passed = (result && strcmp(result, expected) == 0);
    
    if (!passed) {
        printf("FAIL: test_part2_example\n");
        printf("  Expected: %s\n", expected);
        printf("  Got:      %s\n", result ? result : "(null)");
    } else {
        printf("PASS: test_part2_example\n");
    }
    
    free(input);
    free(expected);
    if (result) free(result);
    return passed ? 1 : 0;
}

#ifdef TEST_MODE
int main() {
    int passed = 0;
    int total = 0;
    
    total++;
    passed += test_part1_example();
    
    total++;
    passed += test_part2_example();
    
    printf("\nTests: %d/%d passed\n", passed, total);
    return (passed == total) ? 0 : 1;
}
#endif
"@
            ".gitignore" = @"
*.o
*.exe
advent-of-code
test-runner
"@
        }
        DirectoryStructure = @("src/days", "tests", "tests/test_data/Day01")
    }
    
    cpp = @{
        Name = "C++"
        ConfigFile = "Makefile"
        RunCommand = 'make run DAY=<day> PART=<part> [EXAMPLE=1]'
        TestCommand = "make test"
        ExtraFiles = @{
            "Makefile" = @"
CXX = g++
CXXFLAGS = -Wall -Wextra -std=c++17 -g
SRC_DIR = src/days
TEST_DIR = tests
TARGET = advent-of-code
TEST_TARGET = test-runner

SRCS = `$(wildcard `$(SRC_DIR)/*.cpp) src/main.cpp
TEST_SRCS = `$(wildcard `$(TEST_DIR)/*.cpp) `$(SRCS)

.PHONY: all clean run test

all: `$(TARGET)

`$(TARGET): `$(SRCS)
	`$(CXX) `$(CXXFLAGS) -o `$(TARGET) `$(SRCS)

run: `$(TARGET)
	@if [ -z "`$(DAY)" ] || [ -z "`$(PART)" ]; then \
		echo "Usage: make run DAY=<day> PART=<part> [EXAMPLE=1]"; \
		exit 1; \
	fi
	@if [ "`$(EXAMPLE)" = "1" ]; then \
		./`$(TARGET) `$(DAY) `$(PART) example; \
	else \
		./`$(TARGET) `$(DAY) `$(PART); \
	fi

test: `$(TEST_TARGET)
	./`$(TEST_TARGET)

`$(TEST_TARGET): `$(TEST_SRCS)
	`$(CXX) `$(CXXFLAGS) -o `$(TEST_TARGET) `$(TEST_SRCS) -DTEST_MODE

clean:
	rm -f `$(TARGET) `$(TEST_TARGET)

"@
            "src/main.cpp" = @"
#include <iostream>
#include <fstream>
#include <string>
#include <sstream>
#include <map>
#include <functional>

// Forward declarations
std::string solve_part1_day01(const std::string& input);
std::string solve_part2_day01(const std::string& input);

std::string read_file(const std::string& path) {
    std::ifstream file(path);
    if (!file.is_open()) {
        return "";
    }
    
    std::stringstream buffer;
    buffer << file.rdbuf();
    std::string content = buffer.str();
    
    // Remove trailing whitespace
    while (!content.empty() && (content.back() == '\n' || content.back() == '\r' || content.back() == ' ')) {
        content.pop_back();
    }
    
    return content;
}

int main(int argc, char* argv[]) {
    if (argc < 3) {
        std::cout << "Usage: " << argv[0] << " <day> <part> [example]" << std::endl;
        std::cout << "  day: Day number (1-25)" << std::endl;
        std::cout << "  part: Part number (1 or 2)" << std::endl;
        std::cout << "  example: Optional flag to use example input" << std::endl;
        return 1;
    }

    int day = std::stoi(argv[1]);
    int part = std::stoi(argv[2]);
    bool use_example = argc > 3 && std::string(argv[3]) == "example";

    std::string input_path = "Inputs/Day" + (day < 10 ? "0" : "") + std::to_string(day) + 
                            "/" + (use_example ? "example" : "input") + ".txt";

    std::string input = read_file(input_path);
    if (input.empty()) {
        std::cerr << "Error: Could not read input file: " << input_path << std::endl;
        return 1;
    }

    std::string result;
    if (day == 1) {
        result = part == 1 ? solve_part1_day01(input) : solve_part2_day01(input);
    } else {
        std::cerr << "Error: Day" << (day < 10 ? "0" : "") << day << " not implemented yet" << std::endl;
        return 1;
    }

    std::cout << "Day " << day << ", Part " << part << ": " << result << std::endl;
    return 0;
}
"@
            "src/days/day01.cpp" = @"
#include <string>

std::string solve_part1_day01(const std::string& input) {
    // TODO: Implement Part 1 solution
    return "0";
}

std::string solve_part2_day01(const std::string& input) {
    // TODO: Implement Part 2 solution
    return "0";
}
"@
            "src/days/day01.h" = @"
#ifndef DAY01_H
#define DAY01_H

#include <string>

std::string solve_part1_day01(const std::string& input);
std::string solve_part2_day01(const std::string& input);

#endif
"@
            "tests/day01_test.cpp" = @"
#include <iostream>
#include <fstream>
#include <string>
#include <sstream>
#include "../src/days/day01.h"

std::string read_file(const std::string& path) {
    std::ifstream file(path);
    if (!file.is_open()) {
        return "";
    }
    
    std::stringstream buffer;
    buffer << file.rdbuf();
    std::string content = buffer.str();
    
    // Remove trailing whitespace
    while (!content.empty() && (content.back() == '\n' || content.back() == '\r' || content.back() == ' ')) {
        content.pop_back();
    }
    
    return content;
}

bool test_part1_example() {
    std::string input = read_file("../Inputs/Day01/example.txt");
    if (input.empty()) {
        std::cout << "SKIP: test_part1_example - input file not found" << std::endl;
        return true; // Skip, don't fail
    }
    
    std::string expected = read_file("test_data/Day01/part1.example.expected.txt");
    if (expected.empty()) {
        std::cout << "SKIP: test_part1_example - expected file not found" << std::endl;
        return true; // Skip, don't fail
    }
    
    std::string result = solve_part1_day01(input);
    bool passed = (result == expected);
    
    if (!passed) {
        std::cout << "FAIL: test_part1_example" << std::endl;
        std::cout << "  Expected: " << expected << std::endl;
        std::cout << "  Got:      " << result << std::endl;
    } else {
        std::cout << "PASS: test_part1_example" << std::endl;
    }
    
    return passed;
}

bool test_part2_example() {
    std::string input = read_file("../Inputs/Day01/example.txt");
    if (input.empty()) {
        std::cout << "SKIP: test_part2_example - input file not found" << std::endl;
        return true; // Skip, don't fail
    }
    
    std::string expected = read_file("test_data/Day01/part2.example.expected.txt");
    if (expected.empty()) {
        std::cout << "SKIP: test_part2_example - expected file not found" << std::endl;
        return true; // Skip, don't fail
    }
    
    std::string result = solve_part2_day01(input);
    bool passed = (result == expected);
    
    if (!passed) {
        std::cout << "FAIL: test_part2_example" << std::endl;
        std::cout << "  Expected: " << expected << std::endl;
        std::cout << "  Got:      " << result << std::endl;
    } else {
        std::cout << "PASS: test_part2_example" << std::endl;
    }
    
    return passed;
}

#ifdef TEST_MODE
int main() {
    int passed = 0;
    int total = 0;
    
    total++;
    if (test_part1_example()) passed++;
    
    total++;
    if (test_part2_example()) passed++;
    
    std::cout << std::endl << "Tests: " << passed << "/" << total << " passed" << std::endl;
    return (passed == total) ? 0 : 1;
}
#endif
"@
            ".gitignore" = @"
*.o
*.exe
advent-of-code
test-runner
"@
        }
        DirectoryStructure = @("src/days", "tests", "tests/test_data/Day01")
    }
    
    java = @{
        Name = "Java"
        ConfigFile = "pom.xml"
        RunCommand = 'mvn exec:java -Dexec.args="<day> <part> [example]"'
        TestCommand = "mvn test"
        ExtraFiles = @{
            "pom.xml" = @"
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <groupId>com.adventofcode</groupId>
    <artifactId>advent-of-code-$Year</artifactId>
    <version>1.0.0</version>
    
    <properties>
        <maven.compiler.source>17</maven.compiler.source>
        <maven.compiler.target>17</maven.compiler.target>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <junit.version>5.10.0</junit.version>
    </properties>
    
    <dependencies>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>`${junit.version}</version>
            <scope>test</scope>
        </dependency>
    </dependencies>
    
    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.11.0</version>
                <configuration>
                    <source>17</source>
                    <target>17</target>
                </configuration>
            </plugin>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-surefire-plugin</artifactId>
                <version>3.1.2</version>
            </plugin>
            <plugin>
                <groupId>org.codehaus.mojo</groupId>
                <artifactId>exec-maven-plugin</artifactId>
                <version>3.1.0</version>
                <configuration>
                    <mainClass>Main</mainClass>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
"@
            "src/main/java/Main.java" = @"
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.HashMap;
import java.util.Map;
import java.util.function.Function;

public class Main {
    private static final Map<Integer, Day> days = new HashMap<>();
    
    static {
        days.put(1, new Day01());
    }
    
    public static void main(String[] args) {
        if (args.length < 2) {
            System.out.println("Usage: mvn exec:java -Dexec.args=\"<day> <part> [example]\"");
            System.out.println("  day: Day number (1-25)");
            System.out.println("  part: Part number (1 or 2)");
            System.out.println("  example: Optional flag to use example input");
            return;
        }

        int day = Integer.parseInt(args[0]);
        int part = Integer.parseInt(args[1]);
        boolean useExample = args.length > 2 && args[2].toLowerCase().equals("example");

        String dayStr = String.format("%02d", day);
        String inputFile = "Inputs/Day" + dayStr + "/" + (useExample ? "example" : "input") + ".txt";

        try {
            String input = Files.readString(Paths.get(inputFile)).trim();

            Day dayInstance = days.get(day);
            if (dayInstance == null) {
                System.err.println("Error: Day" + dayStr + " not implemented yet. Create src/main/java/Day" + dayStr + ".java first.");
                return;
            }

            String result = part == 1 ? dayInstance.solvePart1(input) : dayInstance.solvePart2(input);
            System.out.println("Day " + day + ", Part " + part + ": " + result);
        } catch (IOException e) {
            System.err.println("Error reading input file: " + e.getMessage());
        }
    }
}

interface Day {
    String solvePart1(String input);
    String solvePart2(String input);
}
"@
            "src/main/java/Day01.java" = @"
public class Day01 implements Day {
    @Override
    public String solvePart1(String input) {
        // TODO: Implement Part 1 solution
        return "0";
    }

    @Override
    public String solvePart2(String input) {
        // TODO: Implement Part 2 solution
        return "0";
    }
}
"@
            "src/test/java/Day01Test.java" = @"
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.BeforeAll;
import static org.junit.jupiter.api.Assertions.assertEquals;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;

public class Day01Test {
    private static Day01 day;
    private static String part1Input;
    private static String part1Expected;
    private static String part2Input;
    private static String part2Expected;
    
    @BeforeAll
    public static void setUp() throws IOException {
        day = new Day01();
        String testDataDir = "src/test/resources/test_data/Day01";
        part1Input = Files.readString(Paths.get(testDataDir + "/part1.example.input.txt")).trim();
        part1Expected = Files.readString(Paths.get(testDataDir + "/part1.example.expected.txt")).trim();
        part2Input = Files.readString(Paths.get(testDataDir + "/part2.example.input.txt")).trim();
        part2Expected = Files.readString(Paths.get(testDataDir + "/part2.example.expected.txt")).trim();
    }
    
    @Test
    public void testPart1Example() {
        String result = day.solvePart1(part1Input);
        assertEquals(part1Expected, result);
    }
    
    @Test
    public void testPart2Example() {
        String result = day.solvePart2(part2Input);
        assertEquals(part2Expected, result);
    }
}
"@
            ".gitignore" = @"
target/
*.class
.idea/
*.iml
"@
        }
        DirectoryStructure = @("src/main/java", "src/test/java", "src/test/resources/test_data/Day01")
    }
    
    go = @{
        Name = "Go"
        ConfigFile = "go.mod"
        RunCommand = 'go run cmd/main.go <day> <part> [example]'
        TestCommand = "go test ./..."
        ExtraFiles = @{
            "go.mod" = @"
module advent-of-code-$Year

go 1.21
"@
            "cmd/main.go" = @"
package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
	
	"advent-of-code-$Year/days"
)

func main() {
	if len(os.Args) < 3 {
		fmt.Println("Usage: go run cmd/main.go <day> <part> [example]")
		fmt.Println("  day: Day number (1-25)")
		fmt.Println("  part: Part number (1 or 2)")
		fmt.Println("  example: Optional flag to use example input")
		return
	}

	day, _ := strconv.Atoi(os.Args[1])
	part, _ := strconv.Atoi(os.Args[2])
	useExample := len(os.Args) > 3 && strings.ToLower(os.Args[3]) == "example"

	dayStr := fmt.Sprintf("%02d", day)
	inputFile := fmt.Sprintf("Inputs/Day%s/%s.txt", dayStr, map[bool]string{true: "example", false: "input"}[useExample])

	inputBytes, err := os.ReadFile(inputFile)
	if err != nil {
		fmt.Fprintf(os.Stderr, "Error reading input file: %v\n", err)
		return
	}

	input := strings.TrimSpace(string(inputBytes))

	var result string
	switch day {
	case 1:
		if part == 1 {
			result = days.SolvePart1Day01(input)
		} else {
			result = days.SolvePart2Day01(input)
		}
	default:
		fmt.Fprintf(os.Stderr, "Error: Day%s not implemented yet\n", dayStr)
		return
	}

	fmt.Printf("Day %d, Part %d: %s\n", day, part, result)
}
"@
            "days/day01.go" = @"
package days

func SolvePart1Day01(input string) string {
	// TODO: Implement Part 1 solution
	return "0"
}

func SolvePart2Day01(input string) string {
	// TODO: Implement Part 2 solution
	return "0"
}
"@
            "days/day01_test.go" = @"
package days

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestPart1Day01Example(t *testing.T) {
	testDataDir := filepath.Join("..", "tests", "test_data", "Day01")
	inputFile := filepath.Join(testDataDir, "part1.example.input.txt")
	expectedFile := filepath.Join(testDataDir, "part1.example.expected.txt")

	inputBytes, err := os.ReadFile(inputFile)
	if err != nil {
		t.Skip("Test data files not found")
	}

	expectedBytes, err := os.ReadFile(expectedFile)
	if err != nil {
		t.Skip("Test data files not found")
	}

	input := strings.TrimSpace(string(inputBytes))
	expected := strings.TrimSpace(string(expectedBytes))

	result := SolvePart1Day01(input)
	if result != expected {
		t.Errorf("Part 1: expected %s, got %s", expected, result)
	}
}

func TestPart2Day01Example(t *testing.T) {
	testDataDir := filepath.Join("..", "tests", "test_data", "Day01")
	inputFile := filepath.Join(testDataDir, "part2.example.input.txt")
	expectedFile := filepath.Join(testDataDir, "part2.example.expected.txt")

	inputBytes, err := os.ReadFile(inputFile)
	if err != nil {
		t.Skip("Test data files not found")
	}

	expectedBytes, err := os.ReadFile(expectedFile)
	if err != nil {
		t.Skip("Test data files not found")
	}

	input := strings.TrimSpace(string(inputBytes))
	expected := strings.TrimSpace(string(expectedBytes))

	result := SolvePart2Day01(input)
	if result != expected {
		t.Errorf("Part 2: expected %s, got %s", expected, result)
	}
}
"@
            ".gitignore" = @"
*.exe
*.exe~
*.dll
*.so
*.dylib
*.test
*.out
go.work
"@
        }
        DirectoryStructure = @("days", "cmd", "tests/test_data/Day01")
    }
}

# Get configuration for selected language
$config = $languageConfigs[$Language.ToLower()]

if (-not $config) {
    Write-Error "Unknown language: $Language"
    exit 1
}

Write-Host "Setting up $($config.Name) project structure..." -ForegroundColor Cyan

# Replace $Year placeholder in directory structure
$resolvedDirs = @()
foreach ($dir in $config.DirectoryStructure) {
    $resolvedDirs += $dir -replace '\$Year', $Year
}

# Create directory structure
foreach ($dir in $resolvedDirs) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "  Created directory: $dir" -ForegroundColor Green
    }
}

# Create all files
foreach ($filePath in $config.ExtraFiles.Keys) {
    $content = $config.ExtraFiles[$filePath]
    
    # Replace $Year placeholder if present
    $content = $content -replace '\$Year', $Year
    
    # Ensure parent directories exist
    $parentDir = Split-Path -Parent $filePath
    if ($parentDir -and -not (Test-Path $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }
    
    # Write file
    [System.IO.File]::WriteAllText($filePath, $content, [System.Text.Encoding]::UTF8)
    Write-Host "  Created: $filePath" -ForegroundColor Green
}

# Create empty test data files for Day01
$testDataDirs = $resolvedDirs | Where-Object { $_ -like "*test_data*" -or $_ -like "*TestData*" }
foreach ($testDataDir in $testDataDirs) {
    $part1Input = Join-Path $testDataDir "part1.example.input.txt"
    $part1Expected = Join-Path $testDataDir "part1.example.expected.txt"
    $part2Input = Join-Path $testDataDir "part2.example.input.txt"
    $part2Expected = Join-Path $testDataDir "part2.example.expected.txt"
    
    if (-not (Test-Path $part1Input)) {
        "" | Out-File -FilePath $part1Input -Encoding utf8 -NoNewline
        Write-Host "  Created: $part1Input" -ForegroundColor Green
    }
    if (-not (Test-Path $part1Expected)) {
        "" | Out-File -FilePath $part1Expected -Encoding utf8 -NoNewline
        Write-Host "  Created: $part1Expected" -ForegroundColor Green
    }
    if (-not (Test-Path $part2Input)) {
        "" | Out-File -FilePath $part2Input -Encoding utf8 -NoNewline
        Write-Host "  Created: $part2Input" -ForegroundColor Green
    }
    if (-not (Test-Path $part2Expected)) {
        "" | Out-File -FilePath $part2Expected -Encoding utf8 -NoNewline
        Write-Host "  Created: $part2Expected" -ForegroundColor Green
    }
}

# Create README for the language
$readmeContent = @"
# $($config.Name) Setup

This directory contains the $($config.Name) implementation for Advent of Code $Year.

## Structure

- Day solutions: `Days/DayXX.*` (or `days/dayXX.*` or `src/days/dayXX.*` depending on language)
- Main entry point: Runs specific day/part solutions
- Test files: Organized by day
- Test data: `tests/test_data/DayXX/` (or language-specific test data location)

## Running Solutions

To run a solution:
```bash
$($config.RunCommand)
```

Examples:
- Run Day 1, Part 1: `dotnet run 1 1` (.NET) or `npm start -- 1 1` (JS/TS) or `python src/main.py 1 1` (Python)
- Run Day 1, Part 1 with example: `dotnet run 1 1 example` (.NET) or `npm start -- 1 1 example` (JS/TS)

## Running Tests

To run tests:
```bash
$($config.TestCommand)
```

## Adding a New Day

1. Copy the Day01 template file to create DayXX
2. Update the main entry point to register the new day
3. Create test files for the new day
4. Add test data files in the test data directory

## Notes

- Input files are located in `../Inputs/DayX/`
- Example inputs are in `../Inputs/DayX/example.txt`
- Problem descriptions are in `../Notes/DayX/`
- Test data files should be populated with example inputs and expected outputs from the puzzle description
"@

$readmePath = "$($Language.ToLower())-README.md"
[System.IO.File]::WriteAllText($readmePath, $readmeContent, [System.Text.Encoding]::UTF8)
Write-Host "  Created: $readmePath" -ForegroundColor Green

Write-Host "`nSetup complete!" -ForegroundColor Green
Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host "  1. Review the generated files in the project structure" -ForegroundColor Yellow
Write-Host "  2. Implement Day01 solutions in the Days directory" -ForegroundColor Yellow
Write-Host "  3. Add example input and expected output to test data files" -ForegroundColor Yellow
Write-Host "  4. Enable tests (remove Skip/ignore attributes)" -ForegroundColor Yellow
Write-Host "  5. Run tests: $($config.TestCommand)" -ForegroundColor Yellow
Write-Host "  6. Run solution: $($config.RunCommand)" -ForegroundColor Yellow

# Language-specific next steps
switch ($Language.ToLower()) {
    "javascript" {
        Write-Host "`nDon't forget to install dependencies:" -ForegroundColor Cyan
        Write-Host "  npm install" -ForegroundColor Yellow
    }
    "typescript" {
        Write-Host "`nDon't forget to install dependencies:" -ForegroundColor Cyan
        Write-Host "  npm install" -ForegroundColor Yellow
    }
    "python" {
        Write-Host "`nConsider creating a virtual environment:" -ForegroundColor Cyan
        Write-Host "  python -m venv venv" -ForegroundColor Yellow
        Write-Host "  .\venv\Scripts\Activate.ps1  # Windows PowerShell" -ForegroundColor Yellow
        Write-Host "  pip install -r requirements.txt" -ForegroundColor Yellow
    }
    "rust" {
        Write-Host "`nThe project is ready to use with Cargo!" -ForegroundColor Cyan
    }
    "dotnet" {
        Write-Host "`nThe project is ready to use with .NET SDK!" -ForegroundColor Cyan
    }
    "java" {
        Write-Host "`nDon't forget to install dependencies:" -ForegroundColor Cyan
        Write-Host "  mvn install" -ForegroundColor Yellow
    }
    "go" {
        Write-Host "`nDon't forget to initialize Go modules:" -ForegroundColor Cyan
        Write-Host "  go mod tidy" -ForegroundColor Yellow
    }
}

