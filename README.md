# cheatsheet.nvim

A floating-window keymap cheatsheet for Neovim, with a persistent notes section
you can edit right from the same window.

- Bring your own content — the plugin ships with no hardcoded keymaps.
- `:Cheatsheet` opens a searchable (`/`) markdown buffer with your sections.
- Press `e` inside the cheatsheet to open a real, editable notes file
  (`:w` to save, full undo/redo, markdown highlighting — it's just a normal buffer).
- Notes persist across restarts and are shared across all projects
  (stored at `stdpath("data")/cheatsheet/notes.md` by default).

## Installation (lazy.nvim)

```lua
{
  "yourname/cheatsheet.nvim", -- or dir = "~/path/to/cheatsheet.nvim" for local dev
  cmd = "Cheatsheet",
  keys = { { "<leader>?", "<cmd>Cheatsheet<cr>", desc = "Open cheatsheet" } },
  config = function()
    require("cheatsheet").setup({
      sections = {
        {
          title = "Find",
          items = {
            { "<leader>ff", "Find files" },
            { "<leader>fg", "Live grep" },
          },
        },
      },
    })
  end,
}
```

## Configuration

```lua
require("cheatsheet").setup({
  -- List of { title, items } where items is a list of { key, description }.
  sections = {},

  -- Where notes are persisted. Defaults to a global file shared by every project.
  notes_path = vim.fn.stdpath("data") .. "/cheatsheet/notes.md",
})
```

## Keys (inside the cheatsheet window)

| Key | Action |
|-----|--------|
| `q` / `<Esc>` | Close |
| `e` | Edit notes (opens `notes_path` as a real, editable buffer) |
| `/` | Search (native Neovim search, it's a normal buffer) |

## License

MIT
