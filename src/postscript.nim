import
  std/options,
  std/os,
  std/strutils
import noise
import 
  general,
  stdlib,
  interpreter

proc repl() =
  var noise = Noise.init()
  
  echo "PostScript REPL; type '-quit' or '-exit' to exit"

  while true:
    let ok = noise.readLine()
    if not ok:
      break

    let line = noise.getLine()
    case line
    of "-quit", "-exit":
      break
    else:
      discard

    var
      interpreter = initInterpreter(some(stdlib.stdlib))
      errored = false

    try:
      interpreter.execute(line)
    except PostScriptError as e:
      errored = true
      echo e

    if line.len > 0 and (not errored or line.endsWith("\\")):
      noise.historyAdd(if line.endsWith("\\"): line[0..^1] else: line)
    

proc main() =
  if paramCount() == 0:
    echo "expected 'postscript <file>'"
    quit 1

  let arg = paramStr(1)

  if arg == "-repl" or arg == "--repl":
    repl()
    return

  var content = readFile(arg)

  var interpreter = initInterpreter(some(stdlib.stdlib))

  try:
    interpreter.execute(content)
  except PostScriptError as e:
    echo e
    quit 1
  

when isMainModule:
  main()
