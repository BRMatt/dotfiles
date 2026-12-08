-- Rex config. Migrated from Ghostty (cmd+k kept as Rex session picker).

local terminal = "com.superlogical.terminal"
local shell = "com.superlogical.terminal.shell"

-- Overridden by the table local.lua returns.
local settings = {
  -- Where the Claude actions open.
  project_dir = os.getenv("HOME"),
}

-- Splits along the pane's longer side, like pane.split.auto.
local function best_fit_direction(block_id)
  local size = rex.block.call(terminal, "size", { block_id = block_id })
  if size == nil then return "horizontal" end
  local width = size.columns * size.cell_width_px
  local height = size.rows * size.cell_height_px
  if width >= height then return "horizontal" end
  return "vertical"
end

rex.action{
  name  = "claude_project",
  title = "Open Claude in default project",
  args  = { direction = "string?" },
  run   = function(ctx, args)
    local split, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = args.direction or best_fit_direction(ctx.block_id),
      side      = "after",
      focus     = true,
      layout    = rex.layout.block{
        flavor  = shell,
        options = {
          cwd     = settings.project_dir,
          command = { "claude" },
        },
      },
    }
    if err ~= nil then error(err, 0) end
    return { block_id = split.block_ids[1] }
  end,
}

rex.action{
  name  = "fork_claude",
  title = "Fork Claude Session in Split",
  run   = function(ctx)
    local process, err = rex.block.call(terminal, "process", { block_id = ctx.block_id })
    if process == nil then error(err, 0) end
    if process.foreground == nil then error("no foreground process in this pane", 0) end

    local path = string.format("%s/.claude/sessions/%d.json", os.getenv("HOME"), process.foreground.pid)
    local file = io.open(path)
    if file == nil then error("no Claude session running in this pane", 0) end
    local session = rex.json.decode(file:read("*a"))
    file:close()

    local split, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = best_fit_direction(ctx.block_id),
      side      = "after",
      focus     = true,
      layout    = rex.layout.block{
        flavor  = shell,
        options = {
          cwd           = session.cwd,
          initial_input = string.format("claude --resume %s --fork-session\n", session.sessionId),
        },
      },
    }
    if err ~= nil then error(err, 0) end
    return { block_id = split.block_ids[1] }
  end,
}

rex.action{
  name  = "claude_adopt",
  title = "Adopt URL in Claude…",
  args  = { url = "string?" },
  run   = function(ctx, args)
    local url = args.url or rex.ui.input{
      title       = "Adopt URL",
      placeholder = "GitHub PR or Linear ticket URL",
      confirm     = "Adopt",
    }
    if url == nil then return end
    url = url:match("^%s*(.-)%s*$")
    if url == "" then return end

    local session, err = rex.call("session.create", {
      initial_windows = {
        {
          layout = rex.layout.block{
            flavor  = shell,
            options = {
              cwd     = settings.project_dir,
              command = { "claude", "/adopt " .. url },
            },
          },
        },
      },
    })
    if err ~= nil then error(err, 0) end

    _, err = rex.client.perform{
      action = "session.select",
      args   = { session_id = session.session_id },
    }
    if err ~= nil then error(err, 0) end
    return { block_id = session.initial_windows[1].block_ids[1] }
  end,
}

-- Replace the default pane.split.auto and pane.zoom bindings.
rex.bind("cmd+o", "claude_adopt")
rex.bind("cmd+enter", "claude_project")
rex.bind("shift+cmd+enter", "fork_claude")
rex.bind("cmd+e", "pane.zoom")

-- Machine-specific config lives in local.lua beside this file, which isn't
-- tracked. It can bind keys and define actions, and return a table of
-- settings. Loading it last lets it override anything above.
for template in package.path:gmatch("[^;]+") do
  local file = io.open((template:gsub("%?", "local")))
  if file ~= nil then
    file:close()
    local overrides = require("local")
    if type(overrides) == "table" then
      for key, value in pairs(overrides) do settings[key] = value end
    end
    break
  end
end
