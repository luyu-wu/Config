_G.darkMode = false
local darkMode = _G.darkMode
activeBor = "rgb(f0f0f0)"
inactiveBor =  "rgb(90a0a0)"
blurPasses = 2
if darkMode then
	activeBor = "rgb(606060)"
	inactiveBor = "rgb(303030)"
	blurPasses = 3
end
hl.config({
    general = {
        gaps_in          = 12,
        gaps_out         = 16,
        gaps_workspaces  = 0,
        border_size      = 0,
        col              = {
            active_border   = activeBor,
            inactive_border = inactiveBor,
        },
        resize_on_border = true,
    },

    layout = {
        single_window_aspect_ratio = { 8, 6 },
    },

    dwindle = {
        preserve_split = true,
    },

    scrolling = {
        column_width = 0.4,
    },

    input = {
        touchpad       = {
            scroll_factor        = 0.2,
            clickfinger_behavior = true,
            disable_while_typing = false,
            tap_and_drag         = true,
            natural_scroll       = true,
            drag_lock            = false,
        },
        tablet = {
        	output = "eDP-1",
        },
        sensitivity    = 0.4,
        accel_profile  = "flat",
        repeat_rate    = 50,
        force_no_accel = true,
        repeat_delay   = 200,
        emulate_discrete_scroll = 0,
        -- follow_mouse  = 2,
    },

    cursor = {
        enable_hyprcursor = true,
        inactive_timeout  = 0,
        use_cpu_buffer    = false,
        no_warps          = false,
        zoom_disable_aa	  = false,
    },

    gestures = {
        workspace_swipe_distance       = 700,
        workspace_swipe_cancel_ratio   = 0.1,
        workspace_swipe_direction_lock = false,
    },

    binds = {
        scroll_event_delay               = 0,
        hide_special_on_workspace_change = true,
        drag_center_window 				 = false
    },

    misc = {
        disable_autoreload         = false,
        allow_session_lock_restore = true,
        focus_on_activate          = true,
        animate_manual_resizes     = false,
        vrr                        = 0,
        initial_workspace_tracking = 0,
        middle_click_paste         = false,
        font_family                = "SF Pro",
        disable_hyprland_logo      = true,
        key_press_enables_dpms 	   = true,
        disable_splash_rendering   = true,
        force_default_wallpaper    = 0,
        float_force_onscreen = 1,
        --background_color	= "0x0000ff",
        enable_anr_dialog = false
    },

    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },

    xwayland = {
        enabled              = true,
        force_zero_scaling   = true,
        use_nearest_neighbor = true,
    },

    decoration = {
        rounding     = 16,
        rounding_power = 3,

        shadow       = {
            enabled        = true,
            range          = 36,
            render_power   = 4,
            color          = "rgba(00000030)",
            color_inactive = "rgba(00000020)",
        },
        dim_inactive = false,
        dim_strength = 0,
        dim_special  = 0.3,
        dim_around   = 0.6,


        blur = {
            enabled        = true,
            special        = false,
            popups         = false,
            input_methods  = true,
            xray           = false,
            ignore_opacity = false,
            size           = 6,
            passes         = blurPasses,
            contrast       = 1,
            brightness     = 1.2,
            vibrancy       = 0.17,
            noise          = 0,
            proportional = true,
            variant = "kawase",
        },
        motion_blur = {
        	enabled = false,
        	samples = 20,
        },
        wobble = {
        	enabled = false,
        	mesh = 6,
        	stiffness = 400,
        	damping = 16,
        }
 
    },

    render = {
        new_render_scheduling = true,
        use_shader_blur_blend = true,
        async_commit		  = true,
        cm_enabled			  = false
    },

    debug = {
        error_position = 1,
        overlay = false,
        suppress_errors = false,
    }
})
