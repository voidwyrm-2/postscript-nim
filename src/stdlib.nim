import
  std/options,
  std/sugar
import
  types,
  typesbase,
  scope,
  stack,
  lexer

proc psDef(sc: Scope, st: Stack) =
  let
    val = st.pop()
    name = st.pop()

  sc.set(name.getValue(""), val)

proc psLit(sc: Scope, st: Stack) =
  let name = Symbol(st.pop())
  st.push(sc.get(name.getValue()))

proc psSwap(sc: Scope, st: Stack) =
  let
    a = st.pop()
    b = st.pop()

  st.push(b)
  st.push(a)

proc psAdd(sc: Scope, st: Stack) =
  let
    b = st.pop()
    a = st.pop()

  st.push(a + b)

proc psSub(sc: Scope, st: Stack) =
  let
    b = st.pop()
    a = st.pop()

  st.push(a - b)

proc psMul(sc: Scope, st: Stack) =
  let
    b = st.pop()
    a = st.pop()

  st.push(a * b)

proc psDiv(sc: Scope, st: Stack) =
  let
    b = st.pop()
    a = st.pop()

  st.push(a / b)

var stdlib* = newScope(none[Scope]())

stdlib.set("print", newPSFunction(@[PostScriptTypes.any], (sc: Scope, st: Stack) => echo st.pop()))

stdlib.set("dump", newPSFunction(@[], (sc: Scope, st: Stack) => echo st))

stdlib.set("def", newPSFunction(@[PostScriptTypes.any, PostScriptTypes.symbol], psDef))

stdlib.set("lit", newPSFunction(@[PostScriptTypes.symbol], psLit))

stdlib.set("swap", newPSFunction(@[PostScriptTypes.any, PostScriptTypes.any], psSwap))

stdlib.set("add", newPSFunction(@[PostScriptTypes.any, PostScriptTypes.any], psAdd))
stdlib.set("sub", newPSFunction(@[PostScriptTypes.any, PostScriptTypes.any], psSub))
stdlib.set("mul", newPSFunction(@[PostScriptTypes.any, PostScriptTypes.any], psMul))
stdlib.set("div", newPSFunction(@[PostScriptTypes.any, PostScriptTypes.any], psDiv))
