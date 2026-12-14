-- Use the Python interpreter and ansible-lint from the project's own .venv,
-- since every Ansible project pins its own versions. The .venv is looked up
-- from the server's root directory (ansible.cfg / .ansible-lint) upwards, so
-- it works regardless of Neovim's current working directory. Without a .venv
-- the server falls back to python3 and the ansible-lint installed by Mason.
local function find_venv(start)
  return vim.fs.find(".venv", { path = start, upward = true, type = "directory" })[1]
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ansiblels = {
          before_init = function(_, config)
            local venv = find_venv(config.root_dir or vim.fn.getcwd())
            if not venv then
              return
            end
            local ansible = { python = { interpreterPath = venv .. "/bin/python" } }
            if vim.uv.fs_stat(venv .. "/bin/ansible-lint") then
              ansible.validation = { lint = { path = venv .. "/bin/ansible-lint" } }
            end
            config.settings = vim.tbl_deep_extend("force", config.settings or {}, { ansible = ansible })
          end,
        },
      },
    },
  },
}
