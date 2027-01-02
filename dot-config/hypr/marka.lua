-- Marka (widget shell) keybinds + layer animations.

--------------------------------------------------------------------- BINDS
hl.bind("SUPER + ALT + R", hl.dsp.exec_cmd("marka restart"))

hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("marka -t runner"),             { release = true })
hl.bind("SUPER + ALT + X",     hl.dsp.exec_cmd("marka -t powermenu"),          { release = true })
hl.bind("SUPER + ALT + V",     hl.dsp.exec_cmd("marka toggle clipboard"),      { release = true })
hl.bind("Caps_Lock",     hl.dsp.exec_cmd("marka osd capslock"),          { release = true, locked = true })
hl.bind("SUPER + CTRL + Q",     hl.dsp.exec_cmd("marka-lock"),                  { release = true })
hl.bind("SUPER + ALT + P",     hl.dsp.exec_cmd("marka -t colourpicker"),       { release = true })
hl.bind("XF86Fn",              hl.dsp.exec_cmd("marka tap emoji"),             { release = true }) -- Fn twice: emoji picker

--
local function overview(open)
  local shown = #hl.get_layers({ namespace = "marka.overview" }) > 0
  if shown ~= open then hl.exec_cmd("marka -t overview") end
end
hl.gesture({ fingers = 3, direction = "up",   action = function() overview(true) end })
hl.gesture({ fingers = 3, direction = "down", action = function() overview(false) end })

hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("marka volume up"),       { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("marka volume down"),     { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("marka volume mute"),     { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("marka mic mute"),        { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("marka brightness up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("marka brightness down"), { locked = true, repeating = true })

hl.bind("Print",                hl.dsp.exec_cmd("marka capture"))
hl.bind("SUPER + Print",        hl.dsp.exec_cmd("marka capture screen"))
hl.bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd("marka capture region --record"))
hl.bind("SUPER + CTRL + Print", hl.dsp.exec_cmd("marka capture stop"))

-- macOS-style captures (the MacBook has no Print key)
hl.bind("SUPER + SHIFT + 3",     hl.dsp.exec_cmd("marka capture screen"))
hl.bind("SUPER + SHIFT + 4",     hl.dsp.exec_cmd("marka capture region"))
hl.bind("SUPER + SHIFT + 5",     hl.dsp.exec_cmd("marka capture region --record"))
hl.bind("SUPER + SHIFT + 6",     hl.dsp.exec_cmd("marka capture window"))
hl.bind("SUPER + SHIFT + 7",     hl.dsp.exec_cmd("marka toggle capture"))
hl.bind("SUPER + CTRL + Escape", hl.dsp.exec_cmd("marka capture stop"))

---------------------------------------------------------------- LAYER RULES
hl.layer_rule({ name = "marka-bar",                 match = { namespace = "marka.bar" },                 animation = "slide" })
hl.layer_rule({ name = "marka-dock",                match = { namespace = "marka.dock" },                animation = "slide" })
hl.layer_rule({ name = "marka-dock-menu",           match = { namespace = "marka.dock.menu" },           animation = "popin 80%" })
hl.layer_rule({ name = "marka-quickmenu",           match = { namespace = "marka.quickmenu" },           animation = "slide right" })
hl.layer_rule({ name = "marka-notification-center", match = { namespace = "marka.notification-center" }, animation = "slide right" })
hl.layer_rule({ name = "marka-osd",                 match = { namespace = "marka.osd" },                 animation = "slide" })
hl.layer_rule({ name = "marka-notifications",       match = { namespace = "marka.notifications" },       no_anim = true })
hl.layer_rule({ name = "marka-powermenu",           match = { namespace = "marka.powermenu" },           animation = "slide" })
hl.layer_rule({ name = "marka-runner",              match = { namespace = "marka.runner" },              animation = "popin 50%" })
hl.layer_rule({ name = "marka-capture",             match = { namespace = "marka.capture" },             no_anim = true })
hl.layer_rule({ name = "marka-capture-thumbnail",   match = { namespace = "marka.capture.thumbnail" },   animation = "slide" })
hl.layer_rule({ name = "marka-colourpicker",        match = { namespace = "marka.colourpicker" },        no_anim = true })
