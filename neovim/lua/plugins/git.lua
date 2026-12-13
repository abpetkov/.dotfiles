return {
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      -- Inline blame at the end of the cursor line, like VS Code / GitLens.
      current_line_blame = true,
      current_line_blame_opts = { delay = 300, ignore_whitespace = true },
      current_line_blame_formatter = "<author>, <author_time:%R> • <summary>",
    },
    keys = {
      {
        "<leader>gO",
        function()
          -- gitsigns keeps the cursor line's blame here; GitHub's commit page links to its PR.
          local blame = vim.b.gitsigns_blame_line_dict
          if not blame or blame.sha:match("^0+$") then
            return vim.notify("No commit for this line", vim.log.levels.WARN)
          end
          Snacks.gitbrowse({ what = "commit", commit = blame.sha })
        end,
        desc = "Open Blame Commit",
      },
      { "<leader>uB", function() require("gitsigns").toggle_current_line_blame() end, desc = "Toggle Line Blame" },
    },
  },
}
