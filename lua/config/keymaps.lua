-- Keybindings migrated from kickstart.nvim
-- These are added to LazyVim's default keymaps

-- Delete without affecting clipboard
vim.keymap.set({ "n", "v" }, "d", '"_d', { noremap = true })
vim.keymap.set({ "n", "v" }, "D", '"_D', { noremap = true })
vim.keymap.set({ "n", "v" }, "<Del>", '"_x', { noremap = true })

-- Select all text
vim.keymap.set("n", "<C-a>", "ggVG", { desc = "Select all text" })

-- Clear highlights on search when pressing Esc
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR><cmd>match none<CR>")

-- Open diagnostic quickfix list
vim.keymap.set("n", "<leader>Q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

-- Exit terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Window navigation with Ctrl+hjkl
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- Neo-tree toggle with backslash
vim.keymap.set("n", "\\", "<cmd>Neotree toggle<CR>", { desc = "Toggle Neo-tree" })

-- Toggle inline git blame (requires gitsigns)
vim.keymap.set("n", "<leader>tb", function()
  local ok, gitsigns = pcall(require, "gitsigns")
  if ok then
    gitsigns.toggle_current_line_blame()
  else
    vim.notify("gitsigns not available", "error")
  end
end, { desc = "[T]oggle git [b]lame line" })

-- Toggle LSP diagnostics
vim.keymap.set("n", "<leader>td", function()
  -- Initialize state if not set
  if vim.g.diagnostics_visible == nil then
    vim.g.diagnostics_visible = true
  end
  vim.g.diagnostics_visible = not vim.g.diagnostics_visible
  if vim.g.diagnostics_visible then
    vim.diagnostic.show()
    vim.notify("LSP diagnostics enabled", vim.log.levels.INFO)
  else
    vim.diagnostic.hide()
    vim.notify("LSP diagnostics disabled", vim.log.levels.INFO)
  end
end, { desc = "[T]oggle LSP [d]iagnostics" })

-- Unbind Shift+J (join lines)
vim.keymap.set("n", "J", "<nop>", { noremap = true })

vim.keymap.set('v', '<leader>f', function()
  local start_row = vim.fn.line("'<") - 1
  local end_row = vim.fn.line("'>")
  vim.lsp.buf.format({
    range = {
      ["start"] = { start_row, 0 },
      ["end"] = { end_row, 0 }
    }
  })
end, { desc = 'LSP Format Selection' })

-- Map mouse side button (X1) to jump backward in the jump list (like browser back)
-- Rapid clicks arrive as <2-..>, <3-..>, <4-..>; map each so they don't fall through to visual mode.
-- Map the other side button (X2) to jump forward
for _, prefix in ipairs({ '', '2-', '3-', '4-' }) do
  vim.keymap.set({ 'n', 'v', 'o' }, '<' .. prefix .. 'X1Mouse>', '<C-o>', { noremap = true, silent = true })
  vim.keymap.set({ 'n', 'v', 'o' }, '<' .. prefix .. 'X2Mouse>', '<C-i>', { noremap = true, silent = true })
end

vim.keymap.set('n', '<MiddleMouse>', '<C-LeftMouse>', { desc = "Middle click to Go to Definition" })

-- Double click highlights every occurrence of the word under the cursor
vim.keymap.set("n", "<2-LeftMouse>", function()
  local word = vim.fn.escape(vim.fn.expand("<cword>"), "\\")
  vim.cmd("highlight DoubleClick ctermbg=green guibg=green")
  vim.cmd("match DoubleClick /\\V\\<" .. word .. "\\>/")
end, { silent = true, desc = "Highlight word under cursor" })

-- XML format Selection
vim.keymap.set("v", "<leader>cx", ":!xmllint --format -<CR>", {
    silent = true,
    desc = "Format selected XML with xmllint"
})
vim.keymap.set("v", "<leader>cj", ":.!jq .<CR>", { desc = "Format selected JSON" })

-- Debugger hotkeys (nvim-dap). Modules are required lazily so nvim-dap loads on first use.
vim.keymap.set("n", "<F5>", function() require("dap").continue() end, { desc = "Debug: Continue / Start" })
vim.keymap.set("n", "<S-F5>", function() require("dap").terminate() end, { desc = "Debug: Terminate" })
vim.keymap.set("n", "<F9>", function() require("dap").toggle_breakpoint() end, { desc = "Debug: Toggle breakpoint" })
vim.keymap.set("n", "<F10>", function() require("dap").step_over() end, { desc = "Debug: Step over" })
vim.keymap.set("n", "<F11>", function() require("dap").step_into() end, { desc = "Debug: Step into" })
vim.keymap.set("n", "<F12>", function() require("dap").step_out() end, { desc = "Debug: Step out" })

-- Toggle exception breakpoints between none ({}) and all ({"all"}).
-- nvim-dap only applies these to a live session, so refuse when there is none to keep state in sync.
local exception_filter_all = false
vim.keymap.set("n", "<leader>dx", function()
  local dap = require("dap")
  local session = dap.session()
  if not session or not session.capabilities.exceptionBreakpointFilters then
    vim.notify("Exception breakpoints need an active debug session with adapter support", vim.log.levels.WARN)
    return
  end
  exception_filter_all = not exception_filter_all
  dap.set_exception_breakpoints(exception_filter_all and { "all" } or {})
  vim.notify("Exception breakpoints: " .. (exception_filter_all and "all" or "none"), vim.log.levels.INFO)
end, { desc = "Debug: Toggle exception breakpoints (none/all)" })
