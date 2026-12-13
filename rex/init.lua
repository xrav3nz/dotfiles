rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

-- Neovim handles its own splits first and calls Rex at the edge.
-- Let a manually started tmux handle its own navigation too.
local function handles_navigation(name)
  name = name:match("[^/]+$") or name
  return name == "nvim" or name == "vim" or name == "tmux" or name == "tmux: client"
end

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    local proc = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
    local fg = proc and proc.foreground
    if not fg or handles_navigation(fg.name or "") or handles_navigation(fg.argv0 or "") then
      return false
    end
    rex.session.focus_direction({ direction = direction, wrap = false })
    return true
  end)
end

rex.bind("ctrl+a>left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+a>down", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+a>up", "pane.resize", { amount = 5, direction = "up" })

rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/down", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/up", "pane.resize", { amount = 5, direction = "up" })

rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>o", "pane.focus_next")
rex.bind("ctrl+a>shift+1", "pane.move_to_new_tab")

rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+a>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+a>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+a>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+a>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+a>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+a>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+a>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+a>9", "client.tab.goto", { index = 9 })
rex.bind("ctrl+a>,", "client.tab.rename")

rex.bind("ctrl+a>s", "session.switch")
rex.bind("ctrl+a>shift+4", "session.rename")
rex.bind("ctrl+a>shift+9", "session.previous")
rex.bind("ctrl+a>shift+0", "session.next")

rex.bind("ctrl+a>[", "pane.copy_mode.enter")
rex.bind("ctrl+a>r", "client.config.reload")
