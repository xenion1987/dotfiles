-- YAML formatting: use yamlfmt when the project has a yamlfmt config file,
-- otherwise prettier (which honours .prettierrc and .editorconfig on its own).
-- This also applies to compound filetypes like yaml.ansible and
-- yaml.docker-compose, since conform falls back to the "yaml" entry for them.
local yamlfmt_configs = { ".yamlfmt", ".yamlfmt.yml", ".yamlfmt.yaml", "yamlfmt.yml", "yamlfmt.yaml" }

---@param ctx {dirname: string}
local function find_yamlfmt_config(ctx)
  return vim.fs.find(yamlfmt_configs, { path = ctx.dirname, upward = true })[1]
end

return {
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      opts.formatters_by_ft.yaml = { "yamlfmt", "prettier", stop_after_first = true }

      opts.formatters = opts.formatters or {}
      opts.formatters.yamlfmt = {
        condition = function(_, ctx)
          return find_yamlfmt_config(ctx) ~= nil
        end,
        -- Pass the config explicitly: yamlfmt only looks for it in its working
        -- directory, which is Neovim's cwd and not necessarily the project root.
        prepend_args = function(_, ctx)
          return { "-conf", find_yamlfmt_config(ctx) }
        end,
      }
    end,
  },
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "yamlfmt" } },
  },
}
