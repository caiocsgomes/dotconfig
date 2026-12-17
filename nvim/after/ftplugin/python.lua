-- <leader>ci adds missing imports for the whole buffer.
-- Ruff runs on save but cannot add imports. See lua/utils/python-imports.lua.
vim.keymap.set("n", "<leader>ci", function()
  require("utils.python-imports").add_missing()
end, { buffer = true, desc = "Add missing imports" })
