-- tmux-style shortcuts for Rex. Ctrl+Space starts a sequence; Esc cancels it.
local prefix = "ctrl+space>"
local terminal = "com.superlogical.terminal"

local function foreground_process(ctx)
  if not ctx.block_id then return nil end
  local process = rex.block.call(terminal, "process", { block_id = ctx.block_id })
  return process and process.foreground
end

local function block_cwd(ctx)
  if not ctx.block_id then return nil end

  local process = rex.block.call(terminal, "process", { block_id = ctx.block_id })
  if process then
    if process.foreground and process.foreground.cwd then
      return process.foreground.cwd
    end
    if process.ancestors then
      for _, proc in ipairs(process.ancestors) do
        if proc.cwd then return proc.cwd end
      end
    end
    if process.child and process.child.cwd then
      return process.child.cwd
    end
  end

  local reported = rex.block.call(terminal, "pwd", { block_id = ctx.block_id })
  if reported and reported.pwd then
    local path = reported.pwd:gsub("^file://[^/]*", "")
    path = path:gsub("%%(%x%x)", function(hex)
      return string.char(tonumber(hex, 16))
    end)
    return path
  end

  return nil
end

local function shell_layout(ctx, command)
  return rex.layout.block{
    flavor = terminal .. ".shell",
    options = { cwd = block_cwd(ctx), command = command },
  }
end

rex.action{
  name = "open_terminal_tab",
  title = "Open Terminal Tab in Current Directory",
  args = { program = "string?", prompt = "boolean?" },
  run = function(ctx, args)
    local command, label
    if args.prompt then
      local input, reason, detail = rex.ui.input{
        title = "Open command in new tab",
        placeholder = "Command and arguments",
      }
      if not input then
        if reason == "cancelled" then return end
        error(detail or reason, 0)
      end
      if not input:find("%S") then return end
      command = { "sh", "-c", input }
    elseif args.program then
      command, label = { args.program }, args.program
    end

    local window, err = rex.session.new_window{
      window_label = label,
      layout = shell_layout(ctx, command),
    }
    if not window then error(err, 0) end

    -- The app keeps its own tab selection, separate from the server's active window.
    if ctx.client_id and ctx.session_id and (ctx.origin == "key" or ctx.origin == "palette") then
      rex.client.queue("session.select", {
        session_id = ctx.session_id,
        window_id = window.window_id,
      })
    end
    return { window_id = window.window_id }
  end,
}

rex.action{
  name = "split_terminal_here",
  title = "Split Pane in Current Directory",
  args = { direction = "string", side = "string?" },
  run = function(ctx, args)
    local split, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = args.direction,
      side = args.side or "after",
      focus = true,
      layout = shell_layout(ctx),
    }
    if not split then error(err, 0) end
  end,
}

rex.action{
  name = "pick_session_tab",
  title = "Pick Tab in Current Session",
  args = { close = "boolean?" },
  run = function(ctx, args)
    local view, err = rex.session.view{}
    if not view then error(err, 0) end

    local items = {}
    for index, window in ipairs(view.windows or {}) do
      items[index] = {
        id = window.window_id,
        title = index .. ": " .. (window.label or "Tab"),
      }
    end
    if #items == 0 then return end

    local id, reason, detail = rex.ui.pick{
      title = args.close and "Close tab and its panes" or "Jump to tab",
      confirm = args.close and "Close Tab" or "Switch Tab",
      items = items,
    }
    if not id then
      if reason == "cancelled" then return end
      error(detail or reason, 0)
    end

    local result, action_err
    if args.close then
      result, action_err = rex.session.close_window{ window_id = id, undoable = true }
    else
      result, action_err = rex.session.focus_window{ window_id = id }
    end
    if not result then error(action_err, 0) end
  end,
}

rex.action{
  name = "new_session_then_rename",
  title = "New Session and Rename",
  run = function()
    -- Queue in order so the rename prompt follows the new session selection.
    rex.client.queue("session.new")
    rex.client.queue("session.rename")
  end,
}

