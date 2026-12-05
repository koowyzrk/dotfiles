-- Dynamically resolve the workspace root.
local function markdown_root()
  local buf = vim.api.nvim_buf_get_name(0)
  local cwd = vim.fn.getcwd()
  local dir = buf ~= "" and vim.fs.dirname(buf) or cwd

  return vim.fs.root(dir, { ".obsidian" })
    or vim.fs.root(dir, { ".notes", ".git" })
    or ((dir == cwd or vim.startswith(dir, cwd:gsub("/$", "") .. "/")) and cwd)
    or dir
end

-- Native Markdown preview (no browser or WebView).
local preview_job
local preview_file

local function close_native_viewer()
  local job = preview_job
  preview_job, preview_file = nil, nil
  if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
    vim.fn.jobstop(job)
  end
end

local function open_native_viewer()
  local executable = vim.fn.exepath("md-viewer")
  if executable == "" then
    vim.notify("md-viewer not found in PATH", vim.log.levels.ERROR)
    return
  end

  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or vim.fn.filereadable(file) ~= 1 then
    vim.notify("Save the Markdown file first (:w)", vim.log.levels.WARN)
    return
  end

  if preview_job and preview_file == file and vim.fn.jobwait({ preview_job }, 0)[1] == -1 then
    return
  end

  -- Keep a single preview process managed by this Neovim instance.
  close_native_viewer()
  local errors = {}
  local job = vim.fn.jobstart({ executable, "--foreground", file }, {
    cwd = vim.fs.dirname(file),
    stderr_buffered = true,
    on_stderr = function(_, data)
      errors = data or {}
    end,
    on_exit = function(id, code)
      if preview_job ~= id then
        return
      end
      preview_job, preview_file = nil, nil
      if code ~= 0 then
        local message = vim.trim(table.concat(errors, "\n"))
        vim.schedule(function()
          vim.notify("md-viewer exited with code " .. code .. "\n" .. message, vim.log.levels.ERROR)
        end)
      end
    end,
  })

  if job <= 0 then
    vim.notify("Could not start md-viewer", vim.log.levels.ERROR)
    return
  end
  preview_job, preview_file = job, file
end

return {
  -- Note management and navigation.
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    ft = "markdown",
    opts = {
      legacy_commands = false,
      workspaces = {
        { name = "dynamic", path = markdown_root, strict = true },
      },
      new_notes_location = "current_dir",
      frontmatter = { enabled = false },
      link = { style = "markdown", format = "relative" },
      note_id_func = function(title)
        return title and title ~= "" and title or os.date("%Y%m%d-%H%M%S")
      end,
      ui = { enable = false },
    },
    keys = {
      { "<leader>nn", "<cmd>Obsidian new<cr>", desc = "New note", ft = "markdown" },
      { "<leader>nf", "<cmd>Obsidian quick_switch<cr>", desc = "Find note", ft = "markdown" },
      { "<leader>ns", "<cmd>Obsidian search<cr>", desc = "Search notes", ft = "markdown" },
      { "<leader>nl", "<cmd>Obsidian links<cr>", desc = "Outgoing links", ft = "markdown" },
      { "<leader>nb", "<cmd>Obsidian backlinks<cr>", desc = "Backlinks", ft = "markdown" },
      { "<leader>nt", "<cmd>Obsidian toc<cr>", desc = "Table of contents", ft = "markdown" },
      { "<leader>ni", "<cmd>Obsidian paste_img<cr>", desc = "Paste image", ft = "markdown" },
      { "gd", "<cmd>Obsidian follow_link<cr>", desc = "Follow note link", ft = "markdown" },
      { "<leader>np", open_native_viewer, desc = "Open Markdown preview", ft = "markdown" },
      { "<leader>no", open_native_viewer, desc = "Open native Markdown viewer", ft = "markdown" },
      { "<leader>nv", close_native_viewer, desc = "Close Markdown preview", ft = "markdown" },
    },
  },

  -- Inline Markdown rendering.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      enabled = true,
      render_modes = { "n", "c", "t" },
      heading = { enabled = true },
      code = { enabled = true },
      checkbox = { enabled = true },
      pipe_table = { enabled = true },
      anti_conceal = { enabled = true },
    },
  },

  -- Avoid overlapping Markdown language servers.
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { marksman = { enabled = false } } },
  },

  -- Disable competing preview plugins, even if imported elsewhere.
  { "toppair/peek.nvim", enabled = false },
  { "delphinus/md-render.nvim", enabled = false },
  { "brianhuster/live-preview.nvim", enabled = false },
  { "iamcco/markdown-preview.nvim", enabled = false },
}
