%{
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#define MAX_STR_LEN	100
#include "ada.tab.h"
int process_token(const char *text, const char *TokenType,
		  const char *TokenVal, const int TokenID); 
char *strnncpy(char *dst, const char *src, const int n);
char string_buf[MAX_STR_LEN];
int string_len = 0;

%}


%x COMMENT
%x STRING

%%

	/* usuwanie białych znaków */
[\n \t]+

		/* komentarze */
"--".*$
		
"--" { BEGIN COMMENT; /* Ustawienie stanu COMMENT */ }

<COMMENT>[^\n]*          {}
<COMMENT>\n              { BEGIN INITIAL; }

	/* stałe napisowe STRING_CONST */
	
\"[^\"]*\"    { return process_token(yytext, "STRING_CONST", yytext, STRING_CONST); }

	
\" {
    BEGIN STRING;
    string_len = 0;
    string_buf[0] = '\0';
    strcat(string_buf, "\"");
    string_len = 1;
}

<STRING>[^\"\n]+ {
    int l = strlen(yytext);
    strncat(string_buf, yytext, l);
    string_len += l;
}

<STRING>\"\" {
    string_buf[string_len++] = '"';
    string_buf[string_len] = '\0';
}

<STRING>\" {    
    strcat(string_buf, "\"");
    BEGIN INITIAL;
    return process_token(string_buf, "STRING_CONST", string_buf, STRING_CONST);
}

<STRING>\n {
    BEGIN INITIAL;
    fprintf(stderr, "Błąd: niezamknięty napis\n");
}

	/* stałe znakowe CHARACTER_CONST */

\'([^\'\n]|\'\')\' { return process_token(yytext, "CHARACTER_CONST", yytext, CHARACTER_CONST); }



	/* stałe całkowite INTEGER_CONST */
[0-9]+ { return process_token(yytext, "INTEGER_CONST ", yytext, INTEGER_CONST ); }

	/* stałe zmiennoprzecinkowe FLOAT_CONST */
[0-9]+\.[0-9]+([eE][+-]?[0-9]+)? { return process_token(yytext, "FLOAT_CONST ", yytext, FLOAT_CONST ); }


	/* słowa kluczowe KW_słowo */
with	{ return process_token(yytext, "KW_WITH", "", KW_WITH); }
use	{ return process_token(yytext, "KW_USE", "", KW_USE); }
procedure	{ return process_token(yytext, "KW_PROCEDURE", "", KW_PROCEDURE); }
constant	{ return process_token(yytext, "KW_CONSTANT", "", KW_CONSTANT); }
is	{ return process_token(yytext, "KW_IS", "", KW_IS); }
begin	{ return process_token(yytext, "KW_BEGIN", "", KW_BEGIN); }
end	{ return process_token(yytext, "KW_END", "", KW_END); }
for	{ return process_token(yytext, "KW_FOR", "", KW_FOR); }
in	{ return process_token(yytext, "KW_IN", "", KW_IN); }
range	{ return process_token(yytext, "KW_RANGE", "", KW_RANGE); }
loop	{ return process_token(yytext, "KW_LOOP", "", KW_LOOP); }
package	{ return process_token(yytext, "KW_PACKAGE", "", KW_PACKAGE); }
body	{ return process_token(yytext, "KW_BODY", "", KW_BODY); }
out	{ return process_token(yytext, "KW_OUT", "", KW_OUT); }
if	{ return process_token(yytext, "KW_IF", "", KW_IF); }
then	{ return process_token(yytext, "KW_THEN", "", KW_THEN); }
else	{ return process_token(yytext, "KW_ELSE", "", KW_ELSE); }
array	{ return process_token(yytext, "KW_ARRAY", "", KW_ARRAY); }
record	{ return process_token(yytext, "KW_RECORD", "", KW_RECORD); }
of	{ return process_token(yytext, "KW_OF", "", KW_OF); }
	/* identyfikatory */
	
[a-zA-Z_]+ { return process_token(yytext, "IDENT", yytext, IDENT); }

	/* operatory przypisania, zakresu, <=, >= */
