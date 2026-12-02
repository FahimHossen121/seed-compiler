# Seed Compiler Lab Project

A small language processor using Flex, Bison and plain C. It supports single-letter numeric variables, declarations, assignments, arithmetic, comparisons and numeric output.

Conditions and loops are **syntax-only**: they are recognized without executing their headers or bodies.

## Requirements

Windows PowerShell, `win_bison`, `win_flex` and `gcc` on PATH.

## Run

Edit `input.txt`, then run from this folder:

```powershell
.\build.ps1
```

Results are written to `output.txt`. The script builds generated C and the executable in a temporary folder.

## Example

```text
num a;
a = 2 + 3 * 4;
print(a);
```

Output: `14`.

## Files

- `seed.l`: lexical rules.
- `seed.y`: grammar, checks and semantic actions.
- `input.txt`, `output.txt`: current demonstration input and output.
- `build.ps1`: build and run script.
- `Rewritten Reports`: lexical-analysis proposal and final report.

All variables use `double` storage and names `a` to `z`. Control bodies are single `print(...)` statements. Strings, functions, nested control bodies and executable loops are not supported.
