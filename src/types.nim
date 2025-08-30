import
  std/sugar,
  std/strutils,
  std/strformat
import
  general,
  typesbase,
  scope,
  stack,
  lexer

# the newPS* functions have PS in their names to avoid collisions with builtins

type
  Symbol* = ref object of PostScriptType
    value: string

  String* = ref object of PostScriptType
    value: string

  Number* = ref object of PostScriptType
    value: float

  PSNativeProc* = proc(sc: Scope, st: Stack)

  Function* = ref object of PostScriptType
    native: PSNativeProc
    tokens: seq[Token]
    args: seq[PostScriptTypes] = @[]
    isNativeF: bool = false

func unsOp(a: PostScriptType, op: string, b: PostScriptType): ref PostScriptError =
  newPSError(fmt"Unsupported types for operation '{op}': {a.kind} and {b.kind}")

func newPSSymbol*(name: string): Symbol =
  Symbol(kind: PostScriptTypes.symbol, value: name)

method copy*(self: Symbol): PostScriptType =
  self

method `$`*(self: Symbol): string =
  "/" & self.value

func newPSString*(value: string): String =
  String(kind: PostScriptTypes.string, value: value)

method copy*(self: String): PostScriptType =
  newPSString(self.value)

func `+`*(self: String, b: PostScriptType): PostScriptType =
  if b == PostScriptTypes.string:
    newPSString(self.value & String(b).value)
  else:
    raise unsOp(self, "+", b)

method `$`*(self: String): string =
  self.value

func newPSNumber*(value: float): Number =
  Number(kind: PostScriptTypes.number, value: value)

method copy*(self: Number): PostScriptType =
  newPSNumber(self.value)

func `+`*(self: Number, b: PostScriptType): PostScriptType =
  if b == PostScriptTypes.number:
    newPSNumber(self.value + Number(b).value)
  else:
    raise unsOp(self, "+", b)

func `-`*(self: Number, b: PostScriptType): PostScriptType =
  if b == PostScriptTypes.number:
    newPSNumber(self.value - Number(b).value)
  else:
    raise unsOp(self, "-", b)

func `*`*(self: Number, b: PostScriptType): PostScriptType =
  if b == PostScriptTypes.number:
    newPSNumber(self.value * Number(b).value)
  else:
    raise unsOp(self, "*", b)

func `/`*(self: Number, b: PostScriptType): PostScriptType =
  if b == PostScriptTypes.number:
    newPSNumber(self.value / Number(b).value)
  else:
    raise unsOp(self, "/", b)

func `==`*(self: Number, b: PostScriptType): PostScriptType =
  newPSNumber(0)

method `$`*(self: Number): string =
  $self.value

proc newPSFunction*(args: seq[PostScriptTypes], native: PSNativeProc): Function =
  Function(kind: PostScriptTypes.function, native: native, args: args, isNativeF: true)

proc newPSFunction*(args: seq[PostScriptTypes], tokens: seq[Token]): Function =
  Function(kind: PostScriptTypes.function, tokens: tokens, args: args)

proc newPSFunction*(args: seq[PostScriptTypes], text: string): Function =
  var lexer = initLexer(text)
  newPSFunction(args, lexer.lex())

method copy*(self: Function): PostScriptType =
  if self.isNativeF:
    newPSFunction(self.args, self.native)
  else:
    newPSFunction(self.args, self.tokens)

func isNative*(self: Function): bool =
  self.isNativeF

func getArgs*(self: Function): seq[PostScriptTypes] =
  self.args

method `$`*(self: Function): string =
  if self.isNative:
    "<native function>"
  else:
    let formatted = collect:
        for i in self.tokens: i.fmtLiteral()

    "{" & formatted.join(" ") & "}"

template doOp(a: PostScriptType, b: PostScriptType, op: untyped): PostScriptType =
  case a.kind
  of symbol:
    op(Symbol(a), b)
  of string:
    op(String(a), b)
  of number:
    op(Number(a), b)
  of function:
    op(Function(a), b)
  else:
    raise newException(Defect, fmt"unreachable (kindof {a.kind} and {b.kind})")

func `+`*(a: PostScriptType, b: PostScriptType): PostScriptType =
  doOp(a, b, `+`)

func `-`*(a: PostScriptType, b: PostScriptType): PostScriptType =
  doOp(a, b, `-`)

func `*`*(a: PostScriptType, b: PostScriptType): PostScriptType =
  doOp(a, b, `*`)

func `/`*(a: PostScriptType, b: PostScriptType): PostScriptType =
  doOp(a, b, `/`)
