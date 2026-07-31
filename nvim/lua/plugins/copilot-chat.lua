return {
  "CopilotC-Nvim/CopilotChat.nvim",
  branch = "main",
  dependencies = {
    { "zbirenbaum/copilot.lua" }, -- Depends on the completion plugin
    { "nvim-lua/plenary.nvim" },
  },
  opts = {
    -- Configuration options here
    window = {
      layout = "float", -- 'vertical', 'horizontal', 'float', 'replace'
      width = 0.8, -- fractional width of parent, or absolute width in columns
      height = 0.8, -- fractional height of parent, or absolute height in rows
    },
  },
  keys = {
    -- Toggle the chat window
    {
      "<Leader>cc",
      "<cmd>CopilotChatToggle<cr>",
      desc = "Copilot Chat",
    },
    -- Explain the selected code
    {
      "<Leader>ce",
      "<cmd>CopilotChatExplain<cr>",
      desc = "Copilot Explain",
      mode = "v", -- Only works in visual mode
    },
    -- Fix the selected code
    {
      "<Leader>cf",
      "<cmd>CopilotChatFix<cr>",
      desc = "Copilot Fix",
      mode = "v",
    },
  },
}
