$ENV.CLAUDE_PROJECT_DIR as $root
| [$root, ($root | sub("/[^/]+$"; "/baked"))] as $allowed
| [
    (.tool_input.file_path // empty),
    (.tool_input.path // empty),
    ((.tool_input.command // "") | [scan("(?:^|[\\s'\"=:(])((?:/|~)[^\\s'\";)]*)")] | .[][])
  ]
| map(
    . as $path
    | select($path != "/dev/null")
    | select($path | test("^/tmp/claude-[0-9]+/") | not)
    | select(any($allowed[]; . as $a | $path == $a or ($path | startswith($a + "/"))) | not)
  )
| length > 0
