-- macOS-style Cmd (SUPER) shortcuts: Ctrl in apps, the terminal's own keys in terminals.

local terminals = { Alacritty = true, floatcritty = true, kitty = true, ["dev.zellij.Zellij"] = true, ["dev.warp.Warp"] = true }

-- True when zellij runs under pid (terminal > shell > zellij)
local function runs_zellij(pid, depth)
    local f = io.open(("/proc/%d/task/%d/children"):format(pid, pid))
    if not f then return false end
    local children = f:read("a")
    f:close()
    for child in children:gmatch("%d+") do
        local comm = io.open("/proc/" .. child .. "/comm")
        local name = comm and comm:read("l")
        if comm then comm:close() end
        if name == "zellij" or (depth > 1 and runs_zellij(child, depth - 1)) then return true end
    end
    return false
end

local function in_zellij(win)
    return win.class == "dev.zellij.Zellij" or runs_zellij(win.pid, 3)
end

local function send(mods, key)
    hl.dispatch(hl.dsp.send_shortcut({ mods = mods, key = key, window = "activewindow" }))
end

-- app/term: { mods, key }. Without term, the key goes to Zellij as real Cmd and other terminals
-- ignore it: passing it on would type the letter, and Ctrl+D or Ctrl+Z would hit the shell.
local function cmd(keys, app, term, opts)
    local mods, key = keys:match("^(.-)%s*%+?%s*(%S+)$")
    hl.bind("SUPER + " .. keys, function()
        local win = hl.get_active_window()
        if not win then return end
        if not terminals[win.class] then
            send(app[1], app[2])
        elseif term then
            send(term[1], term[2])
        elseif in_zellij(win) then
            send(mods == "" and "SUPER" or "SUPER " .. mods, key)
        end
    end, opts)
end

-- Clipboard and editing
cmd("C", { "CTRL", "C" }, { "CTRL SHIFT", "C" })
cmd("V", { "CTRL", "V" }, { "CTRL SHIFT", "V" }, { repeating = true })
cmd("Z", { "CTRL", "Z" }, nil, { repeating = true })
cmd("SHIFT + Z", { "CTRL SHIFT", "Z" }, nil, { repeating = true })
cmd("SHIFT + V", { "CTRL SHIFT", "V" }, { "CTRL SHIFT", "V" })
for _, key in ipairs({ "A", "X", "S", "B", "I" }) do cmd(key, { "CTRL", key }) end

-- Tabs, windows, search
for _, key in ipairs({ "T", "W", "N", "R", "L", "F", "G", "K", "D", "O", "P", "comma" }) do cmd(key, { "CTRL", key }) end
for _, key in ipairs({ "T", "N", "R", "F", "G", "D", "P" }) do cmd("SHIFT + " .. key, { "CTRL SHIFT", key }) end
cmd("bracketleft", { "ALT", "Left" })
cmd("bracketright", { "ALT", "Right" })
cmd("SHIFT + bracketleft", { "CTRL", "Prior" })
cmd("SHIFT + bracketright", { "CTRL", "Next" })

-- Zoom
cmd("equal", { "CTRL", "equal" }, { "CTRL", "equal" }, { repeating = true })
cmd("minus", { "CTRL", "minus" }, { "CTRL", "minus" }, { repeating = true })

-- Cmd+Delete moves files to the trash, as in Finder; other apps get the key unchanged
local file_managers = { ["org.gnome.Nautilus"] = true, thunar = true, Thunar = true }
hl.bind("SUPER + BackSpace", function()
    local win = hl.get_active_window()
    if not win then return end
    if file_managers[win.class] then send("", "Delete") else send("SUPER", "BackSpace") end
end)

-- Cmd+click opens links in a new tab
hl.bind("SUPER + mouse:272", function() send("CTRL", "mouse:272") end)
hl.bind("SUPER + SHIFT + mouse:272", function() send("CTRL SHIFT", "mouse:272") end)
