local ok, util = pcall(require, "zk.util")
if not ok or util.notebook_root(vim.fn.expand("%:p")) == nil then
  return
end

vim.opt_local.spell = true
vim.opt_local.wrap = true
vim.opt_local.conceallevel = 2
vim.opt_local.concealcursor = "nc"

local map = vim.keymap.set
local function cmd(command)
  return "<cmd>" .. command .. "<cr>"
end

-- Follow and preview links through the zk language server.
map("n", "<CR>", vim.lsp.buf.definition, { buffer = 0, desc = "Follow zk link" })
map("n", "K", vim.lsp.buf.hover, { buffer = 0, desc = "Preview zk link" })

map("n", "<leader>zb", cmd("ZkBacklinks"), { buffer = 0, desc = "Backlinks" })
map("n", "<leader>zl", cmd("ZkLinks"), { buffer = 0, desc = "Outgoing links" })
map("n", "<leader>zi", cmd("ZkInsertLink"), { buffer = 0, desc = "Insert link" })
map("x", "<leader>zi", ":'<,'>ZkInsertLinkAtSelection<cr>", { buffer = 0, desc = "Insert link for selection" })

map("n", "<leader>zn", function()
  local title = vim.fn.input("Note title: ")
  if title == "" then
    return
  end
  vim.cmd("ZkNew { dir = " .. vim.fn.string(vim.fn.expand("%:p:h")) .. ", title = " .. vim.fn.string(title) .. " }")
end, { buffer = 0, desc = "New note in this directory" })

map("x", "<leader>znt", ":'<,'>ZkNewFromTitleSelection { dir = vim.fn.expand('%:p:h') }<cr>", {
  buffer = 0,
  desc = "New note titled by selection",
})
map(
  "x",
  "<leader>znc",
  ":'<,'>ZkNewFromContentSelection { dir = vim.fn.expand('%:p:h'), title = vim.fn.input('Title: ') }<cr>",
  { buffer = 0, desc = "New note from selection" }
)
