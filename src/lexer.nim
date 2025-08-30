import
  std/options,
  std/tables,
  std/strformat,
  std/strutils
import general

type
  TokenTypes* = enum none, ident, symbol, string, number, braceOpen, braceClose, print

  Token* = object
    kind: TokenTypes
    lit: string
    col, ln: int

  Lexer* = object
    text: string
    idx, col, ln: int
    ch: Option[char]

let charToTokenType = newTable([
  ('{', TokenTypes.braceOpen),
  ('}', TokenTypes.braceClose),
  ('=', TokenTypes.print),
])

func isIdentChar(ch: char): bool =
  ch.isAlphaNumeric() or ch == '_' or ch == '-'

func initToken*(kind: TokenTypes, lit: string, col, ln: int): Token =
  Token(kind: kind, lit: lit, col: col, ln: ln)

func tokentype*(self: Token): TokenTypes =
  self.kind

func literal*(self: Token): string =
  self.lit

func fmtLiteral*(self: Token): string =
  case self.kind:
  of TokenTypes.symbol:
    "/" & self.lit
  of TokenTypes.string:
    "\"" & self.lit & "\""
  else:
    self.lit

func line*(self: Token): int =
  self.ln

func efmt*(self: Token, msg: string): string =
  fmt"Error on line {self.ln}, col {self.col}: " & msg

func createCtx*(self: Token, tokens: string): string =
  fmt"(line {self.ln}, col {self.col}) {tokens}"

func `==`*(a: Token, b: TokenTypes): bool =
  a.kind == b

func `==`*(a: Token, b: string): bool =
  a.lit == b

func `$`*(self: Token): string =
  "{" & fmt"{self.kind} `{self.lit}` {self.col} {self.ln}" & "}"

func advance(self: var Lexer); # Nim, you're a modern compiled language, how is this an issue

func initLexer*(text: string): Lexer =
  var l = Lexer(text: text, idx: -1, col: 1, ln: 1, ch: options.none[char]())
  l.advance()
  l

func error(self: Lexer, msg: string) =
  raise newException(PostScriptError, fmt"Error on line {self.ln}, col {self.col}: {msg}")

func advance(self: var Lexer) =
  self.idx += 1
  self.col += 1

  self.ch = if self.idx < self.text.len(): some(self.text[self.idx]) else: options.none[char]()

  if self.ch.get('\0') == '\n':
    self.ln += 1
    self.col = 1

func peek(self: Lexer): Option[char] =
  if self.idx + 1 < self.text.len(): some(self.text[self.idx + 1]) else: options.none[char]()

func collectString(self: var Lexer): Token =
  let
    startCol = self.col
    startLn = self.ln

  var lit = ""

  self.advance()

  while not self.ch.isNone() and self.ch.get('\0') != ')':
    lit &= $self.ch.get()
    self.advance()

  if self.ch.get('\0') != ')':
    self.error("Unterminated string literal")

  self.advance()

  initToken(TokenTypes.string, lit, startCol, startLn)

func collectNumber(self: var Lexer, neg: bool = false): Token =
  let
    startCol = self.col
    startLn = self.ln

  var
    dot = false
    lit = ""

  if neg:
    lit &= "-"

  while self.ch.get('\0').isDigit() or self.ch.get('\0') == '.':
    let ch = self.ch.get()

    if ch == '.':
      if dot:
        break
      dot = true

    lit &= $ch
    self.advance()

  initToken(TokenTypes.number, lit, startCol, startLn)

func collectIdent(self: var Lexer, kind: TokenTypes = TokenTypes.ident, adv: bool = false): Token =
  let
    startCol = self.col
    startLn = self.ln

  var lit = ""

  if adv:
    self.advance()

  while self.ch.get('\0').isIdentChar():
    lit &= $self.ch.get()
    self.advance()

  initToken(kind, lit, startCol, startLn)

proc lex*(self: var Lexer): seq[Token] =
  var tokens: seq[Token]

  while not self.ch.isNone():
    let ch = self.ch.get()

    if ch.isSpaceAscii():
      while self.ch.get('\0').isSpaceAscii():
        self.advance()
    elif ch == '%':
      while self.ch.get('\0') != '\n':
        self.advance()
    elif charToTokenType.hasKey(ch):
      tokens.add(initToken(charToTokenType[ch], $ch, self.col, self.ln))
      self.advance()
    elif ch == '(':
      tokens.add(self.collectString())
    elif ch.isDigit():
      tokens.add(self.collectNumber())
    elif ch == '-' and self.peek().get('\0').isDigit():
      tokens.add(self.collectNumber())
    elif ch.isIdentChar():
      tokens.add(self.collectIdent())
    elif ch == '/' and self.peek().get('\0').isIdentChar():
      tokens.add(self.collectIdent(TokenTypes.symbol, true))
    else:
      self.error(fmt"Illegal character '{ch}'")

  tokens
