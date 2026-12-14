-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.g.minianimate_disable = true
vim.g.snacks_animate = false

-- Detect (docker|podman-)compose files, including overrides like
-- compose.override.yaml, so the compose language server attaches to them.
vim.filetype.add({
  pattern = {
    [".*/compose%.ya?ml"] = "yaml.docker-compose",
    [".*/compose%.[%w%-_]+%.ya?ml"] = "yaml.docker-compose",
    [".*/docker%-compose%.ya?ml"] = "yaml.docker-compose",
    [".*/docker%-compose%.[%w%-_]+%.ya?ml"] = "yaml.docker-compose",
    [".*/podman%-compose%.ya?ml"] = "yaml.docker-compose",
    [".*/podman%-compose%.[%w%-_]+%.ya?ml"] = "yaml.docker-compose",
  },
})
