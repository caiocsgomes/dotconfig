-- Add missing Python imports for the whole buffer with basedpyright quick fixes.
--
-- Ruff formats on save, but it only sorts and removes imports. It cannot add them.
-- basedpyright knows which module defines a name, so this module asks it for fixes.
--
-- Flow:
--   1. Find the first basedpyright "reportUndefinedVariable" diagnostic.
--   2. Ask basedpyright for its "from X import Y" quick fixes at that position.
--   3. One fix: apply it. More than one fix: show a picker. No fix: skip the name.
--   4. Wait for new diagnostics, then repeat until no undefined names remain.
--
-- The module fixes one name per pass because each edit shifts line numbers.
-- Diagnostics from before an edit point to wrong positions after it.

local M = {}

local SOURCE = "basedpyright"
local CODE = "reportUndefinedVariable"
-- Stop if basedpyright does not send new diagnostics in this time.
local WAIT_MS = 3000

-- The diagnostic message is: "Enum" is not defined
local function name_of(diag)
  return diag.message:match('^"(.-)"') or diag.message
end

local function undefined_names(bufnr, skipped)
  return vim.tbl_filter(function(d)
    return d.source == SOURCE and d.code == CODE and not skipped[name_of(d)]
  end, vim.diagnostic.get(bufnr))
end

local function import_actions(client, bufnr, diag)
  local lsp_diag = diag.user_data and diag.user_data.lsp
  if not lsp_diag then
    return {}
  end
  local res = client:request_sync("textDocument/codeAction", {
    textDocument = { uri = vim.uri_from_bufnr(bufnr) },
    range = lsp_diag.range,
    context = { diagnostics = { lsp_diag }, only = { "quickfix" } },
  }, 2000, bufnr)
  return vim.tbl_filter(function(a)
    return a.edit ~= nil and a.title:match("import") ~= nil
  end, res and res.result or {})
end

local function finish(state)
  local msg = ("Added %d import(s)"):format(state.added)
  local skipped = vim.tbl_keys(state.skipped)
  if #skipped > 0 then
    table.sort(skipped)
    msg = msg .. ". No import for: " .. table.concat(skipped, ", ")
  end
  vim.notify(msg, vim.log.levels.INFO, { title = "Python imports" })
end

local step

-- Run the next pass when basedpyright publishes diagnostics for the edited buffer.
local function after_diagnostics(state)
  local done = false
  local id
  local function continue()
    if done then
      return
    end
    done = true
    pcall(vim.api.nvim_del_autocmd, id)
    vim.schedule(function()
      step(state)
    end)
  end
  id = vim.api.nvim_create_autocmd("DiagnosticChanged", {
    buffer = state.bufnr,
    callback = function(ev)
      local diags = ev.data and ev.data.diagnostics or {}
      -- Ignore updates from ruff. Wait for basedpyright, or for an empty list.
      if #diags == 0 or vim.iter(diags):any(function(d)
        return d.source == SOURCE
      end) then
        continue()
      end
    end,
  })
  vim.defer_fn(continue, WAIT_MS)
end

local function apply(state, action)
  vim.lsp.util.apply_workspace_edit(action.edit, state.client.offset_encoding)
  state.added = state.added + 1
  after_diagnostics(state)
end

step = function(state)
  if not vim.api.nvim_buf_is_valid(state.bufnr) then
    return
  end
  for _, diag in ipairs(undefined_names(state.bufnr, state.skipped)) do
    local name = name_of(diag)
    local actions = import_actions(state.client, state.bufnr, diag)
    if #actions == 1 then
      return apply(state, actions[1])
    elseif #actions > 1 then
      return vim.ui.select(actions, {
        prompt = ("Import for %s:"):format(name),
        format_item = function(a)
          return a.title
        end,
      }, function(choice)
        if choice then
          apply(state, choice)
        else
          -- Cancel skips this name and moves on to the next one.
          state.skipped[name] = true
          step(state)
        end
      end)
    end
    state.skipped[name] = true
  end
  finish(state)
end

function M.add_missing()
  local bufnr = vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = SOURCE })[1]
  if not client then
    vim.notify(SOURCE .. " is not attached to this buffer", vim.log.levels.WARN, { title = "Python imports" })
    return
  end
  step({ bufnr = bufnr, client = client, added = 0, skipped = {} })
end

return M
