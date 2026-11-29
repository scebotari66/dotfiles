-- Personal snippets live in ../../snippets (VSCode format, loaded by blink.cmp).
-- When a personal snippet shares a prefix with one from friendly-snippets,
-- hide the friendly one so only the personal version shows up.
local function personal_snippets()
  local by_prefix = {}
  local dir = vim.fn.stdpath("config") .. "/snippets"
  for _, file in ipairs(vim.fn.globpath(dir, "**/*.json", false, true)) do
    if vim.fs.basename(file) ~= "package.json" then
      local ok, decoded = pcall(vim.json.decode, table.concat(vim.fn.readfile(file), "\n"))
      if ok and type(decoded) == "table" then
        for _, snippet in pairs(decoded) do
          local prefixes = type(snippet.prefix) == "table" and snippet.prefix or { snippet.prefix }
          for _, prefix in ipairs(prefixes) do
            local body = type(snippet.body) == "table" and table.concat(snippet.body, "\n") or snippet.body
            by_prefix[prefix] = by_prefix[prefix] or {}
            by_prefix[prefix][body] = true
          end
        end
      end
    end
  end
  return by_prefix
end

return {
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      local personal = personal_snippets()
      opts.sources = opts.sources or {}
      opts.sources.providers = opts.sources.providers or {}
      opts.sources.providers.snippets = opts.sources.providers.snippets or {}
      opts.sources.providers.snippets.transform_items = function(_, items)
        return vim.tbl_filter(function(item)
          -- Personal snippet bodies have no variables, so insertText == body.
          local bodies = personal[item.label]
          return not bodies or bodies[item.insertText] == true
        end, items)
      end
    end,
  },
}
