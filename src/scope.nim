import
  std/tables,
  std/options,
  std/strformat
import general
from typesbase import nil

type
  Scope* = ref object
    parent: Option[Scope]
    vars: Table[string, typesbase.PostScriptType]

func newScope*(parent: Option[Scope]): Scope =
  var v: Table[string, typesbase.PostScriptType]
  Scope(parent: parent, vars: v)

func set*(self: Scope, name: string, value: typesbase.PostScriptType) =
  self.vars[name] = value

func get*(self: Scope, name: string): typesbase.PostScriptType =
  if not self.vars.hasKey(name):
    if self.parent.isSome():
      return self.parent.get().get(name)
    raise newException(PostScriptError, fmt"Symbol '{name}' does not exist")
  self.vars[name]