rex.bind(prefix .. "ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind(prefix .. "r", "client.config.reload")
rex.bind(prefix .. "c", "client.tab.new")
rex.bind(prefix .. "shift+c", "open_terminal_tab")
rex.bind(prefix .. "shift+\\", "split_terminal_here", { direction = "horizontal" })
rex.bind(prefix .. "-", "split_terminal_here", { direction = "vertical" })
rex.bind("cmd+d", "split_terminal_here", { direction = "horizontal", side = "after" })
rex.bind("shift+cmd+d", "split_terminal_here", { direction = "vertical", side = "after" })
rex.bind("shift+cmd+right", "split_terminal_here", { direction = "horizontal", side = "after" })
rex.bind("shift+cmd+left", "split_terminal_here", { direction = "horizontal", side = "before" })
rex.bind("shift+cmd+down", "split_terminal_here", { direction = "vertical", side = "after" })
rex.bind("shift+cmd+up", "split_terminal_here", { direction = "vertical", side = "before" })
rex.bind(prefix .. "g", "open_terminal_tab", { program = "lazygit" })
rex.bind(prefix .. "shift+s", "open_terminal_tab", { program = "serpl" })
rex.bind(prefix .. "o", "open_terminal_tab", { prompt = true })

rex.bind(prefix .. "n", "new_session_then_rename")
rex.bind(prefix .. "ctrl+n", "client.tab.next")
rex.bind(prefix .. "ctrl+l", "client.tab.next")
rex.bind(prefix .. "p", "client.tab.previous")
rex.bind(prefix .. "ctrl+p", "client.tab.previous")
rex.bind(prefix .. "ctrl+h", "client.tab.previous")
rex.bind(prefix .. "shift+n", "client.tab.move", { direction = "forward" })
rex.bind(prefix .. "shift+p", "client.tab.move", { direction = "backward" })
rex.bind(prefix .. ",", "client.tab.rename")
rex.bind(prefix .. "shift+,", "pane.rename")
rex.bind(prefix .. "shift+4", "session.rename")
for index = 1, 9 do
  rex.bind(prefix .. index, "client.tab.goto", { index = index })
end

rex.bind(prefix .. "ctrl+e", "session.switch")
rex.bind(prefix .. "s", "session.switch")
rex.bind(prefix .. "q", "session.close")
rex.bind(prefix .. "f", "pick_session_tab")
rex.bind(prefix .. "ctrl+f", "pick_session_tab")
rex.bind(prefix .. "x", "client.close")
rex.bind(prefix .. "shift+x", "pick_session_tab", { close = true })
rex.bind(prefix .. "shift+b", "pane.move_to_new_tab")
rex.bind(prefix .. "shift+e", "pane.move_to_tab")
rex.bind(prefix .. "z", "pane.zoom")
rex.bind(prefix .. "[", "pane.copy_mode.enter")
rex.bind(prefix .. "y", "pane.copy")
rex.bind(prefix .. "t", "client.setting.interface.toolbar.auto_hide_toolbar")
rex.bind(prefix .. "ctrl+k", "client.setting.interface.toolbar.layout", { value = "above" })

local vim_commands = {
  vi = true, vim = true, nvim = true, view = true, nview = true,
  vimdiff = true, nvimdiff = true, gvim = true, gview = true, gvimdiff = true,
}
local pane_directions = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(pane_directions) do
  rex.bind(prefix .. key, "pane.focus", { direction = direction })
  rex.bind(prefix .. "shift+" .. key, "pane.resize", { direction = direction, amount = 5 })
  rex.bind(prefix .. "ctrl+shift+" .. key, "pane.resize", { direction = direction, amount = 10 })

  -- Let Vim handle its own splits; forward the key if process info is unavailable.
  -- Skip ctrl+l so it passes through to the shell to clear the visible screen (prefix + l still focuses right).
  if key ~= "l" then
    rex.bind("ctrl+" .. key, function(ctx)
      local foreground = foreground_process(ctx)
      if not foreground or vim_commands[foreground.name] then return false end
      local focused = rex.session.focus_direction{ direction = direction, wrap = true }
      return focused ~= nil
    end)
  end
end
