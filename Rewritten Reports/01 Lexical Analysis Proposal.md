# Seed: Lexical Analysis and Project Proposal

## 1. Objective

Build a small language using Flex for tokens, Bison for grammar, and C actions for calculations and file output. Seed follows the lab examples and simplified project rules.

## 2. Language Overview

Seed supports declarations, assignments, arithmetic, comparisons and numeric output. Variables are single letters, a-z; the numeric type is `num`.

Keywords: `num` declares, `print` displays, `if` and `else` form conditions, and `while` and `for` form loops. Controls are checked, not executed; no jump code or custom execution stack is needed.

## 3. Proposed Syntax

```text
num a,b;
a=18; b=5;
print((a+b)/2);
if(a>b) print(a); else print(b);
while(a>0) print(a);
for(a=0;a<3;a=a+1) print(a);
```

Simple statements end with semicolons. Each control body has one print statement without braces. Else-if chains are allowed; nested controls and multiple body statements are not.

## 4. Tokens and Lexical Rules

| Input | Token/value |
|---|---|
| Keywords | NUM, PRINT, IF, ELSE, WHILE, FOR |
| `[a-z]` | ID, index 0-25 |
| `[0-9]+` or `[0-9]+[.][0-9]+` | NUMBER, converted value |
| `<= >= == !=` | LE, GE, EQ, NE |
| `+ - * / < > = ( ) , ;` | Character token |
| Unsupported words or characters | INVALID |

The word pattern is `[A-Za-z_][A-Za-z_0-9]*`. Keyword rules come first; longest matching rejects `printer` as one word. Whitespace `[ \t\r\n]+` and comments (`//`, `/*...*/`) are skipped. Unclosed comments are errors. Decimals need digits on both sides; `.5`, `5.` and scientific notation are unsupported.

## 5. Planned Processing

For `a=18;`, Flex returns `ID(0), '=', NUMBER(18), ';'`. Bison will use `sym[26]` for values and `visited[26]` for declarations. Declared values start at zero. Top-level assignments and prints execute; separate syntax-only rules prevent controls from changing values or printing branch results.

## 6. Scope and Expected Checks

Check syntax, undeclared variables, duplicate declarations and division by zero in evaluated expressions. Recognize if/else-if/else, while and for without execution.

No strings, language arrays, functions, constants, extra types, logical operators, input commands, switch, type conversion or running loops.

## References

1. Compiler Lab Flex slides and examples.
2. Compiler Lab Bison slides and calculator examples.
3. GNU Flex and Bison manuals.
