--[[
    MoonLib - Vintage Interface
    -----------------------------------------------------------
    Executor-compatible UI library. Dark "Vantage"-style skin
    inspired by the reference admin dashboard (dark slate panels,
    indigo accent, icon sidebar, 2x2 grid logo).

    Basic usage:

        local MoonLib = loadstring(game:HttpGet("YOUR_RAW_URL"))()
        local Window = MoonLib:CreateWindow("Moon", "rbxassetid://...")
        local Tab = Window:CreateTab("Home", "rbxassetid://...", 1)

    or create a fully themed window from the start:

        local Window = MoonLib:CreateWindow("Moon", nil, {
            BaseColor = Color3.fromRGB(120, 220, 255),
            Sidebar = Color3.fromRGB(20, 26, 30),
            BackgroundImage = "rbxassetid://123456789",
            BackgroundImageTransparency = 0.4,
            TabsStrokeColor = Color3.fromRGB(120, 220, 255),
            Font = Enum.Font.Gotham,
            CornerRadius = 8,
        })

    FEATURES AT A GLANCE
    --------------------
    - Tabbed windows with buttons, inputs, pickers, dropdowns and progress.
    - Theme presets, custom colors/fonts, export/import and previews.
    - Toasts, in-page banners, announcement history, and a separate
      console with expandable entries.
    - Screen-edge toolbars, tab transitions, tooltips and optional sounds.
    - Clipboard helpers where a compatible executor API is available.

    GUIDE CONTENTS
    --------------
    1. Tab controls: arguments, callback arguments, and handle returns
    2. Window/tab/theme return quick reference
    3. Theme keys, registry and shareable tokens
    4. Announcements, window, toolbar and tab features
    5. Environment notes
    In game, use MoonLib:Help("Elements"), :Help("Themes"),
    :Help("Announce"), :Help("Window"), or :Help("Tabs").

    READING THIS REFERENCE
    ----------------------
    `?` means optional (use nil to skip a positional argument).
    `->` shows what the method returns; it does NOT describe callback
    arguments. Each interactive control lists those separately as
    `Callback:`. `no return` means Lua supplies nil to an assignment.
    `order` is the tab's LayoutOrder; lower numbers appear first.

    A Tab:Create... call returns its control handle, or nil if creation
    fails. Handles expose their backing GUI instance as .Frame, EXCEPT
    for CreateAnnouncement's banner handle, which does not expose .Frame.
    Setters with `fire?` are normally silent unless fire is truthy;
    pass true to fire. NumberInput specifically requires true. Not every
    handle has every method; see each control's list below.

    TAB ELEMENTS: CONTROLS AND CALLBACKS
    ====================================

    DISPLAY AND BUTTONS

    Tab:CreateLabel(text, order?, color?, options?) -> basic handle | nil
    Tab:CreateHeader(title, subtitle?, order?, options?) -> basic handle | nil
    Tab:CreateInfoCard(title, description, accentColor?, order?, options?)
        -> basic handle | nil
    Tab:CreateStatCard(title, value, accentColor?, order?, options?)
        -> basic handle | nil
    Tab:CreateButton(text, callback?, customColor?, order?, options?)
        -> basic handle | nil
        Callback: function() -- no arguments, on click.
    Tab:CreateDangerButton(text, callback?, order?, options?)
        -> basic handle | nil
        Callback: function() -- no arguments, only after confirmation.
        The first click arms the button; click again within ~3 seconds.

    Basic handles (the six creators above):
        h.Frame                         -> backing GuiObject
        h:SetText(text)                 -> true if a text target was found
        h:GetText()                     -> string | nil
        h:SetEnabled(bool)              -> resulting boolean state
        h:IsEnabled()                   -> boolean
        h:SetVisible(bool)              -> resulting boolean state
        h:IsVisible()                   -> boolean
        h:Destroy()                     -> true
        SetText/GetText target the primary text; StatCard uses its value.
        Disabling a basic button dims it and blocks its primary callback.

    TOGGLE

    Tab:CreateToggle(text, default?, callback?, order?, customColor?, options?)
        -> toggle handle | nil
        Callback: function(enabled) -- enabled: boolean, the NEW state.
        h:GetValue()                    -> boolean
        h:SetValue(bool, fire?)         -> no return; fires if fire is truthy
        h:Toggle()                      -> no return; flips and fires callback
        h:Destroy()                     -> no return

    SLIDER

    Tab:CreateSlider(text, defaultState?, callback?, defaultValue?, min?, max?,
        order?, customColor?, options?) -> slider handle | nil
        Callback: function(enabled, value)
            enabled: boolean toggle state; value: number. Both are sent
            on drag and on toggle, in THAT order. Drag values are floored;
            programmatic SetValue clamps to the range without flooring.
        Default range is 0..100. Reversed bounds are swapped.
        h:GetValue()                    -> number
        h:IsEnabled()                   -> boolean (the slider's toggle state)
        h:SetValue(number, fire?)       -> no return; optionally fires callback
        h:SetEnabled(bool, fire?)       -> no return; optionally fires callback
        h:Destroy()                     -> no return
        IsEnabled describes the value passed to the callback; it is not
        the basic handle's disabled-interaction switch.

    TEXTBOX

    Tab:CreateTextbox(text, placeholder?, callback?, order?, customColor?,
        defaultValue?, options?) -> textbox handle | nil
        Callback: function(text, enterPressed)
            text: string; enterPressed: boolean. Fires on FocusLost.
        h.Input                         -> backing TextBox instance
        h:GetValue()                    -> string
        h:SetValue(value, fire?)        -> resulting string
        h:Clear(fire?)                  -> ""
        h:SetPlaceholder(text)          -> no return
        h:Focus() / h:Destroy()         -> no return
        A programmatic callback receives enterPressed == false.

    DROPDOWN -- values, IDs, and selection

    Tab:CreateDropdown(text, choices, callback?, order?, customColor?,
        multiSelect?, elementOptions?) -> dropdown handle | nil
        choices = a table of [id] = value, or function() -> such a table.
        Values must be strings or numbers and are displayed/returned as
        strings. An ID is the ORIGINAL TABLE KEY, not the visual position.
        Array choices therefore use 1, 2, ... as IDs; a keyed table keeps
        its keys. multiSelect == true or "Multi" enables multi-selection.

        SINGLE Callback: function(value, id)
            value: string | nil, id: original key | nil.
        MULTI Callback: function(values, ids)
            values: array of strings, ids: parallel array of original
            keys. values[i] and ids[i] describe the SAME option. Arrays
            follow option order, not click order. Empty selection gives
            {} and {}; single selection gives nil, nil.
        The callback order is VALUE FIRST, ID SECOND in both modes.

        Example -- the two callback arguments are NOT reversed:
            local difficulty = Tab:CreateDropdown("Difficulty", {
                [10] = "Easy", [20] = "Hard",
            }, function(value, id)
                print(value, id) -- choosing Hard prints: Hard  20
            end, 1)
            difficulty:SetValue(20, true) -- select by ID; also call callback
            local value = difficulty:GetValue() -- "Hard"
            local id = difficulty:GetIds()     -- 20

        Multi example:
            local modules = Tab:CreateDropdown("Modules", {
                fly = "Fly", esp = "ESP",
            }, function(values, ids)
                for i, value in ipairs(values) do
                    print(value, ids[i]) -- e.g. Fly  fly
                end
            end, 2, nil, true)
            modules:SetValue({ "Fly", "ESP" }, true)
            local values, ids = modules:GetSelection()

        h:GetValue()                    -> string | nil (single), or values[]
        h:GetIds()                      -> id | nil (single), or ids[]
        h:GetSelection()                -> values[], ids[] in BOTH modes
        h:GetOptions()                  -> all values[], all ids[]
        h:GetMode()                     -> "Single" | "Multi"
        h:SetValue(valueOrId, fire?)    -> true if any option matched,
                                           otherwise false; multi takes an array
        h:Clear(fire?)                  -> no return; optionally calls callback
        h:Refresh(choices?, fire?)      -> true; rebuilds using new/current source
        h:SetOptions(choices, fire?)    -> true; alias of Refresh
        h:GetSource()                   -> current table | function
        h:SetRefreshOnOpen(bool)        -> no return
        h:SetOpen(bool)                 -> no return; does not refresh by itself
        h:IsOpen()                      -> boolean
        h:Destroy()                     -> no return
        Choices are refreshed when the header is opened by default; a
        source function is evaluated then as well as on creation/Refresh.
        Refresh preserves selections by displayed value where possible.
        SetValue accepts matching values or original IDs; if a value and
        another ID collide, the first matching option in option order wins.
        fire is opt-in and only fires when at least one option matched. Clear(true) may
        send nil, nil (single) or two empty arrays (multi).

    KEYBIND AND KEYBIND RECORDER

    Tab:CreateKeybind(text, defaultKey?, callback?, order?, options?)
    Tab:CreateKeybindRecorder(text, defaultKey?, callback?, order?, options?)
        -> keybind handle | nil
        Callback: function(key) -- Enum.KeyCode | nil (unbound).
        These controls REPORT a changed binding; they do not run your
        feature when the bound key is pressed. Connect your own input logic.
        Keybind captures in-row; Recorder opens a modal and commits on Save.
        Cancel discards the modal candidate; the row's X unbinds.
        h:GetKey()                      -> Enum.KeyCode | nil
        h:SetKey(keyOrNil, fire?)       -> true if accepted, else false
        h:SetBinding(keyOrNil, fire?)   -> same as SetKey
        h:IsEnabled()                   -> boolean
        h:SetEnabled(bool)              -> resulting boolean state
        h:Destroy()                     -> true

    COLOR PICKER

    Tab:CreateColorPicker(text, defaultColor?, callback?, order?, options?)
        -> color-picker handle | nil
        Callback: function(color) -- color: Color3, committed by Done.
        defaultColor / SetValue accept Color3 or a "#RRGGBB" string.
        Changes in the modal are pending until Done; Cancel discards them.
        h:GetValue()                    -> Color3
        h:SetValue(colorOrHex, fire?)   -> true if valid, else false
        h:SetColor(colorOrHex, fire?)   -> same as SetValue
        h:IsEnabled()                   -> boolean
        h:SetEnabled(bool)              -> resulting boolean state
        h:Destroy()                     -> true

    NUMBER INPUT

    Tab:CreateNumberInput(text, defaultValue?, callback?, order?, options?)
        -> number-input handle | nil
        Callback: function(value) -- number; called when the value CHANGES.
        options: { Min = number, Max = number, Step = number,
                   Unit = string, Decimals = number, Tooltip = ... }
        Defaults: no min/max, Step = 1, Unit = ""; decimals are derived
        from Step. Edits snap to the step grid and clamp to the bounds.
        h:GetValue()                    -> number
        h:SetValue(value, fire?)        -> true if valid, else false
        h:Increment() / h:Decrement()  -> resulting number; fire on change
        h:IsEnabled()                   -> boolean
        h:SetEnabled(bool)              -> resulting boolean state
        h:Destroy()                     -> true
        SetValue(..., true) fires only if the snapped value changed.

    OPTION SELECTOR

    Tab:CreateOptionSelector(text, choices, callback?, order?, options?)
        -> option-selector handle | nil
        choices: array of strings/numbers (displayed and returned as strings).
        Callback: function(value, index) -- string | nil, 1-based index | nil.
        Arrow clicks fire when the selected index changes. Arrows wrap by
        default; options: { Default = value, Loop = false, EmptyText = "...",
                           Tooltip = ... }. Invalid Default selects the first.
        h:GetValue() / h:GetIndex()     -> selected string / index, or nil
        h:GetOptions()                  -> fresh array of strings
        h:SetValue(value, fire?)        -> boolean; selects first matching value
        h:SetIndex(index, fire?)        -> boolean; 1-based integer index
        h:SetOptions(choices, fire?)    -> boolean; keeps current value if present,
                                           otherwise selects first or nil
        h:Next() / h:Previous()         -> resulting value, index; fire on change
        h:IsEnabled() / h:SetEnabled(bool) -> boolean
        h:Destroy()                     -> true
        Setters fire only when fire == true and selection changes. Empty or
        single-item selectors never fire for an arrow press.

    COPY BUTTON

    Tab:CreateCopyButton(text, valueOrFunction, callback?, order?, options?)
        -> copy-button handle | nil
        Callback: function(text, copied) -- resolved string, success boolean.
        A function value is called to resolve the latest text when needed.
        h:GetValue() / h:GetText()      -> resolved string
        h:SetValue(valueOrFunction)     -> true; SetText is an alias
        h:Copy()                        -> boolean; fires callback on an attempt
        h:IsEnabled()                   -> boolean
        h:SetEnabled(bool)              -> resulting boolean state
        h:Destroy()                     -> true
        Disabled/destroyed buttons return false without making an attempt.
        Clipboard support depends on the executor. Some fallback APIs do
        not guarantee the copied text reaches the OS clipboard.

    GRADIENT PICKER

    Tab:CreateGradientPicker(text, defaultSequence?, callback?, order?, options?)
        -> gradient-picker handle | nil
        Callback: function(sequence) -- committed ColorSequence on Done.
        The modal supports up to 10 stops; endpoints cannot be moved or
        deleted. Cancel discards pending changes.
        h:GetValue()                    -> ColorSequence
        h:SetValue(sequence, fire?)     -> true if valid, else false
        h:IsEnabled()                   -> boolean
        h:SetEnabled(bool)              -> resulting boolean state
        h:Destroy()                     -> true

    PROGRESS ROW AND ANNOUNCEMENT BANNER

    Tab:CreateProgress(title, subtitle?, order?, customColor?, lifetime?, options?)
        -> progress handle | nil; this control has no callback parameter.
        h:SetValue(number)              -> clamped number (0..1)
        h:GetValue()                    -> number
        h:SetSubtitle(text)             -> true
        h:SetIndeterminate(bool)        -> resulting boolean state
        h:Done(finalText?)              -> true; fills and colors the bar
        h:Destroy()                     -> true; removes the row immediately
        A positive lifetime removes the row after that many seconds FROM
        CREATION. With nil/0 lifetime, Done does NOT remove the row; call
        Destroy when finished if you want it gone.

    Tab:CreateAnnouncement(title, message, state?, order?, color?, icon?, options?)
        -> banner handle | nil. States: Info, Success, Warn, Error, Custom.
        h:GetState()                    -> normalized state string
        h:SetState(state, color?)       -> normalized state string
        h:GetColor()                    -> current Color3 accent
        h:SetColor(color)               -> true if valid, else false
        h:GetTitle() / h:GetMessage()   -> string
        h:SetTitle(text) / h:SetMessage(text) -> true
        h:SetIcon(imageOrNil)           -> true if accepted, else false
        h:Dismiss() / h:Destroy()       -> no return
        The banner is also logged to the separate console.

    COMMON ELEMENT OPTIONS

    All of the above factories accept the trailing options table shown
    in their signature: { ClickSound = id, HoverSound = id,
    UnhoverSound = id, Tooltip = "hint" }. A NumberInput combines these
    with Min/Max/Step/Unit/Decimals in the same options table.
    Every control handle above also has:
        h:SetClickSound(idOrNil) / h:SetHoverSound(idOrNil)
        h:SetUnhoverSound(idOrNil)      -> true
        h:GetClickSound() / h:GetHoverSound() / h:GetUnhoverSound()
                                         -> supplied id | nil
        h:SetTooltip(textOrNil)         -> true
        h:GetTooltip()                  -> string | nil
    Do not assume that specialized controls have basic-handle methods
    such as SetVisible or SetText; use the methods listed for each type.

    WINDOW, TAB AND THEME RETURN QUICK REFERENCE
    =============================================
    MoonLib:CreateWindow(title, image?, theme?) -> Window | nil on failure
    Window:CreateTab(name, icon?, order?)      -> Tab
    Window:GetTab(name)                        -> Tab | nil; case-insensitive
    Window:SelectTab(name)                     -> boolean (found/selected)
    Tab:SetSubtitle(text)                      -> true
    Tab:GetSubtitle()                          -> string
    Tab:SetTabIcon(imageOrNilOrMinusOne)       -> true
    Tab:GetTabIcon()                           -> image/glyph | -1 | nil
    Tab:SetBadge(value)                        -> true if accepted, else false
    Tab:GetBadge()                             -> badge value | nil
    Window:IsVisible()                         -> boolean
    Window:Toggle() / SetVisible(bool) / SetSize(UDim2) /
        SetPosition(UDim2) / SetTitle(text)    -> no return
    Window:GetTitle()                          -> string
    Window:SetSidebarCollapsed(bool) /
        ToggleSidebar()                        -> true
    Window:GetSidebarCollapsed()               -> boolean
    Window:SetWindowScale(number)              -> true, appliedScale | false
    Window:GetWindowScale()                    -> number
    Window:SetStateKeybind(Enum.KeyCode)       -> true if valid, else false
    Window:GetStateKeybind()                   -> Enum.KeyCode
    Window:SetTabTransition(style)             -> true if valid, else false
    Window:GetTabTransition()                  -> transition string
    Window:SetOuterColorAnimation(sequenceOrNil, type?, options?) -> boolean
    Window:GetOuterColorAnimation()            -> config table | nil
    Window:GetOuterColorAnimationSpeed()       -> number
    Window:SeparateConsoleMenu(bool)           -> resulting shown state
    Window:SetWindowImage(image) / SetImage(image) -> no return
    Window:SetUser(name, role, image?, color?) -> true
    Window:SetUserVisible(bool)                -> resulting boolean state
    Window:SetDefaultSubtitle(text)            -> true
    Window:SetProfileName(text) / SetProfileRank(text, color?) -> true
    Window:GetProfileName() / GetProfileRank() -> string
    Window:SetProfileRankColor(color) /
        SetProfileCardColor(color)             -> true if valid, else false
    Window:SetPresenceColor(color) /
        SetPresenceStyle(style) /
        SetPresenceImage(imageOrNil)          -> true if valid, else false
    Window:GetPresenceColor()                  -> Color3
    Window:GetPresenceStyle()                  -> "Dot" | "Ring" | "Hidden"
    Window:GetPresenceImage()                  -> image identifier | nil
    Window:SetBackground(colorOrImageOrConfig) -> boolean
    Window:GetBackground()                     -> current color/image/config
    Window:SetBackgroundTransparency(number) /
        SetBackgroundImageTransparency(number) -> true
    Window:GetBackgroundTransparency() /
        GetBackgroundImageTransparency()      -> number
    Window:SetFont(fontOrConfig) /
        SetCornerRadius(number)                -> true if valid, else false
    Window:GetFont()                           -> { Regular, Bold } font table
    Window:GetCornerRadius()                   -> number
    Window:Destroy()                           -> no return

    Window:SetTheme(table)                     -> true (expects a table;
                                                   invalid keys may warn)
    Window:GetTheme()                          -> effective theme snapshot
    Window:SetBaseColor(Color3)                -> true (invalid type asserts)
    Window:GetBaseColor()                      -> Color3
    Individual color setters listed below      -> true if valid, else false
    MoonLib:RegisterTheme(name, table)         -> boolean
    MoonLib:UnregisterTheme(name)              -> boolean (whether it existed)
    MoonLib:GetTheme(name)                     -> copied table | nil
    MoonLib:GetRegisteredThemes()             -> array of names
    Window:ThemeSave(name)                     -> true | false, errorMessage
    Window:ThemeLoad(name)                     -> true | false
    Window:ThemeExport()                       -> token string
    Window:ThemeImport(token, name?, opts?)    -> boolean
    Window:ThemeImportConfirm() /
        ThemeImportRevert()                    -> boolean (preview pending)
    MoonLib:CopyToClipboard(text)              -> boolean
    MoonLib:GetClipboard()                     -> clipboard value | nil
    MoonLib:Help(topic?)                       -> boolean (topic found)

    Window:Announce(...) / AnnounceInfo(...) / AnnounceSuccess(...) /
        AnnounceWarn(...) / AnnounceError(...) / AnnounceCustom(...)
        -> toast Frame | nil (e.g. if suppressed). Coalesced calls can
           return the existing Frame. An action callback receives no args.
    Window:AnnounceProgress(title, message?)  -> progress-toast handle | nil
        h:SetValue(number)                     -> clamped number (0..1)
        h:GetValue()                           -> number
        h:SetMessage(text) / h:Done(text?)    -> true
        Done schedules this TOAST to dismiss after four seconds; it is
        different from a Tab:CreateProgress row.
    Window:GetAnnounceHistory()                -> copied array of entries
    Window:SetAnnounceBaseColor(bool) /
        PauseAnnouncements(bool)              -> resulting boolean state
    Window:GetAnnounceBaseColor() /
        GetPausedAnnouncements()              -> boolean
    Window:SetAnnounceSound(state, idOrNil) /
        SetAnnounceCustomIcon(imageOrNil)      -> true if accepted, else false
    Window:GetAnnounceSound(state)             -> sound identifier | nil
    Window:GetAnnounceCustomIcon()             -> image identifier | nil

    DETAILED FEATURE REFERENCE
    ==========================

    CUSTOM THEMES  (NEW)

        MoonLib:CreateWindow(title, windowImage, theme)
            Optional third argument. Only the keys present in `theme`
            are applied; everything not in the table keeps its current value.

        Window:SetTheme(theme)
            Applies a theme table at any time. Same rule: keys present
            in the table are changed, everything else is left alone.
            Returns true.

            Recognized keys (all optional):

                Surfaces & panels
                    MainBackground      Color3   window body color
                    Sidebar             Color3   sidebar panel color
                    Panel               Color3   hero/dropdown panels
                    PanelLight          Color3   off-state switches & inner surfaces
                    Card                Color3   cards & control rows
                    CardHover           Color3   card hover color
                    Input               Color3   (legacy) textbox/palette fill
                    Secondary           Color3   on-state switches, textbox
                                          backgrounds & slider rails
                    TabActiveColor      Color3   active sidebar tab fill

                Accent
                    BaseColor           Color3   accent (BlueLight/BlueDark derived)
                    BadgeColor          Color3   sidebar badge fill (defaults to the accent)
                    BadgeTextColor      Color3   badge number/pill text
                    PresenceColor       Color3   user presence dot/ring color

                Tabs (sidebar buttons)
                    TabsStrokeColor         Color3   stroke color of tab buttons
                    TabStrokeThickness      number   stroke thickness   (default 1)
                    TabStrokeTransparency   number   stroke transparency (default ~0.5)

                Text
                    Text                Color3
                    SecondaryText       Color3
                    MutedText           Color3
                    DarkText            Color3

                Borders & strokes
                    Border              Color3   subtle borders (window furniture)
                    BrightBorder        Color3   bright borders (window frame)
                    ElementStroke       Color3   strokes of buttons & elements
                                          inside tabs (cards, toggles, sliders,
                                          textboxes, dropdowns)

                Background (window body behind the panels)
                    Background          Color3 | assetString | configTable
                                          - Color3:   solid background
                                          - string:   image background
                                          - table:    full background config
                                            { Image=, Rows=, Columns=,
                                              FrameCount=, FrameRate=,
                                              ImageSize=Vector2.new,
                                              ImageTransparency=, ScaleType= }
                    BackgroundImage             string   image shorthand (asset id/url)
                    BackgroundImageTransparency number   image fade (0..1)
                    BackgroundTransparency      number   window fade (0..1)
                    BackgroundConfig            table    sprite-sheet options merged
                                                           onto the current image

                Global style
                    Font                Enum.Font | { Regular=, Bold= }
                                          (Enum.Font applies everywhere;
                                           table form keeps a bold family)
                    CornerRadius        number   px radius for all corners
                                          (clamped per-instance)

                Animations
                    TabTransition       string   tab switch effect
                                          ("Fade", "Drop-In", "Pop", "Focus",
                                          "Ripple", "None" -- default "Fade")
                    OuterColorAnimation table    window outer-border animation:
                                          { ColorSequence=, AnimationType=
                                            'Wave'|'Heartbeat', Speed=Hz,
                                            Thickness=px } or false when
                                          disabled. Imported snapshots
                                          re-enable it (or disable a
                                          running one) automatically.

            Unknown keys are ignored with a warning.

        Window:SetSidebarColor(color) / SetPanelColor / SetPanelLightColor /
        SetCardColor / SetCardHoverColor / SetInputColor / SetTabActiveColor /
        SetTextColor / SetSecondaryTextColor / SetMutedTextColor / SetDarkTextColor /
        SetBorderColor / SetBrightBorderColor / SetDividerColor /
        SetSecondaryColor / SetElementStrokeColor /
        SetBadgeColor / SetBadgeTextColor

            Individual one-key setters. Each changes exactly one thing.
            Divider tints the small separator lines (sidebar/content,
            content/header). Window:GetDividerColor() reads it.
            Secondary re-colors on-state switches, textbox backgrounds
            and slider rails. ElementStroke re-colors the strokes of
            buttons and other tab elements. GetSecondaryColor() and
            GetElementStrokeColor() read them back.

        Window:SetTabsStrokeColor(color) / SetTabStrokeThickness(number) /
        SetTabStrokeTransparency(number)

        Window:SetBaseColor(color)     Window:GetBaseColor()
            Same as SetMainColor/GetMainColor (kept for compatibility).
            Changing it re-tints the accent, the logo gradient, the
            page scrollbar and anything tagged to the accent.

        Window:SetFont(fontOrConfig)   Window:GetFont()
            Applies to existing text and to elements created afterward.
        Window:SetCornerRadius(number) Window:GetCornerRadius()

        Theme registry
        --------------
        MoonLib:RegisterTheme("Ocean", { ... })   save a theme for later
        Window:ThemeLoad("Ocean")                 apply a registered theme
        Window:ThemeSave("Ocean")                 save the window's CURRENT
                                                  effective theme as "Ocean"
        MoonLib:UnregisterTheme("Ocean")
        MoonLib:GetTheme("Ocean")                 -> copied theme table | nil
        MoonLib:GetRegisteredThemes()             -> { "Ocean", ... }

            Built-in themes: "Vantage" (default), "Ocean", "Crimson",
            "Emerald", "Gold". Registering the same name again REPLACES
            the previously registered theme (the old snapshot is dropped,
            so there is never more than one entry per name).

        Window:GetTheme()                         -> snapshot table of the
                                                     current effective theme

    THEME TOKENS

        Window:ThemeExport()                       -> token string
            Packs the window's theme into one short one-line ASCII
            string (safe to paste into chats, config files, anywhere).

        Window:ThemeImport(token, name?, opts?)
            Applies a token produced by ThemeExport. Same partial-theme
            rules as SetTheme: only the keys present in the token change,
            unknown keys are skipped, and an invalid token returns false
            (with a warning). Pass an optional `name` to also register
            the imported theme, so it can be re-applied later.

            Pass opts = { preview = seconds } for preview-then-commit:
            the theme applies immediately but reverts itself after
            `seconds` unless you call Window:ThemeImportConfirm()
            in time (or Window:ThemeImportRevert() to roll it back
            yourself). Without opts.preview it is a plain switch —
            no rollback.

            Example — sharing a theme between two machines:

                local token = Window:ThemeExport()   -- machine A
                MoonLib:CopyToClipboard(token)       -- pcall'd internally;
                                                     -- false on failure (or print(token))

                Window:ThemeImport(tokenString)               -- machine B: apply now
                Window:ThemeImport(tokenString, "Oceanic")    -- apply + register
                Window:ThemeLoad("Oceanic")                   -- reload it anytime
                -- or one-liner: Window:ThemeImport(MoonLib:GetClipboard(), "Oceanic")

                -- preview-then-commit (auto-reverts unless confirmed):
                Window:ThemeImport(tokenString, nil, { preview = 5 })
                Window:ThemeImportConfirm()   -- keep it (or ThemeImportRevert() to bail)

            Tokens carry every serializable theme key (colors, numbers,
            booleans, strings, the font pair, corner radius, tab stroke
            settings and flat background configs such as Rows/Columns/
            ImageSize/ScaleType) -- plus the animation settings:
            TabTransition (the tab switch effect) and
            OuterColorAnimation (the window outer-border animation:
            ColorSequence, AnimationType, Speed and Thickness -- or
            false when idle; importing a token with false stops a
            running animation). Anything that cannot be represented
            is skipped with a warning.

    ANNOUNCEMENTS  (NEW)
        Five states. The announcement's UICorner stroke (and icon) change
        color per state:

            Info     -> follows BaseColor (the base GUI color)
            Success  -> forced green
            Warn     -> forced yellow
            Error    -> forced red
            Custom   -> whatever Color3 you pass

        States are case-insensitive; "warning"/"danger"/"fail" also work.

        Window:Announce(title, message, state, duration, color)
            Floating toast. duration in seconds.
            Defaults: 6 seconds for Info/Success/Warn; ERROR is sticky
            (never auto-hides) unless you pass an explicit duration.
            Pass 0 to force sticky on any state. Passing only one string
            shows it as the message with the state label as title.
            Window:Announce({ Title=, Message=, State=, Duration=, Color= })
            also works; Color is used only by the "Custom" state.

        Window:AnnounceInfo(message, title, duration, action?)
        Window:AnnounceSuccess(message, title, duration, action?)
        Window:AnnounceWarn(message, title, duration, action?)
        Window:AnnounceError(message, title, duration, action?)
        Window:AnnounceCustom(message, title, color, duration, action?)

            Optional trailing `action` adds a small accent pill button
            on the toast's right edge:

                Window:AnnounceSuccess("Banned 3 players", "Moderation",
                    6, { Label = "Undo",
                         Callback = function() ... end })

            action = { Label = string, Callback = function }
            (label is capped at 16 chars; lowercase label/callback also
            accepted). Clicking the pill runs the callback (errors are
            swallowed) and dismisses the toast. Window:Announce(tbl)
            takes the same thing via { ..., Action = {...} }.

        Toast queueing / coalescing
            Identical toasts (same state + title + message) fired
            within ~4 seconds merge into the live toast with a " xN"
            suffix instead of stacking up; the live toast's own
            timer is unchanged. History still records every fire.

        Window:AnnounceProgress(title, message?)   -> progress toast
            Sticky toast with a filling accent bar, for long jobs.
                handle:SetValue(0-1) :GetValue() :SetMessage(text)
                       :Done(finalMessage?)  -- bar, icon ring and
                                                borders fill success
                                                green; auto-hides
                                                after 4s

        Tab:CreateAnnouncement(title, message, state, order, color, icon)
            In-page banner with the same 5 states; color is used only
            by the "Custom" state. icon (optional) overrides the icon
            image for this banner only.

            AnnouncementObject:
                :SetState(state, color?)   :GetState()
                :SetColor(color)           :GetColor()
                :SetTitle(text)    :GetTitle()
                :SetMessage(text)  :GetMessage()
                :SetIcon(image)    :SetIcon(nil) resets to the default
                :Dismiss()      :Destroy()

        Window:SetAnnounceBaseColor(bool)   Window:GetAnnounceBaseColor()
            Default false: every type keeps its defined color
            (Info = BaseColor, Success/Warn/Error forced, Custom = the
            color you pass). Set true to force EVERY notification —
            toasts and in-page banners, all five types — to follow
            BaseColor instead. Existing banners update immediately.

        Window:SetAnnounceCustomIcon(imageOrNil)   Window:GetAnnounceCustomIcon()
            Custom-type icon. Default nil: the Custom state shows a star.
            Pass an image id / rbxassetid to use your own image for the
            Custom type instead (toasts and in-page banners). Pass nil
            to go back to the star.

        Sounds (2.34) — Window:SetAnnounceSound(state, soundOrNil)
            Window:GetAnnounceSound(state)
            Per-type sound that plays when a toast of that type is
            created. state = Info|Success|Warn|Error|Custom (aliases
            accepted). nil clears. Body sounds (options table) play in
            addition; the per-type sound is silent when the call
            passes Sound = false.

        Focus mode (2.34) — Window:PauseAnnouncements(bool)
            Window:GetPausedAnnouncements()
            Non-Error toasts are suppressed but still recorded in
            Window:GetAnnounceHistory() with announcementSuppressed =
            true (Errors always show). Returns the new state.

        Any element / the toast body also accepts a trailing options
        table with sounds and a tooltip (see COMMON ELEMENT OPTIONS above):
            { ClickSound = "rbxassetid://123", HoverSound = ...,
              UnhoverSound = ..., Tooltip = "hint" }
            Window:Announce({ ..., Sound = id })       one-off sound when
                                                       this toast shows
            Window:Announce({ ..., Sound = false })    silence just this one
            AnnounceInfo/...(message, title, duration, action, options)
            wires the same body sounds for that call; ClickSound plays
            when the toast body is pressed.

    WINDOW

        Window = MoonLib:CreateWindow(title, windowImage, theme)
            Creates the window. windowImage nil -> drawn 2x2 grid logo.

        Window:SetMainColor(color)     Window:GetMainColor()
            Re-skins the accent (aliases SetBaseColor/GetBaseColor).

        Window:SetSidebarColor / SetPanelColor / ... (see CUSTOM THEMES)

        Window:SetBackground(colorOrImageOrConfig)
        Window:GetBackground()
        Window:SetBackgroundTransparency(transparency)
        Window:GetBackgroundTransparency()
        Window:SetBackgroundImageTransparency(number)
        Window:GetBackgroundImageTransparency()

            SetBackground accepts:
                Color3                        solid background
                asset id / image string       image background
                {
                    Image = "rbxassetid://...",
                    Rows = 4, Columns = 4, FrameCount = 16,
                    FrameRate = 12,
                    ImageSize = Vector2.new(1024, 1024),
                    ImageTransparency = 0,
                    ScaleType = Enum.ScaleType.Crop,
                }
            Sprite-sheet animation uses ImageRectSize/ImageRectOffset.

        Window:SetTitle(title)         Window:GetTitle()
        Window:SetWindowImage(image)
        Window:SetUser(name, role, avatarImage, roleColor)   (NEW, cosmetic)
            Sets the bottom-left user card in one call.
        Window:SetUserVisible(bool)
        Window:SetDefaultSubtitle(text)
        Window:SetProfileName(text)         Window:GetProfileName()
        Window:SetProfileRank(text, color?) Window:GetProfileRank()
        Window:SetProfileRankColor(color)
        Window:SetProfileCardColor(color)
            Granular control of the bottom-left user card.
        Window:SetPresenceColor(color)      Window:GetPresenceColor()
        Window:SetPresenceStyle("Dot" | "Ring" | "Hidden")   Window:GetPresenceStyle()
        Window:SetPresenceImage(assetOrNil) Window:GetPresenceImage()
            Status bubble next to the avatar. No image is added by
            default; pass an asset id/string to decorate the bubble,
            or nil to go back to the plain dot.

        Window:CreateNewToolbar(name, toolbarType?, length?, visualOptions?) -> Toolbar
            Screen-edge bar, separate from the main window. Vertical (default)
            uses Left/Right (default Right); Horizontal uses Top/Bottom (default
            Bottom). Length is the long-axis size in pixels (default 300,
            minimum 120), clamped to the screen. Extra buttons scroll. Collapse
            fades vertical buttons last-to-first before smoothly shrinking;
            expansion grows first, then fades them in first-to-last. Horizontal
            toolbars use the opposite order for each fade. Controls stay put
            and follow the accent. Default button fills follow
            Card. visualOptions:
            { Side = "Right", CustomColorCode = Color3 } -- color is optional;
            default background follows MainBackground. Close destroys the bar;
            Collapse keeps only Close and Uncollapse visible.
            toolbar:CreateButton(name, description, callback?, customColor?,
                order?, options?) -> button
                options = { Icon = imageOrGlyph | -1, ClickSound = id,
                            HoverSound = id, UnhoverSound = id }
                Icon omitted/nil = first letter; -1 = no icon. Hover shows
                description in a contrast-aware strip next to the toolbar.
            toolbar:SetShownState(bool) / SetVisibleState(bool) / IsVisible()
            toolbar:SetLength(pixels) / GetLength()
            toolbar:SetCollapsed(bool) / IsCollapsed() / Destroy()
            Window:RemoveToolbar(nameOrToolbar) -- destroys a named/owned bar
            button:SetName(name) / GetName() / SetDescription(text) / GetDescription()
            button:SetIcon(imageOrNilOrMinusOne) / GetIcon() / SetColor(colorOrNil)
            button:SetOrder(number) / SetEnabled(bool) / IsEnabled()
            button:SetVisible(bool) / Destroy()

            Return values: CreateNewToolbar / CreateButton -> handle | nil;
            toolbar:SetShownState / SetVisibleState -> resulting shown state;
            IsVisible / IsCollapsed -> boolean; SetCollapsed -> resulting
            collapsed state (false also means expanded); SetLength -> success
            boolean; GetLength -> requested number. Destroy / RemoveToolbar
            -> success boolean. Button GetName/GetDescription -> string;
            GetIcon -> configured image/glyph | -1 | nil. Button SetEnabled /
            SetVisible -> resulting state; the other button setters and
            Destroy -> success boolean. Button callback: function(), no args.

        Window:SetSize(UDim2)          Window:SetPosition(UDim2)
        Window:SetVisible(bool)        Window:IsVisible()
        Window:SetStateKeybind(Enum.KeyCode)
        Window:GetStateKeybind()
        Window:SelectTab(tabName)
        Window:Toggle()
        Window:Destroy()
        Window:SetSidebarCollapsed(bool)   Window:GetSidebarCollapsed()
        Window:ToggleSidebar()
            Collapses the sidebar to a 64px icon rail (toggles the
            same mode as the ‹/› button in the top-right of the
            content area). Tab titles hide, icons center, badges
            shrink to corner dots, the user card collapses to the
            avatar (+presence dot) and the window title hides;
            icon-less tabs show their first letter. Layout is a
            single width tween, so the sidebar, divider and content
            area resize together.

    TABS

        Tab = Window:CreateTab(name, iconImage, order)
            iconImage:
                nil                 -> first-letter icon (default)
                asset id/string     -> image icon
                any other string    -> short glyph text label
                -1                  -> NO icon at all

        Tab:SetTabIcon(image)          Tab:GetTabIcon()
            image = asset id / image string / glyph text; nil restores
            the first-letter icon; -1 removes the icon completely.

        Tab:SetBadge(value)             Tab:GetBadge()
            Sidebar badge on the tab button. number (or a numeric
            string) -> count badge, caps at "9+"; 0 or nil hides it.
            Asset-like string (rbxassetid://..., 5936124050, ...) ->
            round image badge. Any other string -> small text pill
            (max 8 chars). Themeable via BadgeColor / BadgeTextColor
            (those keys only ever recolor the badges, never the
            accent or the window logo).

        Window:GetTab(name)               -> Tab | nil
            Look up a tab by name (case-insensitive) so you can spawn
            elements on a tab other than the one you're on:
                local Logs = Window:GetTab("Logs")
                Logs:CreateProgress("Banning...", "0/20", nil, nil, 8)
        Tab:SetSubtitle(text)          Tab:GetSubtitle()   (NEW)
            Subtitle shown under the big page title while active.

        Window:SetTabTransition("Fade" | "Drop-In" | "Pop" | "Focus" | "Ripple" | "None")
        Window:GetTabTransition()
            Tab switch animation. "Fade" loads the new page's items
            top-to-bottom with a fade (default), staggering from
            the currently visible region of the page when it is
            scrolled. "Drop-In" slides the items in from off-screen
            to the left, clipping into place at the page's left edge
            and gliding into their slots, staggered top-to-bottom
            (positional only, no transparency change). "Pop" springs
            the items from nothing to full size, one at a time
            (scroll-aware, positional overshoot only). "Focus" fades
            the items in while each settles from a slightly zoomed
            frame (like the page racking into focus). "Ripple" is
            "Fade" in reverse: items fade in bottom-to-top, always
            starting from the bottom of the currently visible region
            and working upward; items scrolled off the visible area
            land instantly. "None" disables the animation completely.

        Window:SetWindowScale(number 0.5-2)  Window:GetWindowScale()
            Zooms the whole window (pivots at its center).

        Window:SetOuterColorAnimation(ColorSequence, AnimationType, options?)
        Window:GetOuterColorAnimation()   Window:GetOuterColorAnimationSpeed()
            Animates the window's outer border (the UIStroke on the
            frame). While active, the stroke wears `ColorSequence` as a
            UIGradient and is re-colored white so the sequence shows
            through un-tinted. AnimationType: "Wave" rotates the
            gradient around the frame; "Heartbeat" keeps it static and
            double-thumps Transparency/Thickness in a lub-dub rhythm.
            Rest is a fully visible stroke at the configured Thickness;
            each beat surges Transparency to opaque and adds a fixed
            +1.6 px on top of it. `options` is a table: { Speed = Hz,
            Thickness = px } -- Speed is the cycle rate in Hz (default
            1, must be a positive finite number); Thickness is the base
            stroke width in pixels -- Wave keeps it static, Heartbeat
            surges from it by 1.6px and returns to it (defaults to the
            static window stroke's thickness, 1px). Passing nil (or
            AnimationType "None", "Off", "Disabled") stops the
            animation and restores the static BrightBorder stroke.
            GetOuterColorAnimation() returns { ColorSequence=,
            AnimationType=, Speed=, Thickness= } or nil while off;
            GetOuterColorAnimationSpeed() returns the configured rate
            (default 1). Tab transition and border-animation settings
            are included in theme snapshots.

        Window:GetAnnounceHistory()
            Returns a copy of every announcement fired this session:
            { timestamp, announcingUser, announcementMessage,
              announcementType, announcementDuration,
              announcementSuppressed }

        Window:SeparateConsoleMenu(state)
            Force-opens (true) or force-hides (anything else) the
            separate console menu: a floating, draggable 480x420 panel
            listing everything MoonLib catches -- announcements,
            internal warnings and callback crashes -- with level-colored
            rows, Copy-all and Clear buttons. The x button only hides
            the panel and the log persists (capped at 300 entries).
            The menu is created lazily: it exists only after the first
            call. Returns state == true.

    ERROR BOUNDARY  (2.35)

        MoonLib:CreateWindow(...) survives its own init failure: if
        window construction throws, the caller gets nil back, a visible
        fallback panel ("MoonLib could not load: <reason>"), and a
        console/warn entry instead of a silently dead script.
        Likewise every Tab:Create* element factory is pcall-wrapped:
        a bad argument or internal failure reports through
        Window:AnnounceError (plus the console buffer) and returns
        nil -- your script never hard-crashes on a widget.

    NOTES

        Image formats: "rbxassetid://123456789" | 123456789 | "https://..."
        External http urls require an executor (getcustomasset/writefile).
        The state keybind defaults to RightShift and toggles the window.
        Sidebar collapse is icon-rail only (64px); there is no fully
        hidden sidebar mode.

        ENVIRONMENT
            Works both in plain Roblox (Studio / require) and in executors.
            - Plain Roblox:   UI parents to PlayerGui, protectGui is skipped,
                              executor-only file APIs are never touched.
            - Executors:      UI parents to gethui() (CoreGui fallback),
                              protectGui is applied when available,
                              remote images can be cached via writefile.
            Executor-only globals are resolved dynamically by name, so the
            module compiles and loads without them.

    For normal executor usage:

        local MoonLib = loadstring(game:HttpGet("YOUR_RAW_URL"))()
]]

local MoonLib = {}
MoonLib.Version = "2.35.0"

-- In-game index, see MoonLib:Help()
local helpEntries = {
    Order = {
        "MoonLib 2.35 quick index (MoonLib:Help('Topic') prints full details)",
        "Topics: Themes, Announce, Window, Tabs, Elements",
        "Every element accepts trailing options = { ClickSound=, HoverSound=, UnhoverSound=, Tooltip= }",
        "Basic elements return handles: .Frame :SetText/:GetText :SetEnabled/:IsEnabled :SetVisible/:IsVisible :Destroy",
        "handle:SetClickSound(id) :SetHoverSound(id) :SetUnhoverSound(id) :SetTooltip(text) -- all elements",
        "Window:SetAnnounceSound(state, idOrNil)  -- per-type toast sound",
        "Window:PauseAnnouncements(bool)  -- focus mode: non-Error toasts muted, still in history; Errors pierce",
        "MoonLib:CopyToClipboard(text) -- false outside executors, never errors",
        "local Window = MoonLib:CreateWindow(title, logoImage?, theme?)",
        "MoonLib:RegisterTheme('Ocean', { BaseColor = Color3.fromRGB(80,180,255) })",
        "Window:SetTheme({ Sidebar = ..., TabsStrokeColor = ... }) -- partial",
        "Window:ThemeLoad('Ocean')  /  Window:ThemeSave('MyTheme')",
        "MoonLib:GetRegisteredThemes()  MoonLib:GetTheme(name)",
        "Window:ThemeExport()  -> one-line token of the current theme",
        "Window:ThemeImport(token, 'name?')  -- apply it; 'name' also registers it",
        "Built-ins: Vantage, Ocean, Crimson, Emerald, Gold",
        "Window:Announce(title, message, 'Info'|'Success'|'Warn'|'Error', seconds)",
        "Window:AnnounceInfo/Success/Warn/Error(message, title?, duration?, action?)",
        "   action = { Label = 'Undo', Callback = fn }  -- pill button on the toast",
        "Window:AnnounceCustom(message, title?, color, duration?)",
        "Tab:CreateAnnouncement(title, message, state, order, color?, icon?)",
        "Info = accent | Success = green | Warn = yellow | Error = red | Custom = your Color3",
        "Error toasts are sticky unless you pass a duration",
        "Window:SetTabTransition('Fade'|'Drop-In'|'Pop'|'Focus'|'Ripple'|'None') -- tab transition",
        "Window:SetOuterColorAnimation(ColorSequence, 'Wave'|'Heartbeat', { Speed=, Thickness= }?) -- animated window border (None/nil restores)",
        "Tab:CreateDangerButton(text, callback, order?) -- arm-then-confirm destructive button",
        "Tab:CreateProgress(title, subtitle?, order?, color?, lifetime?) -- async status bar: :SetValue(0-1) :SetIndeterminate(bool) :Done(text?) :Destroy()",
        "Window:GetTab('Logs')  -- look up a tab by name (case-insensitive) to spawn rows elsewhere",
        "Window:SetWindowScale(0.5-2) / Window:GetWindowScale() -- whole-window zoom",
        "Window:GetAnnounceHistory() -- copy of every announcement: {timestamp, announcingUser, announcementMessage, announcementType, announcementDuration}",
        "Window:AnnounceProgress(title, msg?) -> :SetValue(0-1) :SetMessage(t) :Done(msg?)",
        "Window:SeparateConsoleMenu(state) -- force-open/hide the floating console (x button only hides; log persists, 300-entry cap)",
        "MoonLib:CreateWindow(...) -- init failure returns nil + fallback panel; every Tab:Create* is guarded: failure -> AnnounceError + nil, never a hard crash",
        "Identical toasts (same state+title+message) fired within ~4s coalesce with an xN suffix",
        "Tab:SetBadge(nOrStr|nil) Tab:GetBadge()  -- counts cap at 9+; 0/nil hides; strings = images/pills",
        "Tab:CreateTab(name, -1, order)  -- no icon; nil keeps the first letter",
        "Only keys in a theme table are applied; the rest stay unchanged.",
    },
    Themes = {
        "MoonLib:CreateWindow(title, logoImage?, theme?)",
        "Window:SetTheme(theme) -- applies ONLY the keys you provide",
        "Keys: MainBackground Sidebar Panel PanelLight Card CardHover Input",
        "      TabActiveColor BaseColor PresenceColor Border BrightBorder Divider",
        "      Secondary ElementStroke",
        "      Text SecondaryText MutedText DarkText",
        "      TabsStrokeColor TabStrokeThickness TabStrokeTransparency",
        "      Background BackgroundImage BackgroundImageTransparency",
        "      BackgroundTransparency BackgroundConfig",
        "      Font (Enum.Font | { Regular=, Bold= })  CornerRadius (px)",
        "      TabTransition OuterColorAnimation",
        "Window:SetSidebarColor(c) SetPanelColor(c) SetPanelLightColor(c)",
        "Window:SetCardColor(c) SetCardHoverColor(c) SetInputColor(c)",
        "Window:SetTabActiveColor(c)",
        "Window:SetTextColor(c) SetSecondaryTextColor(c) SetMutedTextColor(c)",
        "Window:SetDarkTextColor(c) SetBorderColor(c) SetBrightBorderColor(c) SetDividerColor(c)",
        "Window:SetSecondaryColor(c) SetElementStrokeColor(c)",
        "Window:SetTabsStrokeColor(c) SetTabStrokeThickness(n) SetTabStrokeTransparency(n)",
        "Window:SetBaseColor(c) Window:GetBaseColor()  (== SetMainColor)",
        "Window:SetFont(fontOrConfig) Window:GetFont()",
        "Window:SetCornerRadius(px) Window:GetCornerRadius()",
        "Window:SetBackgroundImageTransparency(n) Window:GetBackgroundImageTransparency()",
        "Window:ThemeSave(name) -- save current effective theme",
        "Window:ThemeLoad(name)  MoonLib:RegisterTheme(name, theme)",
        "RegisterTheme with an existing name replaces the old registration",
        "MoonLib:UnregisterTheme(name) MoonLib:GetTheme(name) MoonLib:GetRegisteredThemes()",
        "Window:GetTheme() -- snapshot of the current effective theme",
        "Window:ThemeExport() -- snapshot as a one-line token string",
        "Window:ThemeImport(token, name?) -- apply an exported token;",
        "   passing 'name' also registers it (ThemeLoad(name) later)",
        "local t = Window:ThemeExport(); Window:ThemeImport(t, 'Mine')",
        "Window:ThemeLoad('Mine')  -- reload it by name any time",
        "BadgeColor / BadgeTextColor -- tab badge fill / text colors",
        "Window:ThemeImport(token, name?, { preview = seconds })",
        "   -- applies + auto-reverts unless ThemeImportConfirm() is called",
        "Window:ThemeImportRevert() -- roll back the preview immediately",
    },
    Announce = {
        "States: Info | Success | Warn | Error | Custom",
        "(aliases: warning/danger/fail)",
        "Info = BaseColor accent | Success = forced green",
        "Warn = forced yellow | Error = forced red | Custom = your Color3",
        "Window:Announce(title, message, state?, duration?, color?)",
        "   duration: 6s default for Info/Success/Warn",
        "   Error is sticky unless a duration is passed; 0 = sticky on any state",
        "Window:Announce({ Title=, Message=, State=, Duration=, Color= })",
        "Window:AnnounceInfo/Success/Warn/Error(msg, title?, duration?, action?)",
        "   action = { Label = 'Undo', Callback = fn } -- pill on the toast's",
        "   right edge; clicking it runs the callback and dismisses the toast",
        "   Window:Announce({ ..., Action = { Label = ..., Callback = fn } }) works too",
        "Window:AnnounceCustom(msg, title?, color, duration?)",
        "Window:AnnounceProgress(title, message?) -> :SetValue(0-1) :SetMessage :GetValue :Done(msg?)",
        "   sticky until :Done(); Done fills green and auto-hides after 4s",
        "Identical toasts (same state+title+message) fired within ~4s",
        "   coalesce into one toast with an xN suffix",
        "Window:SetAnnounceBaseColor(bool) -- all types follow BaseColor when true (default false)",
        "Window:GetAnnounceBaseColor()",
        "Window:SetAnnounceCustomIcon(imageOrNil) -- Custom-type icon; nil = star",
        "Window:GetAnnounceCustomIcon()",
        "Window:SetAnnounceSound('Info'|'Success'|'Warn'|'Error'|'Custom', soundIdOrNil)",
        "   Per-type sound played when a toast of that type is created; nil clears",
        "Window:GetAnnounceSound(state)",
        "Window:Announce({ ..., Sound = id })  -- one-off show sound for this toast (false = silent)",
        "   Body sounds: add ClickSound/HoverSound/UnhoverSound/Tooltip to the",
        "   announce table, or pass a trailing options table to the Announce*() calls",
        "Window:PauseAnnouncements(bool)  Window:GetPausedAnnouncements() -- focus mode",
        "   Non-Error toasts suppressed (still recorded with announcementSuppressed=true);",
        "   Errors always show",
        "Tab:CreateAnnouncement(title, message, state, order, color?, icon?)",
        "   -> :SetState(state, color?) :GetState :SetColor :GetColor",
        "      :SetTitle :GetTitle :SetMessage :GetMessage :SetIcon(imageOrNil)",
        "      :Dismiss :Destroy",
    },
    Window = {
        "Window:SetTitle/GetTitle  Window:SetWindowImage(image)",
        "Window:SetSize/SetPosition/SetVisible/IsVisible/Toggle/Destroy",
        "Window:SetStateKeybind(Enum.KeyCode) Window:GetStateKeybind()",
        "Window:SetSidebarCollapsed(bool) GetSidebarCollapsed() ToggleSidebar()",
        "   Sidebar collapses to a 64px icon rail (‹/› button also provided)",
        "   Tab titles hide, icons center, badges shrink to corner dots,",
        "   user card collapses to avatar, icon-less tabs show first letter",
        "Window:SelectTab(name)",
        "Window:SetMainColor/GetMainColor (== SetBaseColor)",
        "Window:SetBackground(Color3|asset|{Image,Rows,Columns,FrameCount,",
        "   FrameRate,ImageSize,ImageTransparency,ScaleType})",
        "Window:SetBackgroundTransparency(n) Window:GetBackgroundTransparency()",
        "Window:SetUser(name, role, avatarImage?, roleColor?) Window:SetUserVisible(bool)",
        "Window:SetProfileName(n) GetProfileName Window:SetProfileRank(r, color?)",
        "Window:GetProfileRank SetProfileRankColor(c) SetProfileCardColor(c)",
        "Window:SetPresenceColor(c) GetPresenceColor SetPresenceStyle('Dot'|'Ring'|'Hidden')",
        "Window:CreateNewToolbar(name, 'Vertical'|'Horizontal', length?, { Side=, CustomColorCode= }?)",
        "   Vertical Left/Right (default Right); Horizontal Top/Bottom (default Bottom)",
        "   :CreateButton(name, description, callback?, color?, order?, { Icon= }?)",
        "   toolbar:SetShownState(bool) :SetLength(n) :SetCollapsed(bool) :Destroy()",
        "   button:SetName(name) :SetDescription(text) :SetIcon(image|nil|-1) :Destroy()",
        "   Window:RemoveToolbar(nameOrToolbar)",
        "Window:GetPresenceStyle Window:SetPresenceImage(assetOrNil)",
        "Window:SetDefaultSubtitle(text)",
        "Window:GetAnnounceHistory()   -- all announcements, copied",
        "Window:SetWindowScale(0.5-2) GetWindowScale()   -- window zoom",
        "MoonLib:CopyToClipboard(text) -> bool  MoonLib:GetClipboard() -> string|nil",
        "   Executor-safe; false / nil when no clipboard API exists (never errors)",
        "Window:SeparateConsoleMenu(state) -- force-open/hide the floating console panel",
        "   x button only hides it; the log persists (300-entry cap). Created lazily.",
        "MoonLib:CreateWindow(...) -- init failure returns nil + fallback panel (never",
        "   a dead window); every Tab:Create* factory is guarded: failure -> AnnounceError + nil",
        "Window:SetTabTransition('Fade'|'Drop-In'|'Pop'|'Focus'|'Ripple'|'None') GetTabTransition()",
        "   Fade = fade in top-to-bottom (default) | Drop-In = slide",
        "   in from off-screen left into slots (positional) | Pop = spring",
        "   into size one at a time | Focus = fade + settle from slight zoom",
        "   | Ripple = Fade in reverse, bottom to top | None = off",
        "Window:SetOuterColorAnimation(cs, 'Wave'|'Heartbeat', {Speed=, Thickness=}?) -- animated border",
        "   Wave = rotating ColorSequence gradient | Heartbeat = lub-dub thump",
        "   (transparency+thickness) | nil/None = off",
        "   Speed = Hz (default 1) | Thickness = base px (Wave static,",
        "   Heartbeat surges +1.6 and returns) | GetOuterColorAnimation()",
        "   -> {ColorSequence, AnimationType, Speed, Thickness} | GetOuterColorAnimationSpeed()",
    },
    Tabs = {
        "Window:CreateTab(name, iconImage?, order) -> Tab",
        "   iconImage: nil -> letter | asset/string -> image or glyph | -1 -> NO icon",
        "Window:GetTab('Name')  -- find a tab by name (case-insensitive)",
        "Tab:SetTabIcon(image) Tab:GetTabIcon()  -- nil restores letter, -1 removes",
        "Tab:SetBadge(value) Tab:GetBadge()  -- number -> count (caps 9+, 0/nil hides)",
        "   asset-like string -> round image badge | other string -> text pill",
        "Tab:SetSubtitle(text) Tab:GetSubtitle()",
    },
    Elements = {
        "ALL element creators take a trailing options table:",
        "   { ClickSound=, HoverSound=, UnhoverSound=, Tooltip= }  (sounds are pcall-guarded)",
        "Every element returns a handle (or nil on construction failure):",
        "   :SetClickSound(id) :GetClickSound()  :SetHoverSound(id) :GetHoverSound()",
        "   :SetUnhoverSound(id) :GetUnhoverSound()  :SetTooltip(text) :GetTooltip()  :Destroy()",
        "   handle.Frame is the backing instance, except for announcement banners",
        "Basic elements (Label/Header/InfoCard/StatCard/Button/DangerButton) also get:",
        "   :SetText(text) :GetText()  -- StatCard targets the VALUE label",
        "   :SetEnabled(bool) :IsEnabled() -- disabled = dimmed + callback swallowed",
        "   :SetVisible(bool) :IsVisible()",
        "Tab:CreateLabel(text, order, color?, options?)",
        "Tab:CreateHeader(title, subtitle?, order?, options?)",
        "Tab:CreateInfoCard(title, description, accentColor?, order?, options?)",
        "Tab:CreateStatCard(title, value, accentColor?, order?, options?)",
        "Tab:CreateButton(text, callback, customColor?, order?, options?) -- callback()",
        "Tab:CreateDangerButton(text, callback, order?, options?) -- two-click confirm (red)",
        "Tab:CreateProgress(title, subtitle?, order?, color?, lifetime?, options?) -- async bar:",
        "   -> :SetValue(0-1) :SetIndeterminate(bool) :Done(text?) :Destroy()",
        "   lifetime = seconds until the row removes itself (0 = stays)",
        "Tab:CreateToggle(text, default, callback, order?, customColor?, options?) -- callback(enabled)",
        "   -> :GetValue() :SetValue(v, callCallback) :Toggle() :Destroy()",
        "Tab:CreateSlider(text, defaultState, callback, defaultValue, min, max,",
        "   order?, customColor?, options?) -- callback(enabled, value)",
        "   -> :GetValue() :IsEnabled() :SetValue(v, callCallback)",
        "      :SetEnabled(v, callCallback) :Destroy()",
        "Tab:CreateTextbox(text, placeholder, callback, order?, customColor?,",
        "   defaultValue?, options?) -- callback(text, enterPressed)",
        "   -> :GetValue() :SetValue(v, callCallback)",
        "      :Clear(callCallback) :SetPlaceholder(p) :Focus() :Destroy()",
        "Tab:CreateKeybind(text, defaultKey?, callback?, order?, options?)",
        "   Click chip -> 'Press a key' capture; Escape/click cancels; modifier keys skipped",
        "   -> :GetKey() :SetKey(keyOrNil, callCallback) :IsEnabled() :SetEnabled(bool)",
        "      :SetBinding alias :Destroy()  -- callback(key|nil) on every change",
        "Tab:CreateColorPicker(text, defaultColor?, callback?, order?, options?)",
        "   defaultColor = Color3 or '#RRGGBB'; HSV modal; closes via Done/Cancel only",
        "   -> :GetValue() :SetValue(colorOrHex, callCallback) :SetColor alias",
        "      :IsEnabled() :SetEnabled(bool) :Destroy()  -- callback(color) once, on Done",
        "Tab:CreateNumberInput(text, defaultValue?, callback?, order?, options?)",
        "   '-' / '+' stepper + editable mono value box. options = { Min=, Max=, Step=,",
        "      Unit=, Decimals= }; snaps to the step grid, clamps to [Min, Max]",
        "   -> :GetValue() :SetValue(v, callCallback) :Increment() :Decrement()",
        "      :IsEnabled() :SetEnabled(bool) :Destroy()  -- callback(value) on change",
        "Tab:CreateOptionSelector(text, choices, callback?, order?, options?)",
        "   Left/right cycle through a string/number array; callback(value, index)",
        "   options = { Default=, Loop=false, EmptyText=, Tooltip= }",
        "   -> :GetValue() :GetIndex() :GetOptions() :SetValue(v, fire?)",
        "      :SetIndex(i, fire?) :SetOptions(choices, fire?) :Next() :Previous()",
        "      :IsEnabled() :SetEnabled(bool) :Destroy()",
        "Tab:CreateCopyButton(text, value, callback?, order?, options?)",
        "   Mono readout + COPY chip (readout click also copies). value may be a literal",
        "      or function() -> string, resolved fresh at copy time",
        "   -> :GetValue() :SetValue(valueOrFn) :Copy() :SetText() :GetText()",
        "      :IsEnabled() :SetEnabled(bool) :Destroy()  -- callback(text, copied)",
        "Tab:CreateGradientPicker(text, defaultColorSequence?, callback?, order?, options?)",
        "   Live preview row -> modal with draggable stop bar (max 10 stops) + inline",
        "      HSV editor. End stops (t=0 / t=1) PINNED: recolor only, never move/delete",
        "   -> :GetValue() :SetValue(sequence, callCallback)",
        "      :IsEnabled() :SetEnabled(bool) :Destroy()  -- callback(sequence) once, on Done",
        "Tab:CreateKeybindRecorder(text, defaultKey?, callback?, order?, options?)",
        "   Chip -> modal with big capture; Save applies, x/Esc/Cancel discards",
        "   -> :GetKey() :SetKey(keyOrNil, callCallback) :SetBinding alias",
        "      :IsEnabled() :SetEnabled(bool) :Destroy()  -- callback(key|nil) on Save",
        "Tab:CreateDropdown(text, options|function, callback, order?, customColor?,",
        "   multiSelect?, elementOptions?) -> dropdown handle (or nil on failure)",
        "   SINGLE callback(value, id); MULTI callback(values, ids). Value FIRST; id is the source table key.",
        "   GetValue/GetIds return scalars (single) or arrays (multi); GetSelection returns both arrays.",
        "   -> :GetValue() :GetIds() :GetSelection() :GetMode()",
        "   :SetOpen(b) :IsOpen() :Clear(callCallback) :SetValue(v, callCallback)",
        "   :Refresh(newOptions?, callCallback?) :SetOptions :GetOptions",
        "   :SetRefreshOnOpen(b) :GetSource() :Destroy()",
        "Tab:CreateAnnouncement(title, message, state, order, color?, icon?, options?)",
    },
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

-- =====================================================
--  Theme (Vantage dark / indigo)
-- =====================================================

local Theme = {
    MainBackground = Color3.fromRGB(16, 23, 40),
    Sidebar        = Color3.fromRGB(16, 23, 40),
    Panel          = Color3.fromRGB(26, 35, 56),
    PanelLight     = Color3.fromRGB(34, 44, 68),
    Card           = Color3.fromRGB(26, 35, 56),
    CardHover      = Color3.fromRGB(36, 47, 73),
    Input          = Color3.fromRGB(21, 29, 49),
    NavActive      = Color3.fromRGB(34, 44, 71),
    Secondary      = Color3.fromRGB(40, 50, 77),
    ElementStroke  = Color3.fromRGB(63, 76, 111),

    Text           = Color3.fromRGB(236, 238, 248),
    SecondaryText  = Color3.fromRGB(169, 176, 204),
    MutedText      = Color3.fromRGB(118, 126, 156),
    DarkText       = Color3.fromRGB(75, 82, 110),

    Border         = Color3.fromRGB(43, 53, 80),
    BrightBorder   = Color3.fromRGB(61, 74, 107),
    Divider        = Color3.fromRGB(46, 56, 83),

    Blue           = Color3.fromRGB(138, 140, 248),
    BlueLight      = Color3.fromRGB(169, 171, 255),
    BlueDark       = Color3.fromRGB(63, 63, 143),
    BaseColor      = Color3.fromRGB(138, 140, 248),
    BadgeColor     = Color3.fromRGB(138, 140, 248), -- default follows the accent; re-tint badges with BadgeColor
    BadgeTextColor = Color3.fromRGB(16, 21, 36),

    Green          = Color3.fromRGB(65, 217, 141),
    Red            = Color3.fromRGB(242, 104, 104),
    Yellow         = Color3.fromRGB(233, 196, 106),
    Purple         = Color3.fromRGB(166, 138, 248),

    OwnerGold      = Color3.fromRGB(233, 196, 106),
}

-- Global corner radius used for newly created corners. Windows
-- re-clamp existing ones through Window:SetCornerRadius.
local cornerRadiusDefault = 10

-- ---------------------------------------------------------------
-- Live color tags.
-- Every GuiObject/UIStroke created through MoonLib is tagged with
-- the theme key(s) whose value its color matched at creation time.
-- swapColor() recolors ONLY tagged matches, which makes theme swaps
-- exact and order-independent: two theme keys that happen to share
-- the same starting color can never cross-recolor each other.
-- ---------------------------------------------------------------

local colorTags = {}

local colorTagProperties = {
    BackgroundColor3 = true,
    TextColor3 = true,
    ImageColor3 = true,
    ScrollBarImageColor3 = true,
}

-- Badge keys are tagged explicitly at the badge creation site only,
-- never by the value-equality scan below: the badge color starts out
-- equal to the accent, and letting the scan pick it up would make
-- every accent-colored object (e.g. the window logo) follow badge
-- swaps and desync irreversibly.
local badgeOnlyKeys = { BadgeColor = true, BadgeTextColor = true }

-- Remove an object from the theme-swap recolor registry, so its
-- colors stay fixed regardless of theme changes (the console's
-- semantic rows and the toast probes rely on this).
local function untagObjectColors(object)
    if not object then
        return
    end

    for index = #colorTags, 1, -1 do
        if colorTags[index].object == object then
            table.remove(colorTags, index)
        end
    end
end

-- Semantic colors (console severity rows, custom caller colors,
-- the expansion accent strip) must survive theme swaps untouched.
-- Tags alone are not enough: SetMainColor repaints objects by pure
-- value equality (replaceColorInGui), so semantically-fixed objects
-- carry an attribute both recolor paths respect.
local function markSemanticColor(object)
    if not object then
        return
    end

    pcall(function()
        object:SetAttribute("MoonSemanticColor", true)
    end)
end

local function isSemanticColor(object)
    local ok, value = pcall(function()
        return object:GetAttribute("MoonSemanticColor")
    end)

    return ok and value == true
end

-- Pin every object in a toast/banner that carries the caller's own
-- custom accent, so a theme swap can never repaint them: explicit
-- caller colors are intentional and stay exactly as they were made.
local function pinCustomAccent(object, accent)
    if typeof(accent) ~= "Color3" then
        return
    end

    for _, descendant in ipairs(object:GetDescendants()) do
        for _, property in ipairs({ "BackgroundColor3", "TextColor3", "ImageColor3", "Color" }) do
            pcall(function()
                if descendant[property] == accent then
                    descendant:SetAttribute("MoonSemanticColor", true)
                end
            end)
        end
    end
end

local function tagObjectColors(object, onlyKey)
    if not object then
        return
    end

    for property in pairs(colorTagProperties) do
        pcall(function()
            local value = object[property]

            if typeof(value) ~= "Color3" then
                return
            end

            for key, themeValue in pairs(Theme) do
                local tagThis
                if onlyKey then
                    tagThis = key == onlyKey
                else
                    tagThis = not badgeOnlyKeys[key]
                end

                if tagThis and typeof(themeValue) == "Color3" and themeValue == value then
                    table.insert(colorTags, {
                        object = object,
                        property = property,
                        key = key,
                    })
                end
            end
        end)
    end

    pcall(function()
        if not object:IsA("UIStroke") then
            return
        end

        local value = object.Color

        for key, themeValue in pairs(Theme) do
            local tagThis
            if onlyKey then
                tagThis = key == onlyKey
            else
                tagThis = not badgeOnlyKeys[key]
            end

            if tagThis and typeof(themeValue) == "Color3" and themeValue == value then
                table.insert(colorTags, {
                    object = object,
                    property = "Color",
                    key = key,
                })
            end
        end
    end)
end

-- Recolor every tagged object that still shows oldValue for key.
-- Entries backed by destroyed instances prune themselves here.
local function recolorTagged(key, oldValue, newValue)
    for index = #colorTags, 1, -1 do
        local tag = colorTags[index]

        if tag.key == key then
            local object = tag.object
            local ok, current = pcall(function()
                return object[tag.property]
            end)

            if isSemanticColor(object) then
                table.remove(colorTags, index)
            elseif not ok then
                table.remove(colorTags, index)
            elseif current == oldValue then
                pcall(function()
                    object[tag.property] = newValue
                end)
            end
        end
    end
end

-- =====================================================
--  Environment detection (executor vs plain Roblox)
-- =====================================================
-- Executor-only globals (gethui, writefile, ...) do NOT exist when the
-- module is loaded as a plain Roblox ModuleScript, and referencing them
-- directly would fail compilation. Everything executor-specific is
-- resolved dynamically BY NAME at runtime, and only under an executor.

local function lookupExecutorGlobal(name)
    local ok, value = pcall(function()
        -- Executors expose their globals on _G / the shared environment.
        if _G[name] ~= nil then
            return _G[name]
        end

        local getfenvFn = _G["getfenv"]

        if type(getfenvFn) == "function" then
            local env = getfenvFn()

            if type(env) == "table" and env[name] ~= nil then
                return env[name]
            end
        end

        return nil
    end)

    if ok then
        return value
    end

    return nil
end

local IS_EXECUTOR = (function()
    local ok, result = pcall(function()
        if _G["identifyexecutor"] ~= nil
            or _G["getexecutorname"] ~= nil
            or _G["getgenv"] ~= nil
            or _G["hookfunction"] ~= nil
            or _G["gethui"] ~= nil
            or _G["protect_gui"] ~= nil then

            return true
        end

        local getfenvFn = _G["getfenv"]

        if type(getfenvFn) == "function" then
            local env = getfenvFn()

            if type(env) == "table" then
                return env["gethui"] ~= nil
                    or env["getgenv"] ~= nil
                    or env["identifyexecutor"] ~= nil
                    or env["hookfunction"] ~= nil
            end
        end

        return false
    end)

    return ok and result == true
end)()

-- =====================================================
--  Small helpers
-- =====================================================

local function isBoldFont(font)
    local name = tostring(font)
    return name:match("Bold") ~= nil
        or name:match("Black") ~= nil
        or name:match("Heavy") ~= nil
end

local regularFamily = {
    [Enum.Font.Gotham] = Enum.Font.GothamBold,
    [Enum.Font.SourceSans] = Enum.Font.SourceSansBold,
    [Enum.Font.Arial] = Enum.Font.ArialBold,
    [Enum.Font.Code] = Enum.Font.Code,
}

-- Resolve a theme Font value into { Regular = font, Bold = font }.
local function resolveFontConfig(fontValue)
    if typeof(fontValue) == "EnumItem" and fontValue.EnumType == Enum.Font then
        return {
            Regular = fontValue,
            Bold = regularFamily[fontValue] or fontValue,
        }
    end

    if type(fontValue) == "table" then
        local regular = fontValue.Regular or fontValue.regular or fontValue.Bold or fontValue.bold
        local bold = fontValue.Bold or fontValue.bold or fontValue.Regular or fontValue.regular

        if typeof(regular) ~= "EnumItem" or regular.EnumType ~= Enum.Font then
            libWarn("[MoonLib] Theme Font table expects Enum.Font values for Regular/Bold")
            return nil
        end

        if typeof(bold) ~= "EnumItem" or bold.EnumType ~= Enum.Font then
            bold = regular
        end

        return { Regular = regular, Bold = bold }
    end

    libWarn("[MoonLib] Theme Font must be an Enum.Font or a { Regular=, Bold= } table")
    return nil
end

-- Monotonic creation counter. Lets layout code reproduce the exact visual
-- order of instances (same as UIListLayout with SortOrder=LayoutOrder and
-- creation-order tie-breaking) without touching attributes.
local creationCounter = 0
local creationOrder = setmetatable({}, { __mode = "k" })
local pendingReveals = setmetatable({}, { __mode = "k" })
-- Font overrides are per window. An absent entry preserves the original
-- fonts (including special-purpose Code labels) until SetFont is used.
local themeFontsByRoot = setmetatable({}, { __mode = "k" })

local function creationSeq(object)
    return creationOrder[object] or 0
end

-- Stores an object's ORIGINAL transparency the first time it is hidden by
-- the tab-open animation. Re-entering the animation never re-captures a
-- mid-hide (transparency=1) value, which previously left the last items
-- permanently invisible after fast tab switches.
local hiddenOriginals = setmetatable({}, { __mode = "k" })


local function create(className, properties)
    -- Optional ThemeKey: force exactly one theme key to be tagged for
    -- this object (badges pass their key so they never follow look-
    -- alike colors like the accent).
    local onlyThemeKey = properties and properties.ThemeKey

    if properties and properties.ThemeKey ~= nil then
        properties.ThemeKey = nil
    end

    local object = Instance.new(className)

    -- Apply Parent LAST: pair order over the properties table is
    -- undefined, and anything with children that lays out on attach
    -- (UIListLayout with a scrolling canvas, UIPageLayout, etc.) must see
    -- all of its other properties already in place when it attaches.
    local parent = properties and properties.Parent

    for property, value in pairs(properties or {}) do
        if property ~= "Parent" then
            object[property] = value
        end
    end

    -- Remember the ORIGINAL weight, then inherit a font explicitly set
    -- on this window. This runs before parenting, so later-created controls,
    -- popups and tooltips paint with the correct font on their first frame.
    if properties and typeof(properties.Font) == "EnumItem" then
        local bold = isBoldFont(properties.Font)
        pcall(function()
            object:SetAttribute("FontBold", bold)
        end)

        local ancestor = parent
        while ancestor do
            local fontConfig = themeFontsByRoot[ancestor]
            if fontConfig then
                object.Font = bold and fontConfig.Bold or fontConfig.Regular
                break
            end
            ancestor = ancestor.Parent
        end
    end

    if parent ~= nil then
        object.Parent = parent
    end

    creationCounter = creationCounter + 1
    creationOrder[object] = creationCounter

    tagObjectColors(object, onlyThemeKey)

    return object
end

local function addCorner(object, radius)
    local baseRadius = radius or cornerRadiusDefault
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, baseRadius)
    corner.Parent = object

    pcall(function()
        corner:SetAttribute("BaseRadius", baseRadius)
    end)

    return corner
end

local function addStroke(object, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Theme.Border
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency or 0
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = object

    tagObjectColors(stroke)

    return stroke
end

local function addGradient(object, firstColor, secondColor, rotation)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, firstColor),
        ColorSequenceKeypoint.new(1, secondColor),
    })
    gradient.Rotation = rotation or 90
    gradient.Parent = object

    return gradient
end

local function normalizeImage(image)
    if image == nil or image == "" then
        return nil
    end

    if type(image) == "number" then
        return "rbxassetid://" .. tostring(image)
    end

    local imageString = tostring(image)

    if imageString:match("^%d+$") then
        return "rbxassetid://" .. imageString
    end

    return imageString
end

local function isAssetLike(imageString)
    if not imageString then
        return false
    end

    return imageString:match("^rbxassetid://") ~= nil
        or imageString:match("^%d+$") ~= nil
        or imageString:match("^https?://") ~= nil
        or imageString:match("^rbxtemp://") ~= nil
        or imageString:match("^asset://") ~= nil
end

local function getGuiParent()
    -- Executors: prefer gethui(), then CoreGui (both pcall-guarded).
    if IS_EXECUTOR then
        local gethuiFn = lookupExecutorGlobal("gethui")

        if type(gethuiFn) == "function" then
            local success, hui = pcall(gethuiFn)

            if success and hui then
                return hui
            end
        end

        local coreGuiOk, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)

        if coreGuiOk and coreGui then
            return coreGui
        end
    end

    -- Plain Roblox (Studio / require()): parent to PlayerGui, which is
    -- always permitted. CoreGui is intentionally not used here.
    if LocalPlayer then
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            or LocalPlayer:WaitForChild("PlayerGui", 5)

        if playerGui then
            return playerGui
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        local playerGui = player:FindFirstChildOfClass("PlayerGui")

        if playerGui then
            return playerGui
        end
    end

    libWarn("[MoonLib] Could not find a PlayerGui to parent the UI to.")
    return nil
end

local function protectGui(gui)
    if not IS_EXECUTOR then
        return
    end

    local synTable = lookupExecutorGlobal("syn")

    if type(synTable) == "table" and type(synTable.protect_gui) == "function" then
        pcall(function()
            synTable.protect_gui(gui)
        end)
    end

    local protect = lookupExecutorGlobal("protectgui")

    if type(protect) == "function" then
        pcall(function()
            protect(gui)
        end)
    end
end

local function setImage(imageObject, image)
    local normalized = normalizeImage(image)

    if normalized then
        imageObject.Image = normalized
        imageObject.Visible = true
    else
        imageObject.Image = ""
        imageObject.Visible = false
    end
end

local function textColorFor(backgroundColor)
    local brightness =
        (0.299 * backgroundColor.R)
        + (0.587 * backgroundColor.G)
        + (0.114 * backgroundColor.B)

    if brightness > 0.52 then
        return Color3.fromRGB(16, 21, 36)
    end

    return Theme.Text
end

local function hoverColorFor(backgroundColor)
    local brightness =
        (0.299 * backgroundColor.R)
        + (0.587 * backgroundColor.G)
        + (0.114 * backgroundColor.B)

    if brightness > 0.52 then
        return backgroundColor:Lerp(Color3.fromRGB(0, 0, 0), 0.08)
    end

    return backgroundColor:Lerp(Color3.fromRGB(255, 255, 255), 0.08)
end

local tweenRegistry = setmetatable({}, { __mode = "k" })

-- Cancels in-flight tweens for an object. With no properties table,
-- cancels everything the registry knows about that object.
local function cancelTweens(object, properties)
    local existing = tweenRegistry[object]

    if not existing then
        return
    end

    local targets = {}

    if type(properties) == "table" and next(properties) ~= nil then
        for property in pairs(properties) do
            targets[property] = true
        end
    else
        for property in pairs(existing) do
            targets[property] = true
        end
    end

    for property in pairs(targets) do
        local previous = existing[property]

        if previous then
            pcall(function()
                previous:Cancel()
            end)
            existing[property] = nil
        end
    end
end

-- Hover/focus tracking. Every hoverable registers a refresh function that
-- re-applies its CURRENT theme-derived colors instantly and synchronously.
-- Window:SetTheme / SetMainColor / SetCardHoverColor (etc.) call
-- refreshAllHovers() at the end, so anything currently hovered snaps to
-- the new palette immediately -- never stuck on the old theme color, and
-- never overridden by a stale in-flight tween afterwards.
local hoverTracked = {}

local function trackHover(object, apply)
    local entry = { object = object, apply = apply, hovered = false }
    table.insert(hoverTracked, entry)
    return entry
end

-- Static inner control backgrounds still need a live re-apply on every
-- theme swap (including when an accent happens to equal their old color).
local function trackSecondarySurface(object)
    return trackHover(object, function()
        object.BackgroundColor3 = Theme.Secondary
    end)
end

local function refreshAllHovers()
    for index = #hoverTracked, 1, -1 do
        local entry = hoverTracked[index]

        if not entry.object or entry.object.Parent == nil then
            table.remove(hoverTracked, index)
        else
            cancelTweens(entry.object)
            pcall(entry.apply, entry.hovered)
        end
    end
end

-- =====================================================
--  Shared element options: sounds, tooltips, handles
--  (2.34). Every element creator accepts a trailing
--  options table: { ClickSound=, HoverSound=,
--  UnhoverSound=, Tooltip= }. Sound playback is
--  pcall-guarded end to end (never errors).
-- =====================================================

local function resolveOptions(options)
    if type(options) == "table" then
        return options
    end

    return {}
end

local function playSound(soundId)
    if soundId == nil then
        return
    end

    local soundString = tostring(soundId)

    if soundString == "" then
        return
    end

    local assetId = normalizeImage(soundString) or soundString

    pcall(function()
        local sound = Instance.new("Sound")
        sound.SoundId = assetId
        sound.Name = "MoonLibSound"

        local parented = pcall(function()
            sound.Parent = game:GetService("SoundService")
        end)

        if not parented or sound.Parent == nil then
            pcall(function()
                sound.Parent = workspace
            end)
        end

        if sound.Parent == nil then
            pcall(function()
                sound:Destroy()
            end)
            return
        end

        sound:Play()

        pcall(function()
            sound.Ended:Connect(function()
                pcall(function()
                    sound:Destroy()
                end)
            end)
        end)

        task.delay(15, function()
            pcall(function()
                if sound and sound.Parent then
                    sound:Destroy()
                end
            end)
        end)
    end)
end

-- Tooltips render at the ScreenGui level (absolute pixel positioning),
-- never inside the element: elements and pages clip their descendants
-- (cards clip by design, pages scroll), so a child tooltip anchored
-- above the element is invisible (this is why the InfoCard tooltip
-- never showed). The panel is re-positioned from AbsolutePosition
-- every time it is shown and flips below the element when there is
-- no room above it.

-- Walk up to the nearest ScreenGui ancestor (the window's), used as
-- the tooltip's clipping-proof, topmost-guaranteed parent. Returns
-- nil only in exotic setups; callers fall back to element parenting.
local function findScreenGui(instance)
    local current = instance

    while current do
        local className = nil

        pcall(function()
            className = current.ClassName
        end)

        if className == "ScreenGui" then
            return current
        end

        local parent = nil

        pcall(function()
            parent = current.Parent
        end)

        current = parent
    end

    return nil
end

local TOOLTIP_TEXT_PADDING = 10
local TOOLTIP_HEIGHT = 26
local TOOLTIP_ACCENT_HEIGHT = 4
-- Keep the tooltip this far away from the window's left/right edges.
local TOOLTIP_EDGE_MARGIN = 20

-- Walk up the ancestry of an element looking for the window's main
-- frame so the tooltip can be clamped inside the window (the tooltip
-- lives on the ScreenGui, so MainFrame's ClipsDescendants does NOT
-- clip it -- without a clamp it can hug or bleed past the window's
-- extreme right/left edges).
local function findWindowFrame(instance)
    local current = instance

    while current do
        local name = nil

        pcall(function()
            name = current.Name
        end)

        if name == "MainFrame" then
            return current
        end

        local parent = nil

        pcall(function()
            parent = current.Parent
        end)

        current = parent
    end

    return nil
end

-- The tooltip's accent bar tracks the same color the card accent bar
-- uses: Theme.Blue, which is re-pointed at the live BaseColor on
-- apply (so the bar follows theme swaps like every other accent). A
-- contrast floor against the tooltip's face
-- guarantees visibility even for a deliberately darkened accent:
-- when the accent is already distinct it is used verbatim, otherwise
-- it is blended toward white (dark panel) or black (light panel).
-- The tooltip face derives from MainBackground (the window body
-- color) the same way the shipped themes hand-author their Card /
-- Panel keys: a dark tint of the body color with a slight white lift.
-- Re-derived (and re-applied) every time the tooltip shows, so
-- a MainBackground swap retints the face automatically -- it never
-- stays stuck on a fixed hue. MainBackground is always a Color3 on
-- the swap path, but the typeof guard keeps a non-Color3 value from
-- breaking the tooltip; it falls back to PanelLight.
local function tooltipBackgroundColor()
    local accent = Theme.MainBackground

    if typeof(accent) ~= "Color3" then
        return Theme.PanelLight
    end

    local dark = accent:Lerp(Color3.new(0, 0, 0), 0.76)

    return dark:Lerp(Color3.new(1, 1, 1), 0.07)
end

local function tooltipBarColor()
    local accent = Theme.Blue
    local panel = tooltipBackgroundColor()

    if typeof(accent) ~= "Color3" or typeof(panel) ~= "Color3" then
        return accent
    end

    local function luminance(c)
        return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
    end

    local s, p = luminance(accent), luminance(panel)
    local delta = math.abs(s - p)
    local minDelta = 0.2

    if delta >= minDelta then
        return accent
    end

    if p <= 0.5 then
        local needed = (p + minDelta - s) / math.max(1 - s, 0.001)

        return accent:Lerp(Color3.new(1, 1, 1), math.clamp(math.max(needed, 0.3), 0.3, 0.6))
    end

    local needed = (s - (p - minDelta)) / math.max(s, 0.001)

    return accent:Lerp(Color3.new(0, 0, 0), math.clamp(math.max(needed, 0.3), 0.3, 0.6))
end
local function createTooltip(instance, text)
    local controller = {}
    local panel = nil
    local textLabel = nil
    local colorFrame = nil
    local currentText = tostring(text or "")

    local function widthFor(value)
        return math.clamp(TOOLTIP_TEXT_PADDING * 2 + #value * 7.2, 76, 300)
    end

    local function screenRoot()
        return findScreenGui(instance)
    end

    local function positionPanel()
        if not panel then
            return
        end

        local root = screenRoot()

        if not root then
            -- Exotic setups: fall back to floating above the element
            -- (may clip; same trade-off as before).
            pcall(function()
                panel.AnchorPoint = Vector2.new(1, 1)
                panel.Position = UDim2.new(1, 4, 0, -8)
            end)
            return
        end

        local absPosition = Vector2.new(0, 0)
        local absSize = Vector2.new(0, 0)
        local rootPosition = Vector2.new(0, 0)

        pcall(function()
            absPosition = instance.AbsolutePosition
        end)
        pcall(function()
            absSize = instance.AbsoluteSize
        end)
        pcall(function()
            rootPosition = root.AbsolutePosition
        end)

        local width = widthFor(currentText)
        local elementRight = absPosition.X - rootPosition.X + absSize.X
        local panelRight = elementRight + 4

        -- Clamp the tooltip horizontally inside the window frame so
        -- it never sits at (or bleeds past) the extreme left/right
        -- edges. The tooltip is anchored by its right edge
        -- (AnchorPoint.X = 1), so Position.X IS its right edge:
        -- shift it left near the right edge, right near the left.
        local boundsLeft = 0
        local boundsRight = nil

        pcall(function()
            local frame = findWindowFrame(instance) or root
            local framePosition = frame and frame.AbsolutePosition
            local frameSize = frame and frame.AbsoluteSize

            if framePosition and frameSize then
                boundsLeft = framePosition.X - rootPosition.X
                boundsRight = boundsLeft + frameSize.X
            end
        end)

        if boundsRight == nil then
            -- Exotic setups without a window frame: clamp against
            -- the root (ScreenGui) if it reports absolute bounds.
            pcall(function()
                local size = root.AbsoluteSize

                if size then
                    boundsRight = boundsLeft + size.X
                end
            end)
        end

        if boundsRight then
            -- Shrink the tooltip itself if the window is narrower
            -- than tooltip + 2*margin (degenerate, but keeps the
            -- margins intact).
            local maxWidth = math.max(boundsRight - boundsLeft - TOOLTIP_EDGE_MARGIN * 2, 60)

            if width > maxWidth then
                width = maxWidth
            end

            local minX = boundsLeft + TOOLTIP_EDGE_MARGIN + width -- tooltip left edge >= margin
            local maxX = boundsRight - TOOLTIP_EDGE_MARGIN        -- tooltip right edge <= margin

            if minX > maxX then
                panelRight = maxX
            else
                panelRight = math.clamp(panelRight, minX, maxX)
            end
        end

        local flipBelow = (absPosition.Y - rootPosition.Y) < TOOLTIP_HEIGHT + 14
        local y = flipBelow
            and (absPosition.Y - rootPosition.Y + absSize.Y + 8)
            or (absPosition.Y - rootPosition.Y - 8)

        pcall(function()
            panel.AnchorPoint = Vector2.new(1, flipBelow and 0 or 1)
            panel.Size = UDim2.new(0, width, 0, TOOLTIP_HEIGHT)
            panel.Position = UDim2.new(0, math.floor(panelRight), 0, math.floor(y))
        end)

        pcall(function()
            panel.BackgroundColor3 = tooltipBackgroundColor()
        end)

        if colorFrame then
            pcall(function()
                colorFrame.BackgroundColor3 = tooltipBarColor()
            end)
        end
    end

    local function build()
        local root = screenRoot()

        -- Structure:
        --   tooltipUI (MoonTooltip)     -- the face: derived bg + UICorner + stroke
        --     UICorner
        --     Text                      -- the label lives OUTSIDE the CanvasGroup:
        --     Canvas (CanvasGroup)      -- CanvasGroup re-renders children, which
        --     UICorner (clone)          -- makes text look foggy. The group only
        --     ColorFrame                -- holds the accent bar now, which needs
        --                               -- the rounded-corner cut to match the body.
        panel = create("Frame", {
            Name = "MoonTooltip",
            Parent = root or instance,
            BackgroundColor3 = tooltipBackgroundColor(),
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(0, widthFor(currentText), 0, TOOLTIP_HEIGHT),
            ZIndex = 10000,
            Visible = false,
            ClipsDescendants = true,
        })

        local tooltipCorner = addCorner(panel, 6)

        local canvas = create("CanvasGroup", {
            Name = "Canvas",
            Parent = panel,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 10000,
            ClipsDescendants = true,
        })

        -- Clone the tooltipUI corner so the canvas cuts its children
        -- along the very same rounded shape.
        local canvasCorner = tooltipCorner:Clone()
        canvasCorner.Name = "UICorner"
        canvasCorner.Parent = canvas

        -- Text sits higher so it never enters the color frame.
        -- Lives on the tooltipUI (not the CanvasGroup) so it keeps
        -- engine-native text anti-aliasing.
        textLabel = create("TextLabel", {
            Name = "Text",
            Parent = panel,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, TOOLTIP_TEXT_PADDING, 0, 0),
            Size = UDim2.new(1, -TOOLTIP_TEXT_PADDING * 2, 1, -TOOLTIP_ACCENT_HEIGHT),
            Font = Enum.Font.Gotham,
            Text = currentText,
            TextColor3 = Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 10001,
        })

        -- Bottom color frame, derived from Theme.Blue (the card
        -- accent) with a contrast floor against the panel background
        -- (always visible). Child of the canvas, so the cloned
        -- UICorner + ClipsDescendants cut its bottom corners along
        -- the same rounded silhouette as the tooltip body.
        colorFrame = create("Frame", {
            Name = "ColorFrame",
            Parent = canvas,
            BackgroundColor3 = tooltipBarColor(),
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 1, -TOOLTIP_ACCENT_HEIGHT),
            Size = UDim2.new(1, 0, 0, TOOLTIP_ACCENT_HEIGHT),
            ZIndex = 10001,
        })

        addStroke(panel, Theme.ElementStroke, 1, 0.45)

        -- If the element vanishes while the panel is up, drop the
        -- panel with it instead of leaving an orphan on the ScreenGui.
        pcall(function()
            instance.AncestryChanged:Connect(function(_, parent)
                if parent == nil then
                    controller.Destroy()
                end
            end)
        end)
    end

    local function setVisible(value)
        if value then
            if not panel then
                pcall(build)
            end

            if panel then
                positionPanel()
                panel.Visible = true
            end
        elseif panel then
            panel.Visible = false
        end
    end

    controller.SetText = function(newText)
        currentText = tostring(newText or "")

        if textLabel then
            pcall(function()
                textLabel.Text = currentText
            end)
        end

        if panel then
            pcall(function()
                panel.Size = UDim2.new(0, widthFor(currentText), 0, TOOLTIP_HEIGHT)
            end)
        end

        return true
    end

    controller.GetText = function()
        return currentText
    end

    controller.Destroy = function()
        if panel then
            pcall(function()
                panel:Destroy()
            end)

            panel = nil
            textLabel = nil
            colorFrame = nil
        end
    end

    pcall(function()
        instance.MouseEnter:Connect(function()
            setVisible(true)
        end)
        instance.MouseLeave:Connect(function()
            setVisible(false)
        end)
    end)

    return controller
end

local function attachTooltip(object, instance, text)
    if object._tooltip then
        object._tooltip:Destroy()
        object._tooltip = nil
    end

    object.Tooltip = nil

    if text ~= nil and tostring(text) ~= "" then
        object._tooltip = createTooltip(instance, tostring(text))
        object.Tooltip = tostring(text)
    end

    return true
end

-- Sounds + tooltip; shared by the generic handle and the existing
-- per-element objects (Toggle/Slider/Textbox/Dropdown/Progress/...).
-- Sound state lives on the object itself, so :SetClickSound()/etc.
-- take effect immediately after creation.
local function attachElementOptions(object, instance, hoverTarget, clickTargets, options)
    options = resolveOptions(options)

    object.Sounds = {
        Click = options.ClickSound,
        Hover = options.HoverSound,
        Unhover = options.UnhoverSound,
    }

    local function enabledForSound()
        if type(object.IsEnabled) == "function" and object:IsEnabled() == false then
            return false
        end

        return true
    end

    if hoverTarget then
        hoverTarget.MouseEnter:Connect(function()
            if enabledForSound() then
                playSound(object.Sounds.Hover)
            end
        end)
        hoverTarget.MouseLeave:Connect(function()
            if enabledForSound() then
                playSound(object.Sounds.Unhover)
            end
        end)
    end

    local wiredClick = false

    for _, target in ipairs(clickTargets or {}) do
        wiredClick = true

        pcall(function()
            target.MouseButton1Click:Connect(function()
                if enabledForSound() then
                    playSound(object.Sounds.Click)
                end
            end)
        end)
    end

    -- Non-button elements have no MouseButton1Click; InputBegan with a
    -- button/touch filter gives them the same ClickSound on press.
    if not wiredClick then
        pcall(function()
            instance.InputBegan:Connect(function(input)
                if not enabledForSound() then
                    return
                end

                local inputType = input and input.UserInputType

                if inputType == Enum.UserInputType.MouseButton1
                    or inputType == Enum.UserInputType.Touch
                    or inputType == Enum.UserInputType.MouseButton2 then
                    playSound(object.Sounds.Click)
                end
            end)
        end)
    end

    function object:SetClickSound(soundId)
        self.Sounds.Click = soundId
        return true
    end

    function object:GetClickSound()
        return self.Sounds.Click
    end

    function object:SetHoverSound(soundId)
        self.Sounds.Hover = soundId
        return true
    end

    function object:GetHoverSound()
        return self.Sounds.Hover
    end

    function object:SetUnhoverSound(soundId)
        self.Sounds.Unhover = soundId
        return true
    end

    function object:GetUnhoverSound()
        return self.Sounds.Unhover
    end

    function object:SetTooltip(text)
        return attachTooltip(self, instance, text)
    end

    function object:GetTooltip()
        return self.Tooltip
    end

    attachTooltip(object, instance, options.Tooltip)

    return object
end

-- Handle for the simple elements (previously they returned the raw
-- Instance; every element now returns a table, matching the existing
-- Toggle/Slider/Textbox objects).
local function makeElementHandle(instance, options, hoverTarget, clickTargets, textChildName)
    local handle = { Frame = instance }

    -- Child lookup order for SetText/GetText; StatCards prefer
    -- "Value" (the live number), everything else prefers "Title".
    local textNames = textChildName and { textChildName, "Title", "Value", "Label" }
        or { "Title", "Value", "Label" }

    local enabled = true
    local savedTransparency = nil

    local function capture()
        savedTransparency = {}

        local function record(object)
            local bg = nil
            local text = nil
            pcall(function() bg = object.BackgroundTransparency end)
            pcall(function() text = object.TextTransparency end)
            if bg ~= nil or text ~= nil then
                savedTransparency[object] = { bg = bg, text = text }
            end
        end

        record(instance)
        pcall(function()
            for _, descendant in ipairs(instance:GetDescendants()) do
                record(descendant)
            end
        end)
    end

    function handle:Destroy()
        pcall(function()
            if self._tooltip then
                self._tooltip:Destroy()
            end
        end)
        pcall(function()
            instance:Destroy()
        end)
        return true
    end

    function handle:SetVisible(visible)
        local value = visible == true
        pcall(function()
            instance.Visible = value
        end)
        return value
    end

    function handle:IsVisible()
        return instance.Visible == true
    end

    function handle:IsEnabled()
        return enabled
    end

    function handle:SetEnabled(value)
        value = value == true

        if enabled == value then
            return enabled
        end

        enabled = value

        if enabled then
            for object, props in pairs(savedTransparency or {}) do
                pcall(function()
                    if props.bg ~= nil then object.BackgroundTransparency = props.bg end
                end)
                pcall(function()
                    if props.text ~= nil then object.TextTransparency = props.text end
                end)
            end

            savedTransparency = nil
            return enabled
        end

        capture()

        for object, props in pairs(savedTransparency or {}) do
            pcall(function()
                if props.bg ~= nil and props.bg < 0.99 then
                    object.BackgroundTransparency = math.clamp(props.bg + 0.55, 0, 0.96)
                end
            end)
            pcall(function()
                if props.text ~= nil and props.text < 0.99 then
                    object.TextTransparency = math.clamp(props.text + 0.5, 0, 0.9)
                end
            end)
        end

        return enabled
    end

    local function setPrimaryText(target, value)
        if target:IsA("TextLabel") or target:IsA("TextButton") or target:IsA("TextBox") then
            target.Text = tostring(value)
            return true
        end

        for _, name in ipairs(textNames) do
            local child = target:FindFirstChild(name)

            if child and (child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox")) then
                child.Text = tostring(value)
                return true
            end
        end

        local fallback = nil

        pcall(function()
            fallback = target:FindFirstChildWhichIsA("TextLabel", true)
        end)

        if fallback then
            fallback.Text = tostring(value)
            return true
        end

        return false
    end

    local function getPrimaryText(target)
        if target:IsA("TextLabel") or target:IsA("TextButton") or target:IsA("TextBox") then
            return target.Text
        end

        for _, name in ipairs(textNames) do
            local child = target:FindFirstChild(name)

            if child and (child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox")) then
                return child.Text
            end
        end

        return nil
    end

    function handle:SetText(text)
        return setPrimaryText(instance, text)
    end

    function handle:GetText()
        return getPrimaryText(instance)
    end

    attachElementOptions(handle, instance, hoverTarget or instance,
        clickTargets or (instance:IsA("GuiButton") and { instance } or nil), options)

    return handle
end

-- User callbacks on handle-bearing elements respect SetEnabled(false):
-- the control looks inert until re-enabled.
-- ===== Separate console buffer (feeds Window:SeparateConsoleMenu) =====
-- Ring buffer of everything MoonLib catches: announcements, callback
-- crashes, and internal warnings. The per-window console menu renders
-- from this; it is capped so long sessions cannot grow it without
-- bound. Reads/writes are pcall-guarded for the listeners.
local nativeWarn = warn

local consoleBuffer = {}
local consoleListeners = {}
local CONSOLE_BUFFER_LIMIT = 300

local function logConsoleEntry(level, message, source, color)
    local entry = {
        timestamp = os.time(),
        level = level or "Info",
        message = tostring(message),
        source = source,
        color = (typeof(color) == "Color3") and color or nil,
    }

    consoleBuffer[#consoleBuffer + 1] = entry

    if #consoleBuffer > CONSOLE_BUFFER_LIMIT then
        table.remove(consoleBuffer, 1)
    end

    for _, listener in ipairs(consoleListeners) do
        pcall(listener, entry)
    end

    return entry
end

local function getConsoleEntries()
    local copy = {}

    for index, entry in ipairs(consoleBuffer) do
        copy[index] = {
            timestamp = entry.timestamp,
            level = entry.level,
            message = entry.message,
            source = entry.source,
            color = entry.color,
        }
    end

    return copy
end

local function clearConsoleBuffer()
    for index in ipairs(consoleBuffer) do
        consoleBuffer[index] = nil
    end
end

-- Every internal MoonLib warning also lands in the console buffer.
local function libWarn(...)
    local parts = {}

    for index = 1, select("#", ...) do
        parts[#parts + 1] = tostring(select(index, ...))
    end

    logConsoleEntry("Warn", table.concat(parts, " "), "moonlib")
    nativeWarn(...)
end

-- Wraps a user callback so a crashing callback is caught, logged to
-- the console menu (level "Error") and surfaced via output, instead of
-- erroring out of the signal connection.
local function pcallCallback(callback, ...)
    local ok, result = pcall(callback, ...)

    if not ok then
        local message = tostring(result)
        logConsoleEntry("Error", message, "callback")
        nativeWarn("[MoonLib] callback error: " .. message)
        return false
    end

    return true, result
end

local function gatedCallback(handle, callback)
    return function(...)
        if handle and handle:IsEnabled() == false then
            return nil
        end

        if callback then
            local ok, result = pcallCallback(callback, ...)

            if not ok then
                return nil
            end

            return result
        end

        return nil
    end
end

local function makeTween(object, duration, properties, easingStyle, easingDirection)
    -- Cancel any in-flight tween on the same object+property so stale
    -- targets never override the newest one (fixes hover/theme races).
    local existing = tweenRegistry[object]

    if existing then
        for property in pairs(properties) do
            local previous = existing[property]

            if previous then
                pcall(function()
                    previous:Cancel()
                end)
            end
        end
    else
        existing = {}
        tweenRegistry[object] = existing
    end

    local tween = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.15,
            easingStyle or Enum.EasingStyle.Quad,
            easingDirection or Enum.EasingDirection.Out
        ),
        properties
    )

    for property in pairs(properties) do
        existing[property] = tween
    end

    pcall(function()
        tween.Completed:Connect(function()
            local registryEntry = tweenRegistry[object]

            if registryEntry then
                for property in pairs(properties) do
                    if registryEntry[property] == tween then
                        registryEntry[property] = nil
                    end
                end
            end
        end)
    end)

    tween:Play()

    return tween
end

-- Turn a user supplied "Icon" into either an ImageLabel or a TextLabel glyph.
local function buildIcon(parent, icon, size, position, zIndex, glyphColor)
    local normalized = normalizeImage(icon)

    if normalized and isAssetLike(normalized) then
        local image = create("ImageLabel", {
            Name = "Icon",
            Parent = parent,
            BackgroundTransparency = 1,
            Position = position,
            Size = size,
            Image = normalized,
            ImageColor3 = glyphColor or Theme.BlueLight,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = zIndex or 5,
        })

        return image, "image"
    elseif icon ~= nil and tostring(icon) ~= "" then
        local glyph = create("TextLabel", {
            Name = "Icon",
            Parent = parent,
            BackgroundTransparency = 1,
            Position = position,
            Size = size,
            Font = Enum.Font.GothamBold,
            Text = tostring(icon),
            TextColor3 = glyphColor or Theme.BlueLight,
            TextSize = math.floor(size.Y.Offset * 0.72),
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = zIndex or 5,
        })

        return glyph, "glyph"
    end

    return nil, nil
end

-- Window-owned toolbars are separate ScreenGui children: they stay at
-- the screen edge even when the main window moves, scales or is hidden.
local function installToolbarAPI(window, screenGui, registerRefresh, connections)
    local toolbars = {}
    local thickness, buttonSize, spacing = 52, 40, 4
    local screenMargin, padding, scrollbarWidth = 16, 4, 3
    local controlSize, controlArea = 20, 28

    local function protectColor(object)
        untagObjectColors(object)
        markSemanticColor(object)
    end

    function window:CreateNewToolbar(name, toolbarType, length, visualOptions)
        if type(name) ~= "string" or name == "" then
            libWarn("[MoonLib] CreateNewToolbar expects a non-empty name")
            return nil
        end
        if toolbars[name] then
            libWarn("[MoonLib] Toolbar already exists: " .. name)
            return nil
        end
        local orientation = string.lower(tostring(toolbarType or "Vertical"))
        if orientation ~= "vertical" and orientation ~= "horizontal" then
            libWarn("[MoonLib] Toolbar type must be Vertical or Horizontal")
            return nil
        end
        local horizontal = orientation == "horizontal"
        local requestedLength = length == nil and 300 or tonumber(length)
        if not requestedLength or requestedLength ~= requestedLength or requestedLength < 120 or requestedLength == math.huge then
            libWarn("[MoonLib] Toolbar length must be a finite number of at least 120 pixels")
            return nil
        end
        if visualOptions ~= nil and type(visualOptions) ~= "table" then
            libWarn("[MoonLib] Toolbar visual options must be a table")
            return nil
        end
        local opts = visualOptions or {}
        local side = string.lower(tostring(opts.Side or (horizontal and "Bottom" or "Right")))
        if (horizontal and side ~= "top" and side ~= "bottom")
            or (not horizontal and side ~= "left" and side ~= "right") then
            libWarn("[MoonLib] Toolbar side must be Top/Bottom for Horizontal or Left/Right for Vertical")
            return nil
        end
        local customBackground = opts.CustomColorCode or opts.BackgroundColor
        if customBackground ~= nil and typeof(customBackground) ~= "Color3" then
            libWarn("[MoonLib] Toolbar CustomColorCode must be a Color3")
            return nil
        end
        local alive, collapsed, shown = true, false, true
        local transitionGeneration = 0
        local expanding, revealStarted = false, false
        local entries = {}
        local hovered = nil
        local resizeConnection = nil
        local root = create("Frame", {
            Name = "Toolbar_" .. name, Parent = screenGui,
            BackgroundColor3 = customBackground or Theme.MainBackground,
            BorderSizePixel = 0, ClipsDescendants = false, Active = true, ZIndex = 200,
        })
        protectColor(root)
        addCorner(root, 12)
        local outline = addStroke(root, Theme.ElementStroke, 1, 0.2)
        protectColor(outline)
        local list = create("ScrollingFrame", {
            Name = "Buttons", Parent = root, BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 0, ClipsDescendants = true,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
            HorizontalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
            ScrollingDirection = horizontal and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 201,
        })
        local listLayout = create("UIListLayout", {
            Parent = list, FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, spacing),
            HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
        })
        local collapseButton = create("TextButton", {
            Name = "Collapse", Parent = root, Size = UDim2.new(0, controlSize, 0, controlSize),
            BackgroundColor3 = Theme.Blue, BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamBold, Text = "", TextSize = 18, ZIndex = 202,
        })
        local closeButton = create("TextButton", {
            Name = "Close", Parent = root, Size = UDim2.new(0, controlSize, 0, controlSize),
            BackgroundColor3 = Theme.Blue, BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamBold, Text = "", TextSize = 18, ZIndex = 202,
        })
        -- Keep the hitboxes and colored backgrounds in place. A centered
        -- label shifted one pixel left compensates for the glyphs' visual
        -- right bias without moving the buttons or their click targets.
        local function controlGlyph(parent, text)
            local glyph = create("TextLabel", {
                Name = "Glyph", Parent = parent,
                BackgroundTransparency = 1, Active = false,
                Position = UDim2.new(0, -1, 0, 0), Size = UDim2.new(1, 0, 1, 0),
                Font = Enum.Font.GothamBold, Text = text, TextSize = 18,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 203,
            })
            protectColor(glyph)
            return glyph
        end
        local collapseGlyph = controlGlyph(collapseButton, "−")
        local closeGlyph = controlGlyph(closeButton, "×")
        addCorner(collapseButton, 8)
        addCorner(closeButton, 8)
        protectColor(collapseButton)
        protectColor(closeButton)
        local tip = create("TextLabel", {
            Name = "Description", Parent = root, BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0, Text = "", Font = Enum.Font.Gotham,
            TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
            Visible = false, ZIndex = 210,
        })
        addCorner(tip, 7)
        protectColor(tip)
        local toolbar = { Frame = root, Name = name }
        toolbars[name] = toolbar

        local updateCanvas
        local effectiveLength = requestedLength
        local function layout(animated)
            local screenSize = screenGui.AbsoluteSize
            local available = screenSize and (horizontal and screenSize.X or screenSize.Y)
            local expandedLength = requestedLength
            if available and available > 0 then
                expandedLength = math.min(expandedLength, math.max(0, available - screenMargin * 2))
            end
            local usedLength = collapsed and math.min(controlArea, expandedLength) or expandedLength
            effectiveLength = usedLength
            local targetSize
            if horizontal then
                -- Fix the right-hand control column while the length changes.
                root.AnchorPoint = Vector2.new(1, side == "top" and 0 or 1)
                root.Position = UDim2.new(0.5, expandedLength / 2, side == "top" and 0 or 1,
                    side == "top" and screenMargin or -screenMargin)
                targetSize = UDim2.new(0, usedLength, 0, thickness)
                list.Position = UDim2.new(0, padding, 0, padding)
                list.Size = UDim2.new(1, -(controlArea + padding * 2), 1, -padding * 2)
                -- Both controls share one column. Close faces the screen edge.
                local controlX = 1
                local controlOffsetX = -controlSize - padding
                collapseButton.Position = UDim2.new(controlX, controlOffsetX, 0,
                    side == "top" and thickness - padding - controlSize or padding)
                closeButton.Position = UDim2.new(controlX, controlOffsetX, 0,
                    side == "top" and padding or thickness - padding - controlSize)
                tip.Size = UDim2.new(1, 0, 0, 26)
                tip.Position = side == "top" and UDim2.new(0, 0, 1, 4) or UDim2.new(0, 0, 0, -30)
            else
                -- The toolbar is centered while expanded, but its TOP stays
                -- fixed as it collapses so the control row never travels.
                root.AnchorPoint = Vector2.new(side == "left" and 0 or 1, 0)
                root.Position = UDim2.new(side == "left" and 0 or 1,
                    side == "left" and screenMargin or -screenMargin, 0.5, -expandedLength / 2)
                targetSize = UDim2.new(0, thickness, 0, usedLength)
                list.Position = UDim2.new(0, padding, 0, controlArea + padding)
                list.Size = UDim2.new(1, -padding * 2, 1, -(controlArea + padding * 2))
                -- Both controls share the top row; Close faces the screen edge.
                collapseButton.Position = UDim2.new(0,
                    side == "left" and thickness - padding - controlSize or padding,
                    0, padding)
                closeButton.Position = UDim2.new(0,
                    side == "left" and padding or thickness - padding - controlSize,
                    0, padding)
                tip.Size = UDim2.new(1, 0, 0, 26)
                if available and available > 0 and (available - expandedLength) / 2 < 30 then
                    tip.Position = side == "left" and UDim2.new(1, 4, 0, 0) or UDim2.new(-1, -4, 0, 0)
                else
                    tip.Position = UDim2.new(0, 0, 0, -30)
                end
            end
            cancelTweens(root, { Size = true })
            if animated then
                makeTween(root, 0.18, { Size = targetSize })
            else
                root.Size = targetSize
            end
            list.Visible = not collapsed
            collapseGlyph.Text = collapsed and "+" or "−"
            if collapsed or not shown then tip.Visible = false end
            if updateCanvas then updateCanvas() end
        end
        updateCanvas = function()
            local count = 0
            for _, item in ipairs(entries) do
                if item._alive and item._visible then count = count + 1 end
            end
            -- Reserve 40px slots even while buttons shrink. This avoids a
            -- show/hide oscillation when the smaller buttons almost fit.
            local extent = math.max(0, count * (buttonSize + spacing) - spacing)
            local viewport = math.max(0, effectiveLength - controlArea - padding * 2)
            local scrollNeeded = extent > viewport
            local displayedSize = scrollNeeded and (buttonSize - scrollbarWidth - 3) or buttonSize
            list.ScrollBarThickness = scrollNeeded and scrollbarWidth or 0
            listLayout.Padding = UDim.new(0, buttonSize + spacing - displayedSize)
            list.CanvasSize = horizontal and UDim2.new(0, extent, 0, 0) or UDim2.new(0, 0, 0, extent)
            for _, item in ipairs(entries) do
                if item._alive then item.Frame.Size = UDim2.new(0, displayedSize, 0, displayedSize) end
            end
        end
        local function paint()
            if not alive then return false end
            root.BackgroundColor3 = customBackground or Theme.MainBackground
            outline.Color = Theme.ElementStroke
            for _, control in ipairs({ collapseButton, closeButton }) do
                control.BackgroundColor3 = Theme.Blue
                control.TextColor3 = textColorFor(Theme.Blue)
            end
            collapseGlyph.TextColor3 = textColorFor(Theme.Blue)
            closeGlyph.TextColor3 = textColorFor(Theme.Blue)
            for _, item in ipairs(entries) do
                if item._alive then item:_paint() end
            end
            if hovered and hovered._alive and not collapsed and shown then
                local color = hovered._color or Theme.Card
                tip.BackgroundColor3 = color
                tip.TextColor3 = textColorFor(color)
                tip.Text = hovered._description
                tip.Visible = tip.Text ~= ""
            else
                tip.Visible = false
            end
            return true
        end
        local function clearHover()
            if hovered and hovered._alive then
                hovered._hover = false
                hovered:_paint()
            end
            hovered = nil
        end
        -- Invalidate delayed steps and restore partial fades before any
        -- new transition, resize, hide or destroy. This prevents old tweens
        -- from resurrecting a bar after rapid repeated clicks.
        local function settleTransition()
            transitionGeneration = transitionGeneration + 1
            expanding, revealStarted = false, false
            cancelTweens(root, { Size = true })
            for _, item in ipairs(entries) do
                if item._alive then item:_restoreFade() end
            end
        end
        function toolbar:SetShownState(value)
            if not alive then return false end
            settleTransition()
            shown = value == true
            root.Visible = shown
            if not shown then clearHover() end
            layout()
            return shown
        end
        toolbar.SetVisibleState = toolbar.SetShownState
        function toolbar:IsVisible() return alive and shown end
        function toolbar:SetLength(value)
            value = tonumber(value)
            if not alive or not value or value ~= value or value < 120 or value == math.huge then return false end
            settleTransition()
            requestedLength = value
            layout()
            return true
        end
        function toolbar:GetLength() return requestedLength end
        function toolbar:SetCollapsed(value)
            if not alive then return false end
            value = value == true
            if collapsed == value then return collapsed end
            settleTransition()
            collapsed = value
            clearHover()
            local token = transitionGeneration
            if not shown then
                for _, item in ipairs(entries) do
                    if item._alive then item.Frame.Visible = item._visible and not collapsed end
                end
                layout()
                return collapsed
            end
            if collapsed then
                -- Vertical fades last-created first; horizontal goes in
                -- the opposite direction. Both finish before shrinking.
                local fading = {}
                for index = 1, #entries do
                    local item = entries[horizontal and index or (#entries - index + 1)]
                    if item._alive and item._visible then table.insert(fading, item) end
                end
                local step = #fading > 1 and math.min(0.025, 0.12 / (#fading - 1)) or 0
                for index, item in ipairs(fading) do
                    task.delay((index - 1) * step, function()
                        if alive and collapsed and transitionGeneration == token and item._alive then
                            item:_fadeOut()
                        end
                    end)
                end
                task.delay(math.max(0, #fading - 1) * step + 0.09, function()
                    if alive and collapsed and transitionGeneration == token then
                        layout(true)
                    end
                end)
            else
                -- Keep everything transparent while the shell grows, then
                -- fade in opposite to this orientation's collapse order.
                expanding, revealStarted = true, false
                for _, item in ipairs(entries) do
                    if item._alive then
                        item.Frame.Visible = item._visible
                        item:_prepareFadeIn()
                    end
                end
                layout(true)
                list.Visible = false
                task.delay(0.18, function()
                    if not alive or collapsed or not shown or transitionGeneration ~= token then return end
                    revealStarted = true
                    list.Visible = true
                    local revealing = {}
                    for index = 1, #entries do
                        local item = entries[horizontal and (#entries - index + 1) or index]
                        if item._alive and item._visible and item._fading then table.insert(revealing, item) end
                    end
                    local step = #revealing > 1 and math.min(0.025, 0.12 / (#revealing - 1)) or 0
                    for index, item in ipairs(revealing) do
                        task.delay((index - 1) * step, function()
                            if alive and not collapsed and shown and transitionGeneration == token
                                and item._alive and item._visible and item._fading then
                                item:_fadeIn(token)
                            end
                        end)
                    end
                    task.delay(math.max(0, #revealing - 1) * step + 0.09, function()
                        if alive and not collapsed and shown and transitionGeneration == token then
                            expanding, revealStarted = false, false
                            -- Hidden entries may have been skipped by the reveal.
                            for _, item in ipairs(entries) do
                                if item._alive and item._fading and not item._revealing then
                                    item:_restoreFade()
                                end
                            end
                        end
                    end)
                end)
            end
            return collapsed
        end
        function toolbar:IsCollapsed() return collapsed end
        function toolbar:Destroy()
            if not alive then return false end
            settleTransition()
            alive = false
            hovered = nil
            for _, item in ipairs(entries) do item._alive = false end
            toolbars[name] = nil
            if resizeConnection then
                resizeConnection:Disconnect()
                for index, connection in ipairs(connections) do
                    if connection == resizeConnection then table.remove(connections, index); break end
                end
                resizeConnection = nil
            end
            root:Destroy()
            return true
        end
        function toolbar:CreateButton(buttonName, description, callback, customColor, order, options)
            if not alive then return nil end
            if type(buttonName) ~= "string" or buttonName == "" then
                libWarn("[MoonLib] Toolbar button needs a non-empty name")
                return nil
            end
            if callback ~= nil and type(callback) ~= "function" then
                libWarn("[MoonLib] Toolbar button callback must be a function")
                return nil
            end
            if customColor ~= nil and typeof(customColor) ~= "Color3" then
                libWarn("[MoonLib] Toolbar button color must be a Color3")
                return nil
            end
            if options ~= nil and type(options) ~= "table" then return nil end
            options = options or {}
            local frame = create("TextButton", {
                Name = "ToolbarButton_" .. buttonName, Parent = list,
                Size = UDim2.new(0, buttonSize, 0, buttonSize),
                BackgroundColor3 = customColor or Theme.Card, BorderSizePixel = 0,
                Text = "", AutoButtonColor = false, LayoutOrder = tonumber(order) or (#entries + 1),
                Visible = not collapsed, ZIndex = 202,
            })
            addCorner(frame, 9)
            protectColor(frame)
            local item = { Frame = frame, _alive = true, _visible = true,
                _name = buttonName, _description = tostring(description or ""),
                _color = customColor, _enabled = true, _hover = false, _icon = options.Icon }
            local iconObject = nil
            local function renderIcon()
                if iconObject then iconObject:Destroy(); iconObject = nil end
                if item._icon == -1 then return end
                local icon = item._icon
                if icon == nil then icon = string.upper(string.sub(item._name, 1, 1)) end
                iconObject = buildIcon(frame, icon, UDim2.new(0, 22, 0, 22), UDim2.new(0.5, -11, 0.5, -11), 203, Theme.Text)
                if iconObject then
                    protectColor(iconObject)
                    if item._fading then
                        if iconObject:IsA("ImageLabel") then iconObject.ImageTransparency = 1
                        else iconObject.TextTransparency = 1 end
                    end
                end
            end
            function item:_paint()
                local base = self._color or Theme.Card
                frame.BackgroundColor3 = self._hover and self._enabled and hoverColorFor(base) or base
                if not self._fading then frame.BackgroundTransparency = self._enabled and 0 or 0.5 end
                if iconObject then
                    local tint = textColorFor(base)
                    if iconObject:IsA("ImageLabel") then iconObject.ImageColor3 = tint
                    else iconObject.TextColor3 = tint end
                end
            end
            function item:_fadeOut()
                self._fading = true
                makeTween(frame, 0.09, { BackgroundTransparency = 1 })
                if iconObject then
                    if iconObject:IsA("ImageLabel") then
                        makeTween(iconObject, 0.09, { ImageTransparency = 1 })
                    else
                        makeTween(iconObject, 0.09, { TextTransparency = 1 })
                    end
                end
            end
            function item:_prepareFadeIn()
                cancelTweens(frame, { BackgroundTransparency = true })
                self._fading = true
                frame.BackgroundTransparency = 1
                if iconObject then
                    cancelTweens(iconObject, { ImageTransparency = true, TextTransparency = true })
                    if iconObject:IsA("ImageLabel") then iconObject.ImageTransparency = 1
                    else iconObject.TextTransparency = 1 end
                end
            end
            function item:_fadeIn(token)
                if self._revealing then return end
                self._revealing = true
                makeTween(frame, 0.09, { BackgroundTransparency = self._enabled and 0 or 0.5 })
                if iconObject then
                    if iconObject:IsA("ImageLabel") then
                        makeTween(iconObject, 0.09, { ImageTransparency = 0 })
                    else
                        makeTween(iconObject, 0.09, { TextTransparency = 0 })
                    end
                end
                task.delay(0.09, function()
                    if alive and not collapsed and shown and transitionGeneration == token and self._alive then
                        self:_restoreFade()
                    end
                end)
            end
            function item:_restoreFade()
                cancelTweens(frame, { BackgroundTransparency = true })
                if iconObject then
                    cancelTweens(iconObject, { ImageTransparency = true, TextTransparency = true })
                    if iconObject:IsA("ImageLabel") then iconObject.ImageTransparency = 0
                    else iconObject.TextTransparency = 0 end
                end
                self._fading = false
                self._revealing = false
                self:_paint()
            end
            function item:SetName(value)
                if not self._alive or type(value) ~= "string" or value == "" then return false end
                self._name = value
                frame.Name = "ToolbarButton_" .. value
                if self._icon == nil then renderIcon() end
                self:_paint()
                return true
            end
            function item:GetName() return self._name end
            function item:SetDescription(value)
                if not self._alive then return false end
                self._description = tostring(value or "")
                paint()
                return true
            end
            function item:GetDescription() return self._description end
            function item:SetIcon(value)
                if not self._alive then return false end
                if value ~= nil and type(value) ~= "string" and type(value) ~= "number" then return false end
                self._icon = value
                renderIcon()
                self:_paint()
                return true
            end
            function item:GetIcon() return self._icon end
            function item:SetColor(value)
                if not self._alive or (value ~= nil and typeof(value) ~= "Color3") then return false end
                self._color = value
                paint()
                return true
            end
            function item:SetOrder(value)
                value = tonumber(value)
                if not self._alive or not value then return false end
                frame.LayoutOrder = value
                return true
            end
            function item:SetEnabled(value)
                if not self._alive then return false end
                self._enabled = value == true
                self:_paint()
                return self._enabled
            end
            function item:IsEnabled() return self._alive and self._enabled end
            function item:SetVisible(value)
                if not self._alive then return false end
                self._visible = value == true
                frame.Visible = self._visible and not collapsed
                if expanding and self._visible and self._fading and revealStarted then
                    self:_fadeIn(transitionGeneration)
                end
                if not self._visible and hovered == self then hovered = nil; paint() end
                updateCanvas()
                return self._visible
            end
            function item:Destroy()
                if not self._alive then return false end
                self._alive = false
                if hovered == self then hovered = nil; paint() end
                frame:Destroy()
                updateCanvas()
                return true
            end
            frame.MouseEnter:Connect(function()
                if not alive or not item._alive or collapsed or item._fading then return end
                item._hover = true
                hovered = item
                paint()
                if options.HoverSound then playSound(options.HoverSound) end
            end)
            frame.MouseLeave:Connect(function()
                if not alive or not item._alive then return end
                item._hover = false
                if hovered == item then hovered = nil end
                paint()
                if options.UnhoverSound then playSound(options.UnhoverSound) end
            end)
            frame.MouseButton1Click:Connect(function()
                if alive and not collapsed and item._alive and item._enabled and not item._fading then
                    if options.ClickSound then playSound(options.ClickSound) end
                    if callback then pcallCallback(callback) end
                end
            end)
            table.insert(entries, item)
            renderIcon()
            if expanding then
                item:_prepareFadeIn()
                if revealStarted then item:_fadeIn(transitionGeneration) end
            end
            updateCanvas()
            paint()
            return item
        end
        collapseButton.MouseButton1Click:Connect(function() toolbar:SetCollapsed(not collapsed) end)
        closeButton.MouseButton1Click:Connect(function() toolbar:Destroy() end)
        resizeConnection = screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if alive then settleTransition(); layout() end
        end)
        table.insert(connections, resizeConnection)
        layout()
        paint()
        registerRefresh(paint)
        return toolbar
    end
    function window:RemoveToolbar(nameOrToolbar)
        local toolbar = type(nameOrToolbar) == "string" and toolbars[nameOrToolbar] or nameOrToolbar
        if type(toolbar) ~= "table" or type(toolbar.Name) ~= "string" or toolbars[toolbar.Name] ~= toolbar then
            return false
        end
        return toolbar:Destroy()
    end
    return function()
        local owned = {}
        for _, toolbar in pairs(toolbars) do table.insert(owned, toolbar) end
        for _, toolbar in ipairs(owned) do toolbar:Destroy() end
    end
end

-- Recursive copy for theme tables (Colors/enums/Vector2 pass through).
local function deepCopy(value, seen)
    if type(value) ~= "table" then
        return value
    end

    -- Roblox value datatypes are immutable and must be returned by reference,
    -- not unpacked into plain tables.
    local valueType = typeof(value)

    if valueType == "EnumItem"
        or valueType == "Color3"
        or valueType == "UDim2"
        or valueType == "UDim"
        or valueType == "Vector2"
        or valueType == "Vector3"
        or valueType == "NumberRange"
        or valueType == "ColorSequence"
        or valueType == "NumberSequence" then
        return value
    end

    seen = seen or {}

    if seen[value] then
        return seen[value]
    end

    local copy = {}
    seen[value] = copy

    for key, nested in pairs(value) do
        copy[key] = deepCopy(nested, seen)
    end

    return copy
end

-- =====================================================
--  Announcement state styling (forced colors)
-- =====================================================

local function normalizeAnnouncementState(state)
    local lowered = string.lower(tostring(state or "Info"))

    if lowered == "success" or lowered == "ok" or lowered == "good" then
        return "Success"
    elseif lowered == "warn" or lowered == "warning" or lowered == "caution" then
        return "Warn"
    elseif lowered == "error" or lowered == "danger" or lowered == "fail" or lowered == "failed" then
        return "Error"
    elseif lowered == "custom" then
        return "Custom"
    end

    return "Info"
end

local function stateColor(state, customColor)
    if state == "Success" then
        return Color3.fromRGB(65, 217, 141) -- forced green
    elseif state == "Warn" then
        return Color3.fromRGB(233, 196, 106) -- forced yellow
    elseif state == "Error" then
        return Color3.fromRGB(242, 104, 104) -- forced red
    elseif state == "Custom" and typeof(customColor) == "Color3" then
        return customColor -- caller-provided color
    end

    return Theme.Blue -- Info/Custom fallback: the GUI accent / BaseColor
end

local function stateGlyph(state)
    if state == "Success" then
        return "✓"
    elseif state == "Warn" then
        return "!"
    elseif state == "Error" then
        return "×"
    elseif state == "Custom" then
        return "★"
    end

    return "i"
end

local function defaultStateTitle(state)
    if state == "Warn" then
        return "Warning"
    end

    return state
end

-- =====================================================
--  Theme tokens (one-line shareable theme strings)
-- =====================================================

-- Format: MOON-THEME:v1:<key=value;key=value;...>
--   Values are tagged:  c: color (R,G,B bytes) | n: number | b: boolean
--   s: string | f: font pair (Regular,Bold) | e: enum item | h: flat table
--   Flat tables (background configs) are their own key=value pairs, then
--   percent-escaped as one nested blob. Keys and string values are
--   percent-escaped too. Imports validate through Window:SetTheme, so a
--   hand-edited token behaves exactly like a hand-written theme table.

local function escToken(s)
    return tostring(s):gsub("[^%w._-]", function(c)
        return ("%%%02X"):format(c:byte())
    end)
end

local function unescToken(s)
    return (tostring(s):gsub("%%(%x%x)", function(h)
        return string.char(tonumber(h, 16))
    end))
end

local function clampByte(n)
    n = tonumber(n) or 0
    if n < 0 then n = 0 elseif n > 255 then n = 255 end
    return math.floor(n + 0.5)
end

local function clampUnit(n)
    n = tonumber(n) or 0
    if n < 0 then n = 0 elseif n > 1 then n = 1 end
    return n
end


-- ===== Color math for the color-picker element =====
-- Kept local (rather than Color3:ToHSV) so behaviour is identical in
-- plain Roblox and in test harnesses, and so hue survives s=0 or v=0.
local function rgbToHsv(r, g, b)
    local maxc = math.max(r, g, b)
    local minc = math.min(r, g, b)
    local d = maxc - minc
    local h = 0

    if d > 0 then
        if maxc == r then
            h = ((g - b) / d) % 6
        elseif maxc == g then
            h = (b - r) / d + 2
        else
            h = (r - g) / d + 4
        end

        h = h / 6
    end

    local s = (maxc > 0) and (d / maxc) or 0

    return h, s, maxc
end

local function hsvToRgb(h, s, v)
    h = h % 1

    if h < 0 then
        h = h + 1
    end

    s = clampUnit(s)
    v = clampUnit(v)

    if s == 0 then
        return v, v, v
    end

    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p = v * (1 - s)
    local q = v * (1 - f * s)
    local t = v * (1 - (1 - f) * s)
    local sector = i % 6

    if sector == 0 then return v, t, p end
    if sector == 1 then return q, v, p end
    if sector == 2 then return p, v, t end
    if sector == 3 then return p, q, v end
    if sector == 4 then return t, p, v end
    return v, p, q
end

local function hsvColor(h, s, v)
    local r, g, b = hsvToRgb(h, s, v)
    return Color3.new(r, g, b)
end

local function colorToHex(color)
    return string.format("#%02X%02X%02X",
        clampByte(color.R * 255),
        clampByte(color.G * 255),
        clampByte(color.B * 255))
end

local function hexToColor3(hex)
    local cleaned = tostring(hex):gsub("^%s+", ""):gsub("%s+$", ""):gsub("^#", "")

    if #cleaned == 3 then
        cleaned = cleaned:gsub("(%x)", "%1%1")
    end

    if #cleaned ~= 6 or not cleaned:match("^%x+$") then
        return nil
    end

    return Color3.fromRGB(
        tonumber(cleaned:sub(1, 2), 16),
        tonumber(cleaned:sub(3, 4), 16),
        tonumber(cleaned:sub(5, 6), 16))
end

local function encodeTokenScalar(value)
    if typeof(value) == "Color3" then
        return ("c:%d,%d,%d"):format(clampByte(value.R * 255), clampByte(value.G * 255), clampByte(value.B * 255))
    elseif type(value) == "number" then
        if value ~= value or value == math.huge or value == -math.huge then
            return nil -- NaN/inf can't roundtrip
        end

        return "n:" .. tostring(value)
    elseif type(value) == "boolean" then
        return "b:" .. tostring(value)
    elseif type(value) == "string" then
        return "s:" .. escToken(value)
    elseif typeof(value) == "Vector2" then
        return ("v:%s,%s"):format(tostring(value.X), tostring(value.Y))
    elseif typeof(value) == "ColorSequence" then
        -- Keypoints joined with '~': time:r,g,b -- the outer table
        -- wrapper (h:) escapes everything, so raw chars stay safe.
        local keypoints = {}

        for _, keypoint in ipairs(value.Keypoints) do
            local color = keypoint.Value
            keypoints[#keypoints + 1] = ("%s:%d,%d,%d"):format(
                tostring(keypoint.Time),
                clampByte(color.R * 255),
                clampByte(color.G * 255),
                clampByte(color.B * 255)
            )
        end

        return "q:" .. table.concat(keypoints, "~")
    elseif typeof(value) == "EnumItem" then
        return "e:" .. tostring(value.Name)
    end

    return nil
end

local function encodeTokenTable(value)
    -- Flat tables only (e.g. a background sprite config). Nested tables
    -- make the whole key unserializable.
    local parts = {}

    for key, item in pairs(value) do
        local scalar = encodeTokenScalar(item)

        if scalar == nil then
            return nil
        end

        parts[#parts + 1] = escToken(tostring(key)) .. "=" .. scalar
    end

    table.sort(parts)

    return "h:" .. escToken(table.concat(parts, ";"))
end

local function encodeTokenValue(key, value)
    if typeof(value) == "Color3" or type(value) == "number"
        or type(value) == "boolean" or type(value) == "string" then
        return encodeTokenScalar(value)
    elseif type(value) == "table" then
        -- Font pair { Regular = Enum.Font, Bold = Enum.Font }
        if typeof(value.Regular) == "EnumItem" and typeof(value.Bold) == "EnumItem"
            and value.Regular.EnumType == Enum.Font and value.Bold.EnumType == Enum.Font then
            return "f:" .. tostring(value.Regular.Name) .. "," .. tostring(value.Bold.Name)
        end

        return encodeTokenTable(value)
    end

    return nil
end

local function encodeThemeToken(theme)
    local parts = {}
    local skipped = {}

    for key, value in pairs(theme) do
        local encoded = encodeTokenValue(key, value)

        if encoded == nil then
            skipped[#skipped + 1] = tostring(key)
        else
            parts[#parts + 1] = escToken(tostring(key)) .. "=" .. encoded
        end
    end

    table.sort(parts)

    if #skipped > 0 then
        table.sort(skipped)
        libWarn("[MoonLib] ThemeExport skipped (not serializable): " .. table.concat(skipped, ", "))
    end

    return "MOON-THEME:v1:" .. table.concat(parts, ";")
end

local function decodeFontName(name)
    local ok, item = pcall(function()
        return Enum.Font[name]
    end)

    if ok and typeof(item) == "EnumItem" and item.EnumType == Enum.Font then
        return item
    end

    return nil
end

local function decodeEnumNameLoose(name)
    -- Enum items in config tables don't record their enum type, so try
    -- the enums themes actually use (ScaleType, Font) before giving up.
    for _, enumType in ipairs({ Enum.ScaleType, Enum.Font }) do
        local ok, item = pcall(function()
            return enumType[name]
        end)

        if ok and typeof(item) == "EnumItem" then
            return item
        end
    end

    return nil
end

local function decodeTokenScalar(tag, val)
    if tag == "c" then
        local r, g, b = val:match("^(%d+),(%d+),(%d+)$")

        if r then
            return Color3.fromRGB(clampByte(r), clampByte(g), clampByte(b))
        end
    elseif tag == "n" then
        return tonumber(val)
    elseif tag == "b" then
        return val == "true"
    elseif tag == "s" then
        return unescToken(val)
    elseif tag == "v" then
        local x, y = val:match("^(-?[%d.]+),(-?[%d.]+)$")

        if x and Vector2 then
            return Vector2.new(tonumber(x) or 0, tonumber(y) or 0)
        end
    elseif tag == "q" then
        local keypoints = {}

        for point in val:gmatch("[^~]+") do
            local t, r, g, b = point:match("^(-?[%d.]+):(%d+),(%d+),(%d+)$")

            if not t then
                return nil
            end

            keypoints[#keypoints + 1] = ColorSequenceKeypoint.new(
                clampUnit(tonumber(t) or 0),
                Color3.fromRGB(clampByte(r), clampByte(g), clampByte(b))
            )
        end

        if #keypoints >= 2 and ColorSequence and ColorSequenceKeypoint then
            return ColorSequence.new(keypoints)
        end

        return nil
    elseif tag == "e" then
        return decodeEnumNameLoose(val)
    end

    return nil
end

local function decodeTokenTable(val)
    local body = unescToken(val)
    local out = {}

    for pair in body:gmatch("[^;]+") do
        local key, rawValue = pair:match("^([^=]*)=(.*)$")

        if key then
            local tag, item = tostring(rawValue or ""):match("^(%a):(.*)$")
            local scalar = tag and decodeTokenScalar(tag, item) or nil
            local unescKey = unescToken(key)

            if scalar ~= nil and unescKey ~= "" then
                out[unescKey] = scalar
            end
        end
    end

    return out
end

local function decodeThemeToken(token)
    local body = tostring(token or ""):match("^MOON%-THEME:v1:(.*)$")

    if body == nil then
        return nil, "not a MOON-THEME:v1 token"
    end

    local theme = {}

    for pair in body:gmatch("[^;]+") do
        local key, rawValue = pair:match("^([^=]*)=(.*)$")

        if key then
            local unescKey = unescToken(key)
            local tag, val = tostring(rawValue or ""):match("^(%a):(.*)$")

            if unescKey ~= "" and tag then
                if tag == "f" then
                    local regularName, boldName = val:match("^([^,]+),([^,]+)$")
                    local regularItem = regularName and decodeFontName(regularName) or nil
                    local boldItem = regularItem and decodeFontName(boldName) or nil

                    if regularItem and boldItem then
                        theme[unescKey] = { Regular = regularItem, Bold = boldItem }
                    end
                elseif tag == "h" then
                    local decodedTable = decodeTokenTable(val)

                    if next(decodedTable) ~= nil then
                        theme[unescKey] = decodedTable
                    end
                else
                    local scalar = decodeTokenScalar(tag, val)

                    if scalar ~= nil then
                        theme[unescKey] = scalar
                    end
                end
            end
        end
    end

    if next(theme) == nil then
        return nil, "token contained no usable keys"
    end

    return theme
end

-- =====================================================
--  Theme registry (shared between all windows)
-- =====================================================

local RegisteredThemes = {}

local function registerThemeInternal(name, theme)
    if type(name) ~= "string" or name == "" then
        return false, "RegisterTheme expects a non-empty name"
    end

    if type(theme) ~= "table" then
        return false, "RegisterTheme expects a theme table"
    end

    -- Overwrite semantics: re-registering the same name drops the old
    -- snapshot completely, so there is never more than one entry per name.
    RegisteredThemes[name] = nil
    RegisteredThemes[name] = deepCopy(theme)

    return true
end

-- Built-in themes.
registerThemeInternal("Vantage", {
    BaseColor = Color3.fromRGB(138, 140, 248),
    TabActiveColor = Color3.fromRGB(34, 44, 71),
    TabsStrokeColor = Color3.fromRGB(61, 74, 107),
    Divider = Color3.fromRGB(46, 56, 83),
    Secondary = Color3.fromRGB(40, 50, 77),
    ElementStroke = Color3.fromRGB(63, 76, 111),
})

registerThemeInternal("Ocean", {
    BaseColor = Color3.fromRGB(80, 180, 255),
    TabActiveColor = Color3.fromRGB(22, 46, 66),
    TabsStrokeColor = Color3.fromRGB(66, 110, 150),
    Divider = Color3.fromRGB(36, 58, 84),
    Secondary = Color3.fromRGB(30, 55, 78),
    ElementStroke = Color3.fromRGB(70, 114, 154),
    Card = Color3.fromRGB(23, 38, 56),
    Panel = Color3.fromRGB(23, 38, 56),
    CardHover = Color3.fromRGB(33, 52, 74),
    Sidebar = Color3.fromRGB(14, 23, 34),
    MainBackground = Color3.fromRGB(14, 23, 34),
})

registerThemeInternal("Crimson", {
    BaseColor = Color3.fromRGB(242, 104, 104),
    TabActiveColor = Color3.fromRGB(66, 30, 34),
    TabsStrokeColor = Color3.fromRGB(150, 70, 70),
    Divider = Color3.fromRGB(60, 36, 38),
    Secondary = Color3.fromRGB(55, 35, 37),
    ElementStroke = Color3.fromRGB(126, 68, 68),
    Card = Color3.fromRGB(46, 26, 28),
    Panel = Color3.fromRGB(46, 26, 28),
    CardHover = Color3.fromRGB(62, 37, 39),
    Sidebar = Color3.fromRGB(34, 19, 21),
    MainBackground = Color3.fromRGB(34, 19, 21),
})

registerThemeInternal("Emerald", {
    BaseColor = Color3.fromRGB(65, 217, 141),
    TabActiveColor = Color3.fromRGB(24, 54, 40),
    TabsStrokeColor = Color3.fromRGB(60, 140, 105),
    Divider = Color3.fromRGB(30, 56, 43),
    Secondary = Color3.fromRGB(28, 60, 47),
    ElementStroke = Color3.fromRGB(55, 126, 94),
    Card = Color3.fromRGB(22, 44, 33),
    Panel = Color3.fromRGB(22, 44, 33),
    CardHover = Color3.fromRGB(32, 60, 47),
    Sidebar = Color3.fromRGB(16, 34, 25),
    MainBackground = Color3.fromRGB(16, 34, 25),
})

registerThemeInternal("Gold", {
    BaseColor = Color3.fromRGB(233, 196, 106),
    TabActiveColor = Color3.fromRGB(56, 46, 22),
    TabsStrokeColor = Color3.fromRGB(150, 130, 80),
    Divider = Color3.fromRGB(56, 50, 32),
    Secondary = Color3.fromRGB(58, 52, 31),
    ElementStroke = Color3.fromRGB(136, 119, 76),
    Card = Color3.fromRGB(44, 39, 22),
    Panel = Color3.fromRGB(44, 39, 22),
    CardHover = Color3.fromRGB(58, 52, 30),
    Sidebar = Color3.fromRGB(33, 29, 17),
    MainBackground = Color3.fromRGB(33, 29, 17),
})

-- =====================================================
--  Module entry point
-- =====================================================

local function createWindowImpl(title, windowImage, theme)
    local Window = {}

    local destroyed = false
    local visible = true
    local currentTab = nil
    local tabTransition = "Fade"

    local stateKeybind = Enum.KeyCode.RightShift
    local defaultSubtitle = ""

    local defaultUserName = (LocalPlayer and (LocalPlayer.DisplayName or LocalPlayer.Name)) or "User"
    local defaultUserRole = "Member"

    local connections = {}
    local tabs = {}
    local tabStrokeRefs = {}   -- strokes of sidebar tab buttons (themeable)
    local destroyToolbars = nil

    -- Effective theme state tracked for snapshots/themes.
    local tabStroke = {
        Color = Theme.BrightBorder,
        Thickness = 1,
        Transparency = 0.5,
    }

    local tabActiveColor = Theme.NavActive

    local backgroundState = {
        Value = Theme.MainBackground,
        Transparency = 0,
        ImageTransparency = 0,
        Config = {
            Rows = 1,
            Columns = 1,
            FrameCount = 1,
            FrameRate = 12,
            ImageSize = Vector2.new(1024, 1024),
            ImageTransparency = 0,
            ScaleType = Enum.ScaleType.Crop,
        },
    }

    local ScreenGui = create("ScreenGui", {
        Name = "MoonLib_Interface",
        Parent = getGuiParent(),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 999999,
    })

    protectGui(ScreenGui)

    -- =================================================
    --  Main frame
    -- =================================================

    local WINDOW_WIDTH = 950
    local WINDOW_HEIGHT = 600
    local SIDEBAR_WIDTH = 230
    local SIDEBAR_RAIL_WIDTH = 64
    local PADDING = 14
    local HEADER_HEIGHT = 64

    local MainFrame = create("Frame", {
        Name = "MainFrame",
        Parent = ScreenGui,
        BackgroundColor3 = Theme.MainBackground,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(0, WINDOW_WIDTH, 0, WINDOW_HEIGHT),
        ClipsDescendants = true,
        ZIndex = 1,
    })

    addCorner(MainFrame, 14)
    -- The window's outer border (UIStroke on MainFrame). Captured so
    -- Window:SetOuterColorAnimation can drive it.
    local OuterStroke = addStroke(MainFrame, Theme.BrightBorder, 1, 0.45)

    -- Outer border animation state. While an animation is active the
    -- stroke wears a UIGradient child holding the caller's ColorSequence
    -- and the stroke itself is re-colored to white so the sequence shows
    -- through un-tinted (Frame/Stroke gradients multiply with the base
    -- color). "Wave" rotates the gradient; "Heartbeat" keeps it static
    -- and double-pulses Transparency/Thickness (lub-dub). "None"/nil
    -- restores the static BrightBorder stroke exactly.
    local outerAnimation = {
        Active = false,
        Type = "None",
        Sequence = nil,
        Speed = 1,
        BaseThickness = 1,
        Elapsed = 0,
        Gradient = nil,
        Connection = nil,
    }

    local function stopOuterColorAnimation()
        if outerAnimation.Connection then
            pcall(function()
                outerAnimation.Connection:Disconnect()
            end)
        end

        outerAnimation.Connection = nil

        if outerAnimation.Gradient then
            pcall(function()
                outerAnimation.Gradient:Destroy()
            end)
        end

        outerAnimation.Gradient = nil
        -- Restore the static stroke exactly as it is authored at creation.
        OuterStroke.Color = Theme.BrightBorder
        OuterStroke.Thickness = 1
        OuterStroke.Transparency = 0.45
        outerAnimation.Active = false
        outerAnimation.Type = "None"
        outerAnimation.Sequence = nil
        outerAnimation.Speed = 1
        outerAnimation.BaseThickness = 1
        outerAnimation.Elapsed = 0
    end

    local function createOuterStrokeGradient(colorSequence)
        if outerAnimation.Gradient then
            pcall(function()
                outerAnimation.Gradient:Destroy()
            end)
        end

        local gradient = Instance.new("UIGradient")
        gradient.Color = colorSequence
        gradient.Rotation = 0
        gradient.Name = "OuterAnimationGradient"
        gradient.Parent = OuterStroke
        outerAnimation.Gradient = gradient

        return gradient
    end

    -- Whole-window zoom: one UIScale on the root frame.
    -- SetWindowScale() rewrites its Scale with a soft tween.
    local WindowScale = create("UIScale", {
        Name = "WindowScale",
        Parent = MainFrame,
        Scale = 1,
    })
    local windowScaleValue = 1

    local InnerFrame = create("Frame", {
        Name = "InnerFrame",
        Parent = MainFrame,
        BackgroundColor3 = Theme.MainBackground,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 1,
    })

    addCorner(InnerFrame, 14)

    local InnerGradient = addGradient(
        InnerFrame,
        Color3.fromRGB(22, 30, 50),
        Color3.fromRGB(13, 18, 32),
        90
    )

    -- Solid/image background behind everything else.
    local BackgroundImage = create("ImageLabel", {
        Name = "BackgroundImage",
        Parent = MainFrame,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        Image = "",
        ImageTransparency = 0,
        ScaleType = Enum.ScaleType.Crop,
        Visible = false,
        ZIndex = 2,
    })

    addCorner(BackgroundImage, 14)

    -- =================================================
    --  Sidebar
    -- =================================================

    local Sidebar = create("Frame", {
        Name = "Sidebar",
        Parent = MainFrame,
        BackgroundColor3 = Theme.Sidebar,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        Size = UDim2.new(0, SIDEBAR_WIDTH, 1, 0),
        ZIndex = 3,
    })

    addCorner(Sidebar, 14)

    -- Logo (custom image or drawn 2x2 grid)
    local LogoIcon = create("Frame", {
        Name = "LogoIcon",
        Parent = Sidebar,
        BackgroundColor3 = Theme.Blue,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 18, 0, 15),
        Size = UDim2.new(0, 38, 0, 38),
        ZIndex = 4,
    })

    addCorner(LogoIcon, 10)
    local LogoGradient = addGradient(
        LogoIcon,
        Theme.BlueLight,
        Theme.BlueDark,
        45
    )

    local GridSquares = {}

    for index, offset in ipairs({
        Vector2.new(10, 10),
        Vector2.new(21, 10),
        Vector2.new(10, 21),
        Vector2.new(21, 21),
    }) do
        GridSquares[index] = create("Frame", {
            Name = "GridSquare" .. index,
            Parent = LogoIcon,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            Position = UDim2.new(0, offset.X, 0, offset.Y),
            Size = UDim2.new(0, 7, 0, 7),
            ZIndex = 5,
        })

        addCorner(GridSquares[index], 2)
    end

    local LogoImage = create("ImageLabel", {
        Name = "LogoImage",
        Parent = Sidebar,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 18, 0, 15),
        Size = UDim2.new(0, 38, 0, 38),
        ScaleType = Enum.ScaleType.Crop,
        Visible = false,
        ZIndex = 6,
    })

    addCorner(LogoImage, 10)

    local function applyLogoImage(image)
        local normalized = normalizeImage(image)

        if normalized then
            LogoImage.Image = normalized
            LogoImage.Visible = true

            for _, square in ipairs(GridSquares) do
                square.Visible = false
            end

            LogoIcon.Visible = false
        else
            LogoImage.Image = ""
            LogoImage.Visible = false

            for _, square in ipairs(GridSquares) do
                square.Visible = true
            end

            LogoIcon.Visible = true
        end
    end

    applyLogoImage(windowImage)

    local WindowTitle = create("TextLabel", {
        Name = "WindowTitle",
        Parent = Sidebar,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 66, 0, 15),
        Size = UDim2.new(1, -78, 0, 38),
        Font = Enum.Font.GothamBold,
        Text = tostring(title or "Moon"),
        TextColor3 = Theme.Text,
        TextSize = 21,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    })

    local SidebarDivider = create("Frame", {
        Name = "SidebarDivider",
        Parent = MainFrame,
        BackgroundColor3 = Theme.Divider,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Position = UDim2.new(0, SIDEBAR_WIDTH, 0, 18),
        Size = UDim2.new(0, 1, 1, -36),
        ZIndex = 3,
    })

    local NavContainer = create("ScrollingFrame", {
        Name = "NavContainer",
        Parent = Sidebar,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 10, 0, 78),
        Size = UDim2.new(1, -20, 1, -162),
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 4,
    })

    create("UIPadding", {
        Parent = NavContainer,
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 6),
    })

    create("UIListLayout", {
        Parent = NavContainer,
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
    })

    -- =================================================
    --  Sidebar user card (bottom-left)
    -- =================================================

    local UserCard = create("Frame", {
        Name = "UserCard",
        Parent = Sidebar,
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 10, 1, -74),
        Size = UDim2.new(1, -20, 0, 60),
        ZIndex = 5,
    })

    addCorner(UserCard, 12)
    addStroke(UserCard, Theme.Border, 1, 0.4)

    local AvatarHolder = create("Frame", {
        Name = "AvatarHolder",
        Parent = UserCard,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 10, 0.5, -19),
        Size = UDim2.new(0, 38, 0, 38),
        ZIndex = 6,
    })

    addCorner(AvatarHolder, 10)

    local AvatarImage = create("ImageLabel", {
        Name = "AvatarImage",
        Parent = AvatarHolder,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        ScaleType = Enum.ScaleType.Crop,
        Image = "",
        Visible = false,
        ZIndex = 7,
    })

    addCorner(AvatarImage, 10)

    local AvatarFallback = create("TextLabel", {
        Name = "AvatarFallback",
        Parent = AvatarHolder,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = string.upper(string.sub(defaultUserName, 1, 1)),
        TextColor3 = Theme.BlueLight,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 7,
    })

    local StatusDot = create("Frame", {
        Name = "StatusDot",
        Parent = AvatarHolder,
        BackgroundColor3 = Theme.Green,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -10, 1, -10),
        Size = UDim2.new(0, 11, 0, 11),
        ZIndex = 8,
    })

    addCorner(StatusDot, 20)
    local presenceStroke = addStroke(StatusDot, Theme.MainBackground, 2, 0)
    -- The presence color is independent of theme accent/surface colors,
    -- even when their RGB values happen to match. Its outline is managed
    -- explicitly by applyPresence as the style or background changes.
    markSemanticColor(StatusDot)
    untagObjectColors(StatusDot)
    markSemanticColor(presenceStroke)
    untagObjectColors(presenceStroke)

    local UserNameLabel = create("TextLabel", {
        Name = "UserName",
        Parent = UserCard,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 56, 0, 10),
        Size = UDim2.new(1, -66, 0, 20),
        Font = Enum.Font.GothamBold,
        Text = tostring(defaultUserName),
        TextColor3 = Theme.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
    })

    local UserRoleLabel = create("TextLabel", {
        Name = "UserRole",
        Parent = UserCard,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 56, 0, 30),
        Size = UDim2.new(1, -66, 0, 16),
        Font = Enum.Font.Gotham,
        Text = tostring(defaultUserRole),
        TextColor3 = Theme.OwnerGold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
    })

    -- Best-effort: pull the local player's headshot for the avatar.
    if LocalPlayer then
        task.spawn(function()
            local ok, url = pcall(function()
                return Players:GetUserThumbnailAsync(
                    LocalPlayer.UserId,
                    Enum.ThumbnailType.HeadShot,
                    Enum.ThumbnailSize.Size48x48
                )
            end)

            if ok and url and AvatarImage.Parent then
                AvatarImage.Image = url
                AvatarImage.Visible = true
                AvatarFallback.Visible = false
            end
        end)
    end

    -- Presence bubble next to the avatar (color / style / custom image).
    -- No image is used unless the user sets one with Window:SetPresenceImage.
    local presenceColor = Theme.Green
    local presenceStyle = "Dot"
    local presenceImage = nil
    local presenceImageLabel = nil

    local function applyPresence()
        local stroke = StatusDot:FindFirstChildOfClass("UIStroke")

        if presenceStyle == "Hidden" then
            StatusDot.Visible = false
        elseif presenceStyle == "Ring" then
            StatusDot.Visible = true
            StatusDot.BackgroundTransparency = 1

            if stroke then
                stroke.Color = presenceColor
                stroke.Thickness = 2
                stroke.Transparency = 0
            end
        else -- Dot
            StatusDot.Visible = true
            StatusDot.BackgroundColor3 = presenceColor
            StatusDot.BackgroundTransparency = 0

            if stroke then
                stroke.Color = Theme.MainBackground
                stroke.Thickness = 2
                stroke.Transparency = 0
            end
        end

        if presenceImage then
            if not presenceImageLabel or not presenceImageLabel.Parent then
                presenceImageLabel = create("ImageLabel", {
                    Name = "PresenceImage",
                    Parent = AvatarHolder,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -15, 1, -15),
                    Size = UDim2.new(0, 15, 0, 15),
                    ScaleType = Enum.ScaleType.Crop,
                    Image = presenceImage,
                    ZIndex = 9,
                })

                addCorner(presenceImageLabel, 20)
                addStroke(presenceImageLabel, Theme.MainBackground, 1, 0)
            else
                presenceImageLabel.Image = presenceImage
                presenceImageLabel.Visible = true
            end

            StatusDot.Visible = false
        elseif presenceImageLabel then
            presenceImageLabel.Visible = false
        end
    end

    -- =================================================
    --  Content area (header + pages)
    -- =================================================

    local CONTENT_X = SIDEBAR_WIDTH + PADDING

    local sidebarCollapsed = false
    -- Per-tab collapse refs, filled in as tabs are created.
    local sidebarCollapseRefs = {}

    local ContentArea = create("Frame", {
        Name = "ContentArea",
        Parent = MainFrame,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, CONTENT_X, 0, 0),
        Size = UDim2.new(1, -(CONTENT_X + PADDING), 1, 0),
        -- Clips page content entering from the sidebar side: the
        -- Drop-In transition slides the page in from the left edge of
        -- this region.
        ClipsDescendants = true,
        ZIndex = 3,
    })

    local PageTitle = create("TextLabel", {
        Name = "PageTitle",
        Parent = ContentArea,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 6, 0, 12),
        Size = UDim2.new(1, -150, 0, 28),
        Font = Enum.Font.GothamBold,
        Text = tostring(title or "Home"),
        TextColor3 = Theme.Text,
        TextSize = 22,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    })

    local PageSubtitle = create("TextLabel", {
        Name = "PageSubtitle",
        Parent = ContentArea,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 6, 0, 38),
        Size = UDim2.new(1, -150, 0, 18),
        Font = Enum.Font.Gotham,
        Text = defaultSubtitle,
        TextColor3 = Theme.MutedText,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 4,
    })

    local HeaderDivider = create("Frame", {
        Name = "HeaderDivider",
        Parent = ContentArea,
        BackgroundColor3 = Theme.Divider,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0, HEADER_HEIGHT),
        Size = UDim2.new(1, 0, 0, 1),
        ZIndex = 4,
    })

    -- Window buttons (top-right): minimize + close.
    local SidebarToggle = create("TextButton", {
        Name = "SidebarToggle",
        Parent = ContentArea,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -138, 0, 10),
        Size = UDim2.new(0, 40, 0, 44),
        Font = Enum.Font.GothamBold,
        Text = "‹",
        TextColor3 = Theme.SecondaryText,
        TextSize = 22,
        AutoButtonColor = false,
        ZIndex = 20,
    })

    local sidebarToggleHover = trackHover(SidebarToggle, function(hovered)
        SidebarToggle.TextColor3 = hovered and Theme.BlueLight or Theme.SecondaryText
    end)
    SidebarToggle.MouseEnter:Connect(function()
        sidebarToggleHover.hovered = true
        makeTween(SidebarToggle, 0.12, { TextColor3 = Theme.BlueLight })
    end)
    SidebarToggle.MouseLeave:Connect(function()
        sidebarToggleHover.hovered = false
        makeTween(SidebarToggle, 0.12, { TextColor3 = Theme.SecondaryText })
    end)

    local MinimizeButton = create("TextButton", {
        Name = "MinimizeButton",
        Parent = ContentArea,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -96, 0, 10),
        Size = UDim2.new(0, 40, 0, 44),
        Font = Enum.Font.GothamBold,
        Text = "–",
        TextColor3 = Theme.SecondaryText,
        TextSize = 24,
        AutoButtonColor = false,
        ZIndex = 20,
    })

    local CloseButton = create("TextButton", {
        Name = "CloseButton",
        Parent = ContentArea,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -54, 0, 10),
        Size = UDim2.new(0, 44, 0, 44),
        Font = Enum.Font.GothamBold,
        Text = "×",
        TextColor3 = Theme.SecondaryText,
        TextSize = 26,
        AutoButtonColor = false,
        ZIndex = 20,
    })

    local minimizeHover = trackHover(MinimizeButton, function(hovered)
        MinimizeButton.TextColor3 = hovered and Theme.BlueLight or Theme.SecondaryText
    end)

    MinimizeButton.MouseEnter:Connect(function()
        minimizeHover.hovered = true
        makeTween(MinimizeButton, 0.12, { TextColor3 = Theme.BlueLight })
    end)

    MinimizeButton.MouseLeave:Connect(function()
        minimizeHover.hovered = false
        makeTween(MinimizeButton, 0.12, { TextColor3 = Theme.SecondaryText })
    end)

    local closeButtonHover = trackHover(CloseButton, function(hovered)
        CloseButton.TextColor3 = hovered and Theme.Red or Theme.SecondaryText
    end)

    CloseButton.MouseEnter:Connect(function()
        closeButtonHover.hovered = true
        makeTween(CloseButton, 0.12, { TextColor3 = Theme.Red })
    end)

    CloseButton.MouseLeave:Connect(function()
        closeButtonHover.hovered = false
        makeTween(CloseButton, 0.12, { TextColor3 = Theme.SecondaryText })
    end)

    local stopBackgroundAnimation

    local function toggleWindow()
        if destroyed then
            return
        end

        visible = not visible
        MainFrame.Visible = visible
    end

    MinimizeButton.MouseButton1Click:Connect(toggleWindow)

    CloseButton.MouseButton1Click:Connect(function()
        if destroyed then
            return
        end

        destroyed = true

        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end

        stopBackgroundAnimation()
        stopOuterColorAnimation()
        if destroyToolbars then destroyToolbars() end
        ScreenGui:Destroy()
    end)

    table.insert(
        connections,
        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or destroyed then
                return
            end

            if input.KeyCode == stateKeybind then
                toggleWindow()
            end
        end)
    )

    -- Dragging (grab the header strip)
    local dragHandle = create("Frame", {
        Name = "DragHandle",
        Parent = ContentArea,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -160, 0, HEADER_HEIGHT),
        Active = true,
        ZIndex = 2,
    })

    local dragging = false
    local dragStart
    local startPosition
    local dragInput

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = MainFrame.Position
            dragInput = input
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then

            dragInput = input
        end
    end)

    table.insert(
        connections,
        UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging and not destroyed then
                local delta = input.Position - dragStart

                local targetPosition = UDim2.new(
                    startPosition.X.Scale,
                    startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale,
                    startPosition.Y.Offset + delta.Y
                )

                MainFrame.Position = MainFrame.Position:Lerp(targetPosition, 0.22)
            end
        end)
    )

    table.insert(
        connections,
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then

                dragging = false
            end
        end)
    )

    -- Pages with a Drop-In sweep in flight. Keyed by page; each value
    -- carries a bail() so an interrupted drop can be finished cleanly
    -- before starting another one.
    local dropSweeps = {}
    local updateCanvas -- assigned below; Drop-In restores it after a sweep

    -- -------------------------------------------------
    -- Tab switch animation.
    -- "Fade":    items appear top-to-bottom with a fade.
    -- "Drop-In": items glide in one at a time from off the left
    --            clip edge into their slots, staggered like the Fade
    --            (scrolled-past items land instantly). Items are
    --            moved to a temporary overlay with the page's exact
    --            geometry and frozen-canvas scroll safety; slot Y is
    --            measured from the engine when it publishes distinct
    --            AbsolutePosition values, and RECONSTRUCTED from the
    --            layout config (padding + gap + item heights, stacked
    --            in visual order) when it doesn't. Items return so
    --            the layout re-derives the slots itself. Items stay
    --            invisible until their own turn, fully opaque through
    --            the sweep.
    -- "Pop":     items spring from Scale 0 to full size one at a
    --            time (scroll-aware like the others). Items never
    --            leave the layout; a temporary UIScale child drives
    --            the animation and is removed when the item finishes.
    -- "Focus":   Fade + each item settles from a slightly zoomed
    --            frame (UIScale 1.07 -> 1) as its opacity fades in,
    --            like the page racking into focus. Same slot-safe
    --            transparency path as Fade; no overlay.
    -- "Ripple":  like "Fade", but the reveal always runs bottom to
    --            top. Same transparency machinery, same scroll-aware
    --            dynamic positioning: items scrolled off the visible
    --            region land instantly, and the cascade starts from
    --            the bottom of the visible area and works upward.
    -- "None":    disabled, instant page swap. Unrecognized values
    --            behave as "None".
    -- -------------------------------------------------

    local function animateTabIn(page, style)
        if destroyed or not page then
            return
        end

        -- Force-stop every Drop-In sweep in flight, not just the one
        -- on this page: a mid-flight sweep keeps its items in an
        -- overlay ABOVE the content area, so a stale sweep would keep
        -- rendering over the tab the user just switched to ("stacking").
        -- The old page is invisible by now, so restoring instantly is
        -- invisible to the user.
        for _, sweepState in pairs(dropSweeps) do
            pcall(sweepState.bail)
        end

        local mode = string.lower(tostring(style or "Fade")):gsub("[%-_%s]", "")

        if mode ~= "fade" and mode ~= "dropin" and mode ~= "pop" and mode ~= "focus" and mode ~= "ripple" then
            return
        end

        local items = {}

        for _, child in ipairs(page:GetChildren()) do
            pcall(function()
                if child:IsA("GuiObject") then
                    table.insert(items, child)
                end
            end)
        end

        if #items == 0 then
            return
        end

        -- Visual order == UIListLayout order: LayoutOrder, then creation
        -- sequence. (Previously Name broke ties, which scrambled the
        -- "load" order into apparent middle-out.)
        table.sort(items, function(a, b)
            local ao = tonumber(a.LayoutOrder) or 0
            local bo = tonumber(b.LayoutOrder) or 0

            if ao ~= bo then
                return ao < bo
            end

            return creationSeq(a) < creationSeq(b)
        end)

        -- Deterministic slot geometry for the "above the fold"
        -- (snap instantly) decision: padding-top, then stacked
        -- heights + layout gap in visual order. Reconstruction never
        -- reads AbsolutePosition -- this runtime does not publish
        -- usable geometry for items. Memoized; used by Fade and Pop.
        local slotYs = {}
        local visualHeights = {}
        local slotsComputed = false

        local function reconstructedSlots()
            if slotsComputed then
                return
            end

            slotsComputed = true

            local padTop, gap = 5, 9

            pcall(function()
                local padding = page:FindFirstChildOfClass("UIPadding")

                if padding then
                    padTop = tonumber(padding.PaddingTop and padding.PaddingTop.Offset) or padTop
                end
            end)

            pcall(function()
                local layoutNow = page:FindFirstChildOfClass("UIListLayout")

                if layoutNow then
                    gap = tonumber(layoutNow.Padding and layoutNow.Padding.Offset) or gap
                end
            end)

            local function slotHeight(item)
                local off = nil

                pcall(function()
                    off = tonumber(item.Size and item.Size.Y and item.Size.Y.Offset)
                end)

                if off and off > 0 then
                    return off
                end

                local h = nil

                pcall(function()
                    h = tonumber(item.AbsoluteSize and item.AbsoluteSize.Y)
                end)

                return h or 50
            end

            local cursor = padTop

            for _, item in ipairs(items) do
                local height = slotHeight(item)
                slotYs[item] = cursor
                visualHeights[item] = height
                cursor = cursor + height + gap
            end
        end

        local stagger = 0.05
        local isFocus = (mode == "focus")
        local isRipple = (mode == "ripple")

        if mode == "dropin" then
            local dropStagger = 0.06
            local slideDuration = 0.28

            -- If a sweep on THIS page is still running (re-switch to
            -- the same tab mid-drop), finish it before starting anew.
            local previous = dropSweeps[page]

            if previous then
                pcall(previous.bail)
            end

            local sweep = { bailed = false }

            -- Shared measurements used by the canvas freeze AND the
            -- slot reconstruction. All of these read properties this
            -- library itself sets, so they work even when the runtime
            -- does not compute layout render positions.
            local function itemHeight(item)
                -- Prefer the library-set Size offset: it is deterministic
                -- on every runtime. AbsoluteSize is only a fallback (this
                -- runtime mispublishes geometry for detached items).
                local off = nil

                pcall(function()
                    off = tonumber(item.Size and item.Size.Y and item.Size.Y.Offset)
                end)

                if off and off > 0 then
                    return off
                end

                local h = nil

                pcall(function()
                    h = tonumber(item.AbsoluteSize and item.AbsoluteSize.Y)
                end)

                return h or 50
            end

            local function layoutMetrics()
                local padTop, padBottom, padL, padR = 5, 8, 4, 4
                local gap = 9

                pcall(function()
                    local padding = page:FindFirstChildOfClass("UIPadding")

                    if padding then
                        padTop = tonumber(padding.PaddingTop and padding.PaddingTop.Offset) or padTop
                        padBottom = tonumber(padding.PaddingBottom and padding.PaddingBottom.Offset) or padBottom
                        padL = tonumber(padding.PaddingLeft and padding.PaddingLeft.Offset) or padL
                        padR = tonumber(padding.PaddingRight and padding.PaddingRight.Offset) or padR
                    end
                end)

                pcall(function()
                    local layoutNow = page:FindFirstChildOfClass("UIListLayout")

                    if layoutNow then
                        gap = tonumber(layoutNow.Padding and layoutNow.Padding.Offset) or gap
                    end
                end)

                return padTop, padBottom, padL, padR, gap
            end

            local function estimateContentHeight()
                local padTop, padBottom, _, _, gap = layoutMetrics()
                local total = padTop + padBottom

                for _, item in ipairs(items) do
                    total = total + itemHeight(item) + gap
                end

                return math.max(0, total - gap)
            end

            -- A detached page has an empty, pinned canvas, so wheel
            -- scrolling cannot do anything for these ~0.3s -- and the
            -- overlay would swallow the input regardless. Disable the
            -- ScrollingFrame for the duration of the sweep.
            local scrollingWasEnabled = nil

            pcall(function()
                scrollingWasEnabled = page.ScrollingEnabled
                page.ScrollingEnabled = false
            end)

            -- Freeze the canvas FIRST: with the items gone the layout
            -- would shrink it and clamp CanvasPosition, losing the
            -- user's scroll. AutomaticCanvasSize is toggled off and
            -- CanvasSize pinned to the live content size; both are
            -- restored when the items are back. CanvasPosition itself
            -- is only ever read, never written.
            local autoCanvas = nil
            local layout = nil

            pcall(function()
                autoCanvas = page.AutomaticCanvasSize
            end)
            pcall(function()
                layout = page:FindFirstChildOfClass("UIListLayout")
            end)

            -- Remember the live scroll window so the pinned canvas
            -- below can never shrink past it (a shrink would clamp
            -- CanvasPosition and jump the user's scroll on open).
            local preCanvasY, preViewportH = 0, 0
            local currentCanvasH = 0
            pcall(function()
                preCanvasY = tonumber(page.CanvasPosition and page.CanvasPosition.Y) or 0
            end)
            pcall(function()
                currentCanvasH = tonumber(page.CanvasSize and page.CanvasSize.Y and page.CanvasSize.Y.Offset) or 0
            end)
            pcall(function()
                preViewportH = tonumber(page.AbsoluteSize and page.AbsoluteSize.Y) or 0
            end)

            if layout and autoCanvas ~= nil then
                local engineH = 0

                pcall(function()
                    engineH = tonumber(layout.AbsoluteContentSize and layout.AbsoluteContentSize.Y) or 0
                end)

                -- This runtime reports AbsoluteContentSize as 0, so pin
                -- the canvas to a self-estimated content height instead
                -- (same padding/gap/heights the reconstruction uses) --
                -- that estimate IS the layout's content height. Never
                -- below what the current scroll position needs, or the
                -- engine clamps CanvasPosition and the window math is
                -- corrupted for the whole sweep. No slack: extra pixels
                -- become scrollable empty space at the bottom.
                local contentH = math.max(engineH, estimateContentHeight(), preCanvasY + math.max(preViewportH, 300))
                contentH = math.min(contentH, 0x0FFFFFFF)

                pcall(function()
                    page.CanvasSize = UDim2.new(0, 0, 0, contentH)
                end)
                pcall(function()
                    page.AutomaticCanvasSize = Enum.AutomaticSize.None
                end)
            end

            -- The item UIListLayout re-applies placement on this
            -- runtime (and does NOT publish its result through
            -- item.Position -- everything reads 0), so per-item motion
            -- must happen outside its reach. The overlay Frame has the
            -- page's EXACT geometry -- same Position, same Size, one
            -- ZIndex up, clipped, no layout of its own. Item positions
            -- are written in page-window coordinates (contentY -
            -- canvasY), which is exactly what the overlay clips
            -- against; the page re-derives the same slots through
            -- its own canvas offset when items land.
            -- The overlay is a plain clipped Frame with the page's
            -- EXACT geometry (same Position, same Size, one ZIndex
            -- up). Items are positioned in PAGE-WINDOW coordinates
            -- (contentY - canvasY), so the overlay renders exactly
            -- the scrolled window the page shows: items above the
            -- fold snap instantly, items in view slide, items below
            -- the fold stay clipped and pop in via the layout on
            -- landing. No second ScrollingFrame, no CanvasPosition
            -- writes, no overlay canvas pinning -- a failed scroll
            -- read degrades to canvasY = 0, i.e. the unscrolled case.
            local overlay = create("Frame", {
                Name = "DropInOverlay",
                Parent = page.Parent,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = page.Position,
                Size = page.Size,
                ClipsDescendants = true,
                Active = false,
                ZIndex = (page.ZIndex or 5) + 1,
            })

            -- The page's layout resolves item scale against its
            -- content box (AbsoluteSize minus padding), so give the
            -- overlay the identical UIPadding or items render wider
            -- than they should while riding it.
            pcall(function()
                local padding = page:FindFirstChildOfClass("UIPadding")

                if padding then
                    create("UIPadding", {
                        Parent = overlay,
                        PaddingTop = padding.PaddingTop,
                        PaddingBottom = padding.PaddingBottom,
                        PaddingLeft = padding.PaddingLeft,
                        PaddingRight = padding.PaddingRight,
                    })
                end
            end)

            -- Capture state and freeze items FULLY INVISIBLE while
            -- they wait for their turn (transparency is never
            -- layout-managed). Slot geometry is measured one frame
            -- later inside task.defer, when the engine has laid out
            -- the freshly visible page.
            local captured = {}

            for _, item in ipairs(items) do
                local entry = { item = item }

                pcall(function()
                    entry.height = tonumber(entry.item.AbsoluteSize and entry.item.AbsoluteSize.Y)
                end)

                pcall(function()
                    entry.bg = item.BackgroundTransparency
                    if entry.bg ~= nil then item.BackgroundTransparency = 1 end
                end)
                pcall(function()
                    entry.tx = item.TextTransparency
                    if entry.tx ~= nil then item.TextTransparency = 1 end
                end)
                pcall(function()
                    entry.im = item.ImageTransparency
                    if entry.im ~= nil then item.ImageTransparency = 1 end
                end)

                -- UIStroke is an untracked child: without this the
                -- buttons & elements arrive as hollow outline ghosts
                -- (background hidden, stroke still drawn) while they
                -- wait their turn. Freeze it too, restore with the
                -- rest.
                pcall(function()
                    entry.strokes = {}
                    for _, d in ipairs(item:GetDescendants()) do
                        pcall(function()
                            if d:IsA("UIStroke") then
                                entry.strokes[#entry.strokes + 1] = { stroke = d, enabled = d.Enabled }
                                d.Enabled = false
                            end
                        end)
                    end
                end)

                -- Children render independently of their parent's
                -- transparency, and at capture time the page has not
                -- been shown/laid out yet, so the old content would
                -- otherwise paint (labels, switches, knobs) until the
                -- precise park happens one frame later. Freeze the
                -- whole subtree to the default state right now --
                -- exactly like Fade does -- and restore per item at
                -- its turn.
                pcall(function()
                    entry.descendants = {}
                    for _, d in ipairs(item:GetDescendants()) do
                        pcall(function()
                            if d:IsA("UIStroke") then
                                return
                            end

                            local rec = { object = d }
                            local okBg, bg = pcall(function() return d.BackgroundTransparency end)
                            local okTx, tx = pcall(function() return d.TextTransparency end)
                            local okIm, im = pcall(function() return d.ImageTransparency end)

                            if okBg and bg ~= nil then rec.BackgroundTransparency = bg end
                            if okTx and tx ~= nil then rec.TextTransparency = tx end
                            if okIm and im ~= nil then rec.ImageTransparency = im end

                            if rec.BackgroundTransparency ~= nil or rec.TextTransparency ~= nil or rec.ImageTransparency ~= nil then
                                if rec.BackgroundTransparency ~= nil then pcall(function() d.BackgroundTransparency = 1 end) end
                                if rec.TextTransparency ~= nil then pcall(function() d.TextTransparency = 1 end) end
                                if rec.ImageTransparency ~= nil then pcall(function() d.ImageTransparency = 1 end) end
                                entry.descendants[#entry.descendants + 1] = rec
                            end
                        end)
                    end
                end)

                table.insert(captured, entry)
            end

            -- Move everything into the overlay (same geometry: nothing
            -- jumps, and everything stays invisible regardless of
            -- where it lands).
            for _, entry in ipairs(captured) do
                pcall(function()
                    entry.item.Parent = overlay
                end)
            end

            -- DEFAULT STATE first, before anything can paint: park
            -- everything far off the left clip edge, invisible, right
            -- now. Slot geometry is only measured one frame later in
            -- task.defer; this far-left park guarantees the tab never
            -- shows stale content even if measurement or the precise
            -- park fails. The defer overwrites this with the exact
            -- per-slot park before anything animates. Done AFTER the
            -- re-parent so the page's layout cannot re-seat the items
            -- over the park before the frame presents.
            for _, entry in ipairs(captured) do
                pcall(function()
                    entry.item.Position = UDim2.new(0, -100000, 0, 0)
                end)
            end

            local function restoreItem(entry)
                pcall(function()
                    if entry.bg ~= nil then entry.item.BackgroundTransparency = entry.bg end
                    if entry.tx ~= nil then entry.item.TextTransparency = entry.tx end
                    if entry.im ~= nil then entry.item.ImageTransparency = entry.im end
                    if entry.descendants then
                        for _, rec in ipairs(entry.descendants) do
                            pcall(function()
                                if rec.BackgroundTransparency ~= nil then rec.object.BackgroundTransparency = rec.BackgroundTransparency end
                                if rec.TextTransparency ~= nil then rec.object.TextTransparency = rec.TextTransparency end
                                if rec.ImageTransparency ~= nil then rec.object.ImageTransparency = rec.ImageTransparency end
                            end)
                        end
                    end
                    if entry.strokes then
                        for _, s in ipairs(entry.strokes) do
                            pcall(function()
                                s.stroke.Enabled = s.enabled
                            end)
                        end
                    end
                end)
            end

            local finishSweep

            -- Seat one item back into the page the moment its slide
            -- ends: from here on the layout owns its position, so the
            -- final rendering is always exactly the slot the layout
            -- derives (never a reconstruction approximation).
            local landedCount = 0

            local function landItem(entry)
                if entry.landed then
                    return
                end

                entry.landed = true
                restoreItem(entry)

                pcall(function()
                    entry.item.Parent = page
                end)

                landedCount = landedCount + 1

                if landedCount >= #captured and finishSweep then
                    task.defer(finishSweep)
                end
            end

            finishSweep = function()
                if sweep.bailed then
                    return
                end

                sweep.bailed = true
                sweep.finished = true

                -- Items go straight back; the layout re-derives its
                -- own output on the next pass, so nothing pops. Order
                -- comes from LayoutOrder, not parenting order.
                for _, entry in ipairs(captured) do
                    if not entry.landed then
                        entry.landed = true
                        restoreItem(entry)

                        -- Same as the bail path: no in-flight tween may
                        -- outlive the sweep that created it.
                        pcall(function()
                            cancelTweens(entry.item, { Position = true })
                        end)

                        pcall(function()
                            entry.item.Parent = page
                        end)
                    end
                end

                pcall(function()
                    overlay:Destroy()
                end)

                if autoCanvas ~= nil then
                    pcall(function()
                        local engineH = 0

                        pcall(function()
                            engineH = layout and tonumber(layout.AbsoluteContentSize and layout.AbsoluteContentSize.Y) or 0
                        end)

                        if engineH > 0 then
                            -- Engine-driven canvas works on this runtime; hand it back.
                            page.AutomaticCanvasSize = autoCanvas
                        else
                            -- This runtime reports no usable content size; restoring
                            -- automatic mode would collapse the canvas and clamp the
                            -- scroll to the top. Keep a never-shrinking pinned canvas.
                            page.AutomaticCanvasSize = Enum.AutomaticSize.None
                            local pinH = math.max(estimateContentHeight(), preCanvasY + math.max(preViewportH, 300))
                            page.CanvasSize = UDim2.new(0, 0, 0, math.min(pinH, 0x0FFFFFFF))
                        end
                    end)
                end

                if scrollingWasEnabled ~= nil then
                    pcall(function()
                        page.ScrollingEnabled = scrollingWasEnabled
                    end)
                end

                dropSweeps[page] = nil
                if updateCanvas then updateCanvas(page, layout) end
            end

            local function bailSweep()
                if sweep.bailed then
                    return
                end

                sweep.bailed = true
                sweep.finished = true

                for _, entry in ipairs(captured) do
                    entry.landed = true

                    -- Kill any in-flight slide this sweep started. Without
                    -- this, the stale tween keeps dragging the restored
                    -- item toward its old target (off-screen / stale Y)
                    -- while the layout re-seats it, which is exactly the
                    -- "breaks on rapid re-open" failure.
                    pcall(function()
                        cancelTweens(entry.item, { Position = true })
                    end)

                    pcall(function()
                        entry.item.Parent = page
                    end)
                    restoreItem(entry)
                end

                pcall(function()
                    overlay:Destroy()
                end)

                if autoCanvas ~= nil then
                    pcall(function()
                        local engineH = 0

                        pcall(function()
                            engineH = layout and tonumber(layout.AbsoluteContentSize and layout.AbsoluteContentSize.Y) or 0
                        end)

                        if engineH > 0 then
                            -- Engine-driven canvas works on this runtime; hand it back.
                            page.AutomaticCanvasSize = autoCanvas
                        else
                            -- This runtime reports no usable content size; restoring
                            -- automatic mode would collapse the canvas and clamp the
                            -- scroll to the top. Keep a never-shrinking pinned canvas.
                            page.AutomaticCanvasSize = Enum.AutomaticSize.None
                            local pinH = math.max(estimateContentHeight(), preCanvasY + math.max(preViewportH, 300))
                            page.CanvasSize = UDim2.new(0, 0, 0, math.min(pinH, 0x0FFFFFFF))
                        end
                    end)
                end

                if scrollingWasEnabled ~= nil then
                    pcall(function()
                        page.ScrollingEnabled = scrollingWasEnabled
                    end)
                end

                dropSweeps[page] = nil
                if updateCanvas then updateCanvas(page, layout) end
            end

            sweep.bail = bailSweep
            dropSweeps[page] = sweep

            task.defer(function()
                if destroyed or not page or not page.Parent then
                    bailSweep()
                    return
                end

                -- Measure slots from the engine's layout output.
                -- item.Position is never used (the layout does not
                -- publish through it). When the engine reports no
                -- usable geometry, slots are reconstructed below from
                -- the layout config instead.
                local pageAbsX, pageAbsY = 0, 0

                pcall(function()
                    pageAbsX = tonumber(page.AbsolutePosition and page.AbsolutePosition.X) or 0
                    pageAbsY = tonumber(page.AbsolutePosition and page.AbsolutePosition.Y) or 0
                end)

                -- Scroll offset: slots are CONTENT coordinates so
                -- they can be shifted into page-window coordinates
                -- (slotY - canvasY) for the overlay. Engine-measured
                -- AbsolutePosition is viewport-relative, so the scroll
                -- is added back; the reconstruction below already
                -- yields content coordinates.
                local canvasY = 0

                pcall(function()
                    canvasY = tonumber(page.CanvasPosition and page.CanvasPosition.Y) or 0
                end)

                local firstY = nil
                local distinct = false
                local anyMissing = false

                for _, entry in ipairs(captured) do
                    local item = entry.item
                    local absX, absY, width = nil, nil, nil

                    pcall(function()
                        local abs = item.AbsolutePosition
                        local size = item.AbsoluteSize
                        absX = tonumber(abs and abs.X)
                        absY = tonumber(abs and abs.Y)
                        width = tonumber(size and size.X)
                    end)

                    if absX == nil or absY == nil then
                        anyMissing = true
                    else
                        entry.slotX = absX - pageAbsX
                        entry.slotY = absY - pageAbsY + canvasY
                        entry.width = width or 420

                        if firstY == nil then
                            firstY = entry.slotY
                        elseif math.abs(entry.slotY - firstY) > 1 then
                            distinct = true
                        end
                    end
                end

                if anyMissing or (#captured > 1 and not distinct) then
                    -- The runtime does not publish usable slot geometry
                    -- (items report the page's own position). Reconstruct
                    -- deterministically from the layout configuration and
                    -- the items' own sizes instead:
                    --   slotY = paddingTop, then heights + layout gap
                    --   stacked in visual order (LayoutOrder, creation)
                    --   slotX = paddingLeft, centered horizontally
                    -- Landing is still guaranteed by the layout itself
                    -- when the items are re-parented afterwards.
                    local padTop, _, padL, padR, gap = layoutMetrics()
                    local pageW = 400
                    local pageH = 300

                    pcall(function()
                        pageW = tonumber(page.AbsoluteSize and page.AbsoluteSize.X) or pageW
                    end)
                    pcall(function()
                        pageH = tonumber(page.AbsoluteSize and page.AbsoluteSize.Y) or pageH
                    end)

                    local estContentH = estimateContentHeight()
                    local sbThickness = 0

                    pcall(function()
                        sbThickness = tonumber(page.ScrollBarThickness) or 0
                    end)

                    local inset = 0

                    if sbThickness > 0 and pageH > 0 and estContentH > pageH then
                        inset = sbThickness
                    end

                    local windowW = pageW - inset
                    local contentW = windowW - padL - padR
                    local centered = true

                    pcall(function()
                        if layout then
                            centered = layout.HorizontalAlignment == Enum.HorizontalAlignment.Center
                        end
                    end)

                    local y = padTop

                    for _, entry in ipairs(captured) do
                        local width = tonumber(entry.item.AbsoluteSize and entry.item.AbsoluteSize.X) or contentW
                        local x = padL

                        if centered then
                            x = padL + math.max(0, (contentW - width) / 2)
                        end

                        entry.height = entry.height or itemHeight(entry.item)
                        entry.slotX = x
                        entry.slotY = y
                        entry.width = width

                        y = y + entry.height + gap
                    end
                end

                -- Park the items off the overlay's clip edge
                -- (still invisible), now that real slots are known.
                for _, entry in ipairs(captured) do
                    pcall(function()
                        entry.item.Position = UDim2.new(
                            0,
                            entry.slotX - entry.width - 24,
                            0,
                            entry.slotY - canvasY
                        )
                    end)
                end

                -- Scroll-aware scheduling, same semantics as Fade:
                -- items scrolled above the viewport land instantly;
                -- everything else follows top-to-bottom from the
                -- visible region.
                local rank = 0
                local maxDelay = 0

                for _, entry in ipairs(captured) do
                    local delayTime = 0
                    local snap = false

                    if canvasY > 0 then
                        local height = entry.height or itemHeight(entry.item)

                        if entry.slotY + height < canvasY then
                            -- Scrolled above the viewport: land instantly.
                            snap = true
                        end
                    end

                    if not snap then
                        delayTime = rank * dropStagger
                        rank = rank + 1
                    end

                    if delayTime > maxDelay then
                        maxDelay = delayTime
                    end

                    task.delay(delayTime, function()
                        if destroyed or not page or not page.Parent or sweep.bailed or sweep.finished then
                            -- An interrupted sweep must not touch the
                            -- sweep that replaced it; the bail path has
                            -- already restored this item.
                            return
                        end

                        restoreItem(entry)

                        local orig = UDim2.new(0, entry.slotX, 0, entry.slotY - canvasY)

                        if snap then
                            pcall(function()
                                entry.item.Position = orig
                            end)
                            landItem(entry)
                            return
                        end

                        local tween = nil

                        pcall(function()
                            tween = makeTween(entry.item, slideDuration, { Position = orig })
                        end)

                        if tween then
                            pcall(function()
                                tween.Completed:Connect(function()
                                    landItem(entry)
                                end)
                            end)
                        end
                    end)
                end

                -- Bring everyone home once the sweep is done.
                task.delay(maxDelay + slideDuration + 0.15, function()
                    if sweep.bailed then
                        return
                    end

                    finishSweep()
                end)
            end)

            return
        end

        if mode == "pop" then
            -- "Pop": items spring from nothing to full size, one at a
            -- time. Items never leave the layout -- no overlay, no slot
            -- math, no canvas freeze -- a temporary UIScale child does
            -- all the work, so there is no placement to get wrong. The
            -- Scale object is destroyed when the item finishes (or by
            -- the safety net), leaving the item exactly as the layout
            -- expects it. Waiting items render at Scale 0: invisible
            -- until their own turn.
            local popStagger = 0.055

            local backStyle = nil
            pcall(function()
                if Enum and Enum.EasingStyle and Enum.EasingStyle.Back then
                    backStyle = Enum.EasingStyle.Back
                end
            end)

            local captured = {}

            for _, item in ipairs(items) do
                -- An interrupted pop may have left a Scale object
                -- behind; start clean.
                pcall(function()
                    local stale = item:FindFirstChild("MoonPopScale")
                    if stale then stale:Destroy() end
                end)

                -- If the item already carries its own UIScale, leave
                -- it alone and skip it (it shows at full size).
                local hasOwnScale = false

                pcall(function()
                    for _, child in ipairs(item:GetChildren()) do
                        pcall(function()
                            if child:IsA("UIScale") and child.Name ~= "MoonPopScale" then
                                hasOwnScale = true
                            end
                        end)
                    end
                end)

                if hasOwnScale then
                    table.insert(captured, { item = item })
                else
                    local scaleObj = nil

                    pcall(function()
                        scaleObj = create("UIScale", {
                            Name = "MoonPopScale",
                            Parent = item,
                            Scale = 0,
                        })
                    end)

                    table.insert(captured, { item = item, scaleObj = scaleObj })
                end
            end

            local function finishPopEntry(entry)
                if entry.done then
                    return
                end

                entry.done = true

                if entry.scaleObj then
                    pcall(function()
                        cancelTweens(entry.scaleObj, { Scale = true })
                    end)

                    local s = entry.scaleObj
                    entry.scaleObj = nil
                    pcall(function()
                        s:Destroy()
                    end)
                end
            end

            local function springEntry(entry, instant)
                if entry.done or not entry.scaleObj then
                    return
                end

                if instant then
                    pcall(function()
                        entry.scaleObj.Scale = 1
                    end)
                    finishPopEntry(entry)
                    return
                end

                local started = false

                if backStyle then
                    local tween = nil

                    pcall(function()
                        tween = makeTween(entry.scaleObj, 0.42, { Scale = 1 }, backStyle, Enum.EasingDirection.Out)
                    end)

                    if tween then
                        started = true
                        pcall(function()
                            tween.Completed:Connect(function()
                                finishPopEntry(entry)
                            end)
                        end)
                    end
                end

                if not started then
                    -- Two-stage spring for runtimes without
                    -- Enum.EasingStyle.Back: fast out to a slight
                    -- overshoot, then settle back to 1.
                    local first = nil

                    pcall(function()
                        first = makeTween(entry.scaleObj, 0.2, { Scale = 1.14 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                    end)

                    if not first then
                        pcall(function()
                            entry.scaleObj.Scale = 1
                        end)
                        finishPopEntry(entry)
                        return
                    end

                    pcall(function()
                        first.Completed:Connect(function()
                            if entry.done then
                                return
                            end

                            local second = nil

                            pcall(function()
                                second = makeTween(entry.scaleObj, 0.18, { Scale = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
                            end)

                            if second then
                                pcall(function()
                                    second.Completed:Connect(function()
                                        finishPopEntry(entry)
                                    end)
                                end)
                            else
                                pcall(function()
                                    entry.scaleObj.Scale = 1
                                end)
                                finishPopEntry(entry)
                            end
                        end)
                    end)
                end
            end

            task.defer(function()
                if destroyed or not page or not page.Parent then
                    for _, entry in ipairs(captured) do
                        finishPopEntry(entry)
                    end

                    return
                end

                local canvasY = 0

                pcall(function()
                    canvasY = tonumber(page.CanvasPosition and page.CanvasPosition.Y) or 0
                end)

                -- Above-fold classification from the reconstructed
                -- slots; never AbsolutePosition (unpublished on this
                -- runtime). Items above the scroll position land
                -- instantly, the rest cascade from the visible point.
                reconstructedSlots()

                for _, entry in ipairs(captured) do
                    entry.height = entry.height or visualHeights[entry.item]
                    entry.slotY = slotYs[entry.item]
                end

                local rank = 0
                local maxDelay = 0

                for _, entry in ipairs(captured) do
                    if entry.scaleObj then
                        local delayTime = 0
                        local snap = false

                        if canvasY > 0 and entry.slotY then
                            if entry.slotY + entry.height < canvasY then
                                -- Scrolled above the viewport: land instantly.
                                snap = true
                            end
                        end

                        if not snap then
                            delayTime = rank * popStagger
                            rank = rank + 1
                        end

                        if delayTime > maxDelay then
                            maxDelay = delayTime
                        end

                        task.delay(delayTime, function()
                            if destroyed or not page or not page.Parent then
                                finishPopEntry(entry)
                                return
                            end

                            springEntry(entry, snap)
                        end)
                    end
                end

                -- Safety net: nobody may stay at Scale 0 forever.
                task.delay(maxDelay + 1.0, function()
                    for _, entry in ipairs(captured) do
                        finishPopEntry(entry)
                    end
                end)
            end)

            return
        end

        for _, item in ipairs(items) do
            local entries = {}

            local function grab(object)
                local entry = { object = object }
                local saved = hiddenOriginals[object]

                pcall(function()
                    entry.BackgroundTransparency = saved and saved.BackgroundTransparency or object.BackgroundTransparency
                end)
                pcall(function()
                    entry.TextTransparency = saved and saved.TextTransparency or object.TextTransparency
                end)
                pcall(function()
                    entry.ImageTransparency = saved and saved.ImageTransparency or object.ImageTransparency
                end)
                pcall(function()
                    if object:IsA("UIStroke") then
                        entry.StrokeTransparency = saved and saved.Transparency or object.Transparency
                    end
                end)

                if not saved then
                    hiddenOriginals[object] = {
                        BackgroundTransparency = entry.BackgroundTransparency,
                        TextTransparency = entry.TextTransparency,
                        ImageTransparency = entry.ImageTransparency,
                        Transparency = entry.StrokeTransparency,
                    }
                end

                table.insert(entries, entry)
            end

            grab(item)

            pcall(function()
                for _, descendant in ipairs(item:GetDescendants()) do
                    grab(descendant)
                end
            end)

                for _, entry in ipairs(entries) do
                    pcall(function()
                        if entry.BackgroundTransparency ~= nil then
                            entry.object.BackgroundTransparency = 1
                        end
                        if entry.TextTransparency ~= nil then
                            entry.object.TextTransparency = 1
                        end
                        if entry.ImageTransparency ~= nil then
                            entry.object.ImageTransparency = 1
                        end
                        if entry.StrokeTransparency ~= nil then
                            entry.object.Transparency = 1
                        end
                    end)
                end

            local focusScale = nil
            local focusScaleCleared = false

            if isFocus then
                local hasOwnScale = false

                pcall(function()
                    for _, child in ipairs(item:GetChildren()) do
                        pcall(function()
                            if child:IsA("UIScale") and child.Name ~= "MoonFocusScale" then
                                hasOwnScale = true
                            end
                        end)
                    end
                end)

                if not hasOwnScale then
                    pcall(function()
                        local stale = item:FindFirstChild("MoonFocusScale")
                        if stale then stale:Destroy() end
                    end)
                    pcall(function()
                        focusScale = create("UIScale", {
                            Name = "MoonFocusScale",
                            Parent = item,
                            Scale = 1.07,
                        })
                    end)
                end
            end

            local function clearFocusScale()
                if focusScaleCleared then
                    return
                end

                focusScaleCleared = true

                pcall(function()
                    if focusScale then
                        focusScale:Destroy()
                    end
                end)
            end

            local function reveal(delayTime)
                task.delay(delayTime, function()
                    if destroyed then
                        return
                    end

                    if focusScale and focusScale.Parent then
                        local scaleTween = nil

                        pcall(function()
                            scaleTween = makeTween(focusScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                        end)

                        if scaleTween then
                            pcall(function()
                                scaleTween.Completed:Connect(function()
                                    clearFocusScale()
                                end)
                            end)
                        end

                        task.delay(1.2, clearFocusScale)
                    end

                    for _, entry in ipairs(entries) do
                        pcall(function()
                            local properties = {}

                            if entry.BackgroundTransparency ~= nil then
                                properties.BackgroundTransparency = entry.BackgroundTransparency
                            end
                            if entry.TextTransparency ~= nil then
                                properties.TextTransparency = entry.TextTransparency
                            end
                            if entry.ImageTransparency ~= nil then
                                properties.ImageTransparency = entry.ImageTransparency
                            end

                            if next(properties) then
                                makeTween(entry.object, 0.24, properties)
                            end

                            if entry.StrokeTransparency ~= nil then
                                makeTween(entry.object, 0.24, { Transparency = entry.StrokeTransparency })
                            end
                        end)
                    end
                end)
            end

            pendingReveals[item] = reveal
        end

        -- Schedule the staggers one frame later, starting from the
        -- currently visible region of the page: items above the scroll
        -- position appear instantly, the rest stagger top-to-bottom from
        -- the visible point. Slots are reconstructed (never
        -- AbsolutePosition, which this runtime does not publish).
        task.defer(function()
            if destroyed or not page.Parent then
                for _, item in ipairs(items) do
                    local reveal = pendingReveals[item]
                    pendingReveals[item] = nil

                    if reveal then
                        reveal(0)
                    end
                end

                return
            end

            local canvasY = 0

            pcall(function()
                canvasY = tonumber(page.CanvasPosition and page.CanvasPosition.Y) or 0
            end)

            -- Same deterministic above-the-fold test Pop uses: items
            -- above the scroll position appear instantly, the rest
            -- stagger in from the top of the visible region.
            reconstructedSlots()

            local rank = 0
            local viewportH = 0

            pcall(function()
                viewportH = tonumber(page.AbsoluteSize and page.AbsoluteSize.Y) or 0
            end)

            -- Ripple: dynamic, scroll-aware cascade, bottom to top.
            -- Items fully outside the visible window land instantly
            -- (they are off-screen anyway); the remaining items
            -- stagger upward from the bottom of the visible area.
            local rippleDelays = nil

            if isRipple then
                local bottomBound = (viewportH > 0) and (canvasY + viewportH) or math.huge
                rippleDelays = {}

                for index = #items, 1, -1 do
                    local item = items[index]
                    local slot = slotYs[item]
                    local visible = true

                    if slot then
                        local height = visualHeights[item] or 50

                        if canvasY > 0 and slot + height <= canvasY then
                            visible = false
                        elseif slot >= bottomBound then
                            visible = false
                        end
                    end

                    if visible then
                        rippleDelays[item] = rank * stagger
                        rank = rank + 1
                    else
                        rippleDelays[item] = 0
                    end
                end
            end

            rank = 0

            for _, item in ipairs(items) do
                local reveal = pendingReveals[item]
                pendingReveals[item] = nil

                if not reveal then
                    -- nothing recorded (already revealed elsewhere); skip
                elseif isRipple then
                    reveal((rippleDelays and rippleDelays[item]) or 0)
                elseif canvasY > 0 and slotYs[item] then
                    if slotYs[item] + visualHeights[item] < canvasY then
                        -- scrolled above the viewport: land instantly
                        reveal(0)
                    else
                        reveal(rank * stagger)
                        rank = rank + 1
                    end
                else
                    reveal(rank * stagger)
                    rank = rank + 1
                end
            end
        end)
    end

    -- =================================================
    --  Tab plumbing
    -- =================================================

    updateCanvas = function(page, layout)
        task.defer(function()
            if not (page and page.Parent) or dropSweeps[page] then return end

            if not layout or not layout.Parent then
                layout = page:FindFirstChildOfClass("UIListLayout")
            end

            if page.AutomaticCanvasSize == Enum.AutomaticSize.Y then
                -- AutomaticCanvasSize expands from CanvasSize as a minimum.
                -- Leaving yesterday's content height here stops the canvas
                -- shrinking when a row is destroyed or hidden.
                local canvas = page.CanvasSize
                if canvas.X.Scale ~= 0 or canvas.X.Offset ~= 0
                    or canvas.Y.Scale ~= 0 or canvas.Y.Offset ~= 0 then
                    page.CanvasSize = UDim2.new(0, 0, 0, 0)
                end
                return
            end

            -- Drop-In can fall back to a manual canvas on clients that do
            -- not publish layout bounds. Recalculate that canvas rather than
            -- keeping its previous, never-shrinking transition pin.
            local height = 0
            if layout and layout.Parent then
                height = tonumber(layout.AbsoluteContentSize and layout.AbsoluteContentSize.Y) or 0
            end
            if height > 0 then
                height = height + 15
            else
                local padding = page:FindFirstChildOfClass("UIPadding")
                local top = padding and tonumber(padding.PaddingTop.Offset) or 0
                local bottom = padding and tonumber(padding.PaddingBottom.Offset) or 0
                local gap = layout and tonumber(layout.Padding.Offset) or 0
                local count = 0
                height = top + bottom
                for _, child in ipairs(page:GetChildren()) do
                    if child:IsA("GuiObject") and child.Visible then
                        local size = child.Size.Y
                        local itemHeight = size.Scale == 0 and size.Offset
                            or (child.AbsoluteSize and child.AbsoluteSize.Y) or 0
                        height = height + math.max(0, itemHeight)
                        count = count + 1
                    end
                end
                height = height + math.max(0, count - 1) * gap
            end
            page.CanvasSize = UDim2.new(0, 0, 0, math.max(0, height))
        end)
    end

    local function setTabVisual(button, active)
        -- A hover tween may still be running when the tab is selected (or
        -- deselected). Stop it before painting the new state, otherwise a
        -- later tween frame can overwrite the active color/transparency.
        cancelTweens(button, { BackgroundColor3 = true, BackgroundTransparency = true })
        button.BackgroundColor3 = active and tabActiveColor or Theme.Sidebar
        button.BackgroundTransparency = active and 0 or 1

        local stroke = button:FindFirstChildOfClass("UIStroke")

        if stroke then
            stroke.Color = tabStroke.Color
            stroke.Thickness = tabStroke.Thickness
            stroke.Transparency = active and math.max(tabStroke.Transparency - 0.1, 0) or tabStroke.Transparency
        end

        local titleObject = button:FindFirstChild("TabTitle")

        if titleObject then
            titleObject.TextColor3 = active and Theme.Text or Theme.SecondaryText
        end

        local iconObject = button:FindFirstChild("Icon")

        if iconObject then
            local tint = active and Theme.BlueLight or Theme.MutedText

            if iconObject:IsA("ImageLabel") then
                iconObject.ImageColor3 = tint
            elseif iconObject:IsA("TextLabel") then
                iconObject.TextColor3 = tint
            end
        end
    end

    local function selectTab(record)
        -- Re-clicking the already-open tab is a no-op. Without this,
        -- every click re-runs the show/hide + force-stop + re-animate
        -- cycle, so spamming the button dumps all items back into the
        -- layout instantly ("added back to the UIList before the
        -- animation finishes").
        if currentTab == record then
            return
        end

        if currentTab then
            currentTab.Page.Visible = false
            setTabVisual(currentTab.Button, false)
        end

        currentTab = record

        -- Prepare the page BEFORE it is shown: the animation paths
        -- hide its entire subtree and park it off-screen synchronously,
        -- so the old content never paints, not even for a frame.
        animateTabIn(currentTab.Page, tabTransition)

        currentTab.Page.Visible = true
        setTabVisual(currentTab.Button, true)

        PageTitle.Text = currentTab.Name
        PageSubtitle.Text = currentTab.Subtitle ~= "" and currentTab.Subtitle or defaultSubtitle
    end

    -- =================================================
    --  Announcements (toasts live above everything)
    -- =================================================

    local announceUseBaseColor = false
    local announceCustomIcon = nil

    local ToastContainer = create("Frame", {
        Name = "Announcements",
        Parent = MainFrame,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0.5, -185, 0, 8),
        Size = UDim2.new(0, 370, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 500,
    })

    create("UIListLayout", {
        Parent = ToastContainer,
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10),
    })

    local toastOrder = 0

    local function dismissToast(toast, stroke, progress)
        if not toast or not toast.Parent then
            return
        end

        -- Latch dismissing state: hover handlers and hover refreshes
        -- check this before touching transparency, so a mouse leave
        -- during the fade can no longer resurrect backgrounds.
        pcall(function()
            toast:SetAttribute("MoonDismiss", true)
        end)

        makeTween(toast, 0.22, { BackgroundTransparency = 1 })

        if stroke then
            makeTween(stroke, 0.22, { Transparency = 1 })
        end

        if progress then
            makeTween(progress, 0.18, { BackgroundTransparency = 1 })
        end

        for _, descendant in ipairs(toast:GetDescendants()) do
            if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
                -- One tween for the whole button/label: the background
                -- rides the same 0.2s curve as the text, so the action
                -- pill fades exactly with the rest of the toast.
                local properties = { TextTransparency = 1 }

                if descendant:IsA("TextButton") then
                    properties.BackgroundTransparency = 1
                end

                makeTween(descendant, 0.2, properties)
            elseif descendant:IsA("UIStroke") then
                makeTween(descendant, 0.2, { Transparency = 1 })
            elseif descendant:IsA("Frame") then
                makeTween(descendant, 0.2, { BackgroundTransparency = 1 })
            end
        end

        task.delay(0.25, function()
            if toast and toast.Parent then
                toast:Destroy()
            end
        end)
    end

    -- Reassigners for colors computed AFTER creation (updaters/tweens,
    -- not tagged at birth). Registered components re-apply their
    -- theme-derived colors on every theme swap so nothing is left
    -- wearing a stale palette (toggle switch, dropdown options).
    local dynamicRefreshers = {}

    local function registerDynamicRefresher(fn)
        table.insert(dynamicRefreshers, fn)
    end

    local function refreshDynamic()
        for index = #dynamicRefreshers, 1, -1 do
            local refresher = dynamicRefreshers[index]
            local ok, result = pcall(refresher)

            if not ok or result == false then
                table.remove(dynamicRefreshers, index)
            end
        end
    end

    -- Toolbar resize connections share the window's normal cleanup.
    destroyToolbars = installToolbarAPI(Window, ScreenGui, registerDynamicRefresher, connections)

    -- Every announcement this session is recorded here (for
    -- Window:GetAnnounceHistory()). Entries are writer-owned; readers
    -- get copies.
    local announceHistory = {}

    -- recentToasts powers toast coalescing (identical toasts merge with
    -- a " ×N" suffix). pendingThemePreview tracks the preview-then-
    -- commit theme flow (ThemeImport with { preview = seconds }).
    local recentToasts = {}
    local pendingThemePreview = nil
    local cancelThemePreview = function()
        pendingThemePreview = nil
    end

    local announceRefreshers = {}

    -- Focus mode: non-Error toasts are suppressed (still recorded in
    -- GetAnnounceHistory() with announcementSuppressed = true).
    local announcePaused = false

    -- Per-type sound effects (opt-in via Window:SetAnnounceSound).
    local announceSounds = {}

    -- BaseColor override: when the window's announce-base-color setting is
    -- enabled, EVERY notification (Info/Success/Warn/Error/Custom) takes the
    -- base accent color instead of its type's defined color.
    local function announceAccent(state, customColor)
        if announceUseBaseColor then
            return Theme.BaseColor or Theme.Blue
        end

        return stateColor(state, customColor)
    end

    local function refreshAnnouncements()
        for index = #announceRefreshers, 1, -1 do
            local refresher = announceRefreshers[index]
            local ok, result = pcall(refresher)

            if not ok or result == false then
                table.remove(announceRefreshers, index)
            end
        end
    end

    local function showToast(title, message, state, duration, customColor, customIcon, action, toastOptions)
        if destroyed then
            return nil
        end

        local normalizedState = normalizeAnnouncementState(state)
        local accent = announceAccent(normalizedState, customColor)

        duration = tonumber(duration)

        if duration == nil then
            -- Error never hides on its own; every other state defaults to 6s.
            duration = (normalizedState == "Error") and 0 or 6
        end

        announceHistory[#announceHistory + 1] = {
            timestamp = os.time(),
            announcingUser = UserNameLabel and UserNameLabel.Text or "Player",
            announcementMessage = tostring(message or ""),
            announcementType = normalizedState,
            announcementDuration = duration,
        }

        logConsoleEntry(normalizedState, tostring(message or ""), "announcement", announceAccent(normalizedState, customColor))

        -- Focus mode: the suppressed toast is history-only (Errors
        -- always pierce the focus mode).
        if announcePaused and normalizedState ~= "Error" then
            announceHistory[#announceHistory].announcementSuppressed = true
            return nil
        end

        -- Per-call icon wins; otherwise the Custom state falls back to the
        -- window's custom icon setting (star when none is set).
        local resolvedIcon = customIcon

        if resolvedIcon == nil and normalizedState == "Custom" then
            resolvedIcon = announceCustomIcon
        end

        if resolvedIcon ~= nil then
            resolvedIcon = normalizeImage(resolvedIcon)
        end

        -- Optional action pill: action = { Label = "Undo", Callback = fn }
        -- (lowercase label/callback accepted). Renders a small accent
        -- button on the toast's right edge; clicking it runs the
        -- callback (pcall-protected) and dismisses the toast.
        local actionLabel = nil
        local actionCallback = nil

        if type(action) == "table" then
            local label = action.Label or action.Text or action.label
            local callback = action.Callback or action.callback or action.Run

            if type(label) == "string" and label:match("%S") and type(callback) == "function" then
                actionLabel = string.sub(label, 1, 16)
                actionCallback = callback
            else
                libWarn("[MoonLib] announcement action expects { Label = string, Callback = function } - ignored")
            end
        elseif action ~= nil then
            libWarn("[MoonLib] announcement action expects a table { Label = ..., Callback = ... } - ignored")
        end

        local actionWidth = actionLabel and math.clamp(28 + #actionLabel * 7, 56, 148) or 0

        local resolvedTitle = title

        if resolvedTitle == nil or resolvedTitle == "" then
            resolvedTitle = defaultStateTitle(normalizedState)
        end

        local messageText = tostring(message or "")
        local signature = normalizedState .. "\n" .. tostring(resolvedTitle) .. "\n" .. messageText
        local coalesceNow = os.clock()
        local createdAt = coalesceNow

        for i = #recentToasts, 1, -1 do
            if coalesceNow - recentToasts[i].at > 4 then
                table.remove(recentToasts, i)
            end
        end

        local coalescedInto = nil

        for _, entry in ipairs(recentToasts) do
            if entry.signature == signature and entry.toast and entry.toast.Parent then
                coalescedInto = entry
                break
            end
        end

        if coalescedInto then
            -- Same state + title + message fired again while the live
            -- toast is still up: bump the counter, don't stack a new one.
            coalescedInto.count = coalescedInto.count + 1
            coalescedInto.at = coalesceNow

            pcall(function()
                if coalescedInto.messageLabel then
                    coalescedInto.messageLabel.Text = messageText .. " ×" .. coalescedInto.count
                end
            end)

            return coalescedInto.toast
        end

        toastOrder = toastOrder + 1

        local toast = create("Frame", {
            Name = "Announcement_" .. toastOrder,
            Parent = ToastContainer,
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 0.02,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 76),
            LayoutOrder = toastOrder,
            ClipsDescendants = true,
            ZIndex = 500,
        })

        addCorner(toast, 12)
        local stroke = addStroke(toast, accent, 2, 0.05)


        -- Body sounds (ClickSound fires when the toast body is
        -- pressed, Hover/Unhover on enter/leave). Options come from
        -- the announce call (table form or trailing argument).
        if type(toastOptions) == "table" then
            local bodyOptions = toastOptions

            if bodyOptions.ClickSound ~= nil or bodyOptions.HoverSound ~= nil
                or bodyOptions.UnhoverSound ~= nil or bodyOptions.Tooltip ~= nil then
                local toastBodyObject = {}
                attachElementOptions(toastBodyObject, toast, toast, nil, bodyOptions)
            end
        end

        local iconCircle = create("Frame", {
            Name = "IconCircle",
            Parent = toast,
            BackgroundColor3 = accent,
            BackgroundTransparency = 0.82,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 12, 0, 15),
            Size = UDim2.new(0, 44, 0, 44),
            ZIndex = 501,
        })

        addCorner(iconCircle, 22)

        if resolvedIcon then
            create("ImageLabel", {
                Name = "IconImage",
                Parent = iconCircle,
                BackgroundTransparency = 1,
                Position = UDim2.new(0.5, -13, 0.5, -13),
                Size = UDim2.new(0, 26, 0, 26),
                ScaleType = Enum.ScaleType.Fit,
                Image = resolvedIcon,
                ImageColor3 = accent,
                ZIndex = 502,
            })
        else
            create("TextLabel", {
                Name = "IconGlyph",
                Parent = iconCircle,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = stateGlyph(normalizedState),
                TextColor3 = accent,
                TextSize = 20,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 502,
            })
        end

        addStroke(iconCircle, accent, 1, 0.25)

        local toastTitleLabel = create("TextLabel", {
            Name = "Title",
            Parent = toast,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 68, 0, 11),
            Size = UDim2.new(1, -110 - actionWidth, 0, 19),
            Font = Enum.Font.GothamBold,
            Text = tostring(resolvedTitle),
            TextColor3 = textColorFor(Theme.Card),
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 501,
        })

        local messageHolder = create("Frame", {
            Name = "MessageHolder",
            Parent = toast,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 68, 0, 31),
            Size = UDim2.new(1, -112 - actionWidth, 0, 32),
            ClipsDescendants = true,
            ZIndex = 501,
        })

        local messageLabel = create("TextLabel", {
            Name = "Message",
            Parent = messageHolder,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Font = Enum.Font.Gotham,
            Text = messageText,
            TextColor3 = textColorFor(Theme.Card),
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 501,
        })

        registerDynamicRefresher(function()
            if toast.Parent == nil then
                return false
            end

            local toastTextColor = textColorFor(Theme.Card)
            toastTitleLabel.TextColor3 = toastTextColor
            messageLabel.TextColor3 = toastTextColor
            return true
        end)

        local close = create("TextButton", {
            Name = "Dismiss",
            Parent = toast,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -32, 0, 8),
            Size = UDim2.new(0, 24, 0, 24),
            Font = Enum.Font.GothamBold,
            Text = "×",
            TextColor3 = Theme.MutedText,
            TextSize = 17,
            AutoButtonColor = false,
            ZIndex = 502,
        })

        local toastCloseHover = trackHover(close, function(hovered)
            close.TextColor3 = hovered and Theme.Text or Theme.MutedText
        end)

        close.MouseEnter:Connect(function()
            toastCloseHover.hovered = true
            makeTween(close, 0.12, { TextColor3 = Theme.Text })
        end)

        close.MouseLeave:Connect(function()
            toastCloseHover.hovered = false
            makeTween(close, 0.12, { TextColor3 = Theme.MutedText })
        end)

        local progress

        if duration > 0 then
            progress = create("Frame", {
                Name = "Progress",
                Parent = toast,
                BackgroundColor3 = accent,
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 14, 1, -3),
                Size = UDim2.new(1, -28, 0, 3),
                ZIndex = 502,
            })

            addCorner(progress, 2)
            makeTween(progress, duration, { Size = UDim2.new(0, 0, 0, 3) })
        end

        -- Optional action pill, stacked under the dismiss button.
        if actionLabel then
            local actionButton = create("TextButton", {
                Name = "Action",
                Parent = toast,
                BackgroundColor3 = accent,
                BackgroundTransparency = 0.12,
                BorderSizePixel = 0,
                Position = UDim2.new(1, -12 - actionWidth, 0, 38),
                Size = UDim2.new(0, actionWidth, 0, 22),
                Font = Enum.Font.GothamBold,
                Text = actionLabel,
                TextColor3 = textColorFor(accent),
                TextSize = 11,
                AutoButtonColor = false,
                ZIndex = 502,
            })

            addCorner(actionButton, 11)

            local function dismissLatched()
                local latched = true

                pcall(function()
                    latched = toast:GetAttribute("MoonDismiss") == true
                end)

                return latched
            end

            local actionHover = trackHover(actionButton, function(hovered)
                if dismissLatched() then
                    return
                end

                actionButton.BackgroundTransparency = hovered and 0 or 0.12
            end)

            actionButton.MouseEnter:Connect(function()
                if dismissLatched() then
                    actionHover.hovered = false
                    return
                end

                actionHover.hovered = true
                makeTween(actionButton, 0.12, { BackgroundTransparency = 0 })
            end)

            actionButton.MouseLeave:Connect(function()
                if dismissLatched() then
                    return
                end

                actionHover.hovered = false
                makeTween(actionButton, 0.12, { BackgroundTransparency = 0.12 })
            end)

            actionButton.MouseButton1Click:Connect(function()
                pcall(actionCallback)
                dismissToast(toast, stroke, progress)
            end)
        end

        close.MouseButton1Click:Connect(function()
            dismissToast(toast, stroke, progress)
        end)

        if duration > 0 then
            task.delay(duration, function()
                -- Wall-clock floor: some runtimes (the smoke mock) fire
                -- timers synchronously; Roblox fires them no earlier.
                if os.clock() - createdAt >= duration - 0.5 then
                    dismissToast(toast, stroke, progress)
                end
            end)
        end

        -- Explicit caller-chosen custom accents stay exactly as made.
        if normalizedState == "Custom" and typeof(customColor) == "Color3" then
            pinCustomAccent(toast, accent)
        end

        recentToasts[#recentToasts + 1] = {
            signature = signature,
            count = 1,
            toast = toast,
            messageLabel = messageLabel,
            at = os.clock(),
        }

        if #recentToasts > 16 then
            table.remove(recentToasts, 1)
        end

        -- One-off Sound on the call wins over the per-type default;
        -- false silences this one.
        local showSound = announceSounds[normalizedState]

        if type(toastOptions) == "table" and toastOptions.Sound ~= nil then
            if toastOptions.Sound == false then
                showSound = nil
            else
                showSound = toastOptions.Sound
            end
        end

        playSound(showSound)

        return toast
    end

    -- =================================================
    --  Tab creation
    -- =================================================

    function Window:CreateTab(name, image, order)
        local tabName = tostring(name or "Tab")
        local removeIcon = type(image) == "number" and tonumber(image) == -1
        local normalizedImage = not removeIcon and normalizeImage(image) or nil

        local record = {}
        local Tab = {}

        local TabButton = create("TextButton", {
            Name = tabName .. "Tab",
            Parent = NavContainer,
            BackgroundColor3 = Theme.Sidebar,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, -4, 0, 38),
            Font = Enum.Font.Gotham,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = order or 0,
            ZIndex = 5,
        })

        addCorner(TabButton, 9)
        local tabStrokeRef = addStroke(TabButton, tabStroke.Color, tabStroke.Thickness, tabStroke.Transparency)
        table.insert(tabStrokeRefs, tabStrokeRef)

        local iconObject

        if removeIcon then
            iconObject = nil
        else
            iconObject = buildIcon(
                TabButton,
                normalizedImage,
                UDim2.new(0, 20, 0, 20),
                UDim2.new(0, 12, 0.5, -10),
                7,
                Theme.MutedText
            )

            if not iconObject then
                iconObject = create("TextLabel", {
                    Name = "Icon",
                    Parent = TabButton,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 12, 0.5, -10),
                    Size = UDim2.new(0, 20, 0, 20),
                    Font = Enum.Font.GothamBold,
                    Text = string.upper(string.sub(tabName, 1, 1)),
                    TextColor3 = Theme.MutedText,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    ZIndex = 7,
                })
            end
        end

        -- Rail-mode letter fallback for icon-less tabs (hidden
        -- otherwise; "no icon" is preserved while expanded). Lazily
        -- created so Tab:SetTabIcon(-1) can add one later.
        local RailLetter = nil
        local collapseRef = nil

        local function ensureRailLetter()
            if RailLetter then
                return RailLetter
            end

            RailLetter = create("TextLabel", {
                Name = "RailLetter",
                Parent = TabButton,
                BackgroundTransparency = 1,
                Position = UDim2.new(0.5, -10, 0.5, -10),
                Size = UDim2.new(0, 20, 0, 20),
                Font = Enum.Font.GothamBold,
                Text = string.upper(string.sub(tabName, 1, 1)),
                TextColor3 = Theme.MutedText,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 7,
                Visible = false,
            })

            if collapseRef then
                collapseRef.railLetter = RailLetter
            end

            return RailLetter
        end

        if iconObject == nil then
            ensureRailLetter()
        end

        local TabTitle = create("TextLabel", {
            Name = "TabTitle",
            Parent = TabButton,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, iconObject and 42 or 12, 0, 0),
            Size = UDim2.new(1, iconObject and -52 or -22, 1, 0),
            Font = Enum.Font.GothamBold,
            Text = tabName,
            TextColor3 = Theme.SecondaryText,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
        })

        -- Tab badge: number count (caps at "9+", hidden at 0/nil),
        -- asset-like string -> round image badge, anything else ->
        -- small text pill (max 8 chars).
        local badgeFrame = create("Frame", {
            Name = "Badge",
            Parent = TabButton,
            BackgroundColor3 = Theme.BadgeColor,
            ThemeKey = "BadgeColor",
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -3, 0.5, 0),
            Size = UDim2.new(0, 18, 0, 18),
            Visible = false,
            ZIndex = 8,
        })

        addCorner(badgeFrame, 9)

        local badgeText = create("TextLabel", {
            Name = "BadgeText",
            Parent = badgeFrame,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Font = Enum.Font.Gotham,
            Text = "1",
            TextColor3 = Theme.BadgeTextColor,
            ThemeKey = "BadgeTextColor",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 9,
        })

        local badgeImage = create("ImageLabel", {
            Name = "BadgeImage",
            Parent = badgeFrame,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Image = "",
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 9,
            Visible = false,
        })

        addCorner(badgeImage, 9)

        -- Renders record.Badge in the right mode for the current
        -- sidebar state (expanded pill/count vs collapsed corner dot).
        -- Also used by Window:SetSidebarCollapsed to re-style live.
        collapseRef = {
            button = TabButton,
            icon = iconObject,
            railLetter = RailLetter,
            title = TabTitle,
            updateBadge = function()
                return record.UpdateBadge()
            end,
        }
        table.insert(sidebarCollapseRefs, collapseRef)

        function record.UpdateBadge()
            local value = record.Badge

            if value == nil or value == 0 then
                badgeFrame.Visible = false
                return true
            end

            badgeFrame.Visible = true

            -- Collapsed rail: every badge collapses to a small
            -- corner dot (no count/text/image), same information
            -- density as the toggle dot on the sidebar edge.
            if sidebarCollapsed then
                badgeFrame.AnchorPoint = Vector2.new(1, 0)
                badgeFrame.Position = UDim2.new(1, -2, 0, 2)
                badgeFrame.Size = UDim2.new(0, 12, 0, 12)
                badgeText.Visible = false
                badgeImage.Visible = false
                return true
            end

            badgeFrame.AnchorPoint = Vector2.new(1, 0.5)
            badgeFrame.Position = UDim2.new(1, -3, 0.5, 0)

            if type(value) == "number" then
                local n = math.floor(tonumber(value) or 0)

                if n <= 0 then
                    badgeFrame.Visible = false
                    return true
                end

                badgeFrame.Size = UDim2.new(0, 18, 0, 18)
                badgeText.Visible = true
                badgeImage.Visible = false
                badgeText.Text = n > 9 and "9+" or tostring(n)
                return true
            end

            local image = normalizeImage(value)

            if isAssetLike(image) then
                badgeFrame.Size = UDim2.new(0, 18, 0, 18)
                badgeText.Visible = false
                badgeImage.Visible = true
                badgeImage.Image = image
                return true
            end

            local text = tostring(value):sub(1, 8)
            badgeFrame.Size = UDim2.new(0, math.max(18, 12 + #text * 7), 0, 18)
            badgeText.Visible = true
            badgeImage.Visible = false
            badgeText.Text = text
            return true
        end

        function Tab:SetBadge(value)
            if value == nil then
                record.Badge = nil
                return record.UpdateBadge()
            end

            if type(value) == "number" then
                local n = value

                if n ~= n or n < 0 then
                    n = 0
                end

                n = math.floor(n)
                record.Badge = n > 0 and n or nil
                return record.UpdateBadge()
            end

            if type(value) == "string" then
                if value == "" then
                    record.Badge = nil
                    return record.UpdateBadge()
                end

                if value:match("^%d+$") then
                    local n = tonumber(value)
                    record.Badge = (n ~= nil and n > 0) and n or nil
                    return record.UpdateBadge()
                end

                local image = normalizeImage(value)

                if isAssetLike(image) then
                    record.Badge = image
                    return record.UpdateBadge()
                end

                record.Badge = value:sub(1, 8)
                return record.UpdateBadge()
            end

            return false
        end

        function Tab:GetBadge()
            return record.Badge
        end


        local Page = create("ScrollingFrame", {
            Name = tabName .. "Page",
            Parent = ContentArea,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, HEADER_HEIGHT + 12),
            Size = UDim2.new(1, 0, 1, -(HEADER_HEIGHT + 26)),
            ScrollBarThickness = 3,
            -- Inset the canvas by the scrollbar gutter while it is
            -- visible, so content never renders under the thumb.
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
            ScrollBarImageColor3 = Theme.Blue,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            ClipsDescendants = true,
            ZIndex = 5,
        })

        create("UIPadding", {
            Parent = Page,
            PaddingTop = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 4),
        })

        local PageLayout = create("UIListLayout", {
            Parent = Page,
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 9),
        })

        -- Normally Roblox sizes this canvas automatically. These signals
        -- also maintain the manual Drop-In fallback when elements are
        -- removed, hidden, resized, or added after the transition.
        local pageChildSignals = {}
        local function watchPageChild(child)
            if not child:IsA("GuiObject") or pageChildSignals[child] then return end
            pageChildSignals[child] = {
                child:GetPropertyChangedSignal("Size"):Connect(function() updateCanvas(Page, PageLayout) end),
                child:GetPropertyChangedSignal("Visible"):Connect(function() updateCanvas(Page, PageLayout) end),
            }
        end
        table.insert(connections, Page.ChildAdded:Connect(function(child)
            watchPageChild(child)
            updateCanvas(Page, PageLayout)
        end))
        table.insert(connections, Page.ChildRemoved:Connect(function(child)
            local signals = pageChildSignals[child]
            if signals then
                for _, signal in ipairs(signals) do signal:Disconnect() end
                pageChildSignals[child] = nil
            end
            updateCanvas(Page, PageLayout)
        end))
        table.insert(connections, PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            updateCanvas(Page, PageLayout)
        end))

        record.Name = tabName
        record.Image = removeIcon and -1 or normalizedImage
        record.Subtitle = ""
        record.Button = TabButton
        record.Page = Page
        record.Layout = PageLayout

        table.insert(tabs, record)

        local tabHover = trackHover(TabButton, function(hovered)
            if currentTab == record then
                return
            end

            if hovered then
                TabButton.BackgroundTransparency = 0
                TabButton.BackgroundColor3 = Theme.CardHover
            else
                TabButton.BackgroundTransparency = 1
                TabButton.BackgroundColor3 = Theme.Sidebar
            end
        end)

        TabButton.MouseEnter:Connect(function()
            tabHover.hovered = true
            if currentTab ~= record then
                makeTween(TabButton, 0.14, {
                    BackgroundTransparency = 0,
                    BackgroundColor3 = Theme.CardHover,
                })
            end
        end)

        TabButton.MouseLeave:Connect(function()
            tabHover.hovered = false
            if currentTab ~= record then
                makeTween(TabButton, 0.14, {
                    BackgroundTransparency = 1,
                })
            end
        end)

        TabButton.MouseButton1Click:Connect(function()
            selectTab(record)
        end)

        if not currentTab then
            selectTab(record)
        end

        function Tab:SetTabIcon(newImage)
            local removeIcon = type(newImage) == "number" and tonumber(newImage) == -1
            local newNormalized = not removeIcon and normalizeImage(newImage) or nil

            record.Image = removeIcon and -1 or newNormalized

            if iconObject and iconObject.Parent then
                iconObject:Destroy()
                iconObject = nil
            end

            if collapseRef then
                collapseRef.icon = nil
            end

            if removeIcon then
                ensureRailLetter()

                TabTitle.Position = UDim2.new(0, 12, 0, 0)
                TabTitle.Size = UDim2.new(1, -22, 1, 0)

                if sidebarCollapsed then
                    TabTitle.Visible = false

                    if RailLetter then
                        RailLetter.Visible = true
                    end
                else
                    TabTitle.Visible = true
                end

                return true
            end

            local rebuilt = buildIcon(
                TabButton,
                newNormalized,
                UDim2.new(0, 20, 0, 20),
                UDim2.new(0, 12, 0.5, -10),
                7,
                (currentTab == record and Theme.BlueLight) or Theme.MutedText
            )

            if rebuilt then
                iconObject = rebuilt
            else
                iconObject = create("TextLabel", {
                    Name = "Icon",
                    Parent = TabButton,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 12, 0.5, -10),
                    Size = UDim2.new(0, 20, 0, 20),
                    Font = Enum.Font.GothamBold,
                    Text = string.upper(string.sub(tabName, 1, 1)),
                    TextColor3 = (currentTab == record and Theme.BlueLight) or Theme.MutedText,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    ZIndex = 7,
                })
            end

            if collapseRef then
                collapseRef.icon = iconObject
            end

            if RailLetter then
                RailLetter.Visible = false
            end

            if sidebarCollapsed then
                TabTitle.Visible = false
                iconObject.Position = UDim2.new(0.5, -10, 0.5, -10)
            else
                TabTitle.Visible = true
            end

            TabTitle.Position = UDim2.new(0, 42, 0, 0)
            TabTitle.Size = UDim2.new(1, -52, 1, 0)

            return true
        end

        function Tab:GetTabIcon()
            return record.Image
        end

        function Tab:SetSubtitle(subtitle)
            record.Subtitle = tostring(subtitle or "")

            if currentTab == record then
                PageSubtitle.Text = record.Subtitle ~= "" and record.Subtitle or defaultSubtitle
            end

            return true
        end

        function Tab:GetSubtitle()
            return record.Subtitle
        end

        -- ===== Modal shell (shared by the color picker and the keybind recorder) =====
        -- A dimmed full-window overlay parented to MainFrame with a
        -- centered panel. Backdrop click, the × button and Escape all
        -- DISMISS via shell.OnDismiss -- every element wires that to its
        -- "revert to the state the modal was opened with" logic, so
        -- closing never silently commits. Shell.Close() alone is what
        -- the explicit Done/Save buttons call after applying.
        local function createModalShell(name, titleText, width, height, options)
            options = options or {}
            local backdropDismiss = options.BackdropDismiss ~= false
            local escapeDismiss = options.EscapeDismiss ~= false
            local showCloseButton = options.CloseButton ~= false
            local overlay = create("TextButton", {
                Name = name .. "Overlay",
                Parent = MainFrame,
                BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                BackgroundTransparency = 0.45,
                BorderSizePixel = 0,
                Text = "",
                TextTransparency = 1,
                AutoButtonColor = false,
                Size = UDim2.new(1, 0, 1, 0),
                Visible = false,
                ZIndex = 120,
            })

            local panel = create("Frame", {
                Name = name .. "Panel",
                Parent = overlay,
                BackgroundColor3 = Theme.Panel,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.new(0, width, 0, height),
                ClipsDescendants = true,
                ZIndex = 121,
            })
            addCorner(panel, 12)
            addStroke(panel, Theme.ElementStroke, 1, 0.25)

            create("TextLabel", {
                Name = "Title",
                Parent = panel,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 10),
                Size = UDim2.new(1, -64, 0, 26),
                Font = Enum.Font.GothamBold,
                Text = titleText,
                TextColor3 = Theme.Text,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 122,
            })

            local CloseButton = create("TextButton", {
                Name = "Close",
                Parent = panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 8),
                Size = UDim2.new(0, 30, 0, 30),
                Font = Enum.Font.GothamBold,
                Text = "×",
                TextColor3 = Theme.Text,
                TextSize = 18,
                AutoButtonColor = false,
                ZIndex = 122,
            })
            addCorner(CloseButton, 8)
            trackSecondarySurface(CloseButton)

            if not showCloseButton then
                CloseButton.Visible = false
            end

            local shell = {
                Overlay = overlay,
                Panel = panel,
                CloseButton = CloseButton,
                -- Set by the element; takes no arguments.
                OnDismiss = nil,
                -- Set by the element; called with (visible: bool) on
                -- every open/close (used to force-end drags).
                OnVisibility = nil,
            }
            local isOpen = false

            function shell.IsOpen()
                return isOpen
            end

            function shell.Open()
                if isOpen then
                    return
                end

                isOpen = true
                overlay.Visible = true

                if shell.OnVisibility then
                    pcall(shell.OnVisibility, true)
                end
            end

            function shell.Close()
                if not isOpen then
                    return
                end

                isOpen = false
                overlay.Visible = false

                if shell.OnVisibility then
                    pcall(shell.OnVisibility, false)
                end
            end

            local function dismiss()
                if shell.OnDismiss then
                    pcall(shell.OnDismiss)
                else
                    shell.Close()
                end
            end

            if backdropDismiss then
                overlay.MouseButton1Click:Connect(dismiss)
            end

            if showCloseButton then
                CloseButton.MouseButton1Click:Connect(dismiss)
            end

            -- One persistent Escape listener per shell, gated on isOpen.
            if escapeDismiss then
                UserInputService.InputBegan:Connect(function(input, gameProcessed)
                    if not isOpen or gameProcessed == true then
                        return
                    end

                    local keyCode = input and input.KeyCode

                    if keyCode and tostring(keyCode.Name) == "Escape" then
                        dismiss()
                    end
                end)
            end

            return shell
        end

        local function finish(instance)
            updateCanvas(Page, PageLayout)
            return instance
        end

        function Tab:CreateLabel(text, itemOrder, color, options)
            local Label = create("TextLabel", {
                Name = "Label",
                Parent = Page,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -8, 0, 26),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = color or Theme.SecondaryText,
                TextSize = 16,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            finish(Label)

            return makeElementHandle(Label, options)
        end

        function Tab:CreateHeader(headerText, subtitle, itemOrder, options)
            local Header = create("Frame", {
                Name = "SectionHeader",
                Parent = Page,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -8, 0, subtitle and subtitle ~= "" and 46 or 26),
                BorderSizePixel = 0,
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            create("TextLabel", {
                Name = "Title",
                Parent = Header,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 2, 0, 0),
                Size = UDim2.new(1, -4, 0, 22),
                Font = Enum.Font.GothamBold,
                Text = string.upper(tostring(headerText)),
                TextColor3 = Theme.MutedText,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 8,
            })

            if subtitle and subtitle ~= "" then
                create("TextLabel", {
                    Name = "Subtitle",
                    Parent = Header,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 2, 0, 20),
                    Size = UDim2.new(1, -4, 0, 20),
                    Font = Enum.Font.Gotham,
                    Text = tostring(subtitle),
                    TextColor3 = Theme.SecondaryText,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 8,
                })
            end

            finish(Header)

            return makeElementHandle(Header, options)
        end

        function Tab:CreateInfoCard(cardTitle, description, accentColor, itemOrder, options)
            local accent = accentColor or Theme.Blue

            local Card = create("Frame", {
                Name = tostring(cardTitle) .. "InfoCard",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 70),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
                ClipsDescendants = true,
            })

            addCorner(Card, 10)
            addStroke(Card, Theme.ElementStroke, 1, 0.35)

            local CardAccentCanvas = create("CanvasGroup", {
                Name = "AccentCanvas",
                Parent = Card,
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                ClipsDescendants = true,
            })

            addCorner(CardAccentCanvas, 10)

            -- The canvas clips the accent to the card's rounded outline,
            -- while the title and description remain outside the group.
            create("Frame", {
                Name = "Accent",
                Parent = CardAccentCanvas,
                BackgroundColor3 = accent,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(0, 4, 1, 0),
                ZIndex = 8,
            })

            create("TextLabel", {
                Name = "Title",
                Parent = Card,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 8),
                Size = UDim2.new(1, -30, 0, 25),
                Font = Enum.Font.GothamBold,
                Text = tostring(cardTitle),
                TextColor3 = Theme.Text,
                TextSize = 16,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 8,
            })

            create("TextLabel", {
                Name = "Description",
                Parent = Card,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 36),
                Size = UDim2.new(1, -30, 0, 24),
                Font = Enum.Font.Gotham,
                Text = tostring(description or ""),
                TextColor3 = Theme.MutedText,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            finish(Card)

            return makeElementHandle(Card, options)
        end

        function Tab:CreateStatCard(statTitle, statValue, accentColor, itemOrder, options)
            local accent = accentColor or Theme.Blue

            local Card = create("Frame", {
                Name = tostring(statTitle) .. "StatCard",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 82),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Card, 10)
            addStroke(Card, Theme.ElementStroke, 1, 0.35)

            create("TextLabel", {
                Name = "Title",
                Parent = Card,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 14, 0, 8),
                Size = UDim2.new(1, -28, 0, 24),
                Font = Enum.Font.GothamBold,
                Text = tostring(statTitle),
                TextColor3 = Theme.SecondaryText,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 8,
            })

            create("TextLabel", {
                Name = "Value",
                Parent = Card,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 14, 0, 30),
                Size = UDim2.new(1, -28, 0, 43),
                Font = Enum.Font.GothamBold,
                Text = tostring(statValue),
                TextColor3 = accent,
                TextSize = 30,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 8,
            })

            finish(Card)

            return makeElementHandle(Card, options, nil, nil, "Value")
        end

        function Tab:CreateButton(text, callback, customColor, itemOrder, options)
            local baseColor = customColor or Theme.Card
            local textColor = textColorFor(baseColor)

            local Button = create("TextButton", {
                Name = tostring(text) .. "Button",
                Parent = Page,
                BackgroundColor3 = baseColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 44),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = textColor,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Center,
                AutoButtonColor = false,
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Button, 9)
            addStroke(
                Button,
                customColor or Theme.ElementStroke,
                1,
                customColor and 0.18 or 0.35
            )

            local buttonHandle = makeElementHandle(Button, options)

            local buttonHover = trackHover(Button, function(hovered)
                if hovered then
                    Button.BackgroundColor3 = hoverColorFor(customColor or Theme.Card)
                else
                    Button.BackgroundColor3 = customColor or Theme.Card
                end
            end)

            Button.MouseEnter:Connect(function()
                buttonHover.hovered = true
                makeTween(Button, 0.14, {
                    BackgroundColor3 = hoverColorFor(customColor or Theme.Card),
                })
            end)

            Button.MouseLeave:Connect(function()
                buttonHover.hovered = false
                makeTween(Button, 0.14, {
                    BackgroundColor3 = customColor or Theme.Card,
                })
            end)


            Button.MouseButton1Click:Connect(gatedCallback(buttonHandle, callback))

            finish(Button)

            return buttonHandle
        end

        function Tab:CreateDangerButton(text, callback, itemOrder, options)
            -- Two-step confirmation for destructive actions: the first
            -- click ARMS the button (red, "click again to confirm");
            -- the second click within 3 seconds fires for real. A
            -- timeout or a successful fire disarms it.
            local originalText = tostring(text)
            local armed = false
            local hovered = false
            local armToken = 0
            local armedAt = 0

            local Button = create("TextButton", {
                Name = originalText .. "DangerButton",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 44),
                Font = Enum.Font.GothamBold,
                Text = originalText,
                TextColor3 = textColorFor(Theme.Card),
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Center,
                AutoButtonColor = false,
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Button, 9)
            addStroke(Button, Theme.Red, 1, 0.5)

            local dangerStroke = Button:FindFirstChildOfClass("UIStroke")

            local function visual()
                if armed then
                    Button.BackgroundColor3 = Theme.Red
                    Button.TextColor3 = textColorFor(Theme.Red)
                    Button.Text = "Click again to confirm"

                    if dangerStroke then
                        dangerStroke.Transparency = 0.05
                    end
                else
                    Button.BackgroundColor3 = hovered and hoverColorFor(Theme.Card) or Theme.Card
                    Button.TextColor3 = textColorFor(Theme.Card)
                    Button.Text = originalText

                    if dangerStroke then
                        dangerStroke.Transparency = hovered and 0.2 or 0.5
                    end
                end
            end

            local function setArmed(state)
                armed = state
                armToken = armToken + 1
                visual()

                if armed then
                    armedAt = os.clock()
                    local token = armToken

                    task.delay(3, function()
                        -- Clock check as well as the token so an early
                        -- timer fire can never disarm a fresh arm.
                        if armed and token == armToken and os.clock() - armedAt >= 2.5 then
                            setArmed(false)
                        end
                    end)
                end
            end

            local dangerHandle = makeElementHandle(Button, options)

            Button.MouseEnter:Connect(function()
                hovered = true
                visual()
            end)
            Button.MouseLeave:Connect(function()
                hovered = false
                visual()
            end)
            Button.MouseButton1Click:Connect(gatedCallback(dangerHandle, function()
                if armed then
                    setArmed(false)

                    if callback then
                        pcallCallback(callback)
                    end
                else
                    setArmed(true)
                end
            end))

            finish(Button)

            return dangerHandle
        end

        function Tab:CreateProgress(title, subtitle, itemOrder, customColor, lifetime, options)
            -- Labeled async status row with an animated bar. Drive it
            -- from your own code:
            --   :SetValue(0-1)        determinate (tweened fill)
            --   :SetIndeterminate(t)  unbounded tasks (shimmer sweep)
            --   :SetSubtitle(s)       update the helper text
            --   :GetValue()           current 0-1 value
            --   :Done(finalText?)     full bar, success green
            --   :Destroy()            force-remove this row right now
            --   lifetime (param)      seconds until the row removes
            --                         itself; 0/nil = stays until
            --                         you destroy it (Done does not remove it)
            local accent = customColor or Theme.Blue
            local lifetimeSeconds = tonumber(lifetime) or 0
            local lifetimeCreatedAt = os.clock()
            local destroyed = false
            local indeterminate = false
            local pulseElapsed = 0
            local heartbeatConn = nil
            local value = 0

            local Progress = create("Frame", {
                Name = tostring(title) .. "Progress",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 64),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Progress, 9)
            addStroke(Progress, customColor or Theme.ElementStroke, 1, customColor and 0.18 or 0.35)

            create("TextLabel", {
                Name = "Title",
                Parent = Progress,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 14, 0, 8),
                Size = UDim2.new(1, -28, 0, 20),
                Font = Enum.Font.GothamBold,
                Text = tostring(title),
                TextColor3 = textColorFor(Theme.Card),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local SubLabel = create("TextLabel", {
                Name = "Subtitle",
                Parent = Progress,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 14, 0, 29),
                Size = UDim2.new(1, -28, 0, 15),
                Font = Enum.Font.Gotham,
                Text = tostring(subtitle or ""),
                TextColor3 = Theme.SecondaryText,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local Rail = create("Frame", {
                Name = "BarRail",
                Parent = Progress,
                BackgroundColor3 = Theme.PanelLight,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 14, 1, -12),
                Size = UDim2.new(1, -28, 0, 5),
                ClipsDescendants = true,
                ZIndex = 8,
            })

            addCorner(Rail, 2)

            local Fill = create("Frame", {
                Name = "BarFill",
                Parent = Rail,
                BackgroundColor3 = accent,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(0, 0, 1, 0),
                ZIndex = 9,
            })

            addCorner(Fill, 2)

            local RunService = nil

            pcall(function()
                if game and game.GetService then
                    RunService = game:GetService("RunService")
                end
            end)

            local function stopPulse()
                local conn = heartbeatConn
                heartbeatConn = nil

                if conn then
                    pcall(function()
                        conn:Disconnect()
                    end)
                end
            end

            local function resetFill()
                stopPulse()

                pcall(function()
                    Fill.Position = UDim2.new(0, 0, 0, 0)
                end)
            end

            local function fadeOutAndDestroy()
                destroyed = true
                indeterminate = false
                stopPulse()

                pcall(function()
                    makeTween(Progress, 0.22, { BackgroundTransparency = 1 })

                    for _, descendant in ipairs(Progress:GetDescendants()) do
                        if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
                            makeTween(descendant, 0.2, { TextTransparency = 1 })
                            makeTween(descendant, 0.2, { BackgroundTransparency = 1 })
                        elseif descendant:IsA("UIStroke") then
                            makeTween(descendant, 0.2, { Transparency = 1 })
                        elseif descendant:IsA("Frame") then
                            makeTween(descendant, 0.2, { BackgroundTransparency = 1 })
                        end
                    end
                end)

                task.delay(0.25, function()
                    pcall(function()
                        Progress:Destroy()
                    end)
                end)
            end

            local ProgressObj = { Frame = Progress }

            function ProgressObj:SetValue(v)
                value = math.min(math.max(tonumber(v) or 0, 0), 1)
                indeterminate = false
                resetFill()

                pcall(function()
                    makeTween(Fill, 0.18, { Size = UDim2.new(value, 0, 1, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                end)

                return value
            end

            function ProgressObj:SetSubtitle(text)
                pcall(function()
                    SubLabel.Text = tostring(text or "")
                end)

                return true
            end

            function ProgressObj:GetValue()
                return value
            end

            function ProgressObj:SetIndeterminate(state)
                indeterminate = state == true

                if indeterminate then
                    resetFill()
                    pulseElapsed = 0

                    pcall(function()
                        Fill.Size = UDim2.new(0.3, 0, 1, 0)
                    end)

                    if RunService and RunService.Heartbeat then
                        pcall(function()
                            heartbeatConn = RunService.Heartbeat:Connect(function(dt)
                                if destroyed or not indeterminate then
                                    stopPulse()
                                    return
                                end

                                pulseElapsed = pulseElapsed + (tonumber(dt) or 0.016)
                                -- 1.4s triangle sweep of a 0.3-wide shimmer
                                -- across the rail.
                                local span = (math.sin(pulseElapsed * (2 * math.pi / 1.4) - math.pi / 2) + 1) / 2
                                local x = -0.3 + span * 1.3

                                pcall(function()
                                    Fill.Position = UDim2.new(x, 0, 0, 0)
                                end)
                            end)
                        end)
                    end
                else
                    resetFill()

                    pcall(function()
                        makeTween(Fill, 0.18, { Size = UDim2.new(value, 0, 1, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                    end)
                end

                return indeterminate
            end

            function ProgressObj:Done(finalText)
                value = 1
                indeterminate = false
                resetFill()

                pcall(function()
                    makeTween(Fill, 0.25, {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = stateColor("Success"),
                    }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                end)

                if finalText ~= nil then
                    self:SetSubtitle(finalText)
                end

                return true
            end

            function ProgressObj:Destroy()
                destroyed = true
                indeterminate = false
                stopPulse()

                pcall(function()
                    Progress:Destroy()
                end)

                return true
            end

            if lifetimeSeconds > 0 then
                task.delay(lifetimeSeconds, function()
                    -- Wall-clock floor: runtimes that fire timers
                    -- synchronously must not nuke fresh rows.
                    if not destroyed and os.clock() - lifetimeCreatedAt >= lifetimeSeconds - 0.5 then
                        fadeOutAndDestroy()
                    end
                end)
            end

            attachElementOptions(ProgressObj, Progress, Progress, nil, options)

            finish(Progress)

            return ProgressObj
        end

        function Tab:CreateToggle(text, default, callback, itemOrder, customColor, options)
            local toggled = default == true
            local baseColor = customColor or Theme.Card

            local ToggleFrame = create("Frame", {
                Name = tostring(text) .. "Toggle",
                Parent = Page,
                BackgroundColor3 = baseColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 48),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(ToggleFrame, 9)
            addStroke(
                ToggleFrame,
                customColor or Theme.ElementStroke,
                1,
                customColor and 0.18 or 0.35
            )

            create("TextLabel", {
                Name = "Title",
                Parent = ToggleFrame,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 0),
                Size = UDim2.new(1, -95, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = textColorFor(baseColor),
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local Switch = create("Frame", {
                Name = "Switch",
                Parent = ToggleFrame,
                BackgroundColor3 = Theme.PanelLight,
                BorderSizePixel = 0,
                Position = UDim2.new(1, -64, 0.5, -11),
                Size = UDim2.new(0, 46, 0, 22),
                ZIndex = 8,
            })

            addCorner(Switch, 20)

            local Knob = create("Frame", {
                Name = "Knob",
                Parent = Switch,
                BackgroundColor3 = Theme.Text,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 3, 0, 3),
                Size = UDim2.new(0, 16, 0, 16),
                ZIndex = 9,
            })

            addCorner(Knob, 20)

            local ClickRegion = create("TextButton", {
                Name = "ClickRegion",
                Parent = ToggleFrame,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1, 0),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 10,
            })

            local function updateToggle()
                -- Disabled (off) keeps the muted Secondary tint; enabled
                -- (on) switches to the live accent so the control follows
                -- the primary color like everything else derived from it.
                makeTween(Switch, 0.13, {
                    BackgroundColor3 = toggled and Theme.Blue or Theme.Secondary,
                })

                makeTween(Knob, 0.13, {
                    Position = toggled and UDim2.new(1, -19, 0, 3) or UDim2.new(0, 3, 0, 3),
                })
            end

            updateToggle()

            registerDynamicRefresher(function()
                if ToggleFrame.Parent == nil then
                    return false
                end

                updateToggle()
                return true
            end)

            ClickRegion.MouseButton1Click:Connect(function()
                toggled = not toggled
                updateToggle()

                if callback then
                    pcallCallback(callback, toggled)
                end
            end)

            local ToggleObject = {
                Frame = ToggleFrame,
            }

            attachElementOptions(ToggleObject, ToggleFrame, ToggleFrame, { ClickRegion }, options)

            function ToggleObject:GetValue()
                return toggled
            end

            function ToggleObject:SetValue(value, callCallback)
                toggled = value == true
                updateToggle()

                if callCallback and callback then
                    pcallCallback(callback, toggled)
                end
            end

            function ToggleObject:Toggle()
                toggled = not toggled
                updateToggle()

                if callback then
                    pcallCallback(callback, toggled)
                end
            end

            function ToggleObject:Destroy()
                ToggleFrame:Destroy()
            end

            finish(ToggleFrame)

            return ToggleObject
        end

        function Tab:CreateSlider(text, defaultState, callback, defaultValue, minimum, maximum, itemOrder, customColor, options)
            local minValue = tonumber(minimum) or 0
            local maxValue = tonumber(maximum) or 100

            if maxValue < minValue then
                minValue, maxValue = maxValue, minValue
            end

            if maxValue == minValue then
                maxValue = minValue + 1
            end

            local toggled = defaultState == true
            local currentValue = tonumber(defaultValue) or minValue

            currentValue = math.clamp(currentValue, minValue, maxValue)

            local baseColor = customColor or Theme.Card

            local SliderFrame = create("Frame", {
                Name = tostring(text) .. "Slider",
                Parent = Page,
                BackgroundColor3 = baseColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 80),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(SliderFrame, 9)
            addStroke(
                SliderFrame,
                customColor or Theme.ElementStroke,
                1,
                customColor and 0.18 or 0.35
            )

            create("TextLabel", {
                Name = "Title",
                Parent = SliderFrame,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 7),
                Size = UDim2.new(1, -100, 0, 25),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = textColorFor(baseColor),
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local ValueDisplay = create("TextLabel", {
                Name = "Value",
                Parent = SliderFrame,
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -74, 0, 7),
                Size = UDim2.new(0, 58, 0, 25),
                Font = Enum.Font.GothamBold,
                Text = tostring(currentValue),
                TextColor3 = Theme.BlueLight,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 8,
            })

            local SliderBack = create("Frame", {
                Name = "SliderBack",
                Parent = SliderFrame,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 52),
                Size = UDim2.new(1, -32, 0, 7),
                ZIndex = 8,
            })

            addCorner(SliderBack, 8)

            local SliderFill = create("Frame", {
                Name = "Fill",
                Parent = SliderBack,
                BackgroundColor3 = Theme.Blue,
                BorderSizePixel = 0,
                Size = UDim2.new(0, 0, 1, 0),
                ZIndex = 9,
            })

            addCorner(SliderFill, 8)

            local SliderKnob = create("Frame", {
                Name = "Knob",
                Parent = SliderBack,
                BackgroundColor3 = Theme.Text,
                BorderSizePixel = 0,
                Size = UDim2.new(0, 16, 0, 16),
                ZIndex = 10,
            })

            addCorner(SliderKnob, 16)

            local function updateSliderVisual()
                local ratio = (currentValue - minValue) / (maxValue - minValue)

                SliderFill.Size = UDim2.new(ratio, 0, 1, 0)
                SliderKnob.Position = UDim2.new(ratio, -8, 0.5, -8)
                ValueDisplay.Text = tostring(currentValue)
            end

            updateSliderVisual()

            local sliderMoving = false
            local sliderMoveConnection
            local sliderEndConnection

            local function stopSlider()
                sliderMoving = false

                if sliderMoveConnection then
                    sliderMoveConnection:Disconnect()
                    sliderMoveConnection = nil
                end

                if sliderEndConnection then
                    sliderEndConnection:Disconnect()
                    sliderEndConnection = nil
                end
            end

            local function updateFromInput(input)
                if SliderBack.AbsoluteSize.X <= 0 then
                    return
                end

                local ratio = math.clamp(
                    (input.Position.X - SliderBack.AbsolutePosition.X) / SliderBack.AbsoluteSize.X,
                    0,
                    1
                )

                currentValue = math.floor(minValue + ((maxValue - minValue) * ratio))
                currentValue = math.clamp(currentValue, minValue, maxValue)

                updateSliderVisual()

                if callback then
                    pcallCallback(callback, toggled, currentValue)
                end
            end

            SliderBack.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1
                    and input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end

                stopSlider()

                sliderMoving = true
                updateFromInput(input)

                sliderMoveConnection =
                    UserInputService.InputChanged:Connect(function(changed)
                        if not sliderMoving then
                            return
                        end

                        if changed.UserInputType == Enum.UserInputType.MouseMovement
                            or changed.UserInputType == Enum.UserInputType.Touch then

                            updateFromInput(changed)
                        end
                    end)

                sliderEndConnection =
                    UserInputService.InputEnded:Connect(function(ended)
                        if ended.UserInputType == Enum.UserInputType.MouseButton1
                            or ended.UserInputType == Enum.UserInputType.Touch then

                            stopSlider()
                        end
                    end)
            end)

            local ToggleArea = create("TextButton", {
                Name = "ToggleArea",
                Parent = SliderFrame,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 0, 36),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 11,
            })

            ToggleArea.MouseButton1Click:Connect(function()
                toggled = not toggled

                if callback then
                    pcallCallback(callback, toggled, currentValue)
                end
            end)

            local SliderObject = {
                Frame = SliderFrame,
            }

            attachElementOptions(SliderObject, SliderFrame, SliderFrame, nil, options)

            function SliderObject:GetValue()
                return currentValue
            end

            function SliderObject:IsEnabled()
                return toggled
            end

            function SliderObject:SetValue(value, callCallback)
                currentValue = math.clamp(tonumber(value) or minValue, minValue, maxValue)

                updateSliderVisual()

                if callCallback and callback then
                    pcallCallback(callback, toggled, currentValue)
                end
            end

            function SliderObject:SetEnabled(value, callCallback)
                toggled = value == true

                if callCallback and callback then
                    pcallCallback(callback, toggled, currentValue)
                end
            end

            function SliderObject:Destroy()
                stopSlider()
                SliderFrame:Destroy()
            end

            finish(SliderFrame)

            return SliderObject
        end

        function Tab:CreateTextbox(text, placeholder, callback, itemOrder, customColor, defaultValue, options)
            local baseColor = customColor or Theme.Card

            local TextboxFrame = create("Frame", {
                Name = tostring(text) .. "Textbox",
                Parent = Page,
                BackgroundColor3 = baseColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 76),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(TextboxFrame, 9)
            addStroke(
                TextboxFrame,
                customColor or Theme.ElementStroke,
                1,
                customColor and 0.18 or 0.35
            )

            create("TextLabel", {
                Name = "Title",
                Parent = TextboxFrame,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 7),
                Size = UDim2.new(1, -32, 0, 23),
                Font = Enum.Font.GothamBold,
                Text = tostring(text or "Input"),
                TextColor3 = textColorFor(baseColor),
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local Input = create("TextBox", {
                Name = "Input",
                Parent = TextboxFrame,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 12, 0, 36),
                Size = UDim2.new(1, -24, 0, 30),
                Font = Enum.Font.Gotham,
                Text = tostring(defaultValue or ""),
                PlaceholderText = tostring(placeholder or "Enter text..."),
                PlaceholderColor3 = Theme.MutedText,
                TextColor3 = Theme.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                TextTruncate = Enum.TextTruncate.AtEnd,
                MultiLine = false,
                TextEditable = true,
                ZIndex = 8,
            })

            addCorner(Input, 7)
            addStroke(Input, Theme.ElementStroke, 1, 0.3)

            local function fireCallback(enterPressed)
                if callback then
                    pcallCallback(callback, Input.Text, enterPressed == true)
                end
            end

            local inputHover = trackHover(Input, function(hovered)
                Input.BackgroundColor3 = hovered and Theme.CardHover or Theme.Secondary
            end)

            Input.Focused:Connect(function()
                inputHover.hovered = true
                makeTween(Input, 0.12, {
                    BackgroundColor3 = Theme.CardHover,
                })
            end)

            Input.FocusLost:Connect(function(enterPressed)
                inputHover.hovered = false
                makeTween(Input, 0.12, {
                    BackgroundColor3 = Theme.Secondary,
                })

                fireCallback(enterPressed)
            end)

            local TextboxObject = {
                Frame = TextboxFrame,
                Input = Input,
            }

            attachElementOptions(TextboxObject, TextboxFrame, TextboxFrame, nil, options)

            function TextboxObject:GetValue()
                return Input.Text
            end

            function TextboxObject:SetValue(value, callCallback)
                Input.Text = tostring(value or "")

                if callCallback then
                    fireCallback(false)
                end

                return Input.Text
            end

            function TextboxObject:Clear(callCallback)
                return self:SetValue("", callCallback)
            end

            function TextboxObject:SetPlaceholder(newPlaceholder)
                Input.PlaceholderText = tostring(newPlaceholder or "")
            end

            function TextboxObject:Focus()
                if Input.Parent then
                    Input:CaptureFocus()
                end
            end

            function TextboxObject:Destroy()
                TextboxFrame:Destroy()
            end

            finish(TextboxFrame)

            return TextboxObject
        end

        -- Keybind capture control. Click the bind chip to enter
        -- "Press a key" mode; the next key press binds (modifier
        -- keys are skipped, Escape or clicking again cancels).
        --   :GetKey()                      -> Enum.KeyCode | nil
        --   :SetKey(keyOrNil, callCallback?)
        --   :SetEnabled(bool) / :IsEnabled()  dims the row; while
        --      disabled presses and captures are ignored
        --   :Destroy()
        -- plus the shared options-table sounds/tooltip and the
        -- :SetClickSound/:SetHoverSound/:SetUnhoverSound/:SetTooltip
        -- methods from every element.
        function Tab:CreateKeybind(text, defaultKey, callback, itemOrder, options)
            local key = nil
            local listening = false
            local enabled = true
            local destroyed = false
            local inputConnection = nil

            local function isValidKeyCode(value)
                return typeof(value) == "EnumItem" and value.EnumType == Enum.KeyCode
            end

            if isValidKeyCode(defaultKey) then
                key = defaultKey
            elseif defaultKey ~= nil then
                libWarn("[MoonLib] CreateKeybind defaultKey expects an Enum.KeyCode - ignoring")
            end

            local MODIFIER_KEYS = {
                LeftControl = true,
                RightControl = true,
                LeftShift = true,
                RightShift = true,
                LeftAlt = true,
                RightAlt = true,
            }

            local function isModifier(keyCode)
                local name = tostring(keyCode and keyCode.Name or "")

                return MODIFIER_KEYS[name] == true
            end

            local Row = create("Frame", {
                Name = "Keybind",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 48),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Row, 9)
            addStroke(Row, Theme.ElementStroke, 1, 0.35)

            local TitleLabel = create("TextLabel", {
                Name = "Title",
                Parent = Row,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 0),
                Size = UDim2.new(1, -190, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = Theme.Text,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local UnbindButton = create("TextButton", {
                Name = "Unbind",
                Parent = Row,
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -124, 0.5, 0),
                Size = UDim2.new(0, 26, 0, 26),
                Font = Enum.Font.GothamBold,
                Text = "×",
                TextColor3 = Theme.MutedText,
                TextSize = 17,
                AutoButtonColor = false,
                ZIndex = 8,
            })

            local BindButton = create("TextButton", {
                Name = "Bind",
                Parent = Row,
                BackgroundColor3 = Theme.PanelLight,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 104, 0, 30),
                Font = Enum.Font.GothamBold,
                Text = key and tostring(key.Name) or "Unbound",
                TextColor3 = Theme.Text,
                TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                ZIndex = 8,
            })

            addCorner(BindButton, 7)
            addStroke(BindButton, Theme.ElementStroke, 1, 0.35)

            local bindHover = trackHover(BindButton, function(hovered)
                if listening then
                    return
                end

                BindButton.BackgroundColor3 = hovered and hoverColorFor(Theme.PanelLight) or Theme.PanelLight
            end)

            BindButton.MouseEnter:Connect(function()
                bindHover.hovered = true

                if not listening then
                    makeTween(BindButton, 0.12, { BackgroundColor3 = hoverColorFor(Theme.PanelLight) })
                end
            end)
            BindButton.MouseLeave:Connect(function()
                bindHover.hovered = false

                if not listening then
                    makeTween(BindButton, 0.12, { BackgroundColor3 = Theme.PanelLight })
                end
            end)

            local unbindHover = trackHover(UnbindButton, function(hovered)
                UnbindButton.TextColor3 = hovered and Theme.Text or Theme.MutedText
            end)

            UnbindButton.MouseEnter:Connect(function()
                unbindHover.hovered = true
                UnbindButton.TextColor3 = Theme.Text
            end)
            UnbindButton.MouseLeave:Connect(function()
                unbindHover.hovered = false
                UnbindButton.TextColor3 = Theme.MutedText
            end)

            local function render()
                if listening then
                    BindButton.Text = "Press a key…"
                    BindButton.BackgroundColor3 = Theme.Secondary
                    BindButton.TextColor3 = textColorFor(Theme.Secondary)
                else
                    BindButton.Text = key and tostring(key.Name) or "Unbound"
                    BindButton.BackgroundColor3 = Theme.PanelLight
                    BindButton.TextColor3 = enabled and Theme.Text or Theme.MutedText
                end

                BindButton.BackgroundTransparency = enabled and 0 or 0.45
                TitleLabel.TextColor3 = enabled and Theme.Text or Theme.MutedText
                UnbindButton.TextColor3 = enabled and Theme.MutedText or Theme.Border
            end

            local function stopListening()
                listening = false

                if inputConnection then
                    pcall(function()
                        inputConnection:Disconnect()
                    end)

                    inputConnection = nil
                end

                render()
            end

            local function beginListening()
                if not enabled or destroyed or listening then
                    return
                end

                listening = true
                render()

                inputConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                    if destroyed then
                        return
                    end

                    -- Never capture keys while the game has already
                    -- processed the press (chat box, other textboxes).
                    if gameProcessed == true then
                        return
                    end

                    local keyCode = input and input.KeyCode

                    if not keyCode or not isValidKeyCode(keyCode) then
                        return
                    end

                    if tostring(keyCode.Name) == "Escape" then
                        stopListening()
                        return
                    end

                    if isModifier(keyCode) then
                        -- Keep listening; a bare modifier is never a bind.
                        return
                    end

                    key = keyCode
                    stopListening()

                    if callback then
                        pcall(callback, key)
                    end
                end)
            end

            BindButton.MouseButton1Click:Connect(function()
                if listening then
                    stopListening()
                else
                    beginListening()
                end
            end)

            UnbindButton.MouseButton1Click:Connect(function()
                if not enabled then
                    return
                end

                if listening then
                    stopListening()
                end

                key = nil
                render()

                if callback then
                    pcall(callback, nil)
                end
            end)

            local KeybindObject = {
                Frame = Row,
            }

            function KeybindObject:GetKey()
                return key
            end

            function KeybindObject:SetKey(newKey, callCallback)
                if newKey ~= nil and not isValidKeyCode(newKey) then
                    libWarn("[MoonLib] Keybind SetKey expects an Enum.KeyCode value or nil")
                    return false
                end

                if listening then
                    stopListening()
                end

                key = newKey
                render()

                if callCallback and callback then
                    pcall(callback, key)
                end

                return true
            end

            function KeybindObject:IsEnabled()
                return enabled
            end

            function KeybindObject:SetEnabled(value)
                enabled = value == true

                if not enabled and listening then
                    stopListening()
                end

                render()
                return enabled
            end

            function KeybindObject:SetBinding(newKey, callCallback)
                return self:SetKey(newKey, callCallback)
            end

            function KeybindObject:Destroy()
                destroyed = true

                if inputConnection then
                    pcall(function()
                        inputConnection:Disconnect()
                    end)

                    inputConnection = nil
                end

                pcall(function()
                    if self._tooltip then
                        self._tooltip:Destroy()
                    end
                end)

                Row:Destroy()
                return true
            end

            attachElementOptions(KeybindObject, Row, BindButton, { BindButton, UnbindButton }, options)

            render()
            finish(Row)

            return KeybindObject
        end

        -- ===== Color picker element =====
        -- A row styled like every other element: title on the left,
        -- hex readout + swatch on the right. Clicking either opens a
        -- modal HSV picker (saturation/value panel + hue bar).
        -- Edits inside the modal stay PENDING: nothing is applied and
        -- the callback does not fire until Done is pressed (callback
        -- fires exactly once). Cancel discards the edit and closes.
        -- The modal ONLY closes via Done or Cancel (backdrop clicks
        -- and Escape do nothing; the × button is hidden). An SVG
        -- triangle or hue wheel is impossible without image assets, so the
        -- picker uses the standard two-axis SV square + hue bar.
        -- callback receives a Color3.
        function Tab:CreateColorPicker(text, defaultColor, callback, itemOrder, options)
            local enabled = true
            local destroyed = false

            local color = nil

            if typeof(defaultColor) == "Color3" then
                color = defaultColor
            elseif type(defaultColor) == "string" then
                color = hexToColor3(defaultColor)

                if not color then
                    libWarn(("[MoonLib] CreateColorPicker defaultColor %q is not a hex color - ignoring"):format(tostring(defaultColor)))
                end
            elseif defaultColor ~= nil then
                libWarn("[MoonLib] CreateColorPicker defaultColor expects a Color3 (or '#RRGGBB') - ignoring")
            end

            color = color or Theme.Blue

            -- Tracked HSV so the SV panel keeps its hue when
            -- saturation or value hits 0 (RGB alone cannot).
            local hue, sat, val = rgbToHsv(color.R, color.G, color.B)
            local openHue, openSat, openVal = hue, sat, val

            local Row = create("Frame", {
                Name = "ColorPicker",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 48),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Row, 9)
            addStroke(Row, Theme.ElementStroke, 1, 0.35)

            local TitleLabel = create("TextLabel", {
                Name = "Title",
                Parent = Row,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 0),
                Size = UDim2.new(1, -240, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = Theme.Text,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local HexButton = create("TextButton", {
                Name = "Hex",
                Parent = Row,
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -88, 0.5, 0),
                Size = UDim2.new(0, 74, 0, 24),
                Font = Enum.Font.Code,
                Text = colorToHex(color),
                TextColor3 = Theme.SecondaryText,
                TextSize = 14,
                AutoButtonColor = false,
                ZIndex = 8,
            })
            addCorner(HexButton, 6)

            local Swatch = create("TextButton", {
                Name = "Swatch",
                Parent = Row,
                BackgroundColor3 = color,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 68, 0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 8,
            })
            addCorner(Swatch, 6)
            addStroke(Swatch, Theme.ElementStroke, 1, 0.2)

            local shell = createModalShell(tostring(text) .. "ColorPicker", tostring(text), 300, 336, {
                BackdropDismiss = false,
                EscapeDismiss = false,
                CloseButton = false,
            })

            -- ===== Saturation / value panel =====
            local svFrame = create("Frame", {
                Name = "SVPanel",
                Parent = shell.Panel,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 46),
                Size = UDim2.new(0, 268, 0, 160),
                ClipsDescendants = true,
                ZIndex = 123,
            })
            addCorner(svFrame, 9)

            local satLayer = create("Frame", {
                Name = "Saturation",
                Parent = svFrame,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 123,
            })

            local satGradient = Instance.new("UIGradient")
            satGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), hsvColor(hue, 1, 1))
            satGradient.Rotation = 0
            satGradient.Parent = satLayer

            local valLayer = create("Frame", {
                Name = "Value",
                Parent = svFrame,
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 124,
            })

            -- Rotation 90 runs the gradient top -> bottom: alpha 1 at
            -- the top (full value, ramp invisible), alpha 0 at the
            -- bottom (opaque black, value = 0).
            pcall(function()
                local ramp = Instance.new("UIGradient")
                ramp.Rotation = 90
                ramp.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0),
                })
                ramp.Parent = valLayer
            end)

            local svKnob = create("Frame", {
                Name = "SVKnob",
                Parent = svFrame,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(sat, 0, 1 - val, 0),
                Size = UDim2.new(0, 16, 0, 16),
                ZIndex = 125,
            })
            addCorner(svKnob, 16)
            addStroke(svKnob, Color3.fromRGB(30, 30, 30), 2, 0.1)

            -- ===== Hue bar =====
            local hueFrame = create("Frame", {
                Name = "HueBar",
                Parent = shell.Panel,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 216),
                Size = UDim2.new(0, 268, 0, 24),
                ClipsDescendants = false,
                ZIndex = 123,
            })
            addCorner(hueFrame, 10)

            pcall(function()
                local rainbow = Instance.new("UIGradient")
                rainbow.Rotation = 0
                rainbow.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
                })
                rainbow.Parent = hueFrame
            end)

            local hueKnob = create("Frame", {
                Name = "HueKnob",
                Parent = hueFrame,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(hue, 0, 0.5, 0),
                Size = UDim2.new(0, 12, 0, 24),
                ZIndex = 124,
            })
            addCorner(hueKnob, 4)
            addStroke(hueKnob, Color3.fromRGB(30, 30, 30), 2, 0.1)

            -- ===== Preview + readouts =====
            local preview = create("Frame", {
                Name = "Preview",
                Parent = shell.Panel,
                BackgroundColor3 = color,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 248),
                Size = UDim2.new(0, 44, 0, 30),
                ZIndex = 123,
            })
            addCorner(preview, 6)
            addStroke(preview, Theme.ElementStroke, 1, 0.2)

            local hexLabel = create("TextLabel", {
                Name = "HexLabel",
                Parent = shell.Panel,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 68, 0, 248),
                Size = UDim2.new(0, 96, 0, 30),
                Font = Enum.Font.Code,
                Text = colorToHex(color),
                TextColor3 = Theme.Text,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 123,
            })

            local rgbLabel = create("TextLabel", {
                Name = "RGBLabel",
                Parent = shell.Panel,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 160, 0, 248),
                Size = UDim2.new(0, 124, 0, 30),
                Font = Enum.Font.Gotham,
                Text = "",
                TextColor3 = Theme.MutedText,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 123,
            })

            local cancelButton = create("TextButton", {
                Name = "Cancel",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 288),
                Size = UDim2.new(0, 120, 0, 34),
                Font = Enum.Font.GothamBold,
                Text = "Cancel",
                TextColor3 = Theme.Text,
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 123,
            })
            addCorner(cancelButton, 8)
            trackSecondarySurface(cancelButton)

            local doneButton = create("TextButton", {
                Name = "Done",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -16, 0, 288),
                Size = UDim2.new(0, 120, 0, 34),
                Font = Enum.Font.GothamBold,
                Text = "Done",
                TextColor3 = textColorFor(Theme.Secondary),
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 123,
            })
            addCorner(doneButton, 8)

            local function render()
                local working = hsvColor(hue, sat, val)

                preview.BackgroundColor3 = working
                Swatch.BackgroundColor3 = color
                HexButton.Text = colorToHex(color)
                hexLabel.Text = colorToHex(working)
                rgbLabel.Text = ("%d, %d, %d"):format(
                    clampByte(working.R * 255),
                    clampByte(working.G * 255),
                    clampByte(working.B * 255))

                pcall(function()
                    satGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), hsvColor(hue, 1, 1))
                end)

                svKnob.Position = UDim2.new(sat, 0, 1 - val, 0)
                hueKnob.Position = UDim2.new(hue, 0, 0.5, 0)
                TitleLabel.TextColor3 = enabled and Theme.Text or Theme.MutedText
                HexButton.TextColor3 = enabled and Theme.SecondaryText or Theme.Border
                Swatch.BackgroundTransparency = enabled and 0 or 0.45
            end

            local function svInputToValues(input)
                local pos = input and input.Position

                if not pos then
                    return
                end

                local absPos = svFrame.AbsolutePosition
                local size = svFrame.AbsoluteSize

                if size.X > 0 and size.Y > 0 then
                    sat = clampUnit((pos.X - absPos.X) / size.X)
                    val = clampUnit(1 - (pos.Y - absPos.Y) / size.Y)
                end
            end

            local function hueInputToValue(input)
                local pos = input and input.Position

                if not pos then
                    return
                end

                local absPos = hueFrame.AbsolutePosition
                local size = hueFrame.AbsoluteSize

                if size.X > 0 then
                    hue = clampUnit((pos.X - absPos.X) / size.X)
                end
            end

            local dragging = nil -- "sv" | "hue" | nil
            local dragMoveConn, dragEndConn = nil, nil

            local function stopDragging()
                dragging = nil

                if dragMoveConn then
                    pcall(function() dragMoveConn:Disconnect() end)
                    dragMoveConn = nil
                end

                if dragEndConn then
                    pcall(function() dragEndConn:Disconnect() end)
                    dragEndConn = nil
                end
            end

            local function startDragging(kind)
                stopDragging()
                dragging = kind

                dragMoveConn = UserInputService.InputChanged:Connect(function(input)
                    if dragging == "sv" then
                        svInputToValues(input)
                        render()
                    elseif dragging == "hue" then
                        hueInputToValue(input)
                        render()
                    end
                end)

                dragEndConn = UserInputService.InputEnded:Connect(function()
                    stopDragging()
                end)
            end

            local function isPrimaryPress(input)
                local inputType = input and input.UserInputType

                return inputType == nil
                    or inputType == Enum.UserInputType.MouseButton1
                    or inputType == Enum.UserInputType.Touch
            end

            svFrame.InputBegan:Connect(function(input, gameProcessed)
                if not enabled or destroyed or gameProcessed == true or not isPrimaryPress(input) then
                    return
                end

                svInputToValues(input)
                startDragging("sv")
                render()
            end)

            hueFrame.InputBegan:Connect(function(input, gameProcessed)
                if not enabled or destroyed or gameProcessed == true or not isPrimaryPress(input) then
                    return
                end

                hueInputToValue(input)
                startDragging("hue")
                render()
            end)

            shell.OnVisibility = function(visible)
                if not visible then
                    stopDragging()
                end
            end

            shell.OnDismiss = function()
                -- Cancel: drop the pending edits. The committed color
                -- was never touched, so nothing to restore and no
                -- callback to fire.
                hue, sat, val = openHue, openSat, openVal
                stopDragging()
                render()
                shell.Close()
            end

            doneButton.MouseButton1Click:Connect(function()
                stopDragging()
                color = hsvColor(hue, sat, val)
                render()
                shell.Close()

                if callback then
                    pcall(callback, color)
                end
            end)

            cancelButton.MouseButton1Click:Connect(function()
                shell.OnDismiss()
            end)

            local function openModal()
                if not enabled or destroyed then
                    return
                end

                openHue, openSat, openVal = hue, sat, val
                shell.Open()
            end

            Swatch.MouseButton1Click:Connect(openModal)
            HexButton.MouseButton1Click:Connect(openModal)

            local hoverSwatch = trackHover(Swatch, function(hovered)
                if not enabled then
                    return
                end

                Swatch.BackgroundTransparency = hovered and 0.15 or 0
            end)

            Swatch.MouseEnter:Connect(function()
                hoverSwatch.hovered = true
            end)

            Swatch.MouseLeave:Connect(function()
                hoverSwatch.hovered = false
            end)

            local ColorPickerObject = {
                Frame = Row,
            }

            function ColorPickerObject:GetValue()
                return color
            end

            function ColorPickerObject:SetValue(newColor, callCallback)
                local parsed = nil

                if typeof(newColor) == "Color3" then
                    parsed = newColor
                elseif type(newColor) == "string" then
                    parsed = hexToColor3(newColor)

                    if not parsed then
                        libWarn(("[MoonLib] ColorPicker SetValue: %q is not a hex color"):format(newColor))
                        return false
                    end
                else
                    libWarn("[MoonLib] ColorPicker SetValue expects a Color3 or '#RRGGBB' hex string")
                    return false
                end

                local h2, s2, v2 = rgbToHsv(parsed.R, parsed.G, parsed.B)

                -- Achromatic colors carry no hue; keep the panel's
                -- hue so it does not snap to red.
                if s2 > 0 and v2 > 0 then
                    hue = h2
                end

                sat, val = s2, v2
                color = parsed
                render()

                if callCallback and callback then
                    pcall(callback, color)
                end

                return true
            end

            function ColorPickerObject:SetColor(newColor, callCallback)
                return self:SetValue(newColor, callCallback)
            end

            function ColorPickerObject:IsEnabled()
                return enabled
            end

            function ColorPickerObject:SetEnabled(value)
                enabled = value == true
                render()
                return enabled
            end

            function ColorPickerObject:Destroy()
                destroyed = true
                stopDragging()

                pcall(function()
                    if self._tooltip then
                        self._tooltip:Destroy()
                    end
                end)

                pcall(function()
                    shell.Overlay:Destroy()
                end)

                Row:Destroy()
                return true
            end

            attachElementOptions(ColorPickerObject, Row, Swatch, { Swatch, HexButton }, options)

            render()
            finish(Row)

            return ColorPickerObject
        end

        -- ===== Keybind recorder element =====
        -- The full recorder variant of CreateKeybind. The chip opens a
        -- centered modal showing the candidate key big. The next
        -- non-modifier KeyCode press becomes the candidate (NOT applied
        -- yet); Save applies it and fires callback(key|nil) once, the
        -- × / Escape / Cancel / backdrop discards it, Clear empties it
        -- (Save then unbinds). SetKey applies directly outside the
        -- modal, exactly like CreateKeybind.
        function Tab:CreateKeybindRecorder(text, defaultKey, callback, itemOrder, options)
            local key = nil
            local candidate = nil
            local enabled = true
            local destroyed = false

            local MODIFIER_KEYS = {
                LeftControl = true, RightControl = true,
                LeftShift = true, RightShift = true,
                LeftAlt = true, RightAlt = true,
            }

            local function isValidKeyCode(value)
                return typeof(value) == "EnumItem" and value.EnumType == Enum.KeyCode
            end

            local function isModifier(keyCode)
                return MODIFIER_KEYS[tostring(keyCode and keyCode.Name or "")] == true
            end

            if isValidKeyCode(defaultKey) then
                key = defaultKey
            elseif defaultKey ~= nil then
                libWarn("[MoonLib] CreateKeybindRecorder defaultKey expects an Enum.KeyCode - ignoring")
            end

            local Row = create("Frame", {
                Name = "KeybindRecorder",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 48),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Row, 9)
            addStroke(Row, Theme.ElementStroke, 1, 0.35)

            local TitleLabel = create("TextLabel", {
                Name = "Title",
                Parent = Row,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 0),
                Size = UDim2.new(1, -190, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = Theme.Text,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local UnbindButton = create("TextButton", {
                Name = "Unbind",
                Parent = Row,
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -124, 0.5, 0),
                Size = UDim2.new(0, 26, 0, 26),
                Font = Enum.Font.GothamBold,
                Text = "×",
                TextColor3 = Theme.MutedText,
                TextSize = 17,
                AutoButtonColor = false,
                ZIndex = 8,
            })

            local BindButton = create("TextButton", {
                Name = "Bind",
                Parent = Row,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 104, 0, 30),
                Font = Enum.Font.GothamBold,
                Text = key and tostring(key.Name) or "Unbound",
                TextColor3 = Theme.Text,
                TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                ZIndex = 8,
            })

            addCorner(BindButton, 7)
            addStroke(BindButton, Theme.ElementStroke, 1, 0.35)

            local shell = createModalShell(tostring(text) .. "KeybindRecorder", tostring(text) .. " - Record keybind", 300, 252)

            local bigKey = create("Frame", {
                Name = "BigKey",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0, 46),
                Size = UDim2.new(0, 128, 0, 110),
                ZIndex = 123,
            })
            addCorner(bigKey, 14)
            addStroke(bigKey, Theme.ElementStroke, 1, 0.25)
            trackSecondarySurface(bigKey)

            local bigKeyLabel = create("TextLabel", {
                Name = "BigKeyLabel",
                Parent = bigKey,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = key and tostring(key.Name) or "—",
                TextColor3 = key and Theme.Text or Theme.MutedText,
                TextSize = 38,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 124,
            })

            local hintLabel = create("TextLabel", {
                Name = "Hint",
                Parent = shell.Panel,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 160),
                Size = UDim2.new(1, -32, 0, 18),
                Font = Enum.Font.Gotham,
                Text = "Press any key - Escape cancels",
                TextColor3 = Theme.MutedText,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Center,
                ZIndex = 123,
            })

            local clearButton = create("TextButton", {
                Name = "Clear",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 204),
                Size = UDim2.new(0, 80, 0, 32),
                Font = Enum.Font.GothamBold,
                Text = "Clear",
                TextColor3 = Theme.MutedText,
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 123,
            })
            addCorner(clearButton, 8)
            trackSecondarySurface(clearButton)

            local cancelButton = create("TextButton", {
                Name = "Cancel",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 108, 0, 204),
                Size = UDim2.new(0, 84, 0, 32),
                Font = Enum.Font.GothamBold,
                Text = "Cancel",
                TextColor3 = Theme.Text,
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 123,
            })
            addCorner(cancelButton, 8)
            trackSecondarySurface(cancelButton)

            local saveButton = create("TextButton", {
                Name = "Save",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -16, 0, 204),
                Size = UDim2.new(0, 80, 0, 32),
                Font = Enum.Font.GothamBold,
                Text = "Save",
                TextColor3 = textColorFor(Theme.Secondary),
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 123,
            })
            addCorner(saveButton, 8)

            local bindHover = trackHover(BindButton, function(hovered)
                BindButton.BackgroundColor3 = hovered and hoverColorFor(Theme.Secondary) or Theme.Secondary
            end)

            BindButton.MouseEnter:Connect(function()
                bindHover.hovered = true
                makeTween(BindButton, 0.12, { BackgroundColor3 = hoverColorFor(Theme.Secondary) })
            end)
            BindButton.MouseLeave:Connect(function()
                bindHover.hovered = false
                makeTween(BindButton, 0.12, { BackgroundColor3 = Theme.Secondary })
            end)

            local unbindHover = trackHover(UnbindButton, function(hovered)
                UnbindButton.TextColor3 = hovered and Theme.Text or Theme.MutedText
            end)

            UnbindButton.MouseEnter:Connect(function()
                unbindHover.hovered = true
                UnbindButton.TextColor3 = Theme.Text
            end)
            UnbindButton.MouseLeave:Connect(function()
                unbindHover.hovered = false
                UnbindButton.TextColor3 = Theme.MutedText
            end)

            local function render()
                BindButton.Text = key and tostring(key.Name) or "Unbound"
                BindButton.BackgroundTransparency = enabled and 0 or 0.45
                TitleLabel.TextColor3 = enabled and Theme.Text or Theme.MutedText
                UnbindButton.TextColor3 = enabled and Theme.MutedText or Theme.Border
                bigKeyLabel.Text = candidate and tostring(candidate.Name) or "—"
                bigKeyLabel.TextColor3 = candidate and Theme.Text or Theme.MutedText
            end

            local function openModal()
                if not enabled or destroyed then
                    return
                end

                candidate = key
                render()
                shell.Open()
            end

            shell.OnDismiss = function()
                -- Backdrop / × / Escape / Cancel: drop the candidate;
                -- the applied binding was never touched.
                candidate = nil
                render()
                shell.Close()
            end

            cancelButton.MouseButton1Click:Connect(function()
                shell.OnDismiss()
            end)

            clearButton.MouseButton1Click:Connect(function()
                candidate = nil
                render()
            end)

            saveButton.MouseButton1Click:Connect(function()
                key = candidate
                candidate = nil
                render()
                shell.Close()

                if callback then
                    pcall(callback, key)
                end
            end)

            BindButton.MouseButton1Click:Connect(openModal)

            UnbindButton.MouseButton1Click:Connect(function()
                if not enabled then
                    return
                end

                key = nil
                render()

                if callback then
                    pcall(callback, nil)
                end
            end)

            -- Capture while the modal is open. The shell owns Escape
            -- (discards and closes); everything else binds a candidate.
            UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if not shell.IsOpen() or destroyed or gameProcessed == true then
                    return
                end

                local keyCode = input and input.KeyCode

                if not isValidKeyCode(keyCode) then
                    return
                end

                if tostring(keyCode.Name) == "Escape" then
                    return
                end

                if isModifier(keyCode) then
                    -- Keep waiting; a bare modifier is never a bind.
                    return
                end

                candidate = keyCode
                render()
            end)

            local KeybindRecorderObject = {
                Frame = Row,
            }

            function KeybindRecorderObject:GetKey()
                return key
            end

            function KeybindRecorderObject:SetKey(newKey, callCallback)
                if newKey ~= nil and not isValidKeyCode(newKey) then
                    libWarn("[MoonLib] KeybindRecorder SetKey expects an Enum.KeyCode value or nil")
                    return false
                end

                key = newKey

                if shell.IsOpen() then
                    candidate = newKey
                end

                render()

                if callCallback and callback then
                    pcall(callback, key)
                end

                return true
            end

            function KeybindRecorderObject:SetBinding(newKey, callCallback)
                return self:SetKey(newKey, callCallback)
            end

            function KeybindRecorderObject:IsEnabled()
                return enabled
            end

            function KeybindRecorderObject:SetEnabled(value)
                enabled = value == true
                render()
                return enabled
            end

            function KeybindRecorderObject:Destroy()
                destroyed = true

                pcall(function()
                    if self._tooltip then
                        self._tooltip:Destroy()
                    end
                end)

                pcall(function()
                    shell.Overlay:Destroy()
                end)

                Row:Destroy()
                return true
            end

            attachElementOptions(KeybindRecorderObject, Row, BindButton, { BindButton, UnbindButton }, options)

            render()
            finish(Row)

            return KeybindRecorderObject
        end

        -- ===== Number stepper element =====
        -- A row with − / + buttons and a directly editable value box.
        -- options = { Min = -inf, Max = inf, Step = 1, Unit = "",
        --             Decimals = nil (auto from Step) }
        -- callback(value) fires on button presses and on valid box
        -- edits (FocusLost/Enter); values are snapped to the step grid
        -- and clamped to [Min, Max].
        function Tab:CreateNumberInput(text, defaultValue, callback, itemOrder, options)
            options = options or {}

            local minV = tonumber(options.Min)
            local maxV = tonumber(options.Max)

            if minV == nil then minV = -math.huge end
            if maxV == nil then maxV = math.huge end

            if minV > maxV then
                libWarn("[MoonLib] CreateNumberInput Min > Max - swapping")
                minV, maxV = maxV, minV
            end

            local step = tonumber(options.Step)

            if step == nil or step ~= step or step <= 0 or step == math.huge then
                if options.Step ~= nil then
                    libWarn("[MoonLib] CreateNumberInput Step must be a positive finite number - using 1")
                end

                step = 1
            end

            local unit = tostring(options.Unit or "")
            local decimals = tonumber(options.Decimals)

            if decimals == nil then
                decimals = 0

                if step % 1 ~= 0 then
                    local fraction = tostring(step):match("%.(%d+)$")
                    decimals = fraction and #fraction or 1
                end
            end

            decimals = math.clamp(math.floor(decimals), 0, 10)

            local function clampValue(v)
                if v ~= v then
                    return (minV == -math.huge) and 0 or minV
                end

                if v < minV then return minV end
                if v > maxV then return maxV end
                return v
            end

            local function snap(v)
                local snapped = math.floor((v / step) + 0.5) * step
                snapped = tonumber(string.format("%." .. decimals .. "f", snapped)) or 0
                return clampValue(snapped)
            end

            local function formatValue(v)
                local s = string.format("%." .. decimals .. "f", v)

                if unit ~= "" then
                    return s .. " " .. unit
                end

                return s
            end

            local function parseValue(inputText)
                local cleaned = tostring(inputText or ""):gsub("^%s+", ""):gsub("%s+$", "")

                if unit ~= "" then
                    local escapedUnit = ("%s$"):format(unit:gsub("(%W)", "%%%1"))
                    cleaned = cleaned:gsub(escapedUnit, "")
                end

                cleaned = cleaned:gsub("^%s+", ""):gsub("%s+$", "")
                return tonumber(cleaned)
            end

            local value = snap(tonumber(defaultValue) or 0)
            local enabled = true
            local destroyed = false

            local Row = create("Frame", {
                Name = "NumberInput",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 48),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Row, 9)
            addStroke(Row, Theme.ElementStroke, 1, 0.35)

            local TitleLabel = create("TextLabel", {
                Name = "Title",
                Parent = Row,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 0),
                Size = UDim2.new(1, -196, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = Theme.Text,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local MinusButton = create("TextButton", {
                Name = "Minus",
                Parent = Row,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -140, 0.5, 0),
                Size = UDim2.new(0, 30, 0, 30),
                Font = Enum.Font.GothamBold,
                Text = "−",
                TextColor3 = Theme.Text,
                TextSize = 17,
                AutoButtonColor = false,
                ZIndex = 8,
            })
            addCorner(MinusButton, 8)

            local ValueBox = create("TextBox", {
                Name = "Value",
                Parent = Row,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -48, 0.5, 0),
                Size = UDim2.new(0, 86, 0, 30),
                Font = Enum.Font.Code,
                Text = formatValue(value),
                TextColor3 = Theme.Text,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Center,
                ClearTextOnFocus = false,
                ZIndex = 8,
            })
            addCorner(ValueBox, 8)
            addStroke(ValueBox, Theme.ElementStroke, 1, 0.4)
            trackSecondarySurface(ValueBox)

            local PlusButton = create("TextButton", {
                Name = "Plus",
                Parent = Row,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 30, 0, 30),
                Font = Enum.Font.GothamBold,
                Text = "+",
                TextColor3 = Theme.Text,
                TextSize = 17,
                AutoButtonColor = false,
                ZIndex = 8,
            })
            addCorner(PlusButton, 8)

            local function render()
                ValueBox.Text = formatValue(value)
                TitleLabel.TextColor3 = enabled and Theme.Text or Theme.MutedText
                ValueBox.TextColor3 = enabled and Theme.Text or Theme.MutedText
                ValueBox.BackgroundTransparency = enabled and 0 or 0.45
                MinusButton.BackgroundTransparency = enabled and 0 or 0.45
                PlusButton.BackgroundTransparency = enabled and 0 or 0.45
            end

            local function commitValue(newValue, fireCallback)
                local snapped = snap(newValue)
                local changed = snapped ~= value
                value = snapped
                render()

                if changed and fireCallback and callback then
                    pcallCallback(callback, value)
                end

                return true
            end

            MinusButton.MouseButton1Click:Connect(function()
                if enabled and not destroyed then
                    commitValue(value - step, true)
                end
            end)

            PlusButton.MouseButton1Click:Connect(function()
                if enabled and not destroyed then
                    commitValue(value + step, true)
                end
            end)

            ValueBox.FocusLost:Connect(function()
                if destroyed then
                    return
                end

                local parsed = parseValue(ValueBox.Text)

                if parsed == nil then
                    -- Not a number: revert the display silently.
                    render()
                    return
                end

                commitValue(parsed, true)
            end)

            local minusHover = trackHover(MinusButton, function(hovered)
                MinusButton.BackgroundColor3 = hovered and hoverColorFor(Theme.Secondary) or Theme.Secondary
            end)
            local plusHover = trackHover(PlusButton, function(hovered)
                PlusButton.BackgroundColor3 = hovered and hoverColorFor(Theme.Secondary) or Theme.Secondary
            end)

            MinusButton.MouseEnter:Connect(function() minusHover.hovered = true; makeTween(MinusButton, 0.12, { BackgroundColor3 = hoverColorFor(Theme.Secondary) }) end)
            MinusButton.MouseLeave:Connect(function() minusHover.hovered = false; makeTween(MinusButton, 0.12, { BackgroundColor3 = Theme.Secondary }) end)
            PlusButton.MouseEnter:Connect(function() plusHover.hovered = true; makeTween(PlusButton, 0.12, { BackgroundColor3 = hoverColorFor(Theme.Secondary) }) end)
            PlusButton.MouseLeave:Connect(function() plusHover.hovered = false; makeTween(PlusButton, 0.12, { BackgroundColor3 = Theme.Secondary }) end)

            local NumberInputObject = {
                Frame = Row,
            }

            function NumberInputObject:GetValue()
                return value
            end

            function NumberInputObject:SetValue(newValue, callCallback)
                local parsed = tonumber(newValue)

                if parsed == nil or parsed ~= parsed then
                    libWarn("[MoonLib] NumberInput SetValue expects a number")
                    return false
                end

                return commitValue(parsed, callCallback == true)
            end

            function NumberInputObject:Increment()
                if enabled then
                    commitValue(value + step, true)
                end

                return value
            end

            function NumberInputObject:Decrement()
                if enabled then
                    commitValue(value - step, true)
                end

                return value
            end

            function NumberInputObject:IsEnabled()
                return enabled
            end

            function NumberInputObject:SetEnabled(value_)
                enabled = value_ == true
                render()
                return enabled
            end

            function NumberInputObject:Destroy()
                destroyed = true

                pcall(function()
                    if self._tooltip then
                        self._tooltip:Destroy()
                    end
                end)

                Row:Destroy()
                return true
            end

            attachElementOptions(NumberInputObject, Row, MinusButton, { MinusButton, ValueBox, PlusButton }, options)

            render()
            finish(Row)

            return NumberInputObject
        end

        -- ===== Single-choice arrow selector =====
        function Tab:CreateOptionSelector(text, choices, callback, itemOrder, options)
            options = resolveOptions(options)

            local function copyChoices(input)
                if type(input) ~= "table" then return nil end
                local count = 0
                for key in pairs(input) do
                    if type(key) ~= "number" or key < 1 or key ~= math.floor(key) then
                        return nil
                    end
                    count = count + 1
                end
                local result = {}
                for i = 1, count do
                    local v = input[i]
                    if type(v) ~= "string" and type(v) ~= "number" then
                        return nil
                    end
                    result[i] = tostring(v)
                end
                return result
            end

            local values = copyChoices(choices)
            if not values then error("CreateOptionSelector choices must be an array of strings or numbers") end
            local selected = (#values > 0) and 1 or nil
            if options.Default ~= nil then
                for i, v in ipairs(values) do
                    if v == tostring(options.Default) then selected = i; break end
                end
            end
            local loop = options.Loop ~= false
            local emptyText = tostring(options.EmptyText or "—")
            local enabled, destroyed = true, false

            local Row = create("Frame", {
                Name = "OptionSelector", Parent = Page, BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0, Size = UDim2.new(1, -8, 0, 48),
                LayoutOrder = itemOrder or 0, ZIndex = 7,
            })
            addCorner(Row, 9)
            addStroke(Row, Theme.ElementStroke, 1, 0.35)
            local TitleLabel = create("TextLabel", {
                Name = "Title", Parent = Row, BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 0), Size = UDim2.new(1, -232, 1, 0),
                Font = Enum.Font.GothamBold, Text = tostring(text), TextColor3 = Theme.Text,
                TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
            })
            local function makeArrow(name, glyph, offset)
                local button = create("TextButton", {
                    Name = name, Parent = Row, BackgroundColor3 = Theme.Secondary,
                    BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, offset, 0.5, 0), Size = UDim2.new(0, 30, 0, 30),
                    Font = Enum.Font.GothamBold, Text = glyph, TextColor3 = Theme.Text,
                    TextSize = 17, AutoButtonColor = false, ZIndex = 8,
                })
                addCorner(button, 8)
                return button
            end
            local PreviousButton = makeArrow("Previous", "‹", -176)
            local ValueLabel = create("TextLabel", {
                Name = "Value", Parent = Row, BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -48, 0.5, 0), Size = UDim2.new(0, 122, 0, 30),
                Font = Enum.Font.Code, Text = "", TextColor3 = Theme.Text, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })
            addCorner(ValueLabel, 8)
            addStroke(ValueLabel, Theme.ElementStroke, 1, 0.4)
            trackSecondarySurface(ValueLabel)
            local NextButton = makeArrow("Next", "›", -12)

            local function render()
                ValueLabel.Text = selected and values[selected] or emptyText
                TitleLabel.TextColor3 = enabled and Theme.Text or Theme.MutedText
                ValueLabel.TextColor3 = enabled and Theme.Text or Theme.MutedText
                PreviousButton.TextColor3 = enabled and Theme.Text or Theme.MutedText
                NextButton.TextColor3 = enabled and Theme.Text or Theme.MutedText
                ValueLabel.BackgroundTransparency = enabled and 0 or 0.45
                PreviousButton.BackgroundTransparency = enabled and 0 or 0.45
                NextButton.BackgroundTransparency = enabled and 0 or 0.45
            end
            local function commit(index, fire)
                local changed = selected ~= index
                selected = index
                render()
                if changed and fire and callback then
                    pcallCallback(callback, selected and values[selected] or nil, selected)
                end
                return true
            end
            local function move(delta)
                if destroyed or not enabled or #values <= 1 or not selected then
                    return selected and values[selected] or nil, selected
                end
                local index = selected + delta
                if loop then
                    index = ((index - 1) % #values) + 1
                else
                    index = math.clamp(index, 1, #values)
                end
                commit(index, true)
                return selected and values[selected] or nil, selected
            end
            PreviousButton.MouseButton1Click:Connect(function() move(-1) end)
            NextButton.MouseButton1Click:Connect(function() move(1) end)
            for _, button in ipairs({ PreviousButton, NextButton }) do
                local hover = trackHover(button, function(hovered)
                    button.BackgroundColor3 = hovered and hoverColorFor(Theme.Secondary) or Theme.Secondary
                end)
                button.MouseEnter:Connect(function()
                    hover.hovered = true
                    makeTween(button, 0.12, { BackgroundColor3 = hoverColorFor(Theme.Secondary) })
                end)
                button.MouseLeave:Connect(function()
                    hover.hovered = false
                    makeTween(button, 0.12, { BackgroundColor3 = Theme.Secondary })
                end)
            end

            local Selector = { Frame = Row }
            function Selector:GetValue() return selected and values[selected] or nil end
            function Selector:GetIndex() return selected end
            function Selector:GetOptions()
                local copy = {}
                for i, v in ipairs(values) do copy[i] = v end
                return copy
            end
            function Selector:SetIndex(index, fire)
                if destroyed or type(index) ~= "number" or index ~= index
                    or index == math.huge or index == -math.huge
                    or index ~= math.floor(index) or index < 1 or index > #values then return false end
                return commit(index, fire == true)
            end
            function Selector:SetValue(value, fire)
                if destroyed or (type(value) ~= "string" and type(value) ~= "number") then return false end
                for i, v in ipairs(values) do
                    if v == tostring(value) then return commit(i, fire == true) end
                end
                return false
            end
            function Selector:SetOptions(newChoices, fire)
                if destroyed then return false end
                local newValues = copyChoices(newChoices)
                if not newValues then return false end
                local oldValue = selected and values[selected] or nil
                local oldIndex = selected
                values = newValues
                selected = #values > 0 and 1 or nil
                if oldValue ~= nil then
                    for i, v in ipairs(values) do
                        if v == oldValue then selected = i; break end
                    end
                end
                render()
                local newValue = selected and values[selected] or nil
                if fire == true and callback and (newValue ~= oldValue or selected ~= oldIndex) then
                    pcallCallback(callback, newValue, selected)
                end
                return true
            end
            function Selector:Next() return move(1) end
            function Selector:Previous() return move(-1) end
            function Selector:IsEnabled() return enabled and not destroyed end
            function Selector:SetEnabled(value)
                if destroyed then return false end
                enabled = value == true
                render()
                return enabled
            end
            function Selector:Destroy()
                if destroyed then return true end
                destroyed = true
                pcall(function() if self._tooltip then self._tooltip:Destroy() end end)
                Row:Destroy()
                return true
            end
            attachElementOptions(Selector, Row, PreviousButton, { PreviousButton, NextButton }, options)
            render()
            finish(Row)
            return Selector
        end

        -- ===== Copyable readout element =====
        -- A row with a mono readout and a COPY chip (the value itself is
        -- also clickable). The value can be a literal (string|number)
        -- or a function returning one (resolved at copy time, handy for
        -- theme tokens / IDs that change). callback(text, copied) fires
        -- after each copy attempt.
        function Tab:CreateCopyButton(text, value, callback, itemOrder, options)
            local enabled = true
            local destroyed = false
            local stored = value
            local flashToken = 0

            local function resolveValue()
                if type(stored) == "function" then
                    local ok, result = pcall(stored)

                    if not ok then
                        logConsoleEntry("Error", tostring(result), "CopyButton value")
                        return ""
                    end

                    return tostring(result)
                end

                if stored == nil then
                    return ""
                end

                return tostring(stored)
            end

            local Row = create("Frame", {
                Name = "CopyButton",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 48),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Row, 9)
            addStroke(Row, Theme.ElementStroke, 1, 0.35)

            local TitleLabel = create("TextLabel", {
                Name = "Title",
                Parent = Row,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 0),
                Size = UDim2.new(0.3, 0, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = Theme.Text,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local ValueButton = create("TextButton", {
                Name = "Value",
                Parent = Row,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                Position = UDim2.new(0.3, 4, 0, 9),
                Size = UDim2.new(0.52, -56, 0, 30),
                Font = Enum.Font.Code,
                Text = resolveValue(),
                TextColor3 = Theme.Text,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                ZIndex = 8,
            })
            addCorner(ValueButton, 7)
            addStroke(ValueButton, Theme.ElementStroke, 1, 0.4)

            do
                local pad = Instance.new("UIPadding")
                pad.PaddingLeft = UDim.new(0, 10)
                pad.PaddingRight = UDim.new(0, 10)
                pad.Parent = ValueButton
            end

            local CopyChip = create("TextButton", {
                Name = "CopyChip",
                Parent = Row,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 68, 0, 30),
                Font = Enum.Font.GothamBold,
                Text = "COPY",
                TextColor3 = Theme.Text,
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 8,
            })
            addCorner(CopyChip, 7)
            addStroke(CopyChip, Theme.ElementStroke, 1, 0.3)
            trackSecondarySurface(CopyChip)

            local function render()
                TitleLabel.TextColor3 = enabled and Theme.Text or Theme.MutedText
                ValueButton.BackgroundTransparency = enabled and 0 or 0.45
                CopyChip.BackgroundTransparency = enabled and 0 or 0.45
            end

            local function flashChip(ok)
                flashToken = flashToken + 1
                local myToken = flashToken

                CopyChip.Text = ok and "COPIED" or "FAILED"
                CopyChip.TextColor3 = ok and stateColor("Success") or stateColor("Error")

                task.delay(1.4, function()
                    if destroyed or flashToken ~= myToken then
                        return
                    end

                    CopyChip.Text = "COPY"
                    CopyChip.TextColor3 = Theme.Text
                end)
            end

            local function doCopy()
                if not enabled or destroyed then
                    return false
                end

                local resolved = resolveValue()
                local ok = MoonLib:CopyToClipboard(resolved) == true
                flashChip(ok)

                if callback then
                    pcallCallback(callback, resolved, ok)
                end

                return ok
            end

            local valueHover = trackHover(ValueButton, function(hovered)
                ValueButton.BackgroundColor3 = hovered and hoverColorFor(Theme.Secondary) or Theme.Secondary
            end)

            ValueButton.MouseEnter:Connect(function()
                valueHover.hovered = true
                ValueButton.BackgroundColor3 = hoverColorFor(Theme.Secondary)
            end)
            ValueButton.MouseLeave:Connect(function()
                valueHover.hovered = false
                ValueButton.BackgroundColor3 = Theme.Secondary
            end)

            local CopyObject = {
                Frame = Row,
            }

            function CopyObject:GetValue()
                return resolveValue()
            end

            function CopyObject:SetValue(newValue)
                stored = newValue
                ValueButton.Text = resolveValue()
                return true
            end

            function CopyObject:SetText(newValue)
                return self:SetValue(newValue)
            end

            function CopyObject:GetText()
                return self:GetValue()
            end

            function CopyObject:Copy()
                return doCopy()
            end

            function CopyObject:IsEnabled()
                return enabled
            end

            function CopyObject:SetEnabled(value_)
                enabled = value_ == true
                render()
                return enabled
            end

            function CopyObject:Destroy()
                destroyed = true

                pcall(function()
                    if self._tooltip then
                        self._tooltip:Destroy()
                    end
                end)

                Row:Destroy()
                return true
            end

            attachElementOptions(CopyObject, Row, ValueButton, { ValueButton, CopyChip }, options)

            ValueButton.MouseButton1Click:Connect(doCopy)
            CopyChip.MouseButton1Click:Connect(doCopy)

            render()
            finish(Row)

            return CopyObject
        end

        -- ===== Gradient picker element =====
        -- Edits a ColorSequence. The row shows a live preview bar;
        -- clicking it opens a modal editor: a draggable gradient bar
        -- with up to 10 stops and an inline HSV editor for the selected
        -- stop. The two endpoints (t = 0 and t = 1) are PINNED: they
        -- can be recolored but not moved or deleted. Done commits and
        -- fires callback(sequence) exactly once; Cancel reverts to the
        -- sequence the modal was opened with; the modal ONLY closes
        -- via Done or Cancel.
        function Tab:CreateGradientPicker(text, defaultColorSequence, callback, itemOrder, options)
            local enabled = true
            local destroyed = false

            local function fallbackSequence()
                return ColorSequence.new(Color3.fromRGB(255, 120, 120), Color3.fromRGB(120, 120, 255))
            end

            local function keypointArray(seq)
                local keypoints = nil

                if typeof(seq) == "ColorSequence" then
                    keypoints = seq.Keypoints
                elseif type(seq) == "table" and type(seq.Keypoints) == "table" then
                    keypoints = seq.Keypoints
                else
                    return nil
                end

                if type(keypoints) ~= "table" or #keypoints < 2 then
                    return nil
                end

                local result = {}

                for _, kp in ipairs(keypoints) do
                    -- Roblox ColorSequenceKeypoints are datatypes (userdata);
                    -- mock/serialized rows are plain tables. Accept either.
                    local shapeOk = typeof(kp) == "ColorSequenceKeypoint" or type(kp) == "table"
                    local kpTime = tonumber(kp.Time)

                    if not shapeOk or typeof(kp.Value) ~= "Color3" or kpTime == nil then
                        return nil
                    end

                    result[#result + 1] = { t = clampUnit(kpTime), color = kp.Value }
                end

                table.sort(result, function(a, b) return a.t < b.t end)

                if result[1].t > 0 then
                    table.insert(result, 1, { t = 0, color = result[1].color })
                end

                result[1].t = 0

                if result[#result].t < 1 then
                    result[#result + 1] = { t = 1, color = result[#result].color }
                end

                result[#result].t = 1

                for index = 2, #result do
                    if result[index].t < result[index - 1].t + 0.001 then
                        result[index].t = math.min(1, result[index - 1].t + 0.001)
                    end
                end

                return result
            end

            if typeof(defaultColorSequence) == "ColorSequence" or (type(defaultColorSequence) == "table" and type(defaultColorSequence.Keypoints) == "table") then
                if not keypointArray(defaultColorSequence) then
                    libWarn("[MoonLib] CreateGradientPicker defaultColorSequence is invalid - ignoring")
                end
            elseif defaultColorSequence ~= nil then
                libWarn("[MoonLib] CreateGradientPicker defaultColorSequence expects a ColorSequence - ignoring")
                defaultColorSequence = nil
            end

            local stops = keypointArray(defaultColorSequence) or keypointArray(fallbackSequence())
            local committed = defaultColorSequence
            local openSnapshot = nil
            local selectedIndex = 1
            local hue, sat, val = 0, 1, 1

            local MAX_STOPS = 10

            local function buildSequence()
                local keypoints = {}

                for index, stop in ipairs(stops) do
                    keypoints[index] = ColorSequenceKeypoint.new(stop.t, stop.color)
                end

                return ColorSequence.new(keypoints)
            end

            committed = buildSequence()

            local function selectStop(index)
                selectedIndex = math.clamp(index, 1, #stops)
                local c = stops[selectedIndex].color
                local h2, s2, v2 = rgbToHsv(c.R, c.G, c.B)

                if s2 > 0 and v2 > 0 then
                    hue = h2
                end

                sat, val = s2, v2
            end

            -- ===== Row (title + committed preview) =====
            local Row = create("Frame", {
                Name = "GradientPicker",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 48),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Row, 9)
            addStroke(Row, Theme.ElementStroke, 1, 0.35)

            local TitleLabel = create("TextLabel", {
                Name = "Title",
                Parent = Row,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 0),
                Size = UDim2.new(0.36, -16, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = Theme.Text,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local PreviewButton = create("TextButton", {
                Name = "Preview",
                Parent = Row,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0.58, -16, 0, 26),
                Text = "",
                AutoButtonColor = false,
                ClipsDescendants = true,
                ZIndex = 8,
            })
            addCorner(PreviewButton, 8)
            addStroke(PreviewButton, Theme.ElementStroke, 1, 0.3)

            local rowGradient = Instance.new("UIGradient")
            rowGradient.Color = committed
            rowGradient.Rotation = 0
            rowGradient.Parent = PreviewButton

            -- ===== Modal =====
            local shell = createModalShell("GradientPicker", tostring(text), 300, 424, {
                BackdropDismiss = false,
                EscapeDismiss = false,
                CloseButton = false,
            })

            local barFrame = create("Frame", {
                Name = "GradientBar",
                Parent = shell.Panel,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 44),
                Size = UDim2.new(0, 268, 0, 44),
                ClipsDescendants = false,
                ZIndex = 123,
            })
            addCorner(barFrame, 9)

            local barGradient = Instance.new("UIGradient")
            barGradient.Color = committed
            barGradient.Rotation = 0
            barGradient.Parent = barFrame

            local handleObjs = {}

            local addStopButton = create("TextButton", {
                Name = "AddStop",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 100),
                Size = UDim2.new(0, 120, 0, 30),
                Font = Enum.Font.GothamBold,
                Text = "Add stop",
                TextColor3 = Theme.Text,
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 123,
            })
            addCorner(addStopButton, 8)
            trackSecondarySurface(addStopButton)

            local removeStopButton = create("TextButton", {
                Name = "RemoveStop",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -16, 0, 100),
                Size = UDim2.new(0, 120, 0, 30),
                Font = Enum.Font.GothamBold,
                Text = "Remove stop",
                TextColor3 = Theme.Text,
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 123,
            })
            addCorner(removeStopButton, 8)
            trackSecondarySurface(removeStopButton)

            -- Inline HSV editor for the selected stop (same math and
            -- layout family as the color picker element).
            local svFrame = create("Frame", {
                Name = "SVPanel",
                Parent = shell.Panel,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 140),
                Size = UDim2.new(0, 268, 0, 136),
                ClipsDescendants = true,
                ZIndex = 123,
            })
            addCorner(svFrame, 9)

            local satLayer = create("Frame", {
                Name = "Saturation",
                Parent = svFrame,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 123,
            })

            local satGradient = Instance.new("UIGradient")
            satGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1))
            satGradient.Rotation = 0
            satGradient.Parent = satLayer

            local valLayer = create("Frame", {
                Name = "Value",
                Parent = svFrame,
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 124,
            })

            pcall(function()
                local ramp = Instance.new("UIGradient")
                ramp.Rotation = 90
                ramp.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0),
                })
                ramp.Parent = valLayer
            end)

            local svKnob = create("Frame", {
                Name = "SVKnob",
                Parent = svFrame,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(0, 16, 0, 16),
                ZIndex = 125,
            })
            addCorner(svKnob, 16)
            addStroke(svKnob, Color3.fromRGB(30, 30, 30), 2, 0.1)

            local hueFrame = create("Frame", {
                Name = "HueBar",
                Parent = shell.Panel,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 284),
                Size = UDim2.new(0, 268, 0, 18),
                ClipsDescendants = false,
                ZIndex = 123,
            })
            addCorner(hueFrame, 9)

            pcall(function()
                local rainbow = Instance.new("UIGradient")
                rainbow.Rotation = 0
                rainbow.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
                })
                rainbow.Parent = hueFrame
            end)

            local hueKnob = create("Frame", {
                Name = "HueKnob",
                Parent = hueFrame,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(0, 12, 0, 22),
                ZIndex = 124,
            })
            addCorner(hueKnob, 4)
            addStroke(hueKnob, Color3.fromRGB(30, 30, 30), 2, 0.1)

            local previewSwatch = create("Frame", {
                Name = "Preview",
                Parent = shell.Panel,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 310),
                Size = UDim2.new(0, 44, 0, 26),
                ZIndex = 123,
            })
            addCorner(previewSwatch, 6)
            addStroke(previewSwatch, Theme.ElementStroke, 1, 0.2)

            local hexLabel = create("TextLabel", {
                Name = "HexLabel",
                Parent = shell.Panel,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 68, 0, 310),
                Size = UDim2.new(0, 96, 0, 26),
                Font = Enum.Font.Code,
                Text = "#FFFFFF",
                TextColor3 = Theme.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 123,
            })

            local rgbLabel = create("TextLabel", {
                Name = "RGBLabel",
                Parent = shell.Panel,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 158, 0, 310),
                Size = UDim2.new(0, 126, 0, 26),
                Font = Enum.Font.Gotham,
                Text = "",
                TextColor3 = Theme.MutedText,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 123,
            })

            local cancelButton = create("TextButton", {
                Name = "Cancel",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 16, 0, 350),
                Size = UDim2.new(0, 120, 0, 34),
                Font = Enum.Font.GothamBold,
                Text = "Cancel",
                TextColor3 = Theme.Text,
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 123,
            })
            addCorner(cancelButton, 8)
            trackSecondarySurface(cancelButton)

            local doneButton = create("TextButton", {
                Name = "Done",
                Parent = shell.Panel,
                BackgroundColor3 = Theme.Secondary,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -16, 0, 350),
                Size = UDim2.new(0, 120, 0, 34),
                Font = Enum.Font.GothamBold,
                Text = "Done",
                TextColor3 = textColorFor(Theme.Secondary),
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 123,
            })
            addCorner(doneButton, 8)

            local function render()
                local seq = buildSequence()

                pcall(function()
                    barGradient.Color = seq
                end)

                for index, stop in ipairs(stops) do
                    local knob = handleObjs[index]

                    if knob then
                        knob.Position = UDim2.new(0, 16 + stop.t * 268, 0, 66)
                        knob.BackgroundColor3 = stop.color

                        local stroke = knob:FindFirstChildOfClass("UIStroke")

                        if stroke then
                            stroke.Color = (index == selectedIndex) and Theme.Blue or Color3.fromRGB(30, 30, 30)
                            stroke.Thickness = (index == selectedIndex) and 2 or 1
                        end
                    end
                end

                local isEndpoint = (selectedIndex == 1 or selectedIndex == #stops)
                removeStopButton.BackgroundTransparency = isEndpoint and 0.5 or 0
                removeStopButton.TextColor3 = isEndpoint and Theme.MutedText or Theme.Text

                local selected = stops[selectedIndex]
                previewSwatch.BackgroundColor3 = selected.color
                hexLabel.Text = colorToHex(selected.color)
                rgbLabel.Text = ("%d, %d, %d"):format(
                    clampByte(selected.color.R * 255),
                    clampByte(selected.color.G * 255),
                    clampByte(selected.color.B * 255))

                pcall(function()
                    satGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), hsvColor(hue, 1, 1))
                end)

                svKnob.Position = UDim2.new(sat, 0, 1 - val, 0)
                hueKnob.Position = UDim2.new(hue, 0, 0.5, 0)
                TitleLabel.TextColor3 = enabled and Theme.Text or Theme.MutedText
                PreviewButton.BackgroundTransparency = enabled and 0 or 0.45
            end

            local function svInputToValues(input)
                local pos = input and input.Position

                if not pos then
                    return
                end

                local absPos = svFrame.AbsolutePosition
                local size = svFrame.AbsoluteSize

                if size.X > 0 and size.Y > 0 then
                    sat = clampUnit((pos.X - absPos.X) / size.X)
                    val = clampUnit(1 - (pos.Y - absPos.Y) / size.Y)
                end
            end

            local function hueInputToValue(input)
                local pos = input and input.Position

                if not pos then
                    return
                end

                local absPos = hueFrame.AbsolutePosition
                local size = hueFrame.AbsoluteSize

                if size.X > 0 then
                    hue = clampUnit((pos.X - absPos.X) / size.X)
                end
            end

            local dragging = nil -- "sv" | "hue" | "stop" | nil
            local stopDragIndex = nil
            local dragMoveConn, dragEndConn = nil, nil

            local function stopInputToValue(input)
                local pos = input and input.Position

                if not pos then
                    return
                end

                local absPos = barFrame.AbsolutePosition
                local size = barFrame.AbsoluteSize
                local t = (size.X > 0) and clampUnit((pos.X - absPos.X) / size.X) or 0
                local lower = (stopDragIndex > 1) and (stops[stopDragIndex - 1].t + 0.001) or 0
                local upper = (stopDragIndex < #stops) and (stops[stopDragIndex + 1].t - 0.001) or 1

                stops[stopDragIndex].t = math.max(lower, math.min(upper, t))
            end

            local function stopDragging()
                dragging = nil
                stopDragIndex = nil

                if dragMoveConn then
                    pcall(function() dragMoveConn:Disconnect() end)
                    dragMoveConn = nil
                end

                if dragEndConn then
                    pcall(function() dragEndConn:Disconnect() end)
                    dragEndConn = nil
                end
            end

            local function startDragging(kind, index)
                stopDragging()
                dragging = kind
                stopDragIndex = index

                dragMoveConn = UserInputService.InputChanged:Connect(function(input)
                    if dragging == "sv" then
                        svInputToValues(input)
                        stops[selectedIndex].color = hsvColor(hue, sat, val)
                        render()
                    elseif dragging == "hue" then
                        hueInputToValue(input)
                        stops[selectedIndex].color = hsvColor(hue, sat, val)
                        render()
                    elseif dragging == "stop" and stopDragIndex then
                        stopInputToValue(input)
                        render()
                    end
                end)

                dragEndConn = UserInputService.InputEnded:Connect(function()
                    stopDragging()
                end)
            end

            local function isPrimaryPress(input)
                local inputType = input and input.UserInputType

                return inputType == nil
                    or inputType == Enum.UserInputType.MouseButton1
                    or inputType == Enum.UserInputType.Touch
            end

            svFrame.InputBegan:Connect(function(input, gameProcessed)
                if not enabled or destroyed or gameProcessed == true or not isPrimaryPress(input) then
                    return
                end

                svInputToValues(input)
                stops[selectedIndex].color = hsvColor(hue, sat, val)
                startDragging("sv")
                render()
            end)

            hueFrame.InputBegan:Connect(function(input, gameProcessed)
                if not enabled or destroyed or gameProcessed == true or not isPrimaryPress(input) then
                    return
                end

                hueInputToValue(input)
                stops[selectedIndex].color = hsvColor(hue, sat, val)
                startDragging("hue")
                render()
            end)

            -- Stop handles are wired at creation time inside rebuildHandles'
            -- caller path; here we bind a single persistent handler per press
            -- via a helper so newly created handles work immediately.
            local function bindHandle(handle, indexGetter)
                handle.InputBegan:Connect(function(input, gameProcessed)
                    if not enabled or destroyed or gameProcessed == true or not isPrimaryPress(input) then
                        return
                    end

                    local index = indexGetter()

                    if not index or not stops[index] then
                        return
                    end

                    selectStop(index)

                    -- Endpoints are pinned: they select, they never drag.
                    if index == 1 or index == #stops then
                        stopDragging()
                    else
                        startDragging("stop", index)
                    end

                    render()
                end)
            end

            local function rebuildHandles()
                for _, handle in ipairs(handleObjs) do
                    pcall(function()
                        handle:Destroy()
                    end)
                end

                handleObjs = {}

                for index in ipairs(stops) do
                    local handle = create("Frame", {
                        Name = "GradientStop" .. index,
                        Parent = shell.Panel,
                        BackgroundColor3 = stops[index].color,
                        BorderSizePixel = 0,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0, 16 + stops[index].t * 268, 0, 66),
                        Size = UDim2.new(0, 14, 0, 30),
                        ZIndex = 126,
                    })
                    addCorner(handle, 4)
                    addStroke(handle, Color3.fromRGB(30, 30, 30), 1, 0)
                    handleObjs[index] = handle

                    bindHandle(handle, function()
                        return index
                    end)
                end

                render()
            end

            addStopButton.MouseButton1Click:Connect(function()
                if not enabled or destroyed or #stops >= MAX_STOPS then
                    return
                end

                local selected = stops[selectedIndex]
                local nextStop = stops[selectedIndex + 1]
                local newT, newColor

                if nextStop then
                    newT = (selected.t + nextStop.t) / 2
                    newColor = selected.color:Lerp(nextStop.color, 0.5)
                else
                    local prevStop = stops[selectedIndex - 1]

                    if prevStop then
                        newT = (prevStop.t + selected.t) / 2
                        newColor = prevStop.color:Lerp(selected.color, 0.5)
                    else
                        newT = selected.t / 2
                        newColor = selected.color
                    end
                end

                table.insert(stops, selectedIndex + 1, { t = newT, color = newColor })
                selectStop(selectedIndex + 1)
                rebuildHandles()
            end)

            removeStopButton.MouseButton1Click:Connect(function()
                if not enabled or destroyed then
                    return
                end

                if selectedIndex == 1 or selectedIndex == #stops then
                    -- Endpoints can only be recolored, never deleted.
                    return
                end

                table.remove(stops, selectedIndex)
                selectStop(math.clamp(selectedIndex, 1, #stops))
                rebuildHandles()
            end)

            shell.OnVisibility = function(visible)
                if not visible then
                    stopDragging()
                end
            end

            shell.OnDismiss = function()
                -- Cancel: discard the edits; the committed sequence
                -- was never touched.
                if openSnapshot then
                    stops = {}

                    for _, stop in ipairs(openSnapshot) do
                        stops[#stops + 1] = { t = stop.t, color = stop.color }
                    end
                end

                stopDragging()
                selectStop(1)
                rebuildHandles()
                shell.Close()
            end

            cancelButton.MouseButton1Click:Connect(function()
                shell.OnDismiss()
            end)

            doneButton.MouseButton1Click:Connect(function()
                stopDragging()
                committed = buildSequence()

                pcall(function()
                    rowGradient.Color = committed
                end)

                shell.Close()

                if callback then
                    pcallCallback(callback, committed)
                end
            end)

            local function openModal()
                if not enabled or destroyed then
                    return
                end

                openSnapshot = {}

                for _, stop in ipairs(stops) do
                    openSnapshot[#openSnapshot + 1] = { t = stop.t, color = stop.color }
                end

                selectStop(1)
                rebuildHandles()
                shell.Open()
            end

            PreviewButton.MouseButton1Click:Connect(openModal)

            local hoverPreview = trackHover(PreviewButton, function(hovered)
                if not enabled then
                    return
                end

                PreviewButton.BackgroundTransparency = hovered and 0.15 or 0
            end)

            PreviewButton.MouseEnter:Connect(function() hoverPreview.hovered = true end)
            PreviewButton.MouseLeave:Connect(function() hoverPreview.hovered = false end)

            local GradientPickerObject = {
                Frame = Row,
            }

            function GradientPickerObject:GetValue()
                return committed
            end

            function GradientPickerObject:SetValue(newSequence, callCallback)
                local parsed = keypointArray(newSequence)

                if not parsed then
                    libWarn("[MoonLib] GradientPicker SetValue expects a ColorSequence")
                    return false
                end

                stops = parsed
                committed = buildSequence()

                pcall(function()
                    rowGradient.Color = committed
                end)

                if shell.IsOpen() then
                    selectStop(1)
                    rebuildHandles()
                end

                if callCallback and callback then
                    pcallCallback(callback, committed)
                end

                return true
            end

            function GradientPickerObject:IsEnabled()
                return enabled
            end

            function GradientPickerObject:SetEnabled(value_)
                enabled = value_ == true
                render()
                return enabled
            end

            function GradientPickerObject:Destroy()
                destroyed = true
                stopDragging()

                pcall(function()
                    if self._tooltip then
                        self._tooltip:Destroy()
                    end
                end)

                pcall(function()
                    shell.Overlay:Destroy()
                end)

                Row:Destroy()
                return true
            end

            attachElementOptions(GradientPickerObject, Row, PreviewButton, { PreviewButton }, options)

            selectStop(1)
            rebuildHandles()
            finish(Row)

            return GradientPickerObject
        end

        function Tab:CreateDropdown(text, options, callback, itemOrder, customColor, multiSelect, optionsTable)
            assert(
                type(options) == "table" or type(options) == "function",
                "MoonLib CreateDropdown options must be a table or a function returning a table"
            )

            local isMulti =
                multiSelect == true
                or (
                    type(multiSelect) == "string"
                    and string.lower(multiSelect) == "multi"
                )

            local currentSource = options
            local refreshOnOpen = true

            local sortedOptions = {}
            local optionButtons = {}

            local baseColor = customColor or Theme.Card
            local isOpen = false

            local DropdownFrame = create("Frame", {
                Name = tostring(text) .. "Dropdown",
                Parent = Page,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 50),
                LayoutOrder = itemOrder or 0,
                ClipsDescendants = false,
                ZIndex = 30,
            })

            local Header = create("TextButton", {
                Name = "Header",
                Parent = DropdownFrame,
                BackgroundColor3 = baseColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 48),
                Font = Enum.Font.GothamBold,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 31,
            })

            addCorner(Header, 9)
            addStroke(
                Header,
                customColor or Theme.ElementStroke,
                1,
                customColor and 0.18 or 0.35
            )

            create("TextLabel", {
                Name = "Title",
                Parent = Header,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 0),
                Size = UDim2.new(0.45, 0, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = tostring(text),
                TextColor3 = textColorFor(baseColor),
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 32,
            })

            local SelectedText = create("TextLabel", {
                Name = "Selected",
                Parent = Header,
                BackgroundTransparency = 1,
                Position = UDim2.new(0.45, 0, 0, 0),
                Size = UDim2.new(0.43, -5, 1, 0),
                Font = Enum.Font.Gotham,
                Text = "Select...",
                TextColor3 = Theme.SecondaryText,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 32,
            })

            local Arrow = create("TextLabel", {
                Name = "Arrow",
                Parent = Header,
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -34, 0, 0),
                Size = UDim2.new(0, 22, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = "▼",
                TextColor3 = Theme.BlueLight,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Center,
                ZIndex = 32,
            })

            local OptionsFrame = create("Frame", {
                Name = "Options",
                Parent = DropdownFrame,
                BackgroundColor3 = Theme.Panel,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 0, 56),
                Size = UDim2.new(1, 0, 0, 0),
                Visible = false,
                ClipsDescendants = false,
                ZIndex = 40,
            })

            addCorner(OptionsFrame, 10)
            addStroke(OptionsFrame, Theme.ElementStroke, 1, 0.25)

            create("UIListLayout", {
                Parent = OptionsFrame,
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
            })

            create("UIPadding", {
                Parent = OptionsFrame,
                PaddingLeft = UDim.new(0, 4),
                PaddingRight = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                PaddingBottom = UDim.new(0, 4),
            })

            local function resolveOptions(source)
                local result = source

                if type(result) == "function" then
                    local success, returned = pcall(result)

                    if not success then
                        libWarn("MoonLib dropdown options function failed: " .. tostring(returned))
                        return {}
                    end

                    result = returned
                end

                if type(result) ~= "table" then
                    libWarn("MoonLib dropdown options must be a table or a function returning a table")
                    return {}
                end

                return result
            end

            local function getSelection()
                local selectedNames = {}
                local selectedIds = {}

                for _, option in ipairs(sortedOptions) do
                    if option.Selected then
                        table.insert(selectedNames, option.Value)
                        table.insert(selectedIds, option.Key)
                    end
                end

                return selectedNames, selectedIds
            end

            local function refreshHeader()
                local names = getSelection()

                if #names == 0 then
                    SelectedText.Text = "Select..."
                elseif not isMulti then
                    SelectedText.Text = names[1]
                elseif #names == 1 then
                    SelectedText.Text = names[1]
                else
                    SelectedText.Text = tostring(#names) .. " selected"
                end
            end

            -- Single writer for an option button's colors. Reads the
            -- option's hover flag so theme refreshes (refreshDynamic /
            -- refreshAllHovers) never clobber the hover state: a hovered
            -- button keeps its hover palette (BlueLight/brightened Secondary) with the
            -- CURRENT theme values instead of snapping back to the base
            -- colors. Also cancels any in-flight hover tween so a stale
            -- tween can never override a finished MouseLeave/refresh.
            local function unselectedOptionHover()
                return Theme.Secondary:Lerp(Color3.new(1, 1, 1), 0.12)
            end

            local function applyOptionColor(option)
                local button = optionButtons[option]

                if not button then
                    return
                end

                cancelTweens(button)

                local hovered = option.Hovered == true
                local background
                local text

                if option.Selected then
                    background = hovered and Theme.BlueLight or Theme.Blue
                    text = textColorFor(background)
                else
                    background = hovered and unselectedOptionHover() or Theme.Secondary
                    text = Theme.Text
                end

                button.BackgroundColor3 = background
                button.TextColor3 = text
            end

            local function getOptionsHeight()
                if #sortedOptions == 0 then
                    return 0
                end

                return (#sortedOptions * 36) + ((#sortedOptions - 1) * 4) + 8
            end

            local function updateDropdownSize()
                local height = getOptionsHeight()

                if isOpen and height > 0 then
                    OptionsFrame.Visible = true
                    OptionsFrame.Size = UDim2.new(1, 0, 0, height)
                    DropdownFrame.Size = UDim2.new(1, -8, 0, 56 + height)
                    Arrow.Text = "▲"
                else
                    OptionsFrame.Visible = false
                    OptionsFrame.Size = UDim2.new(1, 0, 0, 0)
                    DropdownFrame.Size = UDim2.new(1, -8, 0, 50)
                    Arrow.Text = "▼"
                end

                updateCanvas(Page, PageLayout)
            end

            local function fireCallback()
                if not callback then
                    return
                end

                local names, ids = getSelection()

                if isMulti then
                    pcallCallback(callback, names, ids)
                else
                    pcallCallback(callback, names[1], ids[1])
                end
            end

            local function rebuildOptions(newSource)
                if newSource ~= nil then
                    currentSource = newSource
                end

                local source = resolveOptions(currentSource)

                local selectedBefore = {}

                for _, option in ipairs(sortedOptions) do
                    if option.Selected then
                        selectedBefore[option.Value] = true
                    end
                end

                for _, button in pairs(optionButtons) do
                    pcall(function()
                        button:Destroy()
                    end)
                end

                for index = #sortedOptions, 1, -1 do
                    sortedOptions[index] = nil
                end

                for key in pairs(optionButtons) do
                    optionButtons[key] = nil
                end

                for key, value in pairs(source) do
                    if type(value) == "string" or type(value) == "number" then
                        table.insert(sortedOptions, {
                            Key = key,
                            Value = tostring(value),
                            Selected = selectedBefore[tostring(value)] == true,
                        })
                    end
                end

                table.sort(sortedOptions, function(a, b)
                    if type(a.Key) == "number" and type(b.Key) == "number" then
                        return a.Key < b.Key
                    end

                    return tostring(a.Key) < tostring(b.Key)
                end)

                for index, option in ipairs(sortedOptions) do
                    local OptionButton = create("TextButton", {
                        Name = "Option_" .. tostring(index),
                        Parent = OptionsFrame,
                        BackgroundColor3 = Theme.Secondary,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, -8, 0, 36),
                        Font = Enum.Font.GothamBold,
                        Text = option.Value,
                        TextColor3 = Theme.Text,
                        TextSize = 14,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        AutoButtonColor = false,
                        LayoutOrder = index,
                        ZIndex = 41,
                    })

                    OptionButton.Position = UDim2.new(0, 4, 0, 0)

                    addCorner(OptionButton, 7)

                    create("UIPadding", {
                        Parent = OptionButton,
                        PaddingLeft = UDim.new(0, 10),
                    })

                    optionButtons[option] = OptionButton

                    local optionHover = trackHover(OptionButton, function(hovered)
                        option.Hovered = hovered
                        applyOptionColor(option)
                    end)

                    OptionButton.MouseEnter:Connect(function()
                        optionHover.hovered = true
                        option.Hovered = true
                        makeTween(OptionButton, 0.12, {
                            BackgroundColor3 = option.Selected and Theme.BlueLight or unselectedOptionHover(),
                        })
                    end)

                    OptionButton.MouseLeave:Connect(function()
                        optionHover.hovered = false
                        option.Hovered = false
                        -- Cancels the in-flight MouseEnter tween (via
                        -- applyOptionColor) so the final color is the
                        -- current-theme base, not a stale tween target.
                        applyOptionColor(option)
                    end)

                    registerDynamicRefresher(function()
                        if OptionButton.Parent == nil then
                            return false
                        end

                        applyOptionColor(option)
                        return true
                    end)

                    OptionButton.MouseButton1Click:Connect(function()
                        if isMulti then
                            option.Selected = not option.Selected
                        else
                            for _, other in ipairs(sortedOptions) do
                                other.Selected = false
                            end

                            option.Selected = true
                            isOpen = false
                        end

                        for _, other in ipairs(sortedOptions) do
                            applyOptionColor(other)
                        end

                        refreshHeader()
                        updateDropdownSize()
                        fireCallback()
                    end)

                    applyOptionColor(option)
                end

                refreshHeader()
                updateDropdownSize()
            end

            local headerHover = trackHover(Header, function(hovered)
                if hovered then
                    Header.BackgroundColor3 = hoverColorFor(customColor or Theme.Card)
                else
                    Header.BackgroundColor3 = customColor or Theme.Card
                end
            end)

            Header.MouseEnter:Connect(function()
                headerHover.hovered = true
                makeTween(Header, 0.12, {
                    BackgroundColor3 = hoverColorFor(customColor or Theme.Card),
                })
            end)

            Header.MouseLeave:Connect(function()
                headerHover.hovered = false
                makeTween(Header, 0.12, {
                    BackgroundColor3 = customColor or Theme.Card,
                })
            end)

            Header.MouseButton1Click:Connect(function()
                isOpen = not isOpen

                if isOpen and refreshOnOpen then
                    rebuildOptions()
                else
                    updateDropdownSize()
                end
            end)

            local DropdownObject = {
                Frame = DropdownFrame,
            }

            attachElementOptions(DropdownObject, DropdownFrame, Header, { Header }, optionsTable)

            function DropdownObject:GetValue()
                local names = getSelection()

                if isMulti then
                    return names
                end

                return names[1]
            end

            function DropdownObject:GetIds()
                local _, ids = getSelection()

                if isMulti then
                    return ids
                end

                return ids[1]
            end

            function DropdownObject:GetSelection()
                return getSelection()
            end

            function DropdownObject:GetMode()
                return isMulti and "Multi" or "Single"
            end

            function DropdownObject:SetOpen(value)
                isOpen = value == true
                updateDropdownSize()
            end

            function DropdownObject:IsOpen()
                return isOpen
            end

            function DropdownObject:Clear(callCallback)
                for _, option in ipairs(sortedOptions) do
                    option.Selected = false
                    applyOptionColor(option)
                end

                refreshHeader()
                updateDropdownSize()

                if callCallback and callback then
                    fireCallback()
                end
            end

            function DropdownObject:SetValue(value, callCallback)
                local requestedValues = {}

                if isMulti then
                    if type(value) ~= "table" then
                        return false
                    end

                    requestedValues = value
                else
                    requestedValues = { value }
                end

                for _, option in ipairs(sortedOptions) do
                    option.Selected = false
                end

                local matched = false

                for _, requested in ipairs(requestedValues) do
                    for _, option in ipairs(sortedOptions) do
                        if option.Value == tostring(requested)
                            or option.Key == requested then

                            option.Selected = true
                            matched = true
                            break
                        end
                    end
                end

                for _, option in ipairs(sortedOptions) do
                    applyOptionColor(option)
                end

                refreshHeader()

                if not isMulti then
                    isOpen = false
                end

                updateDropdownSize()

                if callCallback and matched then
                    fireCallback()
                end

                return matched
            end

            function DropdownObject:Refresh(newOptions, callCallback)
                rebuildOptions(newOptions)

                if callCallback and callback then
                    fireCallback()
                end

                return true
            end

            function DropdownObject:SetOptions(newOptions, callCallback)
                return self:Refresh(newOptions, callCallback)
            end

            function DropdownObject:GetOptions()
                local values = {}
                local ids = {}

                for _, option in ipairs(sortedOptions) do
                    table.insert(values, option.Value)
                    table.insert(ids, option.Key)
                end

                return values, ids
            end

            function DropdownObject:SetRefreshOnOpen(value)
                refreshOnOpen = value == true
            end

            function DropdownObject:GetSource()
                return currentSource
            end

            function DropdownObject:Destroy()
                DropdownFrame:Destroy()
            end

            rebuildOptions()

            return finish(DropdownObject)
        end

        -- In-page announcement banner. Colors follow the same rules as
        -- toasts: Info = accent, Success/Warn/Error forced.
        function Tab:CreateAnnouncement(annTitle, message, state, itemOrder, color, icon, options)
            local customAccent = color
            local currentState = normalizeAnnouncementState(state)
            local accent = announceAccent(currentState, customAccent)

            logConsoleEntry(currentState, tostring(message or ""), "announcement", accent)

            local Banner = create("Frame", {
                Name = "Announcement",
                Parent = Page,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -8, 0, 64),
                LayoutOrder = itemOrder or 0,
                ZIndex = 7,
            })

            addCorner(Banner, 10)
            local stroke = addStroke(Banner, accent, 1.5, 0.08)

            local IconHolder = create("Frame", {
                Name = "IconHolder",
                Parent = Banner,
                BackgroundColor3 = accent,
                BackgroundTransparency = 0.82,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 11, 0.5, -17),
                Size = UDim2.new(0, 34, 0, 34),
                ZIndex = 8,
            })

            addCorner(IconHolder, 8)
            local iconStroke = addStroke(IconHolder, accent, 1, 0.25)

            local Glyph = create("TextLabel", {
                Name = "Glyph",
                Parent = IconHolder,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = stateGlyph(currentState),
                TextColor3 = accent,
                TextSize = 16,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 9,
            })

            -- Icon resolution: a per-call icon override wins; otherwise the
            -- Custom type falls back to the window's custom icon setting
            -- (a star glyph is used when none is configured).
            local iconOverrideSet = icon ~= nil
            local explicitIcon = iconOverrideSet and normalizeImage(icon) or nil

            local function resolveBannerIcon()
                if iconOverrideSet then
                    return explicitIcon
                end

                if currentState == "Custom" and announceCustomIcon then
                    return normalizeImage(announceCustomIcon)
                end

                return nil
            end

            local iconImage

            local function refreshBannerIcon()
                local img = resolveBannerIcon()

                if img then
                    if not iconImage then
                        iconImage = create("ImageLabel", {
                            Name = "IconImage",
                            Parent = IconHolder,
                            BackgroundTransparency = 1,
                            Size = UDim2.new(1, -8, 1, -8),
                            Position = UDim2.new(0, 4, 0, 4),
                            ScaleType = Enum.ScaleType.Fit,
                            ZIndex = 9,
                        })
                    end

                    iconImage.Image = img
                    iconImage.ImageColor3 = accent
                    iconImage.Visible = true
                    Glyph.Visible = false
                else
                    if iconImage then
                        iconImage.Visible = false
                    end

                    Glyph.Visible = true
                end
            end

            refreshBannerIcon()

            if currentState == "Custom" and typeof(customAccent) == "Color3" then
                pinCustomAccent(Banner, accent)
            end

            local TitleLabel = create("TextLabel", {
                Name = "Title",
                Parent = Banner,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 56, 0, 8),
                Size = UDim2.new(1, -100, 0, 18),
                Font = Enum.Font.GothamBold,
                Text = tostring(annTitle or defaultStateTitle(currentState)),
                TextColor3 = Theme.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            })

            local messageHolder = create("Frame", {
                Name = "MessageHolder",
                Parent = Banner,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 56, 0, 27),
                Size = UDim2.new(1, -100, 0, 26),
                ClipsDescendants = true,
                ZIndex = 8,
            })

            local MessageLabel = create("TextLabel", {
                Name = "Message",
                Parent = messageHolder,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Font = Enum.Font.Gotham,
                Text = tostring(message or ""),
                TextColor3 = Theme.SecondaryText,
                TextSize = 12,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                ZIndex = 9,
            })

            local DismissButton = create("TextButton", {
                Name = "Dismiss",
                Parent = Banner,
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -34, 0.5, -13),
                Size = UDim2.new(0, 26, 0, 26),
                Font = Enum.Font.GothamBold,
                Text = "×",
                TextColor3 = Theme.MutedText,
                TextSize = 16,
                AutoButtonColor = false,
                ZIndex = 10,
            })

            local dismissHover = trackHover(DismissButton, function(hovered)
                DismissButton.TextColor3 = hovered and Theme.Text or Theme.MutedText
            end)

            DismissButton.MouseEnter:Connect(function()
                dismissHover.hovered = true
                makeTween(DismissButton, 0.12, { TextColor3 = Theme.Text })
            end)

            DismissButton.MouseLeave:Connect(function()
                dismissHover.hovered = false
                makeTween(DismissButton, 0.12, { TextColor3 = Theme.MutedText })
            end)

            local AnnouncementObject = {}

            local function applyState(newState, newColor)
                if newColor ~= nil then
                    customAccent = newColor
                end

                currentState = normalizeAnnouncementState(newState)
                accent = announceAccent(currentState, customAccent)

                stroke.Color = accent
                IconHolder.BackgroundColor3 = accent
                iconStroke.Color = accent
                Glyph.TextColor3 = accent
                Glyph.Text = stateGlyph(currentState)

                if iconImage then
                    iconImage.ImageColor3 = accent
                end

                refreshBannerIcon()
            end

            announceRefreshers[#announceRefreshers + 1] = function()
                if Banner.Parent == nil then
                    return false
                end

                applyState(currentState, customAccent)
                refreshBannerIcon()
                return true
            end

            function AnnouncementObject:SetState(newState, color)
                applyState(newState, color)
                return currentState
            end

            function AnnouncementObject:SetColor(color)
                if typeof(color) ~= "Color3" then
                    libWarn("[MoonLib] SetColor expects a Color3")
                    return false
                end

                applyState(currentState, color)
                return true
            end

            function AnnouncementObject:GetColor()
                return accent
            end

            function AnnouncementObject:GetState()
                return currentState
            end

            function AnnouncementObject:SetTitle(newTitle)
                TitleLabel.Text = tostring(newTitle or "")
                return true
            end

            function AnnouncementObject:GetTitle()
                return TitleLabel.Text
            end

            function AnnouncementObject:SetMessage(newMessage)
                MessageLabel.Text = tostring(newMessage or "")
                return true
            end

            function AnnouncementObject:GetMessage()
                return MessageLabel.Text
            end

            function AnnouncementObject:SetIcon(image)
                if image == nil or image == "" then
                    -- Reset to the window default (star, or the custom
                    -- icon set through SetAnnounceCustomIcon).
                    iconOverrideSet = false
                    explicitIcon = nil
                    refreshBannerIcon()
                    return true
                end

                local normalized = normalizeImage(image)

                if not normalized then
                    libWarn("[MoonLib] SetIcon expects an image id, rbxassetid or nil to reset")
                    return false
                end

                iconOverrideSet = true
                explicitIcon = normalized
                refreshBannerIcon()
                return true
            end

            function AnnouncementObject:Dismiss()
                Banner:Destroy()
            end

            AnnouncementObject.Destroy = AnnouncementObject.Dismiss

            attachElementOptions(AnnouncementObject, Banner, Banner, nil, options)

            DismissButton.MouseButton1Click:Connect(function()
                AnnouncementObject:Dismiss()
            end)

            finish(Banner)

            return AnnouncementObject
        end

        record.TabObject = Tab

        -- ===== Guarded element constructors =====
        -- Every element factory is pcall-wrapped: a bad argument or an
        -- internal failure reports via AnnounceError (and the console
        -- buffer) instead of erroring the caller's script / signal.
        -- On failure the constructor returns nil.
        do
            local guarded = {
                "CreateLabel", "CreateHeader", "CreateInfoCard", "CreateStatCard",
                "CreateButton", "CreateDangerButton", "CreateProgress", "CreateToggle",
                "CreateSlider", "CreateTextbox", "CreateKeybind", "CreateDropdown",
                "CreateAnnouncement", "CreateColorPicker", "CreateKeybindRecorder",
                "CreateNumberInput", "CreateOptionSelector", "CreateCopyButton", "CreateGradientPicker",
            }

            for _, name in ipairs(guarded) do
                local original = Tab[name]

                if type(original) == "function" then
                    Tab[name] = function(tabSelf, ...)
                        local ok, result = pcall(original, tabSelf, ...)

                        if not ok then
                            local message = tostring(result)
                            logConsoleEntry("Error", message, name)

                            pcall(function()
                                Window:AnnounceError(
                                    ("MoonLib element %s failed: %s"):format(name, string.sub(message, 1, 120)),
                                    "MoonLib", 8)
                            end)

                            return nil
                        end

                        return result
                    end
                end
            end
        end

        return Tab
    end

    -- Find a tab created by Window:CreateTab, by name (case-insensitive).
    -- Useful for spawning elements on another tab:
    --   local Logs = Window:GetTab("Logs")
    --   Logs:CreateProgress("Banning...", "0/20", nil, nil, 8)
    function Window:GetTab(name)
        local wanted = tostring(name or ""):lower()

        for _, record in ipairs(tabs) do
            if tostring(record.Name):lower() == wanted then
                return record.TabObject
            end
        end

        libWarn("[MoonLib] No tab named '" .. tostring(name) .. "'")
        return nil
    end

    -- =================================================
    --  Window API
    -- =================================================

    function Window:SetTitle(newTitle)
        WindowTitle.Text = tostring(newTitle or "")
    end

    function Window:GetTitle()
        return WindowTitle.Text
    end

    function Window:SetWindowImage(image)
        applyLogoImage(image)
    end

    function Window:SetImage(image)
        applyLogoImage(image)
    end

    function Window:SetUser(name, role, avatarImage, roleColor)
        if name ~= nil then
            UserNameLabel.Text = tostring(name)
            AvatarFallback.Text = string.upper(string.sub(tostring(name), 1, 1))
        end

        if role ~= nil then
            UserRoleLabel.Text = tostring(role)
        end

        if typeof(roleColor) == "Color3" then
            UserRoleLabel.TextColor3 = roleColor
        end

        if avatarImage ~= nil then
            local normalized = normalizeImage(avatarImage)

            if normalized then
                AvatarImage.Image = normalized
                AvatarImage.Visible = true
                AvatarFallback.Visible = false
            end
        end

        return true
    end

    function Window:SetUserVisible(state)
        UserCard.Visible = state == true
        return UserCard.Visible
    end

    -- Whole-window zoom (0.5 - 2.0, pivots around the window's center).
    function Window:SetWindowScale(value)
        local scale = tonumber(value)

        if not scale then
            libWarn("[MoonLib] SetWindowScale expects a number between 0.5 and 2")
            return false
        end

        scale = math.min(math.max(scale, 0.5), 2)
        windowScaleValue = scale

        local tweened = false

        pcall(function()
            makeTween(WindowScale, 0.2, { Scale = scale }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
            tweened = true
        end)

        if not tweened then
            pcall(function()
                WindowScale.Scale = scale
            end)
        end

        return true, scale
    end

    function Window:GetWindowScale()
        return windowScaleValue
    end

    -- Collapsible sidebar (icon rail). Sidebar, its divider and the
    -- content area tween to the rail width; tab labels and the
    -- window title hide, badges collapse to corner dots (see
    -- record.UpdateBadge), the user card collapses to avatar +
    -- status dot, and icon-less tabs show their first letter.
    local function applySidebarCollapse(collapsed)
        local width = collapsed and SIDEBAR_RAIL_WIDTH or SIDEBAR_WIDTH
        local x = width + PADDING

        makeTween(Sidebar, 0.22, { Size = UDim2.new(0, width, 1, 0) })
        makeTween(SidebarDivider, 0.22, { Position = UDim2.new(0, width, 0, 18) })
        makeTween(ContentArea, 0.22, {
            Position = UDim2.new(0, x, 0, 0),
            Size = UDim2.new(1, -(x + PADDING), 1, 0),
        })

        SidebarToggle.Text = collapsed and "›" or "‹"
        WindowTitle.Visible = not collapsed

        for _, ref in ipairs(sidebarCollapseRefs) do
            if ref.title then
                ref.title.Visible = not collapsed
            end

            if ref.icon then
                ref.icon.Position = collapsed
                    and UDim2.new(0.5, -10, 0.5, -10)
                    or UDim2.new(0, 12, 0.5, -10)
            end

            if ref.railLetter then
                ref.railLetter.Visible = collapsed and ref.icon == nil
            end

            if ref.updateBadge then
                pcall(ref.updateBadge)
            end
        end

        UserNameLabel.Visible = not collapsed
        UserRoleLabel.Visible = not collapsed

        AvatarHolder.Position = collapsed
            and UDim2.new(0.5, -19, 0.5, -19)
            or UDim2.new(0, 10, 0.5, -19)

        LogoIcon.Position = collapsed
            and UDim2.new(0.5, -19, 0, 15)
            or UDim2.new(0, 18, 0, 15)

        LogoImage.Position = collapsed
            and UDim2.new(0.5, -19, 0, 15)
            or UDim2.new(0, 18, 0, 15)
    end

    function Window:SetSidebarCollapsed(collapsed)
        local value = collapsed == true

        if sidebarCollapsed == value then
            return true
        end

        sidebarCollapsed = value
        applySidebarCollapse(sidebarCollapsed)

        return true
    end

    function Window:GetSidebarCollapsed()
        return sidebarCollapsed
    end

    function Window:ToggleSidebar()
        return Window:SetSidebarCollapsed(not sidebarCollapsed)
    end

    SidebarToggle.MouseButton1Click:Connect(function()
        Window:ToggleSidebar()
    end)

    -- Granular user card controls.
    function Window:SetProfileName(name)
        name = tostring(name or "")

        UserNameLabel.Text = name
        AvatarFallback.Text = string.upper(string.sub(name, 1, 1))

        return true
    end

    function Window:GetProfileName()
        return UserNameLabel.Text
    end

    function Window:SetProfileRank(rank, color)
        UserRoleLabel.Text = tostring(rank == nil and "" or rank)

        if typeof(color) == "Color3" then
            UserRoleLabel.TextColor3 = color
        end

        return true
    end

    function Window:GetProfileRank()
        return UserRoleLabel.Text
    end

    function Window:SetProfileRankColor(color)
        if typeof(color) ~= "Color3" then
            libWarn("[MoonLib] SetProfileRankColor expects a Color3")
            return false
        end

        UserRoleLabel.TextColor3 = color
        return true
    end

    function Window:SetProfileCardColor(color)
        if typeof(color) ~= "Color3" then
            libWarn("[MoonLib] SetProfileCardColor expects a Color3")
            return false
        end

        UserCard.BackgroundColor3 = color
        return true
    end

    -- Presence bubble controls.
    function Window:SetPresenceColor(color)
        if typeof(color) ~= "Color3" then
            libWarn("[MoonLib] SetPresenceColor expects a Color3")
            return false
        end

        presenceColor = color
        applyPresence()

        return true
    end

    function Window:GetPresenceColor()
        return presenceColor
    end

    function Window:SetPresenceStyle(style)
        local value = string.lower(tostring(style or ""))

        if value == "dot" then
            presenceStyle = "Dot"
        elseif value == "ring" then
            presenceStyle = "Ring"
        elseif value == "hidden" or value == "off" or value == "none" then
            presenceStyle = "Hidden"
        else
            libWarn("[MoonLib] SetPresenceStyle expects 'Dot', 'Ring' or 'Hidden'")
            return false
        end

        applyPresence()
        return true
    end

    function Window:GetPresenceStyle()
        return presenceStyle
    end

    -- Pass an asset id/string to decorate the bubble, or nil to remove it.
    function Window:SetPresenceImage(image)
        if image == nil then
            presenceImage = nil
            applyPresence()
            return true
        end

        local normalized = normalizeImage(image)

        if not normalized then
            libWarn("[MoonLib] SetPresenceImage could not normalize the image")
            return false
        end

        presenceImage = normalized
        applyPresence()

        return true
    end

    function Window:GetPresenceImage()
        return presenceImage
    end

    function Window:SetDefaultSubtitle(text)
        defaultSubtitle = tostring(text or "")

        if currentTab then
            PageSubtitle.Text = currentTab.Subtitle ~= "" and currentTab.Subtitle or defaultSubtitle
        else
            PageSubtitle.Text = defaultSubtitle
        end

        return true
    end

    function Window:SetStateKeybind(keyCode)
        if typeof(keyCode) ~= "EnumItem" or keyCode.EnumType ~= Enum.KeyCode then
            libWarn("MoonLib SetStateKeybind expects an Enum.KeyCode value.")
            return false
        end

        stateKeybind = keyCode

        return true
    end

    function Window:GetStateKeybind()
        return stateKeybind
    end

    function Window:SelectTab(tabName)
        for _, record in ipairs(tabs) do
            if record.Name == tostring(tabName) then
                selectTab(record)
                return true
            end
        end

        return false
    end

    -- Tab switch animation style: "Fade" (default), "Drop-In", "Pop",
    -- "Focus", "Ripple" or "None". "Jump" and "Slide" were removed in
    -- 2.6.0 (they fall back to Fade).
    local transitionFallbackWarned = false

    function Window:SetTabTransition(style)
        local value = string.lower(tostring(style or ""))

        if value == "fade" then
            tabTransition = "Fade"
        elseif value == "drop-in" or value == "drop_in" or value == "dropin" then
            tabTransition = "Drop-In"
        elseif value == "pop" or value == "pop-in" or value == "pop_in" or value == "spring" then
            tabTransition = "Pop"
        elseif value == "focus" or value == "focus-in" or value == "focusin" then
            tabTransition = "Focus"
        elseif value == "ripple" or value == "centerout" or value == "center-out" or value == "center_out" then
            tabTransition = "Ripple"
        elseif value == "jump" or value == "slide" then
            -- Jump (and its former name, Slide) was removed; fall back to
            -- Fade so existing configs keep working.
            if not transitionFallbackWarned then
                transitionFallbackWarned = true
                libWarn("[MoonLib] SetTabTransition('Jump') was removed; using 'Fade' instead")
            end

            tabTransition = "Fade"
        elseif value == "none" or value == "off" or value == "disabled" then
            tabTransition = "None"
        else
            libWarn("[MoonLib] SetTabTransition expects 'Fade', 'Drop-In', 'Pop', 'Focus', 'Ripple' or 'None'")
            return false
        end

        return true
    end

    function Window:GetTabTransition()
        return tabTransition
    end

    -- Outer border animation (the UIStroke on the window frame).
    -- SetOuterColorAnimation(colorSequence, animationType, options?)
    -- where options is { Speed = Hz, Thickness = px }:
    --   animationType: "Wave" (the gradient rotates around the frame)
    --                  or "Heartbeat" (double-thump lub-dub: rest is a
    --                  fully visible stroke at the configured Thickness;
    --                  Transparency surges to opaque and Thickness swells
    --                  from the base px by 1.6 on each beat).
    --   Speed:     cycle rate in Hz -- default 1 (one cycle/second).
    --   Thickness: base stroke width in pixels -- Wave keeps it static;
    --              Heartbeat surges from it and returns to it. Defaults
    --              to whatever the static window stroke uses (1px).
    -- Passing nil (or AnimationType "None"/"Off"/"Disabled") stops the
    -- animation and restores the static BrightBorder stroke exactly.
    -- GetOuterColorAnimation() returns { ColorSequence=, AnimationType=,
    -- Speed=, Thickness= } or nil while off; GetOuterColorAnimationSpeed()
    -- returns the configured rate (default 1).
    function Window:SetOuterColorAnimation(colorSequence, animationType, speedOptions)
        if destroyed then
            return false
        end

        local rawType = animationType == nil and nil or string.lower(tostring(animationType))
        local disable = rawType == "none"
            or rawType == "off"
            or rawType == "disabled"
            or rawType == "nil"
            or (rawType == nil and colorSequence == nil)

        if disable then
            stopOuterColorAnimation()
            return true
        end

        if rawType == nil then
            libWarn("[MoonLib] SetOuterColorAnimation expects an animation type: 'Wave', 'Heartbeat' or 'None'")
            return false
        end

        local mode

        if rawType == "wave" then
            mode = "Wave"
        elseif rawType == "heartbeat" or rawType == "beat" or rawType == "pulse" then
            mode = "Heartbeat"
        else
            libWarn("[MoonLib] SetOuterColorAnimation expects 'Wave', 'Heartbeat' or 'None'")
            return false
        end

        if typeof(colorSequence) ~= "ColorSequence" then
            libWarn("[MoonLib] SetOuterColorAnimation expects a ColorSequence as its first argument")
            return false
        end

        -- Third argument is a table: { Speed = Hz, Thickness = px }.
        -- Speed defaults to 1, Thickness defaults to whatever the
        -- static window stroke currently uses (1px by default).
        local hz = 1
        local requestedThickness = nil

        if speedOptions ~= nil then
            if type(speedOptions) ~= "table" then
                libWarn("[MoonLib] SetOuterColorAnimation expects a table as its third argument: { Speed = Hz, Thickness = px }")
                return false
            end

            local rawSpeed = speedOptions.Speed

            if rawSpeed ~= nil then
                hz = tonumber(rawSpeed)

                if hz == nil or hz <= 0 or hz ~= hz or hz == math.huge then
                    libWarn("[MoonLib] SetOuterColorAnimation Speed must be a positive finite number (Hz); got " .. tostring(rawSpeed))
                    return false
                end
            end

            local rawThickness = speedOptions.Thickness

            if rawThickness ~= nil then
                requestedThickness = tonumber(rawThickness)

                if requestedThickness == nil or requestedThickness < 0
                    or requestedThickness ~= requestedThickness or requestedThickness == math.huge then
                    libWarn("[MoonLib] SetOuterColorAnimation Thickness must be a finite number >= 0; got " .. tostring(rawThickness))
                    return false
                end
            end

            for key in pairs(speedOptions) do
                if key ~= "Speed" and key ~= "Thickness" then
                    libWarn("[MoonLib] SetOuterColorAnimation: unknown option '" .. tostring(key) .. "' (ignored)")
                end
            end
        end

        -- Swap cleanly: restore the static stroke first so a failed or
        -- mode-changing call never leaves half-applied state behind.
        stopOuterColorAnimation()

        -- After the reset the stroke carries its static thickness, so
        -- this is "the default of the window UIStroke" when the caller
        -- did not pass one.
        local baseThickness = requestedThickness or OuterStroke.Thickness

        outerAnimation.Sequence = colorSequence
        outerAnimation.Type = mode
        outerAnimation.Speed = hz
        outerAnimation.BaseThickness = baseThickness
        outerAnimation.Active = true
        outerAnimation.Elapsed = 0

        -- White base so the ColorSequence shows through un-tinted while
        -- the animation is active (gradients on strokes multiply).
        OuterStroke.Color = Color3.fromRGB(255, 255, 255)
        OuterStroke.Transparency = 0.45
        OuterStroke.Thickness = baseThickness

        local gradient = createOuterStrokeGradient(colorSequence)

        local function beat(center, width, amplitude, t)
            local d = (t - center) / width
            return amplitude * math.exp(-d * d)
        end

        if mode == "Wave" then
            gradient.Rotation = 0

            outerAnimation.Connection = RunService.Heartbeat:Connect(function(dt)
                if destroyed or not outerAnimation.Active then
                    return
                end

                outerAnimation.Elapsed = outerAnimation.Elapsed + (tonumber(dt) or 0.016)
                gradient.Rotation = (outerAnimation.Elapsed * outerAnimation.Speed * 360) % 360
            end)
        else
            -- Heartbeat: static gradient + lub-dub. Rest = the
            -- configured Thickness at the default 0.45 transparency
            -- (a fully visible stroke); each beat surges Transparency
            -- to opaque and adds a pre-defined +1.6 px on top of the
            -- configured base, then falls back to rest. The two
            -- gaussian bumps per cycle are the "lub" (strong) and the
            -- "dub" (softer).
            OuterStroke.Transparency = 0.45
            OuterStroke.Thickness = baseThickness

            outerAnimation.Connection = RunService.Heartbeat:Connect(function(dt)
                if destroyed or not outerAnimation.Active then
                    return
                end

                outerAnimation.Elapsed = outerAnimation.Elapsed + (tonumber(dt) or 0.016)

                local t = (outerAnimation.Elapsed * outerAnimation.Speed) % 1
                local envelope = math.min(1, beat(0.10, 0.065, 1.0, t) + beat(0.36, 0.055, 0.65, t))

                OuterStroke.Transparency = math.clamp(0.45 - envelope * 0.45, 0, 1)
                -- Base + pre-defined beat amplitude (1.6px), so the
                -- stroke always returns to the configured thickness.
                OuterStroke.Thickness = baseThickness + envelope * 1.6
            end)
        end

        return true
    end

    function Window:GetOuterColorAnimation()
        if not outerAnimation.Active then
            return nil
        end

        return {
            ColorSequence = outerAnimation.Sequence,
            AnimationType = outerAnimation.Type,
            Speed = outerAnimation.Speed,
            Thickness = outerAnimation.BaseThickness,
        }
    end

    function Window:GetOuterColorAnimationSpeed()
        return outerAnimation.Speed
    end

    function Window:Toggle()
        toggleWindow()
    end

    function Window:IsVisible()
        return visible
    end

    function Window:SetVisible(state)
        visible = state == true
        MainFrame.Visible = visible
    end

    function Window:SetSize(size)
        assert(typeof(size) == "UDim2", "SetSize expects a UDim2")
        MainFrame.Size = size
    end

    function Window:SetPosition(position)
        assert(typeof(position) == "UDim2", "SetPosition expects a UDim2")
        MainFrame.Position = position
    end

    -- =================================================
    --  Separate console menu
    -- =================================================
    -- Floating, draggable menu listing everything MoonLib catches this
    -- session (announcements, callback crashes, internal warnings).
    -- NOT modal and NOT clipped by MainFrame: it floats above the
    -- window like a log console. Window:SeparateConsoleMenu(true|false)
    -- toggles it; its own X button force-closes it.
    local consolePanel = nil
    local consoleCountLabel = nil
    local consoleListFrame = nil
    local renderConsoleEntries = nil

    local function formatConsoleEntry(entry)
        return ("[%s] [%s] %s%s"):format(
            os.date("%H:%M:%S", entry.timestamp or 0),
            string.upper(tostring(entry.level or "INFO")),
            tostring(entry.message or ""),
            entry.source and (" (" .. tostring(entry.source) .. ")") or "")
    end

    local function ensureConsoleMenu()
        if consolePanel then
            return
        end

        consolePanel = create("Frame", {
            Name = "SeparateConsoleMenu",
            Parent = ScreenGui,
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0, 480, 0, 420),
            ClipsDescendants = true,
            Visible = false,
            ZIndex = 900,
        })
        addCorner(consolePanel, 12)
        addStroke(consolePanel, Theme.ElementStroke, 1, 0.25)

        -- Top bar as two background layers (main-window pattern): a
        -- rounded top silhouette plus a square fill below it so the
        -- splice into the body is clean, on any client.
        local TopStrip = create("Frame", {
            Name = "TopStrip",
            Parent = consolePanel,
            BackgroundColor3 = Theme.MainBackground,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 46),
            ZIndex = 901,
        })
        addCorner(TopStrip, 12)

        create("Frame", {
            Name = "TopFill",
            Parent = consolePanel,
            BackgroundColor3 = Theme.MainBackground,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, 12),
            Size = UDim2.new(1, 0, 0, 34),
            ZIndex = 901,
        })

        -- Transparent input layer that carries title/count/close and
        -- the drag handle; renders above both strip layers.
        local Header = create("TextButton", {
            Name = "Header",
            Parent = consolePanel,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 46),
            Text = "",
            AutoButtonColor = false,
            ZIndex = 902,
        })

        -- Roblox input Position values are Vector3 for mouse input;
        -- ScreenGui space is 2D, so normalize once here.
        local function inputPosition2D(pos)
            if typeof(pos) == "Vector2" then
                return pos
            end

            if typeof(pos) == "Vector3" then
                return Vector2.new(pos.X, pos.Y)
            end

            return Vector2.new(0, 0)
        end

        -- Shared drag state for the header (consumed by the drag block).
        local consoleDrag = {
            dragging = false,
            dragStart = nil,
            startPosition = nil,
            dragInput = nil,
        }

        -- The Clear button only works while the log has entries (see
        -- refreshClearButton); otherwise it stays in a dimmed,
        -- unclickable state.
        local clearButtonEnabled = false

        local consoleTitleLabel = create("TextLabel", {
            Name = "Title",
            Parent = Header,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 16, 0, 0),
            Size = UDim2.new(0.5, 0, 1, 0),
            Font = Enum.Font.GothamBold,
            Text = "Console",
            TextColor3 = textColorFor(Theme.MainBackground),
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 902,
        })

        consoleCountLabel = create("TextLabel", {
            Name = "EntryCount",
            Parent = Header,
            BackgroundTransparency = 1,
            Position = UDim2.new(0.5, 0, 0, 0),
            Size = UDim2.new(0.32, -30, 1, 0),
            Font = Enum.Font.Gotham,
            Text = "0 entries",
            TextColor3 = textColorFor(Theme.MainBackground),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 902,
        })

        local CloseButton = create("TextButton", {
            Name = "Close",
            Parent = Header,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.new(0, 30, 0, 30),
            Font = Enum.Font.GothamBold,
            Text = "×",
            TextColor3 = Theme.Text,
            TextSize = 18,
            AutoButtonColor = false,
            ZIndex = 902,
        })
        addCorner(CloseButton, 8)

        -- Drag the menu by its header. Identical mechanics to the main
        -- window drag (proven working): the Panel keeps its 0.5/0.5
        -- anchor and central position, and the drag only re-offsets it --
        -- no anchor switching, no absolute-pixel teleports, no
        -- coordinate-space mixing. The header (a GuiObject) streams
        -- MouseMovement InputChanged events, which become the tracked
        -- drag input for the global listener. The panel lives on the
        -- ScreenGui, fully independent of the main window.
        Header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                consoleDrag.dragging = true
                consoleDrag.dragStart = inputPosition2D(input.Position)
                consoleDrag.startPosition = consolePanel.Position
                consoleDrag.dragInput = input
            end
        end)

        Header.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                consoleDrag.dragInput = input
            end
        end)

        connections[#connections + 1] = UserInputService.InputChanged:Connect(function(input)
            if input == consoleDrag.dragInput and consoleDrag.dragging and not destroyed then
                local delta = inputPosition2D(input.Position) - (consoleDrag.dragStart or Vector2.new(0, 0))
                local base = consoleDrag.startPosition or consolePanel.Position

                consolePanel.Position = UDim2.new(
                    base.X.Scale,
                    base.X.Offset + delta.X,
                    base.Y.Scale,
                    base.Y.Offset + delta.Y)
            end
        end)

        connections[#connections + 1] = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                consoleDrag.dragging = false
            end
        end)

        consoleListFrame = create("ScrollingFrame", {
            Name = "Entries",
            Parent = consolePanel,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 8, 0, 52),
            Size = UDim2.new(1, -16, 1, -104),
            ScrollBarThickness = 4,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
            ScrollBarImageColor3 = Theme.Blue,
            ZIndex = 901,
        })

        create("UIListLayout", {
            Parent = consoleListFrame,
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 4),
        })

        create("UIPadding", {
            Parent = consoleListFrame,
            PaddingTop = UDim.new(0, 2),
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
        })

        local Footer = create("Frame", {
            Name = "Footer",
            Parent = consolePanel,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 8, 1, -46),
            Size = UDim2.new(1, -16, 0, 38),
            ZIndex = 901,
        })

        local copyAllButton = create("TextButton", {
            Name = "CopyAll",
            Parent = Footer,
            BackgroundColor3 = Theme.Blue,
            BorderSizePixel = 0,
            Size = UDim2.new(0, 110, 0, 30),
            Font = Enum.Font.GothamBold,
            Text = "Copy all",
            TextColor3 = textColorFor(Theme.Blue),
            TextSize = 13,
            AutoButtonColor = false,
            ZIndex = 902,
        })
        addCorner(copyAllButton, 8)

        local clearButton = create("TextButton", {
            Name = "Clear",
            Parent = Footer,
            BackgroundColor3 = Theme.Blue,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(0, 90, 0, 30),
            Font = Enum.Font.GothamBold,
            Text = "Clear",
            TextColor3 = textColorFor(Theme.Blue),
            TextSize = 13,
            AutoButtonColor = false,
            ZIndex = 902,
        })
        addCorner(clearButton, 8)

        local function refreshClearButton()
            clearButtonEnabled = #getConsoleEntries() > 0

            if clearButtonEnabled then
                clearButton.BackgroundColor3 = Theme.Blue
                clearButton.TextColor3 = textColorFor(Theme.Blue)
            else
                clearButton.BackgroundColor3 = Theme.PanelLight
                clearButton.TextColor3 = Theme.MutedText
            end

            return clearButtonEnabled
        end

        -- Console click-through fix: Roblox GuiObjects only sink input
        -- when Active is true. Frames/TextLabels default to false, so
        -- clicks "through" the console were landing on buttons behind
        -- it. Sweep every object in the panel (called after static
        -- build and after each row render) and flip Active on.
        local function sinkConsoleInput()
            pcall(function()
                if consolePanel then
                    consolePanel.Active = true
                end
            end)

            if not consolePanel then
                return
            end

            for _, child in ipairs(consolePanel:GetDescendants()) do
                pcall(function()
                    child.Active = true
                end)
            end
        end

        -- Expanded entry view: a fixed "extra menu" pinned to the
        -- middle of the console. Backdrop swallows clicks (and closes
        -- the view); the X button top-right closes it too.
        local expandBackdrop = nil
        local expandPanel = nil
        local expandCanvasGroup = nil
        local expandAccent = nil
        local expandTitle = nil
        local expandMeta = nil
        local expandBody = nil
        local expandedEntry = nil

        local function closeExpand()
            expandedEntry = nil
            if expandBackdrop then
                expandBackdrop.Visible = false
            end

            if expandPanel then
                expandPanel.Visible = false
            end
        end

        local function refreshExpandedAccent(entry)
            local level = tostring(entry.level or "Info")
            local tracksAccent = string.lower(level) == "info"
            local levelColor = (typeof(entry.color) == "Color3") and entry.color or stateColor(level, nil) or Theme.Blue
            local displayColor = tracksAccent and Theme.Blue or levelColor
            expandAccent.BackgroundColor3 = displayColor
            local hex = string.format(
                "#%02X%02X%02X",
                math.floor(displayColor.R * 255 + 0.5),
                math.floor(displayColor.G * 255 + 0.5),
                math.floor(displayColor.B * 255 + 0.5))
            expandMeta.Text = string.format(
                '<font color="%s">%s</font>  ·  %s  ·  %s',
                hex,
                string.upper(level),
                os.date("%Y-%m-%d %H:%M:%S", tonumber(entry.timestamp) or os.time()),
                tostring(entry.source or "console"))
        end

        local function openExpand(entry)
            if not expandPanel or not expandBackdrop then
                return
            end

            expandedEntry = entry
            local tracksAccent = string.lower(tostring(entry.level or "Info")) == "info"
            untagObjectColors(expandAccent)
            pcall(function()
                expandAccent:SetAttribute("MoonSemanticColor", not tracksAccent)
            end)
            refreshExpandedAccent(entry)
            expandTitle.Text = "Console entry"
            local message = tostring(entry.message or "")
            expandBody.Text = message

            -- Rough height estimate for the inner label; real clients
            -- also auto-size it, but the mock just stores numbers.
            local maxCols = 52
            local lines = 0

            for line in (message .. "\n"):gmatch("(.-)\n") do
                lines = lines + math.max(1, math.ceil(#line / maxCols))
            end

            expandBody.Size = UDim2.new(1, -20, 0, math.max(lines * 17 + 12, 17 + 12))

            expandBackdrop.Visible = true
            expandPanel.Visible = true
        end

        expandBackdrop = create("TextButton", {
            Name = "ExpandBackdrop",
            Parent = consolePanel,
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.55,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            Text = "",
            AutoButtonColor = false,
            Visible = false,
            ZIndex = 940,
        })
        expandBackdrop.MouseButton1Click:Connect(function()
            closeExpand()
        end)

        expandPanel = create("Frame", {
            Name = "ExpandPanel",
            Parent = consolePanel,
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(1, -56, 0, 216),
            ClipsDescendants = true,
            Visible = false,
            Active = true,
            ZIndex = 945,
        })
        addCorner(expandPanel, 10)
        addStroke(expandPanel, Theme.ElementStroke, 1, 0.2)

        expandCanvasGroup = create("CanvasGroup", {
            Name = "ExpandCanvasGroup",
            Parent = expandPanel,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Active = true,
            ZIndex = 945,
        })
        addCorner(expandCanvasGroup, 10)

        expandAccent = create("Frame", {
            Name = "ExpandAccent",
            Parent = expandCanvasGroup,
            BackgroundColor3 = Theme.Blue,
            BorderSizePixel = 0,
            Size = UDim2.new(0, 4, 1, 0),
            Active = true,
            ZIndex = 946,
        })

        expandTitle = create("TextLabel", {
            Name = "ExpandedTitle",
            Parent = expandPanel,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 16, 0, 10),
            Size = UDim2.new(1, -64, 0, 20),
            Font = Enum.Font.GothamBold,
            Text = "Console entry",
            TextColor3 = Theme.Text,
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 946,
        })

        expandMeta = create("TextLabel", {
            Name = "ExpandedMeta",
            Parent = expandPanel,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 16, 0, 32),
            Size = UDim2.new(1, -32, 0, 15),
            Font = Enum.Font.Code,
            RichText = true,
            Text = "",
            TextColor3 = Theme.MutedText,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 946,
        })

        local expandScroll = create("ScrollingFrame", {
            Name = "ExpandedScroll",
            Parent = expandPanel,
            BackgroundColor3 = Theme.MainBackground,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 12, 0, 54),
            Size = UDim2.new(1, -24, 1, -66),
            ScrollBarThickness = 4,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
            ScrollBarImageColor3 = Theme.Blue,
            Active = true,
            ZIndex = 946,
        })
        addCorner(expandScroll, 8)

        expandBody = create("TextLabel", {
            Name = "ExpandedMessage",
            Parent = expandScroll,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 10, 0, 6),
            Size = UDim2.new(1, -20, 0, 40),
            AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.Code,
            Text = "",
            TextWrapped = true,
            TextColor3 = Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 947,
        })

        local expandClose = create("TextButton", {
            Name = "ExpandClose",
            Parent = expandPanel,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -8, 0, 6),
            Size = UDim2.new(0, 26, 0, 26),
            Font = Enum.Font.GothamBold,
            Text = "×",
            TextColor3 = Theme.MutedText,
            TextSize = 17,
            AutoButtonColor = false,
            ZIndex = 947,
        })
        expandClose.MouseButton1Click:Connect(function()
            closeExpand()
        end)

        sinkConsoleInput()

        -- Only live Info rows go here; the list is replaced on each render.
        -- Their stored log color is a historical snapshot, never the display
        -- color. Semantic severity/custom rows remain pinned to their snapshot.
        local consoleInfoRows = {}

        local function entryRow(entry, layoutOrder)
            local level = tostring(entry.level or "Info")
            local tracksAccent = string.lower(level) == "info"
            local levelColor = tracksAccent and Theme.Blue
                or ((typeof(entry.color) == "Color3") and entry.color or stateColor(level, nil) or Theme.Blue)

            local row = create("Frame", {
                Name = "Entry",
                Parent = consoleListFrame,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 40),
                LayoutOrder = layoutOrder,
                ZIndex = 902,
            })
            addCorner(row, 7)

            local levelBar = create("Frame", {
                Name = "LevelBar",
                Parent = row,
                BackgroundColor3 = levelColor,
                BorderSizePixel = 0,
                Size = UDim2.new(0, 4, 1, 0),
                ZIndex = 903,
            })

            -- Drop incidental theme tags. Fixed roles are pinned; Info is
            -- explicitly repainted after each theme update.
            untagObjectColors(levelBar)
            if not tracksAccent then markSemanticColor(levelBar) end

            create("TextLabel", {
                Name = "Time",
                Parent = row,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(0, 56, 1, 0),
                Font = Enum.Font.Code,
                Text = os.date("%H:%M:%S", entry.timestamp or 0),
                TextColor3 = Theme.MutedText,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 903,
            })

            create("TextLabel", {
                Name = "Message",
                Parent = row,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 72, 0, 0),
                Size = UDim2.new(1, -130, 1, 0),
                Font = Enum.Font.Gotham,
                Text = tostring(entry.message or ""),
                TextColor3 = Theme.Text,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 903,
            })

            local levelLabel = create("TextLabel", {
                Name = "Level",
                Parent = row,
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.new(0, 46, 0, 16),
                Font = Enum.Font.Code,
                Text = string.upper(level),
                TextColor3 = levelColor,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 903,
            })
            untagObjectColors(levelLabel)
            if not tracksAccent then markSemanticColor(levelLabel) end
            if tracksAccent then
                table.insert(consoleInfoRows, { bar = levelBar, label = levelLabel })
            end

            -- Whole row expands the entry into the fixed "extra menu".
            local expandButton = create("TextButton", {
                Name = "Expand",
                Parent = row,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 905,
            })
            expandButton.MouseButton1Click:Connect(function()
                openExpand(entry)
            end)
        end

        renderConsoleEntries = function()
            consoleInfoRows = {}
            for _, child in ipairs(consoleListFrame:GetChildren()) do
                if child.Name == "Entry" or child.Name == "Empty" then
                    child:Destroy()
                end
            end

            local entries = getConsoleEntries()
            refreshClearButton()
            consoleCountLabel.Text = ("%d entr%s"):format(#entries, #entries == 1 and "y" or "ies")

            sinkConsoleInput()

            if #entries == 0 then
                create("TextLabel", {
                    Name = "Empty",
                    Parent = consoleListFrame,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 60),
                    Font = Enum.Font.Gotham,
                    Text = "Nothing logged yet",
                    TextColor3 = Theme.MutedText,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    ZIndex = 902,
                })
                return
            end

            for index, entry in ipairs(entries) do
                entryRow(entry, index)
            end

            sinkConsoleInput()
        end

        refreshClearButton()

        registerDynamicRefresher(function()
            if destroyed or not consolePanel or not consolePanel.Parent then
                return true
            end

            local topColor = Theme.MainBackground
            local accentColor = Theme.Blue

            -- Update in place so theme swaps preserve scroll position, the
            -- open detail panel and existing rows without rebuilding the log.
            for _, infoRow in ipairs(consoleInfoRows) do
                if infoRow.bar.Parent and infoRow.label.Parent then
                    infoRow.bar.BackgroundColor3 = accentColor
                    infoRow.label.TextColor3 = accentColor
                end
            end
            if expandedEntry and string.lower(tostring(expandedEntry.level or "Info")) == "info" then
                refreshExpandedAccent(expandedEntry)
            end

            if typeof(consoleTitleLabel) == "table" then
                consoleTitleLabel.TextColor3 = textColorFor(topColor)
            end

            if typeof(consoleCountLabel) == "table" then
                consoleCountLabel.TextColor3 = textColorFor(topColor)
            end

            if typeof(copyAllButton) == "table" then
                copyAllButton.TextColor3 = textColorFor(accentColor)
            end

            if typeof(clearButton) == "table" then
                if clearButtonEnabled then
                    clearButton.BackgroundColor3 = accentColor
                    clearButton.TextColor3 = textColorFor(accentColor)
                else
                    clearButton.BackgroundColor3 = Theme.PanelLight
                    clearButton.TextColor3 = Theme.MutedText
                end
            end

            return true
        end)

        consoleListeners[#consoleListeners + 1] = function()
            if consolePanel and consolePanel.Visible and renderConsoleEntries then
                pcall(renderConsoleEntries)
            end
        end

        CloseButton.MouseButton1Click:Connect(function()
            consoleDrag.dragging = false
            closeExpand()
            Window:SeparateConsoleMenu(false)
        end)

        clearButton.MouseButton1Click:Connect(function()
            if not clearButtonEnabled then
                return
            end

            clearConsoleBuffer()
            closeExpand()
            renderConsoleEntries()
        end)

        copyAllButton.MouseButton1Click:Connect(function()
            local lines = {}

            for _, entry in ipairs(getConsoleEntries()) do
                lines[#lines + 1] = formatConsoleEntry(entry)
            end

            MoonLib:CopyToClipboard(table.concat(lines, "\n"))
        end)
    end

    -- Show (or force-close) the floating console menu. It logs
    -- everything MoonLib catches this session: announcements, callback
    -- crashes and internal warnings -- with Info/Success/Warn/Error
    -- colour coding. The X button on the menu closes it too.
    function Window:SeparateConsoleMenu(state)
        ensureConsoleMenu()
        local show = state == true
        consolePanel.Visible = show

        if show and renderConsoleEntries then
            renderConsoleEntries()
        end

        return show
    end

    function Window:Destroy()
        if destroyed then
            return
        end

        destroyed = true

        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end

        stopBackgroundAnimation()
        stopOuterColorAnimation()
        if destroyToolbars then destroyToolbars() end
        ScreenGui:Destroy()
    end

    -- =================================================
    --  Announcement API
    -- =================================================

    -- Window:Announce("Title", "Message", "Success", 5)
    -- Window:Announce("Message")               -- title = state label
    -- Window:Announce({ Title=, Message=, State=, Duration=, Color= })
    -- duration 0 = sticky. States: Info/Success/Warn/Error/Custom.
    -- Error is sticky by default; pass a duration to show a timer.
    -- Progress toast for long-running jobs. Sticky while it runs;
    -- :Done() fills the bar green (success accent) and auto-hides
    -- after 4 seconds. :SetValue fills 0..1.
    function Window:AnnounceProgress(title, message)
        if destroyed then
            return nil
        end

        local resolvedTitle = tostring(title or "")

        if resolvedTitle == "" then
            resolvedTitle = "Working"
        end

        local messageText = tostring(message or "")
        local accent = announceAccent("Info", nil)

        announceHistory[#announceHistory + 1] = {
            timestamp = os.time(),
            announcingUser = UserNameLabel and UserNameLabel.Text or "Player",
            announcementMessage = messageText ~= "" and messageText or resolvedTitle,
            announcementType = "Info",
            announcementDuration = 0,
        }

        logConsoleEntry("Info", messageText ~= "" and messageText or resolvedTitle, "announcement", accent)

        toastOrder = toastOrder + 1

        local toast = create("Frame", {
            Name = "Announcement_" .. toastOrder,
            Parent = ToastContainer,
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 0.02,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 76),
            LayoutOrder = toastOrder,
            ClipsDescendants = true,
            ZIndex = 500,
        })

        addCorner(toast, 12)
        local toastStroke = addStroke(toast, accent, 2, 0.05)


        local iconCircle = create("Frame", {
            Name = "IconCircle",
            Parent = toast,
            BackgroundColor3 = accent,
            BackgroundTransparency = 0.82,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 12, 0, 15),
            Size = UDim2.new(0, 44, 0, 44),
            ZIndex = 501,
        })

        addCorner(iconCircle, 22)

        local iconGlyph = create("TextLabel", {
            Name = "IconGlyph",
            Parent = iconCircle,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            Font = Enum.Font.GothamBold,
            Text = stateGlyph("Info"),
            TextColor3 = accent,
            TextSize = 20,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 502,
        })

        local iconCircleStroke = addStroke(iconCircle, accent, 1, 0.25)

        local toastTitleLabel = create("TextLabel", {
            Name = "Title",
            Parent = toast,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 68, 0, 11),
            Size = UDim2.new(1, -110, 0, 19),
            Font = Enum.Font.GothamBold,
            Text = resolvedTitle,
            TextColor3 = textColorFor(Theme.Card),
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 501,
        })

        local messageLabel = create("TextLabel", {
            Name = "Message",
            Parent = toast,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 68, 0, 31),
            Size = UDim2.new(1, -112, 0, 32),
            Font = Enum.Font.Gotham,
            Text = messageText,
            TextColor3 = textColorFor(Theme.Card),
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 501,
        })

        local fill = create("Frame", {
            Name = "JobProgress",
            Parent = toast,
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
            BackgroundTransparency = 0.05,
            Position = UDim2.new(0, 14, 1, -3),
            Size = UDim2.new(0, 0, 0, 3),
            ZIndex = 502,
        })

        addCorner(fill, 2)

        registerDynamicRefresher(function()
            if toast.Parent == nil then
                return false
            end

            local toastTextColor = textColorFor(Theme.Card)
            toastTitleLabel.TextColor3 = toastTextColor
            messageLabel.TextColor3 = toastTextColor
            return true
        end)

        local close = create("TextButton", {
            Name = "Dismiss",
            Parent = toast,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -32, 0, 8),
            Size = UDim2.new(0, 24, 0, 24),
            Font = Enum.Font.GothamBold,
            Text = "×",
            TextColor3 = Theme.MutedText,
            TextSize = 17,
            AutoButtonColor = false,
            ZIndex = 502,
        })

        local toastCloseHover = trackHover(close, function(hovered)
            close.TextColor3 = hovered and Theme.Text or Theme.MutedText
        end)

        close.MouseEnter:Connect(function()
            toastCloseHover.hovered = true
            makeTween(close, 0.12, { TextColor3 = Theme.Text })
        end)

        close.MouseLeave:Connect(function()
            toastCloseHover.hovered = false
            makeTween(close, 0.12, { TextColor3 = Theme.MutedText })
        end)

        close.MouseButton1Click:Connect(function()
            dismissToast(toast, toastStroke, fill)
        end)

        local handle = { Frame = toast }

        local function clamp01(value)
            local n = tonumber(value) or 0
            if n ~= n then
                n = 0
            end
            return math.max(0, math.min(1, n))
        end

        function handle:SetValue(value)
            if self._done then
                return self._value or 0
            end

            local target = clamp01(value)
            self._value = target
            makeTween(fill, 0.18, { Size = UDim2.new(target, -28 * target, 0, 3) }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
            return target
        end

        function handle:GetValue()
            return self._value or 0
        end

        function handle:SetMessage(text)
            pcall(function()
                messageLabel.Text = tostring(text or "")
            end)

            return true
        end

        function handle:Done(finalMessage)
            if self._done then
                return true
            end

            self._done = true

            local green = stateColor("Success")

            pcall(function()
                toastStroke.Color = green
            end)
            pcall(function()
                iconCircle.BackgroundColor3 = green
            end)
            pcall(function()
                iconGlyph.TextColor3 = green
                iconGlyph.Text = stateGlyph("Success")
            end)
            pcall(function()
                iconCircleStroke.Color = green
            end)
            pcall(function()
                fill.BackgroundColor3 = green
            end)

            if finalMessage ~= nil then
                self:SetMessage(finalMessage)
            end

            makeTween(fill, 0.25, { Size = UDim2.new(1, -28, 0, 3) })
            self._value = 1

            local doneAt = os.clock()

            task.delay(4, function()
                -- Wall-clock floor: some runtimes (the smoke mock) fire
                -- timers synchronously; Roblox fires them no earlier.
                if os.clock() - doneAt >= 4 - 0.5 then
                    dismissToast(toast, toastStroke, fill)
                end
            end)

            return true
        end

        return handle
    end

    function Window:Announce(a, b, c, d, e)
        local title, message, state, duration, color

        local action
        local toastOptions

        if type(a) == "table" then
            local tbl = a
            title = tbl.Title or tbl.title
            message = tbl.Message or tbl.message
            state = tbl.State or tbl.state
            duration = tbl.Duration or tbl.duration
            color = tbl.Color or tbl.color or tbl.CustomColor
            action = tbl.Action or tbl.action
            -- Sound = one-off show sound override (false = silent);
            -- ClickSound/HoverSound/UnhoverSound/Tooltip wire onto the
            -- toast body.
            toastOptions = tbl
        else
            title, message, state, duration, color = a, b, c, d, e
        end

        if message == nil then
            message = title
            title = nil
        end

        return showToast(title, message, state, duration, color, nil, action, toastOptions)
    end

    function Window:AnnounceInfo(message, title, duration, action, options)
        return showToast(title, message, "Info", duration, nil, nil, action, options)
    end

    function Window:AnnounceSuccess(message, title, duration, action, options)
        return showToast(title, message, "Success", duration, nil, nil, action, options)
    end

    function Window:AnnounceWarn(message, title, duration, action, options)
        return showToast(title, message, "Warn", duration, nil, nil, action, options)
    end

    function Window:AnnounceError(message, title, duration, action, options)
        return showToast(title, message, "Error", duration, nil, nil, action, options)
    end

    -- Custom accent toast (color is the accent; falls back to the window
    -- accent when omitted).
    function Window:AnnounceCustom(message, title, color, duration, action, options)
        return showToast(title, message, "Custom", duration, color, nil, action, options)
    end

    -- Every announcement fired this session, oldest first. Returns a
    -- FRESH table of fresh copies (callers can't mutate history).
    -- Entry shape:
    --   timestamp             unix seconds (os.time())
    --   announcingUser        the profile name (Window:SetUser/SetProfileName)
    --   announcementMessage   the message text
    --   announcementType      "Info" | "Success" | "Warn" | "Error" | "Custom"
    --   announcementDuration  seconds on screen (0 = sticky, e.g. Error)
    --   announcementSuppressed  true when the entry was muted by
    --                           Window:PauseAnnouncements (focus mode)
    function Window:GetAnnounceHistory()
        local out = {}

        for index = 1, #announceHistory do
            local entry = announceHistory[index]

            out[index] = {
                timestamp = entry.timestamp,
                announcingUser = entry.announcingUser,
                announcementMessage = entry.announcementMessage,
                announcementType = entry.announcementType,
                announcementDuration = entry.announcementDuration,
                announcementSuppressed = entry.announcementSuppressed,
            }
        end

        return out
    end

    -- Notification color mode. Default false: every type keeps its defined
    -- color (Info = accent, Success/Warn/Error forced, Custom = the color
    -- you pass). Set true to force EVERY notification to the base accent
    -- color (BaseColor), including Custom.
    function Window:SetAnnounceBaseColor(enabled)
        announceUseBaseColor = enabled == true
        refreshAnnouncements()
        return announceUseBaseColor
    end

    function Window:GetAnnounceBaseColor()
        return announceUseBaseColor
    end

    -- Per-type sound effects for toasts (nil = silent). Ids accept
    -- the same formats as tab icons (rbxassetid://123, "123", 123).
    local announceSoundStates = {
        info = true, success = true, ok = true, good = true,
        warn = true, warning = true, caution = true,
        ["error"] = true, danger = true, fail = true, failed = true,
        custom = true,
    }

    function Window:SetAnnounceSound(state, soundId)
        local lowered = string.lower(tostring(state or ""))

        if not announceSoundStates[lowered] then
            libWarn("[MoonLib] SetAnnounceSound expects 'Info', 'Success', 'Warn', 'Error' or 'Custom'")
            return false
        end

        if soundId ~= nil and tostring(soundId) == "" then
            soundId = nil
        end

        announceSounds[normalizeAnnouncementState(state)] = soundId
        return true
    end

    function Window:GetAnnounceSound(state)
        local lowered = string.lower(tostring(state or ""))

        if not announceSoundStates[lowered] then
            return nil
        end

        return announceSounds[normalizeAnnouncementState(state)]
    end

    -- Focus mode: suppress non-Error toasts. Toasts are still
    -- recorded in GetAnnounceHistory() with announcementSuppressed
    -- = true. Errors always show.
    function Window:PauseAnnouncements(value)
        announcePaused = value == true
        return announcePaused
    end

    function Window:GetPausedAnnouncements()
        return announcePaused
    end

    -- Custom-type icon. Default nil: the Custom announcement shows a star.
    -- Pass an image id / rbxassetid to use your own image for the Custom
    -- type (toasts and in-page banners). Pass nil to reset to the star.
    function Window:SetAnnounceCustomIcon(image)
        if image == nil or image == false or image == "" then
            announceCustomIcon = nil
            refreshAnnouncements()
            return true
        end

        local normalized = normalizeImage(image)

        if not normalized then
            libWarn("[MoonLib] SetAnnounceCustomIcon expects an image id, rbxassetid or nil to reset")
            return false
        end

        announceCustomIcon = normalized
        refreshAnnouncements()
        return true
    end

    function Window:GetAnnounceCustomIcon()
        return announceCustomIcon
    end

    -- =================================================
    --  Window appearance API
    -- =================================================

    local mainColor = Theme.Blue
    local backgroundAnimationConnection = nil
    local backgroundAnimationToken = 0

    stopBackgroundAnimation = function()
        backgroundAnimationToken = backgroundAnimationToken + 1

        if backgroundAnimationConnection then
            backgroundAnimationConnection:Disconnect()
            backgroundAnimationConnection = nil
        end

        BackgroundImage.ImageRectOffset = Vector2.zero
        BackgroundImage.ImageRectSize = Vector2.zero
    end

    local function replaceColorInGui(oldColor, newColor)
        for _, object in ipairs(ScreenGui:GetDescendants()) do
            pcall(function()
                local okMark, marked = pcall(function()
                    return object:GetAttribute("MoonSemanticColor")
                end)

                if okMark and marked == true then
                    return
                end

                if object:IsA("GuiObject") then
                    if object.BackgroundColor3 == oldColor then
                        object.BackgroundColor3 = newColor
                    end

                    if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                        if object.TextColor3 == oldColor then
                            object.TextColor3 = newColor
                        end
                    end

                    if object:IsA("ImageLabel") or object:IsA("ImageButton") then
                        if object.ImageColor3 == oldColor then
                            object.ImageColor3 = newColor
                        end
                    end
                elseif object:IsA("UIStroke") then
                    if object.Color == oldColor then
                        object.Color = newColor
                    end
                elseif object:IsA("UIGradient") then
                    local keypoints = {}

                    for _, keypoint in ipairs(object.Color.Keypoints) do
                        local color = keypoint.Value == oldColor and newColor or keypoint.Value
                        table.insert(keypoints, ColorSequenceKeypoint.new(keypoint.Time, color))
                    end

                    object.Color = ColorSequence.new(keypoints)
                end
            end)
        end
    end

    -- Generic single-key surface color swap. Used by the individual
    -- setters and by the theme system.
    local function swapColor(key, value)
        if typeof(value) ~= "Color3" then
            libWarn("[MoonLib] '" .. tostring(key) .. "' expects a Color3")
            return false
        end

        recolorTagged(key, Theme[key], value)
        Theme[key] = value
        refreshAllHovers()
        refreshDynamic()
        refreshAnnouncements()

        return true
    end

    local function refreshAllTabVisuals()
        if currentTab then
            setTabVisual(currentTab.Button, true)
        end

        for _, record in ipairs(tabs) do
            if record ~= currentTab then
                setTabVisual(record.Button, false)
            end
        end
    end

    local function applyTabStrokes()
        for _, stroke in ipairs(tabStrokeRefs) do
            stroke.Color = tabStroke.Color
            stroke.Thickness = tabStroke.Thickness
            stroke.Transparency = tabStroke.Transparency
        end

        refreshAllTabVisuals()
    end

    local currentRegularFont = Enum.Font.Gotham
    local currentBoldFont = Enum.Font.GothamBold

    local function applyFont()
        for _, object in ipairs(ScreenGui:GetDescendants()) do
            if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                local ok, bold = pcall(function()
                    return object:GetAttribute("FontBold")
                end)

                object.Font = (ok and bold) and currentBoldFont or currentRegularFont
            end
        end
    end

    local function applyCornerRadius(radius)
        cornerRadiusDefault = math.max(0, tonumber(radius) or cornerRadiusDefault)

        for _, object in ipairs(ScreenGui:GetDescendants()) do
            if object:IsA("UICorner") then
                local parent = object.Parent
                local side = 0

                if parent and parent:IsA("GuiObject") then
                    local size = parent.AbsoluteSize
                    side = math.min(size.X, size.Y)
                end

                local value = cornerRadiusDefault

                if side > 0 then
                    value = math.min(cornerRadiusDefault, math.floor(side / 2))
                end

                object.CornerRadius = UDim.new(0, value)
            end
        end
    end

    local function mergeSpriteConfig(config)
        local cfg = backgroundState.Config

        if type(config) ~= "table" then
            return cfg
        end

        if config.Rows ~= nil then
            cfg.Rows = math.max(1, math.floor(tonumber(config.Rows) or cfg.Rows))
        end

        if config.Columns ~= nil then
            cfg.Columns = math.max(1, math.floor(tonumber(config.Columns) or cfg.Columns))
        end

        if config.FrameCount ~= nil then
            cfg.FrameCount = math.max(1, math.floor(tonumber(config.FrameCount) or cfg.FrameCount))
        end

        if config.FrameRate ~= nil then
            cfg.FrameRate = math.max(1, tonumber(config.FrameRate) or cfg.FrameRate)
        end

        if config.ImageSize ~= nil then
            if typeof(config.ImageSize) == "Vector2" then
                cfg.ImageSize = config.ImageSize
            end
        end

        if config.ImageTransparency ~= nil then
            cfg.ImageTransparency = math.clamp(tonumber(config.ImageTransparency) or cfg.ImageTransparency, 0, 1)
        end

        if config.ScaleType ~= nil then
            cfg.ScaleType = config.ScaleType
        end

        return cfg
    end

    -- Applies an image/background string with the stored (or merged) config.
    local function applyBackgroundImage(imageString, config)
        stopBackgroundAnimation()

        if config then
            mergeSpriteConfig(config)
        end

        local normalized = normalizeImage(imageString)

        if not normalized then
            BackgroundImage.Visible = false
            BackgroundImage.Image = ""
            backgroundState.Value = imageString
            return false
        end

        -- Executors with file APIs can cache remote images locally.
        -- Skipped entirely outside executors (plain Roblox modules).
        if IS_EXECUTOR and normalized:match("^https?://") then
            local writefileFn = lookupExecutorGlobal("writefile")
            local getcustomassetFn = lookupExecutorGlobal("getcustomasset")

            if type(writefileFn) == "function" and type(getcustomassetFn) == "function" then
                local success, customAsset = pcall(function()
                    local httpOk, response = pcall(function()
                        return game:HttpGet(normalized)
                    end)

                    if not httpOk or not response then
                        return nil
                    end

                    local extension = normalized:match("%.([%w]+)[%?]?.*$") or "png"
                    local fileName = "MoonLibBackground_" .. tostring(math.floor(os.clock() * 100000)) .. "." .. extension
                    writefileFn(fileName, response)
                    return getcustomassetFn(fileName)
                end)

                if success and customAsset then
                    normalized = customAsset
                end
            end
        end

        backgroundState.Value = imageString

        MainFrame.BackgroundColor3 = Theme.MainBackground
        InnerFrame.BackgroundTransparency = 1
        InnerGradient.Enabled = false

        local imageSuccess = pcall(function()
            BackgroundImage.Image = normalized
        end)

        if not imageSuccess then
            BackgroundImage.Visible = false
            return false
        end

        backgroundState.ImageTransparency = backgroundState.Config.ImageTransparency
        BackgroundImage.ImageTransparency = backgroundState.ImageTransparency
        BackgroundImage.ScaleType = backgroundState.Config.ScaleType
        BackgroundImage.Visible = true

        local rows = backgroundState.Config.Rows
        local columns = backgroundState.Config.Columns
        local frameCount = backgroundState.Config.FrameCount
        local frameRate = backgroundState.Config.FrameRate

        if frameCount > 1 and (rows > 1 or columns > 1) then
            local frameSize = Vector2.new(
                backgroundState.Config.ImageSize.X / columns,
                backgroundState.Config.ImageSize.Y / rows
            )

            BackgroundImage.ImageRectSize = frameSize

            local frame = 0
            local elapsed = 0
            local token = backgroundAnimationToken

            backgroundAnimationConnection = RunService.Heartbeat:Connect(function(deltaTime)
                if destroyed or token ~= backgroundAnimationToken then
                    return
                end

                elapsed = elapsed + deltaTime

                local frameDuration = 1 / frameRate

                if elapsed >= frameDuration then
                    local steps = math.floor(elapsed / frameDuration)
                    elapsed = elapsed - steps * frameDuration
                    frame = (frame + steps) % frameCount

                    local column = frame % columns
                    local row = math.floor(frame / columns)

                    BackgroundImage.ImageRectOffset = Vector2.new(column * frameSize.X, row * frameSize.Y)
                end
            end)
        end

        return true
    end

    local function applyBackgroundValue(value)
        if value == nil then
            value = backgroundState.Value
        end

        stopBackgroundAnimation()

        if typeof(value) == "Color3" then
            backgroundState.Value = value
            BackgroundImage.Visible = false
            BackgroundImage.Image = ""
            MainFrame.BackgroundColor3 = value
            InnerFrame.BackgroundColor3 = value
            InnerFrame.BackgroundTransparency = 1
            InnerGradient.Enabled = false
            return true
        end

        local config = type(value) == "table" and value or nil
        local image = config and (config.Image or config.image) or value

        if config then
            mergeSpriteConfig(config)
        end

        return applyBackgroundImage(image, nil)
    end

    function Window:SetMainColor(color)
        assert(typeof(color) == "Color3", "SetMainColor expects a Color3")

        local oldBlue = Theme.Blue
        local oldBlueLight = Theme.BlueLight
        local oldBlueDark = Theme.BlueDark

        local newLight = color:Lerp(Color3.new(1, 1, 1), 0.32)
        local newDark = color:Lerp(Color3.new(0, 0, 0), 0.55)

        replaceColorInGui(oldBlue, color)
        replaceColorInGui(oldBlueLight, newLight)
        replaceColorInGui(oldBlueDark, newDark)

        -- Tag-based pass: catches ScrollBarImageColor3 and any other
        -- property replaceColorInGui does not know about.
        recolorTagged("Blue", oldBlue, color)
        recolorTagged("BlueLight", oldBlueLight, newLight)
        recolorTagged("BlueDark", oldBlueDark, newDark)

        Theme.Blue = color
        Theme.BlueLight = newLight
        Theme.BlueDark = newDark
        Theme.BaseColor = color
        mainColor = color
        refreshAllHovers()
        refreshDynamic()
        refreshAnnouncements()

        LogoGradient.Color = ColorSequence.new(newLight, newDark)

        return true
    end

    function Window:GetMainColor()
        return mainColor
    end

    -- Alias matching the theme key name.
    function Window:SetBaseColor(color)
        return self:SetMainColor(color)
    end

    function Window:GetBaseColor()
        return self:GetMainColor()
    end

    function Window:SetBackground(value)
        local result = applyBackgroundValue(value)

        if result and typeof(value) == "Color3" then
            backgroundState.Transparency = 0
            MainFrame.BackgroundTransparency = 0
        end

        return result
    end

    function Window:GetBackground()
        return backgroundState.Value
    end

    function Window:SetBackgroundTransparency(transparency)
        transparency = math.clamp(tonumber(transparency) or 0, 0, 1)

        backgroundState.Transparency = transparency
        MainFrame.BackgroundTransparency = transparency
        InnerFrame.BackgroundTransparency = transparency
        BackgroundImage.ImageTransparency = math.clamp(
            math.max(backgroundState.ImageTransparency, transparency),
            0,
            1
        )

        return true
    end

    function Window:GetBackgroundTransparency()
        return backgroundState.Transparency
    end

    function Window:SetBackgroundImageTransparency(transparency)
        backgroundState.ImageTransparency = math.clamp(tonumber(transparency) or 0, 0, 1)

        if BackgroundImage.Visible then
            BackgroundImage.ImageTransparency = backgroundState.ImageTransparency
        end

        return true
    end

    function Window:GetBackgroundImageTransparency()
        return backgroundState.ImageTransparency
    end

    -- =================================================
    --  Individual appearance setters (one change each)
    -- =================================================

    local function mainBackgroundSwap(value)
        local ok = swapColor("MainBackground", value)

        if ok and typeof(value) == "Color3" then
            MainFrame.BackgroundColor3 = value
            InnerFrame.BackgroundColor3 = value
            InnerGradient.Color = ColorSequence.new(
                value:Lerp(Color3.new(1, 1, 1), 0.10),
                value:Lerp(Color3.new(0, 0, 0), 0.55)
            )
            applyPresence()
        end

        return ok
    end

    local themeableKeys = {
        MainBackground = true, Sidebar = true, Panel = true, PanelLight = true,
        Card = true, CardHover = true, Input = true,
        TabActiveColor = true, BaseColor = true, PresenceColor = true,
        TabTransition = true, OuterColorAnimation = true,
        Border = true, BrightBorder = true, Divider = true,
        Secondary = true, ElementStroke = true,
        Text = true, SecondaryText = true, MutedText = true, DarkText = true,
        TabsStrokeColor = true, TabStrokeThickness = true, TabStrokeTransparency = true,
        Background = true, BackgroundImage = true, BackgroundImageTransparency = true,
        BackgroundConfig = true, BackgroundTransparency = true,
        Font = true, CornerRadius = true,
        BadgeColor = true, BadgeTextColor = true,
    }

    function Window:SetMainBackgroundColor(value)
        return mainBackgroundSwap(value)
    end

    function Window:SetSidebarColor(value)
        return swapColor("Sidebar", value)
    end

    function Window:SetPanelColor(value)
        return swapColor("Panel", value)
    end

    function Window:SetPanelLightColor(value)
        return swapColor("PanelLight", value)
    end

    function Window:SetCardColor(value)
        return swapColor("Card", value)
    end

    function Window:SetCardHoverColor(value)
        return swapColor("CardHover", value)
    end

    function Window:SetInputColor(value)
        return swapColor("Input", value)
    end

    function Window:SetBadgeColor(value)
        return swapColor("BadgeColor", value)
    end

    function Window:GetBadgeColor()
        return Theme.BadgeColor
    end

    function Window:SetBadgeTextColor(value)
        return swapColor("BadgeTextColor", value)
    end

    function Window:GetBadgeTextColor()
        return Theme.BadgeTextColor
    end

    function Window:SetTabActiveColor(value)
        if typeof(value) ~= "Color3" then
            libWarn("[MoonLib] SetTabActiveColor expects a Color3")
            return false
        end

        replaceColorInGui(tabActiveColor, value)
        tabActiveColor = value
        refreshAllTabVisuals()
        refreshAllHovers()

        return true
    end

    function Window:SetTextColor(value)
        return swapColor("Text", value)
    end

    function Window:SetSecondaryTextColor(value)
        return swapColor("SecondaryText", value)
    end

    function Window:SetMutedTextColor(value)
        return swapColor("MutedText", value)
    end

    function Window:SetDarkTextColor(value)
        return swapColor("DarkText", value)
    end

    function Window:SetBorderColor(value)
        return swapColor("Border", value)
    end

    function Window:SetBrightBorderColor(value)
        return swapColor("BrightBorder", value)
    end

    function Window:SetDividerColor(value)
        return swapColor("Divider", value)
    end

    function Window:GetDividerColor()
        return Theme.Divider
    end

    function Window:SetSecondaryColor(value)
        return swapColor("Secondary", value)
    end

    function Window:GetSecondaryColor()
        return Theme.Secondary
    end

    function Window:SetElementStrokeColor(value)
        return swapColor("ElementStroke", value)
    end

    function Window:GetElementStrokeColor()
        return Theme.ElementStroke
    end

    function Window:SetTabsStrokeColor(value)
        if typeof(value) ~= "Color3" then
            libWarn("[MoonLib] SetTabsStrokeColor expects a Color3")
            return false
        end

        tabStroke.Color = value
        applyTabStrokes()

        return true
    end

    function Window:SetTabStrokeThickness(value)
        value = tonumber(value)

        if not value or value < 0 then
            libWarn("[MoonLib] SetTabStrokeThickness expects a number >= 0 (0 disables the stroke)")
            return false
        end

        tabStroke.Thickness = value
        applyTabStrokes()

        return true
    end

    function Window:SetTabStrokeTransparency(value)
        value = tonumber(value)

        if value == nil then
            libWarn("[MoonLib] SetTabStrokeTransparency expects a number")
            return false
        end

        tabStroke.Transparency = math.clamp(value, 0, 1)
        applyTabStrokes()

        return true
    end

    function Window:SetFont(fontOrConfig)
        local resolved = resolveFontConfig(fontOrConfig)

        if not resolved then
            return false
        end

        currentRegularFont = resolved.Regular
        currentBoldFont = resolved.Bold
        themeFontsByRoot[ScreenGui] = resolved
        applyFont()

        return true
    end

    function Window:GetFont()
        return {
            Regular = currentRegularFont,
            Bold = currentBoldFont,
        }
    end

    function Window:SetCornerRadius(radius)
        local value = tonumber(radius)

        if value == nil then
            libWarn("[MoonLib] SetCornerRadius expects a number of pixels")
            return false
        end

        applyCornerRadius(value)

        return true
    end

    function Window:GetCornerRadius()
        return cornerRadiusDefault
    end

    -- =================================================
    --  Custom themes
    -- =================================================

    -- Applies a theme table. Only keys present in the table are
    -- changed; everything else is left exactly as it was.
    function Window:SetTheme(themeTable)
        -- Taking explicit control of the theme always ends a preview
        -- (without reverting — the caller's choice wins).
        cancelThemePreview()
        assert(type(themeTable) == "table", "SetTheme expects a theme table")

        for key in pairs(themeTable) do
            if not themeableKeys[key] then
                libWarn("[MoonLib] Unknown theme key '" .. tostring(key) .. "' - ignored")
            end
        end

        -- Simple surface colors
        local colorMap = {
            Sidebar = "Sidebar",
            Panel = "Panel",
            PanelLight = "PanelLight",
            Card = "Card",
            CardHover = "CardHover",
            Input = "Input",
            Border = "Border",
            BrightBorder = "BrightBorder",
            Divider = "Divider",
            Secondary = "Secondary",
            ElementStroke = "ElementStroke",
            BadgeColor = "BadgeColor",
            BadgeTextColor = "BadgeTextColor",
            Text = "Text",
            SecondaryText = "SecondaryText",
            MutedText = "MutedText",
            DarkText = "DarkText",
        }

        if themeTable.MainBackground ~= nil then
            local ok, err = pcall(mainBackgroundSwap, themeTable.MainBackground)

            if not ok then
                libWarn("[MoonLib] theme key 'MainBackground' failed - " .. tostring(err))
            end
        end

        -- Accent lands FIRST and whole: whatever else of the theme
        -- applies, the accent never ends up half-patched.
        if themeTable.BaseColor ~= nil then
            local ok, err = pcall(function()
                self:SetMainColor(themeTable.BaseColor)
            end)

            if not ok then
                libWarn("[MoonLib] theme key 'BaseColor' failed - " .. tostring(err))
            end
        end

        for key, themeKey in pairs(colorMap) do
            if themeTable[key] ~= nil then
                local ok, err = pcall(swapColor, themeKey, themeTable[key])

                if not ok then
                    libWarn("[MoonLib] theme key '" .. tostring(themeKey) .. "' failed - " .. tostring(err))
                end
            end
        end

        -- Tab stroke
        local tabStrokeChanged = false

        if themeTable.TabsStrokeColor ~= nil then
            if typeof(themeTable.TabsStrokeColor) == "Color3" then
                tabStroke.Color = themeTable.TabsStrokeColor
                tabStrokeChanged = true
            else
                libWarn("[MoonLib] TabsStrokeColor expects a Color3")
            end
        end

        if themeTable.TabStrokeThickness ~= nil then
            local value = tonumber(themeTable.TabStrokeThickness)

            if value and value >= 0 then
                tabStroke.Thickness = value
                tabStrokeChanged = true
            else
                libWarn("[MoonLib] TabStrokeThickness expects a number >= 0 (0 disables the stroke)")
            end
        end

        if themeTable.TabStrokeTransparency ~= nil then
            local value = tonumber(themeTable.TabStrokeTransparency)

            if value ~= nil then
                tabStroke.Transparency = math.clamp(value, 0, 1)
                tabStrokeChanged = true
            else
                libWarn("[MoonLib] TabStrokeTransparency expects a number")
            end
        end

        if tabStrokeChanged then
            applyTabStrokes()
        end

        if themeTable.TabActiveColor ~= nil then
            self:SetTabActiveColor(themeTable.TabActiveColor)
        end

        if themeTable.PresenceColor ~= nil then
            self:SetPresenceColor(themeTable.PresenceColor)
        end

        -- Tab transition (snapshot-carried animation key)
        if themeTable.TabTransition ~= nil then
            if type(themeTable.TabTransition) == "string" then
                self:SetTabTransition(themeTable.TabTransition)
            else
                libWarn("[MoonLib] TabTransition expects a string like 'Fade'")
            end
        end

        -- Outer border animation (snapshot-carried animation key)
        if themeTable.OuterColorAnimation ~= nil then
            local outerValue = themeTable.OuterColorAnimation

            if outerValue == false then
                stopOuterColorAnimation()
            elseif typeof(outerValue) == "table"
                and typeof(outerValue.ColorSequence) == "ColorSequence"
                and type(outerValue.AnimationType) == "string" then
                self:SetOuterColorAnimation(outerValue.ColorSequence, outerValue.AnimationType, {
                    Speed = outerValue.Speed,
                    Thickness = outerValue.Thickness,
                })
            else
                libWarn("[MoonLib] OuterColorAnimation expects false or { ColorSequence=, AnimationType=, Speed=?, Thickness=? }")
            end
        end

        -- Background (value/image/config)
        if themeTable.Background ~= nil then
            applyBackgroundValue(themeTable.Background)
        end

        if themeTable.BackgroundConfig ~= nil then
            mergeSpriteConfig(themeTable.BackgroundConfig)

            -- Re-apply the stored background so the new config takes effect,
            -- without clobbering it with the stale stored table.
            if BackgroundImage.Visible then
                local stored = backgroundState.Value
                local imageSource = type(stored) == "table" and ((stored.Image or stored.image)) or stored

                if type(imageSource) == "string" or type(imageSource) == "number" then
                    applyBackgroundImage(imageSource, nil)
                end
            end
        end

        if themeTable.BackgroundImage ~= nil then
            applyBackgroundImage(themeTable.BackgroundImage, themeTable.BackgroundConfig)
        end

        if themeTable.BackgroundImageTransparency ~= nil then
            self:SetBackgroundImageTransparency(themeTable.BackgroundImageTransparency)
        end

        if themeTable.BackgroundTransparency ~= nil then
            self:SetBackgroundTransparency(themeTable.BackgroundTransparency)
        end

        -- Global style
        if themeTable.Font ~= nil then
            self:SetFont(themeTable.Font)
        end

        if themeTable.CornerRadius ~= nil then
            self:SetCornerRadius(themeTable.CornerRadius)
        end

        return true
    end

    -- Snapshot of the CURRENT effective theme (all keys).
    function Window:GetTheme()
        return {
            MainBackground = Theme.MainBackground,
            Sidebar = Theme.Sidebar,
            Panel = Theme.Panel,
            PanelLight = Theme.PanelLight,
            Card = Theme.Card,
            CardHover = Theme.CardHover,
            Input = Theme.Input,
            TabActiveColor = tabActiveColor,
            TabTransition = tabTransition,
            -- Always present: false when idle, otherwise
            -- { ColorSequence=, AnimationType=, Speed=, Thickness= }.
            -- false makes imports disable a running animation.
            OuterColorAnimation = outerAnimation.Active and {
                ColorSequence = outerAnimation.Sequence,
                AnimationType = outerAnimation.Type,
                Speed = outerAnimation.Speed,
                Thickness = outerAnimation.BaseThickness,
            } or false,
            BaseColor = Theme.Blue,
            PresenceColor = presenceColor,
            BadgeColor = Theme.BadgeColor,
            BadgeTextColor = Theme.BadgeTextColor,
            Border = Theme.Border,
            BrightBorder = Theme.BrightBorder,
            Divider = Theme.Divider,
            Secondary = Theme.Secondary,
            ElementStroke = Theme.ElementStroke,
            Text = Theme.Text,
            SecondaryText = Theme.SecondaryText,
            MutedText = Theme.MutedText,
            DarkText = Theme.DarkText,
            TabsStrokeColor = tabStroke.Color,
            TabStrokeThickness = tabStroke.Thickness,
            TabStrokeTransparency = tabStroke.Transparency,
            Background = deepCopy(backgroundState.Value),
            BackgroundConfig = deepCopy(backgroundState.Config),
            BackgroundTransparency = backgroundState.Transparency,
            BackgroundImageTransparency = backgroundState.ImageTransparency,
            Font = {
                Regular = currentRegularFont,
                Bold = currentBoldFont,
            },
            CornerRadius = cornerRadiusDefault,
        }
    end

    -- Save the window's current effective theme under a name.
    function Window:ThemeSave(name)
        return registerThemeInternal(name, self:GetTheme())
    end

    -- Load a theme registered with MoonLib:RegisterTheme / Window:ThemeSave.
    function Window:ThemeLoad(name)
        local theme = RegisteredThemes[tostring(name)]

        if not theme then
            local wanted = tostring(name):lower()

            for registered, registeredTheme in pairs(RegisteredThemes) do
                if registered:lower() == wanted then
                    theme = registeredTheme
                    break
                end
            end
        end

        if not theme then
            libWarn("[MoonLib] No theme registered under '" .. tostring(name) .. "'")
            return false
        end

        return self:SetTheme(deepCopy(theme))
    end

    -- Snapshot of the current theme as a one-line shareable token.
    function Window:ThemeExport()
        return encodeThemeToken(self:GetTheme())
    end

    -- Apply a token produced by ThemeExport. All validation flows through
    -- Window:SetTheme, so partial/unknown keys behave exactly like a
    -- hand-written theme table. Pass `name` to also register the imported
    -- theme (Window:ThemeLoad(name) afterwards).
    function Window:ThemeImport(token, name, opts)
        -- An explicit import replaces any running preview (no rollback).
        cancelThemePreview()

        local theme, err = decodeThemeToken(token)

        if theme == nil then
            libWarn("[MoonLib] ThemeImport: " .. tostring(err))
            return false
        end

        local previewSeconds = nil

        if type(opts) == "table" then
            previewSeconds = tonumber(opts.preview)
        end

        if previewSeconds ~= nil and previewSeconds > 0 then
            local snapshot = self:GetTheme()
            local pending = { snapshot = snapshot, startedAt = os.clock() }
            local applied = self:SetTheme(theme)

            if not applied then
                return false
            end

            if name ~= nil then
                local registered, regErr = registerThemeInternal(tostring(name), theme)

                if not registered then
                    libWarn("[MoonLib] ThemeImport: " .. tostring(regErr))
                    -- keep the preview alive; nothing to roll back
                    return false
                end
            end

            pendingThemePreview = pending
            self:AnnounceInfo(("Theme preview active — it reverts in %ss unless you call Window:ThemeImportConfirm()."):format(tostring(previewSeconds)), "Themes", math.max(1, math.floor(previewSeconds)))

            task.delay(previewSeconds, function()
                -- Revert only if this exact preview is still pending.
                if pendingThemePreview == pending and os.clock() - pending.startedAt >= previewSeconds - 0.5 then
                    pendingThemePreview = nil
                    pcall(function()
                        self:SetTheme(deepCopy(pending.snapshot))
                    end)
                    self:AnnounceWarn("Theme preview expired — reverted.", "Themes", 5)
                end
            end)

            return true
        end

        local ok = self:SetTheme(theme)

        if not ok then
            return false
        end

        if name ~= nil then
            local registered, regErr = registerThemeInternal(tostring(name), theme)

            if not registered then
                libWarn("[MoonLib] ThemeImport: " .. tostring(regErr))
                return false
            end
        end

        return true
    end

    -- Keep the currently previewed theme for good.
    function Window:ThemeImportConfirm()
        if not pendingThemePreview then
            libWarn("[MoonLib] ThemeImportConfirm: no theme preview pending")
            return false
        end

        pendingThemePreview = nil
        self:AnnounceSuccess("Theme kept.", "Themes", 4)
        return true
    end

    -- Revert to the theme that was in effect before the preview started.
    function Window:ThemeImportRevert()
        local pending = pendingThemePreview

        if not pending then
            libWarn("[MoonLib] ThemeImportRevert: no theme preview pending")
            return false
        end

        pendingThemePreview = nil
        self:SetTheme(deepCopy(pending.snapshot))
        self:AnnounceInfo("Theme preview reverted.", "Themes", 4)
        return true
    end

    -- Construct the window with an optional theme (only provided keys apply).
    if theme ~= nil then
        Window:SetTheme(theme)
    end

    Window.ScreenGui = ScreenGui
    Window.MainFrame = MainFrame
    Window.Theme = Theme

    return Window
end

-- Minimal standalone panel shown when MoonLib:CreateWindow fails mid
-- init: a visible "MoonLib could not load" notice with the reason and
-- a dismiss button. Parented executor-safe, like the main UI.
local function buildFallbackWindow(reason)
    local screenGui = nil

    pcall(function()
        screenGui = create("ScreenGui", {
            Name = "MoonLib_ErrorFallback",
            Parent = getGuiParent(),
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            DisplayOrder = 999999,
        })
        protectGui(screenGui)
    end)

    pcall(function()
        local panel = create("Frame", {
            Name = "FallbackPanel",
            Parent = screenGui or nil,
            BackgroundColor3 = Color3.fromRGB(36, 41, 61),
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0, 420, 0, 150),
            ZIndex = 100,
        })
        addCorner(panel, 12)

        create("TextLabel", {
            Name = "Title",
            Parent = panel,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 18, 0, 12),
            Size = UDim2.new(1, -36, 0, 26),
            Font = Enum.Font.GothamBold,
            Text = "MoonLib could not load",
            TextColor3 = Color3.fromRGB(255, 120, 120),
            TextSize = 17,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 101,
        })

        create("TextLabel", {
            Name = "Reason",
            Parent = panel,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 18, 0, 42),
            Size = UDim2.new(1, -36, 0, 56),
            Font = Enum.Font.Gotham,
            Text = string.sub(tostring(reason), 1, 220),
            TextColor3 = Color3.fromRGB(226, 232, 240),
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 101,
        })

        local dismiss = create("TextButton", {
            Name = "Dismiss",
            Parent = panel,
            BackgroundColor3 = Color3.fromRGB(88, 101, 242),
            BorderSizePixel = 0,
            Position = UDim2.new(0, 18, 1, -42),
            Size = UDim2.new(0, 120, 0, 30),
            Font = Enum.Font.GothamBold,
            Text = "Dismiss",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 13,
            AutoButtonColor = false,
            ZIndex = 101,
        })
        addCorner(dismiss, 8)

        dismiss.MouseButton1Click:Connect(function()
            if screenGui and screenGui.Parent then
                screenGui:Destroy()
            end
        end)
    end)

    return nil
end

-- MoonLib:CreateWindow survives its own init failure: on any error the
-- caller gets nil, a visible fallback panel, and a warn/console entry,
-- instead of a silently dead window.
function MoonLib:CreateWindow(title, windowImage, theme)
    local ok, windowOrError = pcall(createWindowImpl, title, windowImage, theme)

    if ok then
        return windowOrError
    end

    local reason = tostring(windowOrError)
    libWarn("[MoonLib] Window failed to load: " .. reason)
    logConsoleEntry("Error", reason, "CreateWindow", stateColor("Error", nil))

    pcall(buildFallbackWindow, reason)

    return nil
end

-- =====================================================
--  Theme registry (shared between all windows)
-- =====================================================

-- MoonLib:RegisterTheme("Ocean", { BaseColor = Color3.fromRGB(80, 180, 255), ... })
-- Window:ThemeLoad("Ocean") applies it to a window any time.
function MoonLib:RegisterTheme(name, theme)
    local success, err = registerThemeInternal(name, theme)

    if not success then
        libWarn("[MoonLib] " .. tostring(err))
        return false
    end

    return true
end

function MoonLib:UnregisterTheme(name)
    name = tostring(name)

    local existed = RegisteredThemes[name] ~= nil
    RegisteredThemes[name] = nil

    return existed
end

function MoonLib:GetTheme(name)
    local theme = RegisteredThemes[tostring(name)]

    return theme and deepCopy(theme) or nil
end

function MoonLib:GetRegisteredThemes()
    local names = {}

    for name in pairs(RegisteredThemes) do
        table.insert(names, name)
    end

    table.sort(names)

    return names
end

-- =====================================================
--  In-game documentation helpers
-- =====================================================

MoonLib.Description = Description

-- MoonLib:Help() prints the quick index.
-- MoonLib:Help("Themes") prints one section.
-- Topics (case-insensitive): Themes, Announce, Window, Tabs, Elements.
-- Help body strings are built lazily (and cached) from the
-- helpEntries table, so documentation has exactly one source.
local helpEntryBody = {}

local function helpBody(name)
    local cached = helpEntryBody[name]

    if cached == nil then
        cached = table.concat(helpEntries[name], "\n")
        helpEntryBody[name] = cached
    end

    return cached
end

function MoonLib:Help(topic)
    if topic == nil then
        print(helpBody("Order"))
        return true
    end

    for name in pairs(helpEntries) do
        if name ~= "Order" and string.lower(name) == string.lower(tostring(topic)) then
            print(helpBody(name))
            return true
        end
    end

    local topics = {}

    for name in pairs(helpEntries) do
        if name ~= "Order" then
            topics[#topics + 1] = name
        end
    end

    table.sort(topics)

    libWarn(
        "[MoonLib] Unknown help topic '" .. tostring(topic)
        .. "'. Topics: " .. table.concat(topics, ", ")
    )

    return false
end

-- Clipboard APIs can live in the script environment, _G, or getgenv();
-- these are not necessarily the same table on executors such as Solara.
-- Resolve at call time so late-installed APIs and module scripts work too.
local function clipboardEnvironments()
    local environments, seen = {}, {}
    local function add(env)
        if type(env) == "table" and not seen[env] then
            seen[env] = true
            table.insert(environments, env)
        end
    end
    add(_G)
    -- getfenv is a normal Luau global, not necessarily a member of _G.
    local ok, env = pcall(function() return getfenv(1) end)
    if ok then add(env) end
    ok, env = pcall(function() return getfenv(0) end)
    if ok then add(env) end

    local function addExecutorEnvironment(getter)
        if type(getter) == "function" then
            local success, result = pcall(getter)
            if success then add(result) end
        end
    end
    local directOK, directGetter = pcall(function() return getgenv end)
    if directOK then addExecutorEnvironment(directGetter) end
    -- Include getgenv available in any discovered script/global table.
    local count = #environments
    for index = 1, count do
        local success, getter = pcall(function() return environments[index].getgenv end)
        if success then addExecutorEnvironment(getter) end
    end
    return environments
end

-- Common system-clipboard aliases first; setrbxclipboard is a last resort:
-- some executors define it as a Roblox-only clipboard or a no-op.
function MoonLib:CopyToClipboard(text)
    local environments = clipboardEnvironments()
    local attempted = {}
    local value = tostring(text)
    local function try(fn)
        if type(fn) ~= "function" or attempted[fn] then return false end
        attempted[fn] = true
        local ok, result = pcall(fn, value)
        -- Most executor setters return nil on success; explicit false is failure.
        return ok and result ~= false
    end
    for _, name in ipairs({ "setclipboard", "toclipboard", "set_clipboard", "SetClipboard", "write_clipboard" }) do
        for _, env in ipairs(environments) do
            local ok, fn = pcall(function() return env[name] end)
            if ok and try(fn) then return true end
        end
    end
    for _, env in ipairs(environments) do
        for _, path in ipairs({ { "syn", "write_clipboard" }, { "Clipboard", "set" } }) do
            local ok, fn = pcall(function()
                local container = env[path[1]]
                return type(container) == "table" and container[path[2]] or nil
            end)
            if ok and try(fn) then return true end
        end
    end
    for _, env in ipairs(environments) do
        local ok, fn = pcall(function() return env.setrbxclipboard end)
        if ok and try(fn) then return true end
    end
    return false
end

function MoonLib:GetClipboard()
    for _, env in ipairs(clipboardEnvironments()) do
        local ok, clipboardFn = pcall(function() return env.getclipboard end)
        if ok and type(clipboardFn) == "function" then
            local success, value = pcall(clipboardFn)
            if success and value ~= nil and value ~= false then return value end
        end
    end
    return nil
end

return MoonLib
