%{
#include <stdio.h>
int yylex(void);
void yyerror(const char *message);
extern FILE *yyin;
extern int yylineno;
FILE *result;
double sym[26];
int visited[26];
int failed;

void yyerror(const char *message)
{
    if (!failed)
        fprintf(result, "Error at line %d: %s\n", yylineno, message);
    failed = 1;
}

int declared(int index)
{
    if (!visited[index]) {
        fprintf(result, "Error at line %d: %c is undeclared\n",
                yylineno, index + 'a');
        failed = 1;
        return 0;
    }
    return 1;
}
%}

%define api.value.type {double}
%token NUM PRINT IF ELSE WHILE FOR
%token ID NUMBER LE GE EQ NE INVALID
%nonassoc '<' '>' LE GE EQ NE
%left '+' '-'
%left '*' '/'
%precedence UMINUS

%%
program:
    statements
    ;

statements:
    statement
    | statements statement
    ;

statement:
      NUM names ';'
    | ID '=' expr ';'
      {
          if (!declared((int)$1)) YYABORT;
          sym[(int)$1] = $3;
      }
    | PRINT '(' expr ')' ';'
      {
          fprintf(result, "%.10g\n", $3);
      }
    | if_stmt
      {
          fprintf(result, "if syntax valid\n");
      }
    | WHILE '(' check_expr ')' print_body
      {
          fprintf(result, "while syntax valid\n");
      }
    | FOR '(' check_assign ';' check_expr ';' check_assign ')' print_body
      {
          fprintf(result, "for syntax valid\n");
      }
    ;

names:
      ID
      {
          if (visited[(int)$1]) {
              yyerror("duplicate declaration");
              YYABORT;
          }
          visited[(int)$1] = 1;
          sym[(int)$1] = 0;
      }
    | names ',' ID
      {
          if (visited[(int)$3]) {
              yyerror("duplicate declaration");
              YYABORT;
          }
          visited[(int)$3] = 1;
          sym[(int)$3] = 0;
      }
    ;

expr:
      NUMBER                    { $$ = $1; }
    | ID                        { if (!declared((int)$1)) YYABORT; $$ = sym[(int)$1]; }
    | '(' expr ')'              { $$ = $2; }
    | '-' expr %prec UMINUS     { $$ = -$2; }
    | expr '+' expr             { $$ = $1 + $3; }
    | expr '-' expr             { $$ = $1 - $3; }
    | expr '*' expr             { $$ = $1 * $3; }
    | expr '/' expr
      {
          if ($3 == 0) {
              yyerror("division by zero");
              YYABORT;
          }
          $$ = $1 / $3;
      }
    | expr '<' expr             { $$ = $1 < $3; }
    | expr '>' expr             { $$ = $1 > $3; }
    | expr LE expr              { $$ = $1 <= $3; }
    | expr GE expr              { $$ = $1 >= $3; }
    | expr EQ expr              { $$ = $1 == $3; }
    | expr NE expr              { $$ = $1 != $3; }
    ;

/* These rules check control expressions without calculating them. */
if_stmt:
      IF '(' check_expr ')' print_body else_part
    ;

else_part:
      %empty
    | ELSE print_body
    | ELSE if_stmt
    ;

print_body:
      PRINT '(' check_expr ')' ';'
    ;

check_assign:
      ID '=' check_expr
      {
          if (!declared((int)$1)) YYABORT;
      }
    ;

check_expr:
      NUMBER
    | ID                         { if (!declared((int)$1)) YYABORT; }
    | '(' check_expr ')'
    | '-' check_expr %prec UMINUS
    | check_expr '+' check_expr
    | check_expr '-' check_expr
    | check_expr '*' check_expr
    | check_expr '/' check_expr
    | check_expr '<' check_expr
    | check_expr '>' check_expr
    | check_expr LE check_expr
    | check_expr GE check_expr
    | check_expr EQ check_expr
    | check_expr NE check_expr
    ;

%%

int main(void)
{
    int status;

    result = fopen("output.txt", "w");
    if (!result) {
        perror("output.txt");
        return 1;
    }

    yyin = fopen("input.txt", "r");
    if (!yyin) {
        fprintf(result, "Error: cannot open input.txt\n");
        fclose(result);
        return 1;
    }

    status = yyparse();
    fclose(yyin);
    if (fclose(result) != 0) return 1;

    return status || failed;
}
