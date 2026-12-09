print("🔁 init.lua executed")
hs.alert("✅ Hammerspoon config loaded")

-- Identify the screen
local laptopScreen = "Built-in Retina Display"

-- Create a filter specifically for Google Meet windows
local meetFilter = hs.window.filter.new()
meetFilter:setAppFilter('Google Chrome', {
    allowTitles = "Meet %-" -- This matches the "Meet - abc-defg-hij" format
})

-- Trigger when a window matches the filter (created or focused)
meetFilter:subscribe(hs.window.filter.windowCreated, function(win)
    local targetScreen = hs.screen.find(laptopScreen)
    
    if targetScreen and win:screen() ~= targetScreen then
        -- Small pause to let Chrome stabilize the new tab/window
        hs.timer.doAfter(0.2, function()
            -- Pop the tab out into its own window (Cmd+N style behavior)
            -- Note: If you already clicked "Join" and it's a tab, 
            -- this move command works best if it's already its own window.
            win:moveToScreen(targetScreen)
            win:maximize()
            win:focus()
            hs.alert.show("Meeting moved to Laptop")
        end)
    end
end)

-- Reload config automatically when saved
hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", hs.reload):start()
hs.alert.show("Hammerspoon Config Loaded")
