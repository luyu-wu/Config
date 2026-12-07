hl.monitor({ output = "", mode = "1920x1080", position = "auto", scale = 1 })

-- eDP-1 (laptop screen)
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1280@60",--"2256x1504@60",
    position = "0x0",
    --mirror = "DP-3",
    --bitdepth = 8,
   	--disabled = true,
    scale    = 1,
})

hl.monitor({
    output   = "desc:Ancor Communications Inc ASUS VP239 GBLMTJ020833",
	vrr = 1,
	mode     = "1920x1080@72",
    position = "-1920x0",--"-792x-2160",
    disabled = false,
    scale    = 1,
})
