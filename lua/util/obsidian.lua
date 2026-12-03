local M = {}

-- Retyping rules from the vault's CLAUDE.md. `status = false` removes the line,
-- `nil` keeps the current value.
local types = {
  permanent = { status = "evergreen", tags = { "permanent" }, dir = "01 Notes" },
  reference = { status = false, tags = { "reference" }, dir = "01 Notes" },
  procedure = { status = "draft", tags = { "procedure" }, dir = "01 Notes" },
  structure = { status = false, tags = { "structure", "moc" }, dir = "01 Notes" },
  incident = { tags = { "incident" }, dir = "05 Incidents" },
}

-- Retype the current Inbox note and move it. Body and filename are untouched.
function M.promote()
  local names = vim.tbl_keys(types)
  table.sort(names)
  vim.ui.select(names, { prompt = "Promote to" }, function(name)
    if not name then
      return
    end
    local t = types[name]
    local note = require("obsidian.note").from_buffer(0)

    note:add_field("type", name)
    if t.status == false then
      note.metadata.status = nil
    elseif t.status then
      note:add_field("status", t.status)
    end
    note.tags = vim.tbl_filter(function(tag)
      return tag ~= "fleeting"
    end, note.tags)
    for _, tag in ipairs(t.tags) do
      note:add_tag(tag)
    end
    note:save_to_buffer({ bufnr = 0 })
    vim.cmd.write()

    local old = vim.api.nvim_buf_get_name(0)
    local dir = vim.fs.joinpath(tostring(Obsidian.dir), t.dir)
    local new = vim.fs.joinpath(dir, vim.fs.basename(old))
    if vim.fs.dirname(old) == dir then
      return
    end
    if vim.uv.fs_stat(new) then
      return vim.notify("Promoted in place: " .. new .. " already exists", vim.log.levels.WARN)
    end
    vim.fn.rename(old, new)
    vim.api.nvim_buf_set_name(0, new)
    vim.cmd("silent write!")
    vim.notify("Promoted to " .. name .. ": " .. t.dir)
  end)
end

return M
