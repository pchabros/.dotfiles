require("otter").setup({
  lsp = { hover = { border = "rounded" } },
})

local function nixos_test_node_names(bufnr)
  local ok, parser = pcall(vim.treesitter.get_parser, bufnr, "nix")
  if not ok or not parser then return {} end
  local tree = parser:parse()[1]
  if not tree then return {} end

  local query = vim.treesitter.query.parse("nix", [[
    (binding
      attrpath: (attrpath attr: (identifier) @_key (#any-of? @_key "nodes" "containers"))
      expression: (attrset_expression
        (binding_set
          (binding attrpath: (attrpath attr: (identifier) @node_name)))))
  ]])

  local names = {}
  for id, node in query:iter_captures(tree:root(), bufnr) do
    if query.captures[id] == "node_name" then
      table.insert(names, vim.treesitter.get_node_text(node, bufnr))
    end
  end
  return names
end

local function nixos_test_preamble(bufnr)
  local node_names = nixos_test_node_names(bufnr)
  if #node_names == 0 then return nil end

  local lines = {
    "from typing import TYPE_CHECKING, Callable, cast",
    "",
    "if TYPE_CHECKING:",
    "    from test_driver.driver import AssertionTester",
    "    from test_driver.machine import BaseMachine",
    "",
    "    start_all = cast(Callable[[], None], None)",
    "    serial_stdout_off = cast(Callable[[], None], None)",
    "    t = cast(AssertionTester, None)",
  }
  for _, name in ipairs(node_names) do
    table.insert(lines, ("    %s = cast(BaseMachine, None)"):format(name))
  end
  return lines
end

local function activate_nix_otter(bufnr)
  local preamble = nixos_test_preamble(bufnr)
  local preambles = preamble and { python = preamble } or nil
  require("otter").activate({ "python" }, nil, nil, nil, preambles)
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "nix",
  group = vim.api.nvim_create_augroup("ui.otter", { clear = true }),
  callback = function(ev)
    activate_nix_otter(ev.buf)
    vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged" }, {
      buffer = ev.buf,
      group = vim.api.nvim_create_augroup("ui.otter.refresh" .. ev.buf, { clear = true }),
      callback = function() activate_nix_otter(ev.buf) end,
    })
  end,
})
