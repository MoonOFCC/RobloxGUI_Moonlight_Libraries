--[[
    MoonLib - Complete feature showcase
    ===========================================================
    Paste this whole file into a LocalScript (Studio) or an executor
    script. It builds a "Moon" dashboard with every feature the
    library offers: themes (plus shareable one-line theme tokens
    with preview-then-commit), announcements (coalescing toasts,
    progress toasts, optional action pill with a callback),
    tab badges (themeable via BadgeColor / BadgeTextColor),
    icon-less tabs, window zoom, two-step danger buttons,
    async progress rows with lifetimes and cross-tab placement
    (Window:GetTab), the tab transition family
    (Fade, Drop-In, Pop, Focus, Ripple) and the
    announcement history, and edge-attached toolbars.

    2.34: element handles (SetText/SetEnabled/SetVisible/:Destroy on
    every element), focus mode (Window:PauseAnnouncements — non-Error
    toasts go history-only, Errors pierce), per-type toast sounds
    (Window:SetAnnounceSound) plus ClickSound/HoverSound/UnhoverSound/
    Tooltip on any element via a trailing options table (or :SetClickSound
    etc. on the returned handle), and MoonLib:CopyToClipboard (the
    library's own executor-safe clipboard helpers).

    2.35: error boundary (MoonLib:CreateWindow fails -> nil + a visible
    fallback panel; every Tab:Create* factory is pcall-guarded ->
    AnnounceError + nil instead of a dead script), NumberInput stepper
    (Tab:CreateNumberInput), copyable readout (Tab:CreateCopyButton),
    gradient editor (Tab:CreateGradientPicker — pinned end stops), and
    the separate console menu (Window:SeparateConsoleMenu(true) — x
    button only hides it, log persists, 300-entry cap).

    Announcements: Window:SetAnnounceBaseColor(true) forces every
    notification (all five states) to follow BaseColor instead of the
    type's defined color (default false). Window:SetAnnounceCustomIcon
    picks a custom image for the Custom state (default star).

    The executor example below loads the library from its raw URL.
    Alternatively, require it as a ModuleScript in Studio:

        local MoonLib = require(script.Parent.MoonLib)
]]

local MoonLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/MoonOFCC/RobloxGUI_Moonlight_Libraries/refs/heads/main/Moonlight%20Vintage%20Library/Moonlight-library_Vintage.lua"))()
-- local MoonLib = require(script.Parent.MoonLib) -- Studio alternative

-- Constructor theme: ONLY the keys you provide are applied.
-- Omit a key and it keeps the default.
local Window = MoonLib:CreateWindow("Moon", nil, {
    BaseColor = Color3.fromRGB(138, 140, 248), -- indigo accent (default anyway)
    -- Sidebar = Color3.fromRGB(20, 26, 38), -- Uncomment to customize one thing at a time
})

-- User card (bottom-left). Omit the call to hide it, or: Window:SetUserVisible(false)
Window:SetUser("Moon", "Owner", nil, Color3.fromRGB(233, 196, 106))
-- Window:SetDefaultSubtitle("Server overview and recent activity") -- optional: one subtitle for every tab without its own

-- =====================================================
--  HOME TAB — photo-style overview
-- =====================================================
local Home = Window:CreateTab("Home", nil, 1)
Home:SetSubtitle("Server overview and recent activity")

Home:CreateStatCard("Players", "1", nil, 1)
Home:CreateStatCard("Server uptime", "0m", nil, 2)
Home:CreateStatCard("Average ping", "0 ms", nil, 3)
Home:CreateStatCard("Staff online", "1", nil, 4)

Home:CreateHeader("PROFILE CARD", "Bottom-left of the sidebar — name, rank, presence bubble", 20)
Home:CreateButton("SetProfileName('Moon')", function()
    Window:SetProfileName("Moon")
end, nil, 21)
Home:CreateButton("SetProfileName('Traveler')", function()
    Window:SetProfileName("Traveler")
end, nil, 22)
Home:CreateButton("SetProfileRank('Owner', gold)", function()
    Window:SetProfileRank("Owner", Color3.fromRGB(233, 196, 106))
end, nil, 23)
Home:CreateButton("SetProfileRank('Admin', red)", function()
    Window:SetProfileRank("Admin", Color3.fromRGB(255, 110, 110))
end, nil, 24)
Home:CreateButton("SetPresenceColor(green)", function()
    Window:SetPresenceColor(Color3.fromRGB(65, 217, 141))
end, nil, 25)
Home:CreateButton("SetPresenceColor(red)", function()
    Window:SetPresenceColor(Color3.fromRGB(242, 104, 104))
end, nil, 26)
Home:CreateButton("SetPresenceStyle('Dot')", function()
    Window:SetPresenceStyle("Dot")
end, nil, 27)
Home:CreateButton("SetPresenceStyle('Ring')", function()
    Window:SetPresenceStyle("Ring")
end, nil, 28)
Home:CreateButton("SetPresenceStyle('Hidden')", function()
    Window:SetPresenceStyle("Hidden")
end, nil, 29)
Home:CreateButton("SetPresenceImage(asset)", function()
    -- Pass any asset id to decorate the bubble yourself; omit for the plain dot.
    Window:SetPresenceImage("rbxassetid://5936124050")
end, nil, 30)
Home:CreateButton("SetPresenceImage(nil) — clear", function()
    Window:SetPresenceImage(nil)
end, nil, 31)

Home:CreateHeader("QUICK ACTIONS", "Every button here fires an announcement", 5)
Home:CreateButton("Announce maintenance", function()
    Window:AnnounceWarn("Restart in 10 minutes.", "Maintenance", 6)
end, nil, 6)
Home:CreateButton("Broadcast to server", function()
    Window:AnnounceInfo("Welcome to the server, traveler!", "Broadcast", 5)
end, nil, 7)
Home:CreateButton("Heal everyone", function()
    Window:AnnounceSuccess("Full heal granted.", "Heal", 4)
end, nil, 8)
Home:CreateButton("Something broke", function()
    Window:AnnounceError("Storage quota reached.", "Error", 0) -- 0 = sticky
end, nil, 9)

-- =====================================================
--  CONTROLS TAB — every input element
-- =====================================================
local Controls = Window:CreateTab("Controls", nil, 2)
Controls:SetSubtitle("Toggles, sliders, textboxes and dropdowns")

Controls:CreateLabel("I'm a plain CreateLabel", 1)
Controls:CreateHeader("SECTION HEADER", "Subtitles work with CreateHeader too", 2)

Controls:CreateToggle("Enable sprint", true, function(enabled)
    print("Sprint:", enabled)
end, 3)

Controls:CreateSlider("Walk speed", true, function(enabled, value)
    print("Slider:", enabled, value)
end, 16, 16, 100, 4)

Controls:CreateTextbox("Broadcast", "Type something and press Enter...", function(text, enterPressed)
    if enterPressed and text ~= "" then
        Window:AnnounceInfo(text, "Broadcast", 4)
    end
end, 5, nil, "")

Controls:CreateDropdown("Difficulty", {
    [1] = "Easy",
    [2] = "Normal",
    [3] = "Hard",
}, function(value, id)
    print("Difficulty:", value, "->", id)
end, 6)

Controls:CreateDropdown("Modules (multi)", {
    [1] = "Aimbot",
    [2] = "ESP",
    [3] = "Fly",
    [4] = "Speed",
    [5] = "Noclip",
}, function(values, ids)
    print("Selected", #values, "modules")
end, 7, nil, true)

-- Options can also be a function, re-evaluated every time the dropdown opens.
Controls:CreateDropdown("Live list (function)", function()
    return {
        [1] = "Tick: " .. tostring(os.time()),
        [2] = "Random: " .. tostring(math.random(1, 1000)),
    }
end, function(value, id)
    print("Live option:", value)
end, 8)

Controls:CreateInfoCard(
    "Did you know?",
    "Dropdowns accept a table or a function. Function options refresh on open.",
    nil, 9
)

-- Fresh rows need fresh LayoutOrders, so each run of either demo below
-- gets its own order from this counter (never a tie, never out of order).
local jobCounter = 0
local jobRunning = false
local spawnedRows = {}

Controls:CreateHeader("ASYNC WORK", "Progress rows for jobs with or without a known duration", 10)

-- A determinate job: the bar tweens to i / total as you call :SetValue.
Controls:CreateButton("Simulate a 4-second job (determinate)", function()
    if jobRunning then
        return
    end

    jobRunning = true
    jobCounter = jobCounter + 1
    local job = Controls:CreateProgress("Banning players...", "0 / 20", 100 + jobCounter, Color3.fromRGB(242, 104, 104), 8)
    table.insert(spawnedRows, job)

    task.spawn(function()
        for i = 1, 20 do
            task.wait(0.2)
            job:SetValue(i / 20)
            job:SetSubtitle(("%d / 20"):format(i))
        end

        job:Done("All 20 players banned.")
        jobRunning = false
    end)
end, nil, 11)

-- An indeterminate job: a shimmer slides across the bar until done.
Controls:CreateButton("Simulate a job of unknown length (indeterminate)", function()
    if jobRunning then
        return
    end

    jobRunning = true
    jobCounter = jobCounter + 1
    local job = Controls:CreateProgress("Contacting the server...", nil, 100 + jobCounter, nil, 8)
    table.insert(spawnedRows, job)
    job:SetIndeterminate(true)

    task.delay(2.5, function()
        job:SetIndeterminate(false)
        job:Done("Server responded.")
        jobRunning = false
    end)
end, nil, 12)

-- CreateDangerButton: silent on first click, arms red, fires on the
-- second click inside 3 seconds. Anything else unarms it.
Controls:CreateDangerButton("Wipe ALL player data (click twice)", function()
    Window:AnnounceSuccess("Player data wiped. This was only a demo.", "DangerButton", 4)
end, 13)

-- Element handles + sounds (2.34): every element returns a table with
-- .Frame and handle methods. Basic elements (Label/Header/InfoCard/
-- StatCard/Button/DangerButton) get :SetText/:GetText/:SetEnabled.
-- StatCard's SetText targets the VALUE. SetEnabled swallows the
-- primary callback and dims the row. Every element also takes a
-- trailing options table: { ClickSound=, HoverSound=, UnhoverSound=,
-- Tooltip= } — or set them later with :SetClickSound(id) etc.
-- (Sound ids below are illustrative; use any valid audio asset id —
-- missing ids are silently ignored, never errors.)
Controls:CreateHeader("ELEMENT HANDLES & SOUNDS (2.34)", "Every element is scriptable now", 40)
local handleLabel = Controls:CreateLabel("Handle label - click below to rewrite me", 41)
local labelClicks = 0
Controls:CreateButton("Label: SetText('clicked xN')", function()
    labelClicks = labelClicks + 1
    handleLabel:SetText(("Handle label - clicked x%d"):format(labelClicks))
end, nil, 42)
local handleStat = Controls:CreateStatCard("Click counter", "0", nil, 43)
local statCount = 0
Controls:CreateButton("StatCard: SetText targets the VALUE", function()
    statCount = statCount + 1
    handleStat:SetText(tostring(statCount))
end, nil, 44)
Controls:CreateButton("StatCard: toggle SetEnabled (dims + zeroes)", function()
    handleStat:SetEnabled(not handleStat:IsEnabled())
end, nil, 45)
local disabledBtn = Controls:CreateButton("I am disabled - clicking does nothing", function()
    Window:AnnounceInfo("This can never fire.", "Disabled", 3)
end, nil, 46)
disabledBtn:SetEnabled(false)
Controls:CreateButton("Toggle the disabled button", function()
    disabledBtn:SetEnabled(not disabledBtn:IsEnabled())
end, nil, 47)
Controls:CreateButton("Button with Click/Hover sounds + tooltip", function()
    Window:AnnounceInfo("You clicked the soundy button.", "Sounds", 3)
end, nil, 48, {
    ClickSound = "rbxassetid://9118823106",
    HoverSound = "rbxassetid://9118823106",
    Tooltip = "Sounds + tooltip come from the options table",
})
local soundyToggle = Controls:CreateToggle("Toggle with tooltip + sounds", true, function() end, 49, nil, {
    ClickSound = "rbxassetid://9118823106",
    Tooltip = "Hover and click - tooltip from options",
})
Controls:CreateButton("Swap the toggle's click sound (:SetClickSound)", function()
    soundyToggle:SetClickSound("rbxassetid://9118823106")
    Window:AnnounceInfo("Toggle click sound set via :SetClickSound(id).", "Handles", 3)
end, nil, 50)
Controls:CreateInfoCard("Card with a tooltip", "Hover over this card to see it.", nil, 51, {
    Tooltip = "InfoCard tooltip - set via options",
})
Controls:CreateLabel("Press me - labels answer presses too", 52, nil, {
    ClickSound = "rbxassetid://9118823106",
    Tooltip = "Passive elements fire ClickSound on press (InputBegan filter)",
})

Controls:CreateHeader("WINDOW ZOOM", "SetWindowScale(0.5 - 2) scales the whole window", 14)
Controls:CreateButton("SetWindowScale(0.8) - compact", function()
    Window:SetWindowScale(0.8)
end, nil, 15)
Controls:CreateButton("SetWindowScale(1) - default", function()
    Window:SetWindowScale(1)
end, nil, 16)
Controls:CreateButton("SetWindowScale(1.3) - large", function()
    Window:SetWindowScale(1.3)
end, nil, 17)

-- Tab badges: numbers cap at "9+" and hide at 0/nil; an asset id
-- shows as a round image badge; anything else becomes a text pill.
Controls:CreateHeader("TAB BADGES", "SetBadge drives the pill on the sidebar tab", 18)
Controls:CreateButton("Home badge: 3", function()
    Home:SetBadge(3)
end, nil, 19)
Controls:CreateButton("Home badge: 27 (renders as 9+)", function()
    Home:SetBadge(27)
end, nil, 21)
Controls:CreateButton("Home badge: image", function()
    Home:SetBadge("rbxassetid://5936124050")
end, nil, 22)
Controls:CreateButton("Home badge: text pill", function()
    Home:SetBadge("NEW")
end, nil, 23)
Controls:CreateButton("Home badge: hide", function()
    Home:SetBadge(nil)
end, nil, 24)
-- CreateTab(name, -1, order) = no icon at all; nil keeps the letter.
Controls:CreateButton("Home icon: remove (SetTabIcon(-1))", function()
    Home:SetTabIcon(-1)
end, nil, 25)
Controls:CreateButton("Home icon: restore letter", function()
    Home:SetTabIcon(nil)
end, nil, 26)
-- Rows may be spawned on ANY tab by name; here the job lands on Logs.
Controls:CreateButton("Simulate job on the Logs tab (GetTab)", function()
    local LogsTab = Window:GetTab("Logs")

    if not LogsTab then
        return
    end

    jobCounter = jobCounter + 1
    local job = LogsTab:CreateProgress("Cross-tab job", "spawned from Controls...", 100 + jobCounter, nil, 8)
    table.insert(spawnedRows, job)

    task.spawn(function()
        for i = 1, 10 do
            task.wait(0.25)
            job:SetValue(i / 10)
            job:SetSubtitle(("%d / 10"):format(i))
        end

        job:Done("Done - this row ran on the Logs tab.")
    end)
end, nil, 27)
-- Force-remove every row this demo spawned (rows also self-remove
-- after their lifetime runs out).
Controls:CreateButton("Remove spawned progress rows", function()
    for _, row in ipairs(spawnedRows) do
        row:Destroy()
    end

    table.clear(spawnedRows)
    Window:AnnounceInfo("Progress rows removed.", "Progress", 3)
end, nil, 28)

-- ===== Color picker & keybind recorder modals =====
local accentPicker = Controls:CreateColorPicker("Accent color", Color3.fromRGB(242, 104, 104), function(color)
    print("Accent picked:", color)
end, 29)

Controls:CreateKeybindRecorder("Cast slot 1", Enum.KeyCode.Q, function(key)
    print("Cast slot 1:", key and key.Name or "unbound")
end, 30)

Controls:CreateButton("Print picked accent", function()
    Window:AnnounceInfo("Accent is " .. tostring(accentPicker:GetValue()), "GetValue", 4)
end, nil, 31)

-- =====================================================
--  ANNOUNCE TAB — the states (Info/Success/Warn/Error + your Custom color)
-- =====================================================
local Notify = Window:CreateTab("Announce", nil, 3)
Notify:SetSubtitle("Info = accent | Success = green | Warn = yellow | Error = red | Custom = your color")

Notify:CreateAnnouncement("Info", "This banner follows your accent color (BaseColor). Try a theme below.", "Info", 1)
Notify:CreateAnnouncement("Success", "This banner is forced green — themes cannot change it.", "Success", 2)
Notify:CreateAnnouncement("Warning", "This banner is forced yellow — themes cannot change it.", "Warn", 3)
Notify:CreateAnnouncement("Error", "This banner is forced red — themes cannot change it.", "Error", 4)
Notify:CreateAnnouncement("Custom", "This banner uses the color you passed to it (pink here).", "Custom", 5, Color3.fromRGB(255, 105, 180))

Notify:CreateButton("Toast: Info", function()
    Window:Announce("Info", "Something noteworthy happened.", "Info", 5)
end, nil, 6)
Notify:CreateButton("Toast: Success", function()
    Window:AnnounceSuccess("Everything went fine.", "Success", 4)
end, nil, 7)
Notify:CreateButton("Toast: Warn", function()
    Window:AnnounceWarn("Double-check your settings.", "Warning", 6)
end, nil, 8)
Notify:CreateButton("Toast: Error (sticky)", function()
    -- Error is sticky by default; pass 0 explicitly or omit the duration.
    Window:AnnounceError("This one stays until you close it.", "Error")
end, nil, 9)
Notify:CreateButton("Toast: Error (10s timer)", function()
    -- ...but pass a duration and it times out with a timer like the others.
    Window:AnnounceError("This one hides after 10 seconds.", "Error", 10)
end, nil, 10)
Notify:CreateButton("Toast: Custom (pink)", function()
    -- Custom takes a color argument: Window:AnnounceCustom(msg, title, color, duration)
    Window:AnnounceCustom("Custom accent, your rules.", "Custom", Color3.fromRGB(255, 105, 180), 5)
end, nil, 11)
Notify:CreateButton("Toast: Custom (cyan, sticky)", function()
    Window:AnnounceCustom("Sticky, and cyan.", "Custom", Color3.fromRGB(94, 234, 212), 0)
end, nil, 12)

-- Notification color mode (default OFF = each type keeps its color).
-- Flip it ON to make EVERY notification follow BaseColor instead.
local forceBaseColor = false
local baseColorToggle
baseColorToggle = Notify:CreateButton("Toggle: notifications follow BaseColor (currently OFF)", function()
    forceBaseColor = not forceBaseColor
    Window:SetAnnounceBaseColor(forceBaseColor)
    -- Existing in-page banners refresh instantly; toasts pick it up on next show.
    baseColorToggle.Frame.Text = forceBaseColor
        and "Toggle: notifications follow BaseColor (currently ON)"
        or "Toggle: notifications follow BaseColor (currently OFF)"
end, nil, 13)

-- Custom-type icon: default is a star. Pass your own image to replace it.
local customIconSet = false
local iconToggle
iconToggle = Notify:CreateButton("Toggle: Custom icon = star / custom image (currently star)", function()
    customIconSet = not customIconSet
    Window:SetAnnounceCustomIcon(customIconSet and "rbxassetid://5936124050" or nil)
    iconToggle.Frame.Text = customIconSet
        and "Toggle: Custom icon = star / custom image (currently custom)"
        or "Toggle: Custom icon = star / custom image (currently star)"
end, nil, 14)

-- Per-type toast sounds (2.34): Window:SetAnnounceSound(state, id) plays
-- a sound whenever a toast of that type is created; nil clears it.
-- Any call can override with Sound = id in its options table
-- (Sound = false silences just that one fire).
Notify:CreateButton("SetAnnounceSound('Success', id)", function()
    Window:SetAnnounceSound("Success", "rbxassetid://9118823106")
    Window:AnnounceSuccess("Success toasts now play a chime.", "AnnounceSound", 4)
end, nil, 30)
Notify:CreateButton("SetAnnounceSound('Success', nil) -- clear", function()
    Window:SetAnnounceSound("Success", nil)
    Window:AnnounceInfo("Success chime cleared.", "AnnounceSound", 4)
end, nil, 31)
Notify:CreateButton("One-off Sound override in the announce table", function()
    Window:Announce({ Title = "One-off", Message = "Plays its own chime, ignoring SetAnnounceSound.", State = "Info", Duration = 4, Sound = "rbxassetid://9118823106" })
end, nil, 32)
Notify:CreateButton("Toast body sounds (hover / click / tooltip)", function()
    Window:Announce({
        Title = "Body sounds",
        Message = "Hover me, then press me.",
        State = "Success",
        Duration = 6,
        HoverSound = "rbxassetid://9118823106",
        ClickSound = "rbxassetid://9118823106",
        Tooltip = "Toasts accept the same options table",
    })
end, nil, 33)

-- Focus mode (2.34): non-Error toasts never appear. They still land in
-- GetAnnounceHistory() with announcementSuppressed = true, so you can
-- audit them silently. Errors always pierce.
local focusMode = false
local focusToggle
focusToggle = Notify:CreateButton("Focus mode: OFF (Info / Success / Warn show)", function()
    focusMode = not focusMode
    Window:PauseAnnouncements(focusMode)
    focusToggle.Frame.Text = focusMode
        and "Focus mode: ON (non-Error toasts are history-only; Errors pierce)"
        or "Focus mode: OFF (Info / Success / Warn show)"
end, nil, 34)
Notify:CreateButton("Fire Info toast (watch focus mode)", function()
    Window:AnnounceInfo("If focus mode is ON, this never appears - check history.", "Focus", 4)
end, nil, 35)
Notify:CreateButton("Fire Error toast (always pierces)", function()
    Window:AnnounceError("Errors always appear, even in focus mode.", "Focus", 5)
end, nil, 36)

Notify:CreateButton("Toast: Custom (uses your icon setting)", function()
    -- The window's SetAnnounceCustomIcon applies here automatically:
    -- star by default, your image once you flip the toggle above.
    Window:AnnounceCustom("Same call, icon comes from the setting.", "Custom", Color3.fromRGB(255, 105, 180), 5)
end, nil, 15)

Notify:CreateAnnouncement(
    "Icon demo",
    "This banner uses a custom icon image instead of a glyph.",
    "Custom", 16, Color3.fromRGB(255, 105, 180),
    "rbxassetid://5936124050" -- per-banner icon override (:SetIcon(nil) resets to the window default)
)

-- Window:GetAnnounceHistory() -> a COPY of every announcement fired this
-- session: { timestamp, announcingUser, announcementMessage,
-- announcementType, announcementDuration } (duration 0 = sticky).
-- There is no history viewer UI — this is how you audit it yourself.
-- Toast queueing / coalescing: 8 identical toasts fired back-to-back
-- merge into ONE live toast with a " x8" suffix instead of stacking.
Notify:CreateButton("Spam 8 identical toasts (coalesced)", function()
    for _ = 1, 8 do
        Window:AnnounceSuccess("Coalesce demo fired.", "Coalesce", 5)
    end
end, nil, 18)

-- Progress toast: a sticky toast with a filling accent bar.
-- :Done() fills it green and auto-hides after 4 seconds.
Notify:CreateButton("Progress toast job (3s)", function()
    local job = Window:AnnounceProgress("Banning players...", "Starting...")

    task.spawn(function()
        for i = 1, 10 do
            task.wait(0.3)
            job:SetValue(i / 10)
            job:SetMessage(("Banned %d/10..."):format(i))
        end

        job:Done("Done — 10 players banned.")
    end)
end, nil, 19)

-- Toasts can carry one action pill (right edge, under the x).
-- Clicking it runs your callback and dismisses the toast.
Notify:CreateButton("Toast with an 'Undo' action", function()
    Window:AnnounceWarn("Banned 'xX_DarkLord_Xx' for toxicity.", "Moderation", 8, {
        Label = "Undo",
        Callback = function()
            Window:AnnounceInfo("Ban reverted. No ban was applied.", "Moderation", 4)
        end,
    })
end, nil, 20)

Notify:CreateButton("Print announce history", function()
    local history = Window:GetAnnounceHistory()
    print(("-- Announce history (%d) --"):format(#history))

    for _, entry in ipairs(history) do
        print(("  [%s] %s - %s (%s, %ss)%s"):format(
            os.date("%H:%M:%S", entry.timestamp),
            entry.announcingUser,
            entry.announcementMessage,
            entry.announcementType,
            tostring(entry.announcementDuration),
            entry.announcementSuppressed and "   [suppressed]" or ""))
    end

    Window:AnnounceInfo(("%d announcements this session (see the output)."):format(#history), "GetAnnounceHistory", 4)
end, nil, 17)

-- =====================================================
--  THEMES TAB — the new custom theme system
-- =====================================================
local Themes = Window:CreateTab("Themes", nil, 4)
Themes:SetSubtitle("Change one key or the whole look — the rest stays untouched")
local dividerFlipped = false
local badgeColorFlipped = false
local badgeTextFlipped = false

Themes:CreateHeader("BUILT-IN PRESETS", "Registered out of the box", 1)
for _, preset in ipairs({ "Vantage", "Ocean", "Crimson", "Emerald", "Gold" }) do
    Themes:CreateButton("Apply preset: " .. preset, function()
        Window:ThemeLoad(preset)
    end, nil, 10)
end

Themes:CreateButton("SetDividerColor(vivid) / Reset", function()
    -- The segment separator lines (sidebar divider, header divider) are
    -- theme-driven. One-key setter, like every other surface color.
    dividerFlipped = not dividerFlipped
    Window:SetDividerColor(dividerFlipped and Color3.fromRGB(138, 140, 248) or Color3.fromRGB(46, 56, 83))
end, nil, 15)

Themes:CreateHeader("REGISTER CUSTOM THEMES", "Register once, load anywhere, anytime", 20)

Themes:CreateButton("Register/overwrite + apply 'Midnight'", function()
    -- Re-registering "Midnight" REPLACES the old snapshot — no duplicates,
    -- the registry never holds more than one entry per name.
    MoonLib:RegisterTheme("Midnight", {
        MainBackground = Color3.fromRGB(12, 12, 18),
        Sidebar = Color3.fromRGB(15, 15, 24),
        Card = Color3.fromRGB(22, 22, 34),
        Panel = Color3.fromRGB(22, 22, 34),
        PanelLight = Color3.fromRGB(30, 30, 46),
        CardHover = Color3.fromRGB(30, 30, 46),
        Input = Color3.fromRGB(18, 18, 28),
        BaseColor = Color3.fromRGB(178, 140, 255),
        TabActiveColor = Color3.fromRGB(34, 30, 54),
        TabsStrokeColor = Color3.fromRGB(120, 100, 180),
        Border = Color3.fromRGB(44, 40, 66),
        BrightBorder = Color3.fromRGB(90, 80, 130),
    })

    Window:ThemeLoad("Midnight")
    Window:AnnounceSuccess("Theme 'Midnight' registered and applied.", "Themes", 4)
end, nil, 21)

Themes:CreateButton("Save CURRENT theme as 'MyTheme'", function()
    Window:ThemeSave("MyTheme")
    Window:AnnounceSuccess("Saved. Window:ThemeLoad('MyTheme') restores it.", "Themes", 5)
end, nil, 22)

Themes:CreateButton("Load 'MyTheme'", function()
    if not Window:ThemeLoad("MyTheme") then
        Window:AnnounceWarn("Save the theme first with the button above.", "Themes", 4)
    end
end, nil, 23)

Themes:CreateButton("List registered themes", function()
    local names = MoonLib:GetRegisteredThemes()
    local joined = table.concat(names, ", ")

    print("Registered themes:", joined)
    Window:AnnounceInfo(joined, "Registered themes", 6)
end, nil, 24)

Themes:CreateHeader("PARTIAL THEMES", "Only the keys you provide change", 30)

Themes:CreateButton("Accent only (background stays!)", function()
    Window:SetTheme({ BaseColor = Color3.fromRGB(255, 120, 200) })
    -- Cards, sidebar, text, background... all stay exactly as they are.
end, nil, 31)

Themes:CreateButton("Background image only", function()
    Window:SetTheme({
        BackgroundImage = "rbxassetid://5936124050", -- any wallpaper asset; omit if you have none
        BackgroundImageTransparency = 0.55,
    })
    -- Colors, fonts, corners: untouched. Only the background changed.
end, nil, 32)

Themes:CreateButton("Tab strokes only", function()
    Window:SetTheme({
        TabsStrokeColor = Color3.fromRGB(255, 214, 90),
        TabStrokeThickness = 2,
        TabStrokeTransparency = 0,
    })
end, nil, 33)

Themes:CreateButton("Font + corners only", function()
    Window:SetTheme({
        Font = Enum.Font.Gotham, -- or { Regular = ..., Bold = ... }
        CornerRadius = 16,
    })
end, nil, 34)

Themes:CreateButton("Full background config (sprite sheet)", function()
    Window:SetBackground({
        Image = "rbxassetid://5936124050",
        Rows = 1,
        Columns = 1,
        FrameCount = 1,
        FrameRate = 12,
        ImageTransparency = 0.4,
        ScaleType = Enum.ScaleType.Crop,
    })
end, nil, 35)

Themes:CreateButton("Reset background (solid)", function()
    Window:SetTheme({ Background = Color3.fromRGB(16, 23, 40) })
end, nil, 36)

Themes:CreateHeader("TAB TRANSITION", "Fade | Drop-In | Pop | Focus | Ripple | None — switch between any two tabs to see it", 37)

Themes:CreateButton("SetTabTransition('Fade')", function()
    Window:SetTabTransition("Fade")
end, nil, 38)
Themes:CreateButton("SetTabTransition('Drop-In')", function()
    Window:SetTabTransition("Drop-In")
end, nil, 39)
Themes:CreateButton("SetTabTransition('Pop')", function()
    Window:SetTabTransition("Pop")
end, nil, 40)
Themes:CreateButton("SetTabTransition('Focus')", function()
    Window:SetTabTransition("Focus")
    Window:AnnounceInfo("Focus — items fade in and settle from a slight zoom. Switch tabs!", "Transition", 5)
end, nil, 41)
Themes:CreateButton("SetTabTransition('Ripple')", function()
    Window:SetTabTransition("Ripple")
    Window:AnnounceInfo("Ripple — fade in bottom-to-top, starting at the bottom of the visible area. Switch tabs!", "Transition", 5)
end, nil, 42)
Themes:CreateButton("SetTabTransition('None')", function()
    Window:SetTabTransition("None")
end, nil, 43)
local outerAnimationRainbow = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 84, 84)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 176, 59)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 232, 96)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(111, 255, 139)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(78, 205, 255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(140, 130, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 84, 84)),
})

Themes:CreateHeader("OUTER BORDER ANIMATION", "Wave | Heartbeat — options = { Speed = Hz, Thickness = px } | 'None' restores the static stroke", 44)

Themes:CreateButton("SetOuterColorAnimation(sky -> pink, 'Wave')", function()
    Window:SetOuterColorAnimation(ColorSequence.new(Color3.fromRGB(80, 180, 255), Color3.fromRGB(255, 120, 200)), "Wave")
    Window:AnnounceInfo("Wave — the ColorSequence gradient rotates around the window border, one revolution per second.", "Outer animation", 4)
end, nil, 45)
Themes:CreateButton("SetOuterColorAnimation(rainbow, 'Wave')", function()
    Window:SetOuterColorAnimation(outerAnimationRainbow, "Wave")
end, nil, 46)
Themes:CreateButton("SetOuterColorAnimation(rainbow, 'Wave', { Speed = 2.5 }) — faster", function()
    Window:SetOuterColorAnimation(outerAnimationRainbow, "Wave", { Speed = 2.5 })
end, nil, 47)
Themes:CreateButton("SetOuterColorAnimation(rainbow, 'Wave', { Speed = 0.4 }) — slower", function()
    Window:SetOuterColorAnimation(outerAnimationRainbow, "Wave", { Speed = 0.4 })
end, nil, 48)
Themes:CreateButton("SetOuterColorAnimation(crimson, 'Heartbeat')", function()
    Window:SetOuterColorAnimation(ColorSequence.new(Color3.fromRGB(255, 96, 96), Color3.fromRGB(160, 32, 32)), "Heartbeat")
    Window:AnnounceInfo("Heartbeat — the gradient stays static; transparency and thickness surge in a lub-dub rhythm.", "Outer animation", 4)
end, nil, 49)
Themes:CreateButton("SetOuterColorAnimation(emerald, 'Heartbeat', { Speed = 1.5, Thickness = 2 })", function()
    Window:SetOuterColorAnimation(ColorSequence.new(Color3.fromRGB(120, 255, 170), Color3.fromRGB(20, 120, 60)), "Heartbeat", { Speed = 1.5, Thickness = 2 })
end, nil, 50)
Themes:CreateButton("Print current outer animation (getters)", function()
    local cfg = Window:GetOuterColorAnimation()

    if cfg then
        print(("Outer animation: %s (speed %s Hz)"):format(cfg.AnimationType, tostring(cfg.Speed)))
    else
        print("Outer animation: off (static BrightBorder stroke)")
    end

    print("GetOuterColorAnimationSpeed():", Window:GetOuterColorAnimationSpeed())
    print("Thickness:", cfg and cfg.Thickness or "n/a (off)")
end, nil, 51)
Themes:CreateButton("SetOuterColorAnimation(nil, 'None') — static stroke", function()
    Window:SetOuterColorAnimation(nil, "None")
end, nil, 52)

Themes:CreateHeader("INDIVIDUAL SETTERS", "Same power, one key per call", 54)
Themes:CreateButton("SetCornerRadius(4) — sharp", function()
    Window:SetCornerRadius(4)
end, nil, 55)
Themes:CreateButton("SetCornerRadius(18) — round", function()
    Window:SetCornerRadius(18)
end, nil, 56)
Themes:CreateButton("SetTabsStrokeColor(red)", function()
    Window:SetTabsStrokeColor(Color3.fromRGB(255, 90, 90))
end, nil, 57)
Themes:CreateButton("SetSecondaryColor(teal)", function()
    -- On-state switches, textbox backgrounds and slider rails.
    Window:SetSecondaryColor(Color3.fromRGB(94, 234, 212))
end, nil, 58)
Themes:CreateButton("SetTabActiveColor(deep blue)", function()
    Window:SetTabActiveColor(Color3.fromRGB(20, 40, 80))
end, nil, 59)
Themes:CreateButton("SetSecondaryColor(reset)", function()
    Window:SetSecondaryColor(Color3.fromRGB(40, 50, 77))
end, nil, 60)
Themes:CreateButton("SetFont(Gotham)", function()
    Window:SetFont(Enum.Font.Gotham)
end, nil, 61)
Themes:CreateButton("SetElementStrokeColor(gold)", function()
    -- Strokes of buttons & elements inside tabs (cards, dropdowns...).
    Window:SetElementStrokeColor(Color3.fromRGB(233, 196, 106))
end, nil, 62)
Themes:CreateButton("SetFont(Code)", function()
    Window:SetFont(Enum.Font.Code)
end, nil, 63)
Themes:CreateButton("SetElementStrokeColor(reset)", function()
    Window:SetElementStrokeColor(Color3.fromRGB(63, 76, 111))
end, nil, 64)
Themes:CreateButton("BackgroundImageTransparency(0.7)", function()
    Window:SetBackgroundImageTransparency(0.7)
end, nil, 65)
Themes:CreateButton("SetTabStrokeThickness(0) — hide stroke", function()
    Window:SetTabStrokeThickness(0)
end, nil, 66)
Themes:CreateButton("SetTabStrokeThickness(1) — thin", function()
    Window:SetTabStrokeThickness(1)
end, nil, 67)
Themes:CreateHeader("GETTERS", "Everything is readable too", 68)
Themes:CreateButton("Print current theme", function()
    local theme = Window:GetTheme()

    for key, value in pairs(theme) do
        if type(value) == "table" then
            local parts = {}

            for k, v in pairs(value) do
                parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
            end

            print(("theme.%s = { %s }"):format(tostring(key), table.concat(parts, ", ")))
        else
            print(("theme.%s = %s"):format(tostring(key), tostring(value)))
        end
    end

    Window:AnnounceInfo("Dumped the theme to the output console.", "GetTheme", 4)
end, nil, 69)
Themes:CreateHeader("THEME TOKENS", "Export the look as one string - paste it anywhere", 70)
Themes:CreateButton("Export token (print + clipboard)", function()
    -- Includes TabTransition and OuterColorAnimation too — share one
    -- token to recreate the exact look, border animation included.
    local token = Window:ThemeExport()
    print("Theme token:", token)

    local copied = MoonLib:CopyToClipboard(token)

    Window:AnnounceInfo(copied
        and "Token printed - and copied to your clipboard."
        or "Token printed to the output console.", "ThemeExport", 5)
end, nil, 71)
Themes:CreateTextbox("Theme token", "Paste an exported token, press Enter...", function(text, enterPressed)
    if not enterPressed or text == "" then
        return
    end

    if Window:ThemeImport(text, "ImportedTheme") then
        Window:ThemeLoad("ImportedTheme")
        Window:AnnounceSuccess("Token applied and saved as 'ImportedTheme'.", "ThemeImport", 4)
    else
        Window:AnnounceWarn("Not a valid MOON-THEME:v1 token.", "ThemeImport", 5)
    end
end, 72, nil, "")

Themes:CreateButton("SetBadgeColor(red) / reset", function()
    badgeColorFlipped = not badgeColorFlipped
    Window:SetBadgeColor(badgeColorFlipped and Color3.fromRGB(224, 68, 68) or Color3.fromRGB(138, 140, 248))
end, nil, 77)
Themes:CreateButton("SetBadgeTextColor(white) / reset", function()
    badgeTextFlipped = not badgeTextFlipped
    Window:SetBadgeTextColor(badgeTextFlipped and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(16, 21, 36))
end, nil, 78)
Themes:CreateButton("Apply mini sample token (ocean accent)", function()
    -- A token is just a string; this one is short enough to read:
    local ok = Window:ThemeImport("MOON-THEME:v1:BaseColor=c:80,180,255;Divider=c:30,55,90")
    Window:AnnounceSuccess(ok and "Accent applied." or "Import failed.", "ThemeImport", 4)
end, nil, 73)
-- Preview-then-commit: applies NOW but silently reverts after the
-- given seconds unless you call ThemeImportConfirm() first.
Themes:CreateButton("Preview sample token (6s, auto-reverts)", function()
    Window:ThemeImport("MOON-THEME:v1:BaseColor=c:255,150,60;Divider=c:80,55,20", nil, { preview = 6 })
end, nil, 74)
Themes:CreateButton("ThemeImportConfirm() - keep the preview", function()
    if not Window:ThemeImportConfirm() then
        Window:AnnounceWarn("Nothing is being previewed.", "Themes", 4)
    end
end, nil, 75)
Themes:CreateButton("ThemeImportRevert() - roll it back now", function()
    if not Window:ThemeImportRevert() then
        Window:AnnounceWarn("Nothing is being previewed.", "Themes", 4)
    end
end, nil, 76)

-- =====================================================
--  2.35 TAB — NumberInput / CopyButton / GradientPicker / Console
-- =====================================================
local Latest = Window:CreateTab("New", nil, 6)
Latest:SetSubtitle("The 2.35 batch")

Latest:CreateHeader("NEW IN 2.35", "NumberInput / CopyButton / GradientPicker", 1)

Latest:CreateNumberInput("Health pack size", 25, function(v)
    print("[MoonLib demo] health pack size:", v)
end, 2, { Min = 1, Max = 100, Step = 5, Unit = "hp" })

Latest:CreateNumberInput("Playback speed", 1, function(v)
    print("[MoonLib demo] playback speed:", v)
end, 3, { Min = 0.25, Max = 4, Step = 0.25, Decimals = 2 })

-- One visible choice at a time; arrows wrap and report the selected value.
Latest:CreateOptionSelector("Difficulty", { "Easy", "Normal", "Hard" }, function(value, index)
    print("[MoonLib demo] difficulty:", value, index)
end, 3.5, { Default = "Normal", Tooltip = "Use the arrows to change difficulty" })

Latest:CreateCopyButton("Server ID (literal)", "401-399-8821", function(text, ok)
    print("[MoonLib demo] copied:", text, "->", ok)
end, 4)

-- Function values are resolved fresh at copy time (handy for tokens):
Latest:CreateCopyButton("Copy timestamp", function()
    return tostring(os.time())
end, nil, 5)

Latest:CreateGradientPicker("Trail gradient",
    ColorSequence.new(Color3.fromRGB(255, 170, 0), Color3.fromRGB(120, 70, 255)),
    function(sequence)
        print("[MoonLib demo] gradient committed:", sequence)
    end,
    6)

Latest:CreateButton("Open console menu (x hides; log persists)", function()
    Window:SeparateConsoleMenu(true)
end, nil, 7)

-- 2.35 error boundary in one line: if MoonLib:CreateWindow fails it
-- returns nil and shows its own fallback panel (a script that still
-- runs is a script that can recover). Element factories never throw.

-- =====================================================
--  LOGS TAB — cross-tab progress rows land here
-- =====================================================
local Logs = Window:CreateTab("Logs", nil, 5)
Logs:SetSubtitle("Progress rows can target this tab from anywhere")

Logs:CreateLabel("Rows spawned on this tab (or from Controls via GetTab) appear here.", 1)

Logs:CreateButton("Simulate a job on THIS tab", function()
    jobCounter = jobCounter + 1
    local job = Logs:CreateProgress("Logs job", "starting...", 100 + jobCounter, nil, 8)
    table.insert(spawnedRows, job)

    task.spawn(function()
        for i = 1, 10 do
            task.wait(0.25)
            job:SetValue(i / 10)
            job:SetSubtitle(("%d / 10"):format(i))
        end

        job:Done("Done - nothing to log, but look at that bar.")
    end)
end, nil, 2)

-- =====================================================
--  TOOLBAR TAB — choose a type, then create the example
-- =====================================================
local ToolbarDemo = Window:CreateTab("Toolbar", nil, 7)
ToolbarDemo:SetSubtitle("Create, collapse and close an edge-attached toolbar")

ToolbarDemo:CreateInfoCard(
    "Toolbar demo",
    "Choose a layout and ghost-button count, then create it. Recreate to apply changes.",
    nil, 1
)

-- The dropdown chooses what the Create button will build. Changing the
-- dropdown does not replace a toolbar until Create is pressed again.
local toolbarLayouts = {
    ["Vertical - Right"] = { Type = "Vertical", Side = "Right" },
    ["Vertical - Left"] = { Type = "Vertical", Side = "Left" },
    ["Horizontal - Bottom"] = { Type = "Horizontal", Side = "Bottom" },
    ["Horizontal - Top"] = { Type = "Horizontal", Side = "Top" },
}
local selectedToolbarLayout = "Vertical - Right"
local demoToolbar = nil
local ghostButtonCount = 0

local toolbarDropdown = ToolbarDemo:CreateDropdown("Toolbar type", {
    "Vertical - Right",
    "Vertical - Left",
    "Horizontal - Bottom",
    "Horizontal - Top",
}, function(value)
    if toolbarLayouts[value] then
        selectedToolbarLayout = value
    end
end, 2)
toolbarDropdown:SetValue(selectedToolbarLayout, false)

-- Extra no-op buttons make it easy to exercise overflow in any layout.
-- The count takes effect the next time Create is pressed.
ToolbarDemo:CreateNumberInput("Ghost button count", 0, function(value)
    ghostButtonCount = value
end, 3, { Min = 0, Max = 100, Step = 1 })

ToolbarDemo:CreateButton("Create selected toolbar", function()
    -- Replacing by name also works after the toolbar's X has destroyed it.
    Window:RemoveToolbar("Example toolbar")
    local layout = toolbarLayouts[selectedToolbarLayout]
    demoToolbar = Window:CreateNewToolbar("Example toolbar", layout.Type, 300, {
        Side = layout.Side,
        -- CustomColorCode = Color3.fromRGB(22, 20, 32), -- optional
    })
    if not demoToolbar then
        Window:AnnounceError("Could not create the example toolbar.", "Toolbar", 4)
        return
    end

    -- The buttons default to the first letter of their names. Set
    -- options.Icon to a Roblox image ID, or use button:SetIcon(-1)
    -- to remove the icon. Extra buttons scroll if they don't fit.
    demoToolbar:CreateButton("Home", "Open the Home tab", function()
        Window:SelectTab("Home")
    end, Color3.fromRGB(65, 50, 135), 1)
    demoToolbar:CreateButton("Controls", "Open the Controls tab", function()
        Window:SelectTab("Controls")
    end, Color3.fromRGB(40, 70, 145), 2)
    demoToolbar:CreateButton("Logs", "Open the Logs tab", function()
        Window:SelectTab("Logs")
    end, Color3.fromRGB(125, 55, 30), 3)
    demoToolbar:CreateButton("Notice", "Show an announcement", function()
        Window:AnnounceInfo("This button was pressed from the toolbar.", "Toolbar", 4)
    end, Color3.fromRGB(130, 30, 45), 4)
    demoToolbar:CreateButton("Console", "Open the console", function()
        Window:SeparateConsoleMenu(true)
    end, Color3.fromRGB(115, 35, 80), 5)
    demoToolbar:CreateButton("Themes", "Open the Themes tab", function()
        Window:SelectTab("Themes")
    end, Color3.fromRGB(35, 75, 110), 6)

    for i = 1, ghostButtonCount do
        demoToolbar:CreateButton("Ghost " .. i, "Test button " .. i, nil, nil, 6 + i)
    end
end, nil, 4)

ToolbarDemo:CreateButton("Hide example toolbar", function()
    if demoToolbar then
        demoToolbar:SetShownState(false)
    end
end, nil, 5)

ToolbarDemo:CreateButton("Show example toolbar", function()
    if not demoToolbar or not demoToolbar:SetShownState(true) then
        Window:AnnounceWarn("Create the toolbar first; its X destroys it.", "Toolbar", 4)
    end
end, nil, 6)

ToolbarDemo:CreateButton("Remove example toolbar", function()
    Window:RemoveToolbar("Example toolbar")
    demoToolbar = nil
end, nil, 7)

-- Toolbar controls: minus collapses to Close and Uncollapse; X destroys.
-- Other available methods: toolbar:SetLength(400), :SetCollapsed(true),
-- button:SetName("New name"), :SetDescription("..."), and :SetIcon(image).

print("[MoonLib demo] Loaded. RightShift toggles the UI.")
