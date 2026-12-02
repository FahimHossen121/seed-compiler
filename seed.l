%option noyywrap yylineno
%x COMMENT
%{
#include <stdio.h>
#include <stdlib.h>
#include "seed.tab.h"
void yyerror(const char *message);
%}
%%
"//"[^\n]*                 { /* Ignore a line comment. */ }
"/*"                       { BEGIN(COMMENT); }
<COMMENT>"*/"              { BEGIN(INITIAL); }
<COMMENT>(.|\n)            { /* Ignore a block-comment character. */ }
<COMMENT><<EOF>>           { yyerror("unclosed comment"); return INVALID; }

"num"                 { return NUM; }
"print"                  { return PRINT; }
"if"                    { return IF; }
"else"                   { return ELSE; }
"while"               { return WHILE; }
"for"                  { return FOR; }

[a-z]                      { yylval = yytext[0] - 'a'; return ID; }
[A-Za-z_][A-Za-z_0-9]*    { return INVALID; }
([0-9]+\.[0-9]+)|[0-9]+  { yylval = atof(yytext); return NUMBER; }

"<="                     { return LE; }
">="                     { return GE; }
"=="                     { return EQ; }
"!="                     { return NE; }
[ \t\r\n]+               { /* Ignore whitespace. */ }
[+*/()=,;<>-]              { return yytext[0]; }
.                          { return INVALID; }
%%
