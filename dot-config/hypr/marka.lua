-- Marka (widget shell) keybinds + layer animations.

--------------------------------------------------------------------- BINDS
hl.bind("SUPER + R", hl.dsp.exec_cmd("~/.local/bin/marka restart"))

hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("~/.local/bin/marka -t runner"),             { release = true })
hl.bind("SUPER + X",     hl.dsp.exec_cmd("~/.local/bin/marka -t powermenu"),          { release = true })
hl.bind("SUPER + V",     hl.dsp.exec_cmd("~/.local/bin/marka toggle clipboard"),      { release = true })
hl.bind("Caps_Lock",     hl.dsp.exec_cmd("~/.local/bin/marka osd capslock"),          { release = true, locked = true })
hl.bind("SUPER + L",     hl.dsp.exec_cmd("~/.local/bin/marka-lock"),                  { release = true })
hl.bind("SUPER + P",     hl.dsp.exec_cmd("~/.local/bin/marka -t colourpicker"),       { release = true })

--
local function overview(open)
  local shown = #hl.get_layers({ namespace = "marka.overview" }) > 0
  if shown ~= open then hl.exec_cmd("marka -t overview") end
end
hl.gesture({ fingers = 3, direction = "up",   action = function() overview(true) end })
hl.gesture({ fingers = 3, direction = "down", action = function() overview(false) end })

hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("~/.local/bin/marka volume up"),       { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("~/.local/bin/marka volume down"),     { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("~/.local/bin/marka volume mute"),     { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("~/.local/bin/marka mic mute"),        { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("~/.local/bin/marka brightness up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("~/.local/bin/marka brightness down"), { locked = true, repeating = true })

hl.bind("Print",                hl.dsp.exec_cmd("~/.local/bin/marka capture"))
hl.bind("SUPER + Print",        hl.dsp.exec_cmd("~/.local/bin/marka capture screen"))
hl.bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd("~/.local/bin/marka capture region --record"))
hl.bind("SUPER + CTRL + Print", hl.dsp.exec_cmd("~/.local/bin/marka capture stop"))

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
