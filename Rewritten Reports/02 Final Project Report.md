# Seed: A Small Language Using Flex and Bison

## 1. Introduction

Seed uses English keywords and the lab's Flex/Bison approach. Flex returns tokens; Bison checks grammar; C actions process statements. Input comes from `input.txt`, and results go to `output.txt`.

## 2. Language Features

`num a,b;` declares single-letter variables, stored as doubles and initialized to zero. `a=18;` assigns a value; `print(a);` displays it. Division can produce decimals.

Arithmetic: `+ - * /`, parentheses and unary minus. Comparisons: `< > <= >= == !=`, producing 1 or 0. Unary minus binds highest, then multiplication/division, addition/subtraction, and comparisons. Binary arithmetic is left-associative.

If/else-if/else, while and for are syntax-only: conditions, bodies and loop assignments do not execute. Each valid control produces a recognition message. Bodies contain one print statement; no braces or nested controls.

## 3. Files

`seed.l`: scanner; `seed.y`: grammar/actions; `input.txt`: source program; `output.txt`: results; `build.ps1`: build/run script. The optional lexical demo (`lexical_demo.c`, `lexical-demo.ps1`) is archived separately.

## 4. Lexical Analysis

Keywords: `num`, `print`, `if`, `else`, `while`, `for`.

```text
Variable: [a-z]
Integer:  [0-9]+
Decimal:  [0-9]+[.][0-9]+
```

`yytext[0]-'a'` gives a variable index; `atof()` converts a number. Bison uses double semantic values: ID carries an index, NUMBER carries its value. Indices are cast to int for array access.

Keywords precede the unsupported-word rule. Longest matching rejects `iffy` as one word. Whitespace and comments are skipped. Two-character comparisons return named tokens; other symbols return character tokens.

## 5. Context-Free Grammar

ID and NUMBER are tokens; quoted symbols are literals; empty means no input. Here `op` abbreviates any listed operator; each represents a separate production in the source.

```text
program -> statements
statements -> statement | statements statement
statement -> NUM names ';' | ID '=' expr ';'
           | PRINT '(' expr ')' ';' | if_stmt
           | WHILE '(' check_expr ')' print_body
           | FOR '(' check_assign ';' check_expr ';'
                     check_assign ')' print_body
names -> ID | names ',' ID
if_stmt -> IF '(' check_expr ')' print_body else_part
else_part -> empty | ELSE print_body | ELSE if_stmt
print_body -> PRINT '(' check_expr ')' ';'
check_assign -> ID '=' check_expr
expr -> NUMBER | ID | '(' expr ')' | '-' expr
      | expr op expr
check_expr -> NUMBER | ID | '(' check_expr ')'
            | '-' check_expr | check_expr op check_expr
op: '+' '-' '*' '/' '<' '>' LE GE EQ NE
```

Precedence and associativity set calculation order. Unparenthesized chained comparisons are rejected.

## 6. Parsing and Semantic Actions

`main()` opens the files and calls `yyparse()`, which requests tokens from `yylex()`. In `expr '+' expr`, `$1` and `$3` are operands; `$$=$1+$3;` stores their sum.

`sym[26]` stores values; `visited[26]` marks declarations. Declarations reject duplicates and initialize values to zero. Assignments and output check declarations; evaluated division checks for zero divisors.

Controls use `check_expr` to check structure and declarations without calculating, so loop headers cannot change stored values.

For example, `a=18;` sends ID with index 0, an equals sign, NUMBER with value 18, and a semicolon to Bison. When the assignment rule is reduced, its action stores 18 in `sym[0]`. The assignment produces no output; a later print statement reads the stored value.

## 7. Sample Program and Actual Output

```text
num a,b,c;
a=18; b=5;
c=(a+b)/2;
print(c);
print(a>b);
if(a<b) print(a); else if(a==b) print(0); else print(b);
while(a>0) print(a);
for(a=0;a<3;a=a+1) print(a);
print(a);
```

Output:

```text
11.5
1
if syntax valid
while syntax valid
for syntax valid
18
```

The calculation gives 11.5; the comparison gives 1. Controls only produce recognition messages. The final value of a remains 18. This confirms that recognizing loop syntax does not run its initializer or body.

## 8. Error Handling and Limitations

Checks cover undeclared variables, duplicate declarations, evaluated division by zero, invalid tokens, bad syntax, unclosed comments and file-open errors. Processing stops at the first error; earlier output remains.

No strings, language arrays, functions, constants, extra types, input commands, logical operators, switch, executable controls or nested bodies. Fixed arrays and C actions are used; no machine code is generated.

## 9. Conclusion

Seed demonstrates scanning, parsing and simple calculation without an AST, intermediate-code array or custom evaluation stack.

## References

1. Compiler Lab Flex slides and examples.
2. Compiler Lab Bison slides and calculator examples.
3. GNU Flex and Bison manuals.
