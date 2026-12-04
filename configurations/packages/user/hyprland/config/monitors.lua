-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "0x0",
    scale    = "1.5",
})
hl.monitor({
    output   = "DP-1",
    mode     = "preferred",
    position = "auto-right",
    scale    = "1",
})
hl.monitor({
    output   = "DP-2",
    mode     = "preferred",
    position = "auto-left",
    scale    = "1",
})
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "preferred",
    position = "auto-right",
    scale    = "auto",
})
hl.monitor({
    output   = "Unknown-1",
    disabled = true,
})
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
