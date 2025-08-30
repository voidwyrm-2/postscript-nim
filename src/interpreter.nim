import
  std/options,
  std/strformat,
  std/strutils
import
  general,
  lexer,
  scope,
  stack,
  typesbase,
  types

type
  Interpreter* = object
    scope: Scope
    stack: Stack

func initInterpreter*(outerScope: Option[Scope]): Interpreter =
  Interpreter(scope: newScope(outerScope), stack: newStack())

func createChild*(self: Interpreter): Interpreter =
  Interpreter(scope: newScope(some(self.scope)), stack: self.stack)

proc execute*(self: var Interpreter, tokens: seq[Token]) =
  var idx = 0

  while idx < tokens.len():
    let cur = tokens[idx]
    
    try:
      case cur.tokentype()
      of TokenTypes.print:
        let fn = Function(self.scope.get("print"))
        self.stack.check(fn.getArgs())
        fn.getNative()(self.scope, self.stack)
        idx += 1
      of TokenTypes.symbol:
        self.stack.push(newPSSymbol(cur.literal()))
        idx += 1
      of TokenTypes.string:
        self.stack.push(newPSString(cur.literal()))
        idx += 1
      of TokenTypes.number:
        self.stack.push(newPSNumber(cur.literal().parseFloat()))
        idx += 1
      of TokenTypes.ident:
        let value = self.scope.get(cur.literal())
        if value == PostScriptTypes.function:
          let fn = Function(value)

          self.stack.check(fn.getArgs())

          if fn.isNative():
            fn.getNative()(self.scope, self.stack)
          else:
            var child = self.createChild()
            child.execute(fn.getTokens())
        else:
          self.stack.push(value)
        idx += 1
      of TokenTypes.braceOpen:
        var
          collected: seq[Token]
          foundClosing = false

        for i in idx + 1..<tokens.len():
          if tokens[i] == TokenTypes.braceClose:
            foundClosing = true
            break
          collected.add(tokens[i])

        if not foundClosing:
          raise newPSError("Expected '}' to close the closure declaration")

        self.stack.push(newPSFunction(@[], collected))
        idx += collected.len() + 2
      else:
        raise newPSError(fmt"Unexpected token '{cur.literal()}'")
    except PostScriptError as e:
      var
        before = if idx - 1 > -1: tokens[idx - 1].fmtLiteral() else: ""
        after = if idx + 1 < tokens.len(): tokens[idx + 1].fmtLiteral() else: ""

      if before != "":
        before &= (if tokens[idx - 1].line() != cur.line(): "\n" else: " ")

      if after != "":
        after = (if tokens[idx + 1].line() != cur.line(): "\n" else: " ") & after

      raise e.newPSError(cur.efmt(""), fmt"{before}>>>{cur.fmtLiteral()}<<<{after}")

proc execute*(self: var Interpreter, text: string) =
  var lexer = initLexer(text)
  self.execute(lexer.lex())
