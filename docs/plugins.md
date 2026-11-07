# Plugins

> [!WARNING]
>
> Not built yet.

How a plugin serves a run's functions; what functions are to a sheet is in
[language/rule.md](language/rule.md#functions), and the options in
[cli.md](cli.md).

## Modes

A plugin is a process, joined to bake in one of two ways:

- **Host:** `--functions "<command>"`. Bake starts the command, split on
  whitespace (never by a shell), and asks it to `describe` its functions.
- **Guest:** a parent process starts bake with `--guest` (or `BAKE_GUEST=1`) and
  registers its functions; bake calls them back. One run per process: the parent
  starts bake again to re-bake. Bake's stdout is then the protocol only; what it
  would print there goes to the parent.

`--timeout <ms>` (500 by default) limits `describe` or registration, and every
call; going past it fails the run.

## Protocol

JSON-RPC 2.0 over stdin and stdout, each message framed as in LSP: a
`Content-Length` header, a blank line, the JSON. Both sides answer
asynchronously, matching responses by id, since either may be waiting on the
other. The plugin's stderr is a log, passed through.

```text
→ {"jsonrpc":"2.0","id":1,"method":"describe"}
← {"jsonrpc":"2.0","id":1,"result":{"functions":[{"name":"plural"},{"name":"now","no-cache":true}]}}
→ {"jsonrpc":"2.0","id":2,"method":"call","params":{"function":"plural","args":["Order"]}}
← {"jsonrpc":"2.0","id":2,"result":"Orders"}
```

- In guest mode the parent sends the same list in a `register` request.
- `call` passes a node as its own JSON object, without child lists, with its
  full id in `$id`. A JSON-RPC error fails the run at the call's rule.
