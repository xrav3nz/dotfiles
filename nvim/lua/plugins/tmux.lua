-- A nested tmux session inherits REX_BLOCK but owns pane navigation.
local in_rex = vim.env.REX_BLOCK ~= nil and not vim.env.TMUX and not vim.g.vscode

return {
  {
    "christoomey/vim-tmux-navigator",
    cond = not in_rex,
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
      "TmuxNavigatorProcessList",
    },
    keys = {
      { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
      { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
      { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
      { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
    },
  },
  {
    "smart-splits-nvim/smart-splits.nvim",
    version = "^3.0.0",
    cond = in_rex,
    dependencies = {
      {
        "rawnly/smart-splits-backend-rex",
        opts = { bin = vim.env.REX_BIN_DIR and (vim.env.REX_BIN_DIR .. "/rex") or "rex" },
      },
    },
    opts = {
      mux = { backend = "smart-splits-backend-rex" },
      move = { at_edge = "stop" },
    },
    keys = {
      { "<c-h>", "<cmd>SmartCursorMoveLeft<cr>" },
      { "<c-j>", "<cmd>SmartCursorMoveDown<cr>" },
      { "<c-k>", "<cmd>SmartCursorMoveUp<cr>" },
      { "<c-l>", "<cmd>SmartCursorMoveRight<cr>" },
    },
  },
}
