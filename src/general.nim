import
  std/strutils,
  std/enumerate

type
  PostScriptError* = object of CatchableError
    hasPos: bool = false
    ctxStack: seq[string]

func newPSError*(parent: ref PostScriptError, pos: string, ctx: string): ref PostScriptError =
  if not parent.hasPos:
    parent.msg = pos & "\n " & parent.msg
    parent.hasPos = true
  parent.ctxStack.add(ctx)
  parent

func newPSError*(msg: string): ref PostScriptError =
  (ref PostScriptError)(msg: msg)

func `$`*(self: PostScriptError): string =
  var strs: seq[string]

  for i, ctx in enumerate(self.ctxStack):
    strs.add(indent(ctx, i + 1))

  self.msg & "\nStacktrace:\n" & strs.join("\n")

func `$`*(self: ref PostScriptError): string =
  $(self[])