"<="   { return process_token(yytext, "LE", "", LE); }
">="   { return process_token(yytext, "GE", "", GE); }
":="   { return process_token(yytext, "ASSIGN", "", ASSIGN ); }
".."    { return process_token(yytext, "RANGE", "", RANGE ); }	


	/* pozostałe znaki - identyfikatorem jest kod znaku */
"="   { return process_token(yytext, "=",  "", yytext[0]);  }
"<"    { return process_token(yytext, "<",  "", yytext[0]);  }
">"    { return process_token(yytext, ">",  "", yytext[0]);  }	
"," { return process_token(yytext, ",", "", yytext[0] ); }	
"(" { return process_token(yytext, "(", "", yytext[0] ); }
")" { return process_token(yytext, ")", "", yytext[0] ); }
"." { return process_token(yytext, ".", "", yytext[0] ); }
";" { return process_token(yytext, ";", "", yytext[0] ); }
"+" { return process_token(yytext, "+", "", yytext[0] ); }
"-" { return process_token(yytext, "-", "", yytext[0] ); }
"/" { return process_token(yytext, "/", "", yytext[0] ); }
"*" { return process_token(yytext, "*", "", yytext[0] ); }
":" { return process_token(yytext, ":", "", yytext[0] ); }
"'" { return process_token(yytext, "'", "", yytext[0] ); }



%%

int yywrap()
{
  return 1;
}

/* Nazwa:	strnncpy
 * Cel:		Kopiuje zadaną liczbę znaków napisu umieszczając na końcu
 *		znak o kodzie 0.
 * Parametry:	dst		- (o) napis, do którego ma nastąpić kopiowanie;
 *		src		- (i) napis, który ma być kopiowany;
 *		n		- (i) maksymalna liczba znaków do kopiowania.
 * Zwraca:	dst.
 * Uwagi:	strncpy nie umieszcza znaku o kodzie 0 za kopiowanym napisem.
 *		Napis docelowy musi mieć miejsce na dodatkowy n+1 znak.
 */
char *
strnncpy(char *dst, const char *src, const int n)
{
  if (n > 0) {
    strncpy(dst, src, n);
  }
  dst[n] = '\0';
  return dst;
}/*strnncpy*/

/* Nazwa:	process_token
 * Cel:		Wypisanie informacji o wykrytym elemencie i przekazanie
 *		tej informacji wyżej z ewentualną wartością elementu, jeśli
 *		takowa występuje.
 * Parametry:	text		- (i) tekst, do którego nastąpiło dopasowanie;
 *		TokenType	- (i) napis będący tekstową reprezentacją
 *					nazwy typu elementu;
 *		TokenVal	- (i) wartość elementu, o ile występuje;
 *		TokenID		- (i) identyfikator typu elementu zadeklarowany
 *					za pomocą dyrektywy %token
 *					w pliku ada.y.
 * Zwraca:	Identyfikator typu elementu (TokenID).
 * Uwagi:	Informacja o wykrytym elemencie zwracana jest
 *		w trzech kolumnach. W pierwszej wypisywany jest tekst,
 *		do którego nastąpiło dopasowanie, w drugiej - typ elementu,
 *		w trzeciej - wartość elementu (o ile występuje).
 */
int process_token(const char *text, const char *TokenType,
		  const char *TokenVal, const int TokenID)
{
  int l;
  printf("%-20.20s%-15s %s\n", text, TokenType, TokenVal);
  switch (TokenID) {

  case INTEGER_CONST:
    yylval.i = atoi(text); break;

  case FLOAT_CONST:
    yylval.d = atof(text); break;

  case IDENT:
    strncpy(yylval.s, text, MAX_STR_LEN); break;

  case STRING_CONST:
    l = strlen(text);
    strnncpy(yylval.s, text + 1, l - 2 <= MAX_STR_LEN ? l - 1 : MAX_STR_LEN);
    break;

  case CHARACTER_CONST:
    yylval.i = text[1]; break;

  }
  return(TokenID);
}
