import std/strformat
import general

type
  PostScriptTypes* = enum base, any, symbol, string, number, function

  PostScriptType* = ref object of RootObj
    kind*: PostScriptTypes = PostScriptTypes.base

func `==`*(a: PostScriptType, b: PostScriptTypes): bool =
  a.kind == b or b == PostScriptTypes.any

method copy*(self: PostScriptType): PostScriptType {.base.} =
  PostScriptType(kind: self.kind)

method `$`*(self: PostScriptType): string {.base.} =
  "<base>"
