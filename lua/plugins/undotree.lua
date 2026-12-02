return {
  "mbbill/undotree",
    version = "*",
    event = "VeryLazy",
    config = function()
    vim.keymap.set("n", "<leader>cu", vim.cmd.UndotreeToggle, { desc = "View undotree" })
  end,
}
