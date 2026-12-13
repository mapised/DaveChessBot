local IS_DEBUG = os.getenv("LOCAL_LUA_DEBUGGER_VSCODE") == "1" and arg[2] == "debug"
if IS_DEBUG then
	require("lldebugger").start()

	function love.errorhandler(msg)
		error(msg, 2)
	end
end

function love.conf(t)
    -- System & Identity
    t.identity = "Dave Chess"  -- Name of the save directory
    t.version = "12.0"                  -- Target LÖVE version
    t.console = true                    -- Attach a console window (Windows only, great for debugging)
    t.accelerometerjoystick = false     -- False by default in 12.0
    t.highdpi = true

    -- Window Settings
    t.window.title = "Dave Chess"  -- The window title
    t.window.icon = "assets/pieces/gameroom/wn.png" -- File path to an image file to use as the window icon
    t.window.width = 600               -- Window width in pixels
    t.window.height = 600               -- Window height in pixels
    t.window.borderless = false         -- Remove window borders
    t.window.resizable = true           -- Let the user resize the window
    t.window.minwidth = 600             -- Minimum window width if resizable
    t.window.minheight = 600            -- Minimum window height if resizable
    t.window.fullscreen = false         -- Enable fullscreen mode
    t.window.fullscreentype = "desktop" -- Fullscreen type ("desktop" or "exclusive")
    t.window.vsync = 1                  -- Vertical sync (1 to enable, 0 to disable)
    t.window.msaa = 0                   -- Number of Multi-Sample Anti-Aliasing samples
    t.window.displayindex = 1           -- Updated for 12.0 (Index of the monitor to show the window on)
    t.window.depth = true

    -- Modules
    -- Explicitly setting unused modules to false improves performance and startup times.
    t.modules.audio = true
    t.modules.data = true
    t.modules.event = true
    t.modules.font = true
    t.modules.graphics = true
    t.modules.image = true
    t.modules.joystick = true
    t.modules.keyboard = true
    t.modules.math = true
    t.modules.mouse = true
    t.modules.physics = false           -- Disable if you are handling your own collisions
    t.modules.sound = true
    t.modules.system = true
    t.modules.thread = true
    t.modules.timer = true
    t.modules.touch = true
    t.modules.video = false             -- Disable if not playing video files
    t.modules.window = true
end
