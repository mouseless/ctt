# Neovim

Temporary syntax highlighting for `.ctts` sheets, kept in the repo only. It is
regex, written from [cttl.ebnf.md](../../../docs/cttl.ebnf.md): it colours
tokens without parsing, so a type selector and a plain value can look alike.

To use it, add the folder to the runtimepath in `init.lua`:

```lua
vim.opt.runtimepath:append(vim.fn.expand("~/Repositories/cihandeniz/ctt/misc/editors/nvim"))
```

With lazy.nvim, which resets the runtimepath, add it as a plugin instead:
`{ dir = "~/Repositories/cihandeniz/ctt/misc/editors/nvim" }`.
