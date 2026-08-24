-- cheatsheet.nvim
-- A floating-window keymap cheatsheet with a persistent, editable notes section.
--
-- Usage:
--   require("cheatsheet").setup({
--     sections = {
--       { title = "My section", items = { { "<leader>x", "Does something" } } },
--     },
--   })

local M = {}

M.config = {
  sections = {},
  notes_path = vim.fn.stdpath("data") .. "/cheatsheet/notes.md",
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

local function ensure_notes_file()
  local dir = vim.fn.fnamemodify(M.config.notes_path, ":h")
  if vim.fn.isdirectory(dir) == 0 then
    vim.fn.mkdir(dir, "p")
  end
  if vim.fn.filereadable(M.config.notes_path) == 0 then
    vim.fn.writefile({}, M.config.notes_path)
  end
end

local function read_notes()
  ensure_notes_file()
  local lines = vim.fn.readfile(M.config.notes_path)
  if #lines == 0 then
    return { "_(no notes yet — press e to add some)_" }
  end
  return lines
end

local function build_lines()
  local lines = { "# Cheatsheet", "", "_(q/<Esc> to close, e to edit notes, / to search)_", "" }
  for _, section in ipairs(M.config.sections) do
    table.insert(lines, "## " .. section.title)
    table.insert(lines, "")
    for _, item in ipairs(section.items) do
      local key, desc = item[1], item[2]
      if key == "" then
        table.insert(lines, "")
      else
        table.insert(lines, string.format("  `%-16s` %s", key, desc))
      end
    end
    table.insert(lines, "")
  end

  table.insert(lines, "## Notes")
  table.insert(lines, "")
  for _, line in ipairs(read_notes()) do
    table.insert(lines, "  " .. line)
  end
  table.insert(lines, "")

  return lines
end

local function centered_win_opts(width, height)
  return {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
  }
end

function M.edit_notes()
  ensure_notes_file()

  if M._win and vim.api.nvim_win_is_valid(M._win) then
    vim.api.nvim_win_close(M._win, true)
  end

  local width = math.min(80, math.floor(vim.o.columns * 0.7))
  local height = math.min(25, math.floor(vim.o.lines * 0.7))

  local win = vim.api.nvim_open_win(0, true, vim.tbl_extend("force", centered_win_opts(width, height), {
    title = " Cheatsheet notes ",
    title_pos = "center",
  }))
  vim.cmd.edit(vim.fn.fnameescape(M.config.notes_path))
  vim.wo[win].wrap = true

  local buf = vim.api.nvim_get_current_buf()
  vim.keymap.set("n", "q", function()
    if vim.bo[buf].modified then
      vim.notify("Unsaved changes — :w to save, :q! to discard", vim.log.levels.WARN)
      return
    end
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf, nowait = true, silent = true })
end

function M.open()
  local lines = build_lines()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].filetype = "markdown"
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"

  local width = math.min(90, math.floor(vim.o.columns * 0.85))
  local height = math.min(#lines + 2, math.floor(vim.o.lines * 0.85))

  local win = vim.api.nvim_open_win(buf, true, vim.tbl_extend("force", centered_win_opts(width, height), {
    title = " Cheatsheet ",
    title_pos = "center",
  }))
  vim.wo[win].wrap = false
  vim.wo[win].cursorline = true
  M._win = win

  local close = function()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  vim.keymap.set("n", "q", close, { buffer = buf, nowait = true, silent = true })
  vim.keymap.set("n", "<Esc>", close, { buffer = buf, nowait = true, silent = true })
  vim.keymap.set("n", "e", function()
    close()
    M.edit_notes()
  end, { buffer = buf, nowait = true, silent = true })
end

return M
