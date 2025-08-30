import std/strformat
import 
  general,
  typesbase

type
  Stack* = ref object
    stack: seq[PostScriptType]

func newStack*(): Stack =
  Stack(stack: @[])

proc push*(self: Stack, val: PostScriptType) =
  self.stack.add(val.copy())

func pop*(self: Stack): PostScriptType =
  if self.stack.len() == 0:
    raise newException(PostScriptError, "stack underflow")

  self.stack.pop()

proc check*(self: Stack, items: seq[PostScriptTypes]) =
  if self.stack.len() < items.len():
    raise newPSError(fmt"Expected {items.len()} items on the stack but found {self.stack.len()} items instead")

  var 
    i = self.stack.len() - 1
  for pst in items:
    if self.stack[i] != pst:
      raise newPSError(fmt"Expected type {pst} for stack position {i}, but found type {self.stack[i].kind} instead")
    i -= 1

func `$`*(self: Stack): string =
  $self.stack
