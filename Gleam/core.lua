-- ============================================================================
--  Gleam - personal resource display for WoW 3.3.5a
--  HP / resource / second (mana) bar, proc icons, combo points, settings window
--
--  File layout:  1 compat + texts   2 presets / defaults / media lists   3 bars
--                4 combo points     5 procs                               6 layout + update
--                7 settings window  8 minimap button, options entry, events
-- ============================================================================

-- compat shim: some 3.3.5 clients have no :SetSize on widgets
do
    local function patch(obj)
        local mt = obj and getmetatable(obj)
        local idx = mt and mt.__index
        if type(idx) == "table" and not idx.SetSize then
            idx.SetSize = function(self, w, h) self:SetWidth(w); self:SetHeight(h) end
        end
    end
    pcall(function()
        -- probes live under a hidden parent: a visible EditBox would take the keyboard focus
        local hid = CreateFrame("Frame"); hid:Hide()
        patch(hid); patch(hid:CreateTexture()); patch(hid:CreateFontString())
        for _, kind in ipairs({ "Button", "StatusBar", "Slider", "CheckButton", "EditBox", "Cooldown" }) do
            patch(CreateFrame(kind, nil, hid))
        end
    end)
end

local VERSION = "1.0.5"
local WIN_SCALE = 1.12   -- the settings window is a bit larger than 1:1

local L = {
    en = {
        dragMe = "Gleam (Drag me)",
        resetPos = "Reset Position",
        width = "Width",
        hpHeight = "HP Height",
        ppHeight = "Power Height",
        gap = "Gap",
        posX = "Position X",
        posY = "Position Y",
        fontSize = "Font Size",
        hpBarColor = "HP Bar Color",
        customPpColor = "Custom Power Color",
        hpOnTop = "HP Bar on Top (Uncheck = Power Top)",
        autoPowerColor = "Auto Power Color (Mana/Energy/Rage/RP)",
        numFormat = "Number Format:",
        barTexture = "Bar Texture (Scroll):",
        textFont = "Text Font (Scroll):",
        borderStyle = "Border Style (Scroll):",
        fmt_percent = "Percentage (100%)",
        fmt_current = "Current Number (24.5k)",
        fmt_curmax = "Current / Max (24.5k / 25k)",
        fmt_both = "Both (24.5k - 100%)",
        procSize = "Icon Size",
        procGap = "Icon Spacing",
        procY = "Y offset",
        showProcTimer = "Show Cooldown Seconds",
        spellIdOrName = "Exact Spell ID or Proc Name:",
        enterSpellHint = "Enter Spell ID (e.g. 504249) or exact proc name",
        foundSpell = "Found:",
        namePrefix = "Name: ",
        addProc = "Add Proc",
        trackedProcs = "Tracked Player Procs (Max 8):",
        deleteBtn = "Delete",
        cpEnable = "Enable Combo Points",
        cpSize = "Combo Points Size",
        cpStyle = "Combo Points Style:",
        cpGap = "Point Spacing",
        cpAlpha = "Combo Points Opacity (%)",
    },
    ru = {
        dragMe = "Gleam (Перетащи меня)",
        resetPos = "Сброс позиции",
        width = "Ширина",
        hpHeight = "Высота ХП",
        ppHeight = "Высота ресурса",
        gap = "Зазор",
        posX = "Позиция X",
        posY = "Позиция Y",
        fontSize = "Размер шрифта",
        hpBarColor = "Цвет полосы ХП",
        customPpColor = "Свой цвет ресурса",
        hpOnTop = "ХП сверху (Снять = ресурс сверху)",
        autoPowerColor = "Автоцвет ресурса (Мана/Энергия/Ярость/СП)",
        numFormat = "Формат чисел:",
        barTexture = "Текстура полос (прокрутка):",
        textFont = "Шрифт текста (прокрутка):",
        borderStyle = "Рамка (прокрутка):",
        fmt_percent = "Проценты (100%)",
        fmt_current = "Текущее число (24.5k)",
        fmt_curmax = "Текущее / Макс (24.5k / 25k)",
        fmt_both = "Оба варианта (24.5k - 100%)",
        procSize = "Размер иконок",
        procGap = "Отступ между иконками",
        procY = "Смещение по Y",
        showProcTimer = "Секунды перезарядки",
        spellIdOrName = "Точный ID заклинания или имя прока:",
        enterSpellHint = "Введите ID (напр. 504249) или точное имя прока",
        foundSpell = "Найдено:",
        namePrefix = "Имя: ",
        addProc = "Добавить",
        trackedProcs = "Отслеживаемые проки (макс. 8):",
        deleteBtn = "Удалить",
        cpEnable = "Включить комбопоинты",
        cpSize = "Размер комбопоинтов",
        cpStyle = "Стиль комбопоинтов:",
        cpGap = "Отступ между комбопоинтами",
        cpAlpha = "Прозрачность комбопоинтов (%)",
    }
}


do
    local add = {
        en = {
            tabAppearance = "Appearance", tabBars = "Bars", tabIcons = "Proc settings",
            tabResources = "Combo points", tabProcs = "Add proc", tabProfiles = "Profiles",
            presetsTitle = "Ready-made styles", barsTitle = "Bars",
            skin_aurora = "Glass", skinD_aurora = "Gloss, soft frame",
            skin_carbon = "Carbon", skinD_carbon = "Flat, with numbers",
            skin_custom = "My style", skinD_custom = "Copy + your edits",
            spark = "Glint when resource is full", glossLight = "Light gloss",
            secondBar = "Second resource bar (mana)",
            secondBarHint = "Shows mana under the main bar while shapeshifted (Druid).",
            moveOnScreen = "Move on screen", moveDone = "Done",
            moveHint = "Drag the bars with the mouse, then press Done",
            autosave = "Changes are saved automatically",
            resetTab = "Reset tab", exportStyle = "Export style",
            openSettings = "Open settings",
            optionsHint = "All settings live in a separate window. You can open it any time with /gleam.",
            stackPos = "Stack counter position", stk_topleft = "Top-left", stk_bottomright = "Bottom-right", stk_topright = "Top-right", stk_bottomleft = "Bottom-left", stk_center = "Center",
            procAlpha = "Opacity",
            iconsHint = "Which buffs to show is set in the Add proc tab.",
            cpAnim = "Gain animation", cpCustomColor = "Custom orb color", cpOrbSize = "Orb size (%)",
            cpPosHint = "Position is measured from the center of the bars.",
            profilesTitle = "Share your style",
            profilesText = "Copy your style code to share it, or paste someone else's code to apply it. Position and tracked procs are not included.",
            exportLabel = "Your style code (Ctrl+C to copy):", importLabel = "Paste a code here:",
            importBtn = "Import", importOk = "Style imported.", importBad = "This is not a valid Gleam code.",
            profilesSoon = "Per-character profiles are coming soon.",
            dimHint = "Greyed-out options do not apply to your current choice.",
            posHint = "Position is visible on screen: use \"Move on screen\" in the preview.",
            procX = "X offset", procBarW = "Bar width", procFlash = "Flash before expiring", autoWord = "auto",
            pm_icons = "Icons", pm_iconbar = "Icons + timer bar", pm_bars = "Bars",
            pg_right = "To the right", pg_left = "To the left", pg_center = "Centered",
            procMode = "Display mode:", procGrow = "Direction:", procBarH = "Bar thickness", procRowH = "Row height",
            procColor = "Default bar color", procShowName = "Show spell name", procShowInactive = "Show inactive (dimmed)",
            procBorder = "Icon border", procListHint = "Color: click to change, right-click to reset",
            procBorderCol = "Border color", procCorners = "Corners:", crn_sharp = "Sharp", crn_round = "Rounded",
            minimapShow = "Show minimap button", mmHint = "Click: open settings\nDrag: move the button",
            previewHint = "The preview updates instantly with every change",
            c_hpOnTop = "HP bar on top", c_classColor = "Class color for HP", c_autoPower = "Auto resource color",
            posTitle = "Position", procShape = "Icon shape", shp_square = "Square", shp_rect = "Rectangle",
            scale = "Overall size (%)", hideHp = "Hide health bar", hidePp = "Hide resource bar",
            displayMode = "Show:", dm_combat = "Only in combat", dm_always = "Always", dm_target = "Combat or target",
            c_hpNums = "HP numbers", c_ppNums = "Resource numbers",
            s_opacity = "Opacity", s_cpSize = "Size", s_cpGap = "Spacing", s_cpAlpha = "Opacity",
            cpEnableShort = "Show combo points", cpColorPick = "Orb color",
            tabRunes = "Runes", rnEnableShort = "Show runes", rnAnim = "Ready animation",
            coffeeBtn = "Buy the author a coffee", coffeeTitle = "Gleam is free", coffeeClose = "Close",
            coffeeText = "Gleam is free and will stay free. If it is useful to you, you can buy the author a coffee: copy the link below (Ctrl+C) and open it in your browser. Thank you!",
            loginMsg = "Show the welcome message in chat", loginLoaded = "loaded.", loginAuthor = "Author:", loginHint = "Settings:",
            rnCdStyle = "Recharge animation:", rcd_fill = "Bottom to top", rcd_clock = "Clockwise",
            rnStyle = "Rune style:", rst_retail = "Retail", rst_icons = "Classic",
            runesHint = "Death Knight only. In this window the runes are simulated.",
            pp2Height = "Height (2nd)", c_pp2Nums = "Numbers on 2nd bar", pp2Auto = "Auto color (mana)", pp2Color = "2nd bar color",
        },
        ru = {
            tabAppearance = "Внешний вид", tabBars = "Полосы", tabIcons = "Настройка проков",
            tabResources = "Комбопоинты", tabProcs = "Добавить прок", tabProfiles = "Профили",
            presetsTitle = "Готовые стили", barsTitle = "Полосы",
            skin_aurora = "Glass", skinD_aurora = "Глянец, мягкий",
            skin_carbon = "Carbon", skinD_carbon = "Плоский, с числами",
            skin_custom = "Свой стиль", skinD_custom = "Копия + ваши правки",
            spark = "Блик при полном ресурсе", glossLight = "Лёгкий глянец",
            secondBar = "Вторая полоса ресурса (мана)",
            secondBarHint = "Показывает ману под основной полосой в формах (друид).",
            moveOnScreen = "Двигать на экране", moveDone = "Готово",
            moveHint = "Перетащите полосы мышью и нажмите «Готово»",
            autosave = "Изменения сохраняются автоматически",
            resetTab = "Сбросить вкладку", exportStyle = "Экспорт стиля",
            openSettings = "Открыть настройки",
            optionsHint = "Все настройки находятся в отдельном окне. Открыть его можно в любой момент командой /gleam.",
            stackPos = "Положение счётчика стаков", stk_topleft = "Сверху слева", stk_bottomright = "Снизу справа", stk_topright = "Сверху справа", stk_bottomleft = "Снизу слева", stk_center = "По центру",
            procAlpha = "Прозрачность",
            iconsHint = "Какие баффы показывать — настраивается на вкладке «Добавить прок».",
            cpAnim = "Анимация получения", cpCustomColor = "Свой цвет шариков", cpOrbSize = "Размер шарика (%)",
            cpPosHint = "Позиция отсчитывается от центра полос.",
            profilesTitle = "Поделиться стилем",
            profilesText = "Скопируйте код своего стиля, чтобы поделиться им, или вставьте чужой код, чтобы применить. Позиция и список проков в код не входят.",
            exportLabel = "Код вашего стиля (Ctrl+C — скопировать):", importLabel = "Вставьте код сюда:",
            importBtn = "Импортировать", importOk = "Стиль применён.", importBad = "Это не код Gleam.",
            profilesSoon = "Профили по персонажам — скоро.",
            dimHint = "Серые настройки не относятся к вашему текущему выбору.",
            posHint = "Положение видно на экране: кнопка «Двигать на экране» в предпросмотре.",
            procX = "Смещение по X", procBarW = "Ширина полоски", procFlash = "Мигать перед окончанием", autoWord = "авто",
            pm_icons = "Иконки", pm_iconbar = "Иконки + полоска", pm_bars = "Полоски",
            pg_right = "Вправо", pg_left = "Влево", pg_center = "По центру",
            procMode = "Режим отображения:", procGrow = "Направление:", procBarH = "Толщина полоски", procRowH = "Высота строки",
            procColor = "Цвет полосок", procShowName = "Название заклинания", procShowInactive = "Неактивные — тусклыми",
            procBorder = "Рамка иконок", procListHint = "Цвет: клик — выбрать, правый клик — сбросить",
            procBorderCol = "Цвет рамки", procCorners = "Углы:", crn_sharp = "Острые", crn_round = "Округлые",
            minimapShow = "Показывать кнопку у миникарты", mmHint = "Клик — открыть настройки\nПеретаскивание — двигать кнопку",
            previewHint = "Предпросмотр обновляется сразу при любом изменении",
            c_hpOnTop = "Полоса ХП сверху", c_classColor = "Цвет класса для ХП", c_autoPower = "Авто-цвет ресурса",
            posTitle = "Положение", procShape = "Форма иконок", shp_square = "Квадратные", shp_rect = "Прямоугольные",
            scale = "Общий размер (%)", hideHp = "Скрыть полосу здоровья", hidePp = "Скрыть полосу ресурса",
            displayMode = "Показывать:", dm_combat = "Только в бою", dm_always = "Всегда", dm_target = "В бою или с целью",
            c_hpNums = "Числа ХП", c_ppNums = "Числа ресурса",
            s_opacity = "Прозрачность", s_cpSize = "Размер", s_cpGap = "Расстояние", s_cpAlpha = "Прозрачность",
            cpEnableShort = "Показывать комбопоинты", cpColorPick = "Цвет шариков",
            tabRunes = "Руны", rnEnableShort = "Показывать руны", rnAnim = "Анимация готовности",
            coffeeBtn = "Угостить автора кофе", coffeeTitle = "Gleam бесплатный", coffeeClose = "Закрыть",
            coffeeText = "Gleam бесплатный и останется таким. Если он вам полезен, можно угостить автора кофе: скопируйте ссылку ниже (Ctrl+C) и откройте её в браузере. Спасибо!",
            loginMsg = "Показывать приветствие в чате", loginLoaded = "загружен.", loginAuthor = "Автор:", loginHint = "Настройки:",
            rnCdStyle = "Анимация отката:", rcd_fill = "Снизу вверх", rcd_clock = "По часовой стрелке",
            rnStyle = "Стиль рун:", rst_retail = "Retail", rst_icons = "Классика",
            runesHint = "Только для рыцаря смерти. В этом окне руны показаны для примера.",
            pp2Height = "Высота (2-я)", c_pp2Nums = "Числа 2-й полосы", pp2Auto = "Авто-цвет (мана)", pp2Color = "Цвет 2-й полосы",
        },
    }
    for lang, t in pairs(add) do for k, v in pairs(t) do L[lang][k] = v end end
end

local function GetLang()
    local db = GleamDB
    if db and (db.lang == "ru" or db.lang == "en") then
        return db.lang
    end
    if GetLocale and GetLocale() == "ruRU" then
        return "ru"
    end
    return "en"
end

local function T(key)
    local lang = GetLang()
    return (L[lang] and L[lang][key]) or (L.en and L.en[key]) or key
end

-- A "skin" is just a bundle of these settings. Presets overwrite them,
-- any manual change switches the skin to "custom".
local MEDIA = "Interface\\AddOns\\Gleam\\Media\\"
local SKIN_KEYS = { "tex", "border", "gloss", "spark", "hpHeight", "ppHeight", "pp2Height", "gap",
                    "stackPos", "showHpText", "showPpText", "showPp2Text", "procSize", "font", "fontSize", "alpha", "textFormat" }

local PRESETS = {
    -- Glass: glossy slim bars in a soft rounded frame, glint on a full resource
    { id = "aurora",   v = { tex = "Glass Gradient",    border = "tooltip", gloss = true,  spark = true,
        hpHeight = 10, ppHeight = 10, pp2Height = 6, gap = 2, stackPos = "bottomright", showHpText = false, showPpText = true, showPp2Text = false, procSize = 26,
        font = "Friz Quadrata", fontSize = 9, alpha = 80, textFormat = "current" } },
    -- Carbon: flat ElvUI-like bars in a heavy black frame, with numbers
    { id = "carbon",   v = { tex = "ElvUI Norm",        border = "flat2",  gloss = false, spark = false,
        hpHeight = 12, ppHeight = 10, pp2Height = 7, gap = 0, stackPos = "bottomright", showHpText = true, showPpText = true, showPp2Text = true, procSize = 26,
        font = "Friz Quadrata", fontSize = 9, alpha = 100, textFormat = "current" } },
}

local defaults = {
    lang = "en", skin = "aurora", scale = 100, hideHp = false, hidePp = false, displayMode = "always", secondBar = true, minimapShow = true, minimapAngle = 200,
    width = 188, x = 0, y = -206, alpha = 80,
    hpOnTop = true, font = "Friz Quadrata", fontSize = 9,
    textFormat = "current",
    useClassColor = true, autoPowerColor = true,
    hpR = 0.18, hpG = 0.72, hpB = 0.24, ppR = 0.0, ppG = 0.78, ppB = 0.98,
    pp2Auto = true, pp2R = 0.0, pp2G = 0.44, pp2B = 0.87,
    procGap = 6, procY = 4, showProcTimer = true,
    procMode = "icons", procGrow = "right", procBarH = 4, procRowH = 16,
    procR = 0.31, procG = 0.66, procB = 1.0,
    procShowName = false, procShowInactive = false, procBorder = true, procCorners = "round", procBrdR = 0, procBrdG = 0, procBrdB = 0,
    procFlash = true, procBarW = 0, procX = 0, procShape = "square", procAlpha = 80,
    procs = {},
    cpEnable = true, cpSize = 28, cpGap = 4, cpX = 0, cpY = -28, cpAlpha = 100,
    cpActiveScale = 72, cpUseCustomColor = false, cpR = 0.94, cpG = 0.12, cpB = 0.20,
    cpAnimEnable = true, cpStyle = "forever",
    loginMsg = true,
    rnEnable = true, rnSize = 26, rnGap = 3, rnX = 0, rnY = -28, rnAlpha = 100, rnAnim = true, rnCdStyle = "clock", rnStyle = "retail",
}
for _, pr in ipairs(PRESETS) do if pr.id == "aurora" then for k, v in pairs(pr.v) do defaults[k] = v end end end

local textFormats = {
    { id = "percent", key = "fmt_percent", name = "Percentage (100%)" },
    { id = "current", key = "fmt_current", name = "Current Number (24.5k)" },
    { id = "curmax",  key = "fmt_curmax",  name = "Current / Max (24.5k / 25k)" },
    { id = "both",    key = "fmt_both",    name = "Both (24.5k - 100%)" },
}

local function GetFormatLabel(item)
    if item and item.key then return T(item.key) end
    return item and item.name or ""
end

local textures = {
    { name = "Midnight (Smooth)", path = "Interface\\TargetingFrame\\UI-StatusBar" },
    { name = "Flat (Solid)",      path = "Interface\\Buttons\\WHITE8X8" },
    { name = "Retail Midnight",   path = MEDIA .. "gleam_retail_bar" },
    { name = "Retail Cylinder",   path = MEDIA .. "gleam_retail_cylinder" },
    { name = "Classic Blizzard",  path = "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar" },
    { name = "Raid Frame",        path = "Interface\\RaidFrame\\Raid-Bar-Hp-Fill" },
    { name = "Castbar Smooth",    path = "Interface\\CastingBar\\UI-CastingBar-Bar" },
    { name = "XP Bar Gradient",   path = "Interface\\MainMenuBar\\UI-XP-Bar" },
    { name = "Nameplate Gloss",   path = "Interface\\Tooltips\\UI-Tooltip-Background" },
    { name = "Dark Matte",        path = "Interface\\DialogFrame\\UI-DialogBox-Background" },
    -- materials cut from the Retail unit-frame atlases (grey, so they take the bar colour)
    { name = "Marble",            path = MEDIA .. "gleam_tx_marble.tga" },
    { name = "Carbon",            path = MEDIA .. "gleam_tx_carbon.tga" },
    { name = "Glass Gradient",    path = MEDIA .. "gleam_tx_glass.tga" },
    { name = "Bevel",             path = MEDIA .. "gleam_tx_bevel.tga" },
    { name = "Soft Cloud",        path = MEDIA .. "gleam_tx_cloud.tga" },
    -- ready-coloured art (Demon Hunter / Monk resource bars): drawn as is, the bar colour is not applied
    { name = "Devourer Azure",    path = MEDIA .. "gleam_tx_dh_azure.tga",    raw = true },
    { name = "Devourer Frost",    path = MEDIA .. "gleam_tx_dh_frost.tga",    raw = true },
    { name = "Devourer Void",     path = MEDIA .. "gleam_tx_dh_void.tga",     raw = true },
    { name = "Devourer Shadow",   path = MEDIA .. "gleam_tx_dh_shadow.tga",   raw = true },
    { name = "Devourer Amethyst", path = MEDIA .. "gleam_tx_dh_amethyst.tga", raw = true },
    { name = "Devourer Sigil",    path = MEDIA .. "gleam_tx_dh_sigil.tga",    raw = true },
    { name = "Stagger Green",     path = MEDIA .. "gleam_tx_sg_green.tga",    raw = true },
    { name = "Stagger Amber",     path = MEDIA .. "gleam_tx_sg_amber.tga",    raw = true },
    { name = "Stagger Red",       path = MEDIA .. "gleam_tx_sg_red.tga",      raw = true },
}

local fonts = {
    { name = "Friz Quadrata", path = "Fonts\\FRIZQT__.TTF" },
    { name = "Arial Narrow",  path = "Fonts\\ARIALN.TTF" },
    { name = "Morpheus",      path = "Fonts\\MORPHEUS.TTF" },
    { name = "Skurri",        path = "Fonts\\SKURRI.TTF" },
}

if LibStub then
    local lsm = LibStub("LibSharedMedia-3.0", true)
    if lsm then
        local seenT, seenF = {}, {}
        for _, v in ipairs(textures) do seenT[v.name] = true end
        for _, name in ipairs(lsm:List("statusbar") or {}) do
            if not seenT[name] then
                table.insert(textures, { name = name, path = lsm:Fetch("statusbar", name) })
                seenT[name] = true
            end
        end
        for _, v in ipairs(fonts) do seenF[v.name] = true end
        for _, name in ipairs(lsm:List("font") or {}) do
            if not seenF[name] then
                table.insert(fonts, { name = name, path = lsm:Fetch("font", name) })
                seenF[name] = true
            end
        end
    end
end

local borders = {
    { id = "tooltip", name = "Midnight (Rounded)",     edge = "Interface\\Tooltips\\UI-Tooltip-Border",              size = 8,  off = 1, r = 0.05, g = 0.05, b = 0.07 },
    { id = "flat",    name = "Flat 1px Black",         edge = "Interface\\Buttons\\WHITE8X8",                        size = 1,  off = 1, r = 0.00, g = 0.00, b = 0.00 },
    { id = "flat2",   name = "Thick 2px Black",        edge = "Interface\\Buttons\\WHITE8X8",                        size = 2,  off = 2, r = 0.00, g = 0.00, b = 0.00 },
    { id = "flat3",   name = "Heavy 3px Black",        edge = "Interface\\Buttons\\WHITE8X8",                        size = 3,  off = 3, r = 0.00, g = 0.00, b = 0.00 },
    { id = "steel2",  name = "Steel 2px (Midnight)",   edge = "Interface\\Buttons\\WHITE8X8",                        size = 2,  off = 2, r = 0.42, g = 0.43, b = 0.46 },
    { id = "grey1",   name = "ElvUI 1px Steel",        edge = "Interface\\Buttons\\WHITE8X8",                        size = 1,  off = 1, r = 0.35, g = 0.35, b = 0.40 },
    { id = "white1",  name = "Clean 1px White",        edge = "Interface\\Buttons\\WHITE8X8",                        size = 1,  off = 1, r = 0.90, g = 0.90, b = 0.95 },
    { id = "cyan1",   name = "Runic Cyan 1px",         edge = "Interface\\Buttons\\WHITE8X8",                        size = 1,  off = 1, r = 0.00, g = 0.80, b = 1.00 },
    { id = "class1",  name = "Class Colored 1px",      edge = "Interface\\Buttons\\WHITE8X8",                        size = 1,  off = 1, r = 1.00, g = 1.00, b = 1.00, class = true },
    { id = "classic", name = "Classic Dialog",         edge = "Interface\\DialogFrame\\UI-DialogBox-Border",         size = 8,  off = 2, r = 0.75, g = 0.75, b = 0.75 },
    { id = "gold",    name = "Royal Gold Trim",        edge = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",    size = 8,  off = 2, r = 1.00, g = 0.85, b = 0.20 },
    { id = "achieve", name = "Achievement Wood",       edge = "Interface\\AchievementFrame\\UI-Achievement-WoodBorder",size = 10, off = 2, r = 0.85, g = 0.75, b = 0.60 },
    { id = "slider",  name = "Beveled Metal",          edge = "Interface\\Buttons\\UI-SliderBar-Border",             size = 6,  off = 2, r = 0.70, g = 0.70, b = 0.75 },
    { id = "glow",    name = "Soft Outer Shadow",      edge = "Interface\\TutorialFrame\\UI-TutorialFrame-CalloutGlow",size = 10, off = 3, r = 0.00, g = 0.00, b = 0.00 },
    { id = "none",    name = "No Border (Borderless)", edge = nil,                                                   size = 0,  off = 0 },
}

local f = CreateFrame("Frame", "GleamBars", UIParent)
f:SetAlpha(0); f:Hide()
f:SetMovable(true); f:EnableMouse(false); f:RegisterForDrag("LeftButton")

local function SetSolidBg(tex, r, g, b, a)
    tex:SetTexture("Interface\\Buttons\\WHITE8X8")
    tex:SetVertexColor(r, g, b, a or 1)
end

local function ShortVal(v)
    if v >= 1000000 then return string.format("%.1fm", v / 1000000)
    elseif v >= 10000 then return string.format("%.1fk", v / 1000) end
    return tostring(v)
end

local function FormatBarText(cur, max, fmt, isPower)
    local pct = math.floor((cur / max) * 100)
    if fmt == "percent" then return pct .. "%"
    elseif fmt == "current" then return ShortVal(cur)
    elseif fmt == "curmax" then return ShortVal(cur) .. " / " .. ShortVal(max)
    end
    if isPower and max <= 200 then return tostring(cur) end
    return ShortVal(cur) .. " - " .. pct .. "%"
end

local function MakeBar()
    local b = CreateFrame("StatusBar", nil, f)
    b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetAllPoints(); SetSolidBg(b.bg, 0.05, 0.05, 0.07, 0.90)
    b.gloss = b:CreateTexture(nil, "ARTWORK"); b.gloss:SetDrawLayer("ARTWORK", 1)
    b.shade = b:CreateTexture(nil, "ARTWORK"); b.shade:SetDrawLayer("ARTWORK", 1)
    b.spark = b:CreateTexture(nil, "OVERLAY")
    b.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark"); b.spark:SetBlendMode("ADD"); b.spark:Hide()
    b.glint = b:CreateTexture(nil, "OVERLAY"); b.glint:SetDrawLayer("OVERLAY", 2)
    b.glint:SetTexture(MEDIA .. "gleam_glint"); b.glint:SetTexCoord(78 / 128, 110 / 128, 0, 22 / 64)
    b.glint:SetBlendMode("ADD"); b.glint:Hide()
    b.brd = CreateFrame("Frame", nil, b, BackdropTemplateMixin and "BackdropTemplate" or nil)
    b.txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER")
    return b
end
local hp, pp, pp2 = MakeBar(), MakeBar(), MakeBar()
pp2:Hide()

local procHolder = CreateFrame("Frame", nil, f)
procHolder:SetSize(200, 30)
local procIcons = {}
for i = 1, 8 do
    local ic = CreateFrame("Frame", nil, procHolder)
    ic:SetSize(24, 24)
    ic.brd = ic:CreateTexture(nil, "BACKGROUND"); ic.brd:SetPoint("TOPLEFT", -1, 1); ic.brd:SetPoint("BOTTOMRIGHT", 1, -1); SetSolidBg(ic.brd, 0, 0, 0, 1)
    ic.sa, ic.sb = {}, {}      -- stepped corner strips (art / border) used by the "rounded" corner style
    for k = 1, 10 do
        ic.sb[k] = ic:CreateTexture(nil, "BACKGROUND"); ic.sb[k]:SetDrawLayer("BACKGROUND", 0); ic.sb[k]:Hide()
        ic.sa[k] = ic:CreateTexture(nil, "ARTWORK"); ic.sa[k]:SetDrawLayer("ARTWORK", 0); ic.sa[k]:Hide()
    end
    ic.tex = ic:CreateTexture(nil, "ARTWORK"); ic.tex:SetAllPoints(); ic.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    ic.cd = CreateFrame("Cooldown", nil, ic, "CooldownFrameTemplate"); ic.cd:SetAllPoints(); ic.cd.noCooldownCount = true
    ic.timer = ic:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); ic.timer:SetPoint("CENTER", 0, 0)
    ic.stacks = ic:CreateFontString(nil, "OVERLAY", "NumberFontNormal"); ic.stacks:SetPoint("BOTTOMRIGHT", 2, -1)
    -- timer bar (used by the "icon + bar" and "bars" display modes)
    local bar = CreateFrame("StatusBar", nil, ic)
    bar.edge = bar:CreateTexture(nil, "BACKGROUND")
    bar.edge:SetPoint("TOPLEFT", -1, 1); bar.edge:SetPoint("BOTTOMRIGHT", 1, -1); SetSolidBg(bar.edge, 0, 0, 0, 1)
    bar.bg = bar:CreateTexture(nil, "BORDER"); bar.bg:SetAllPoints(); SetSolidBg(bar.bg, 0.05, 0.05, 0.07, 0.9)
    bar.nameTxt = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); bar.nameTxt:SetPoint("LEFT", 4, 0); bar.nameTxt:SetJustifyH("LEFT")
    bar.timeTxt = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); bar.timeTxt:SetPoint("RIGHT", -4, 0); bar.timeTxt:SetJustifyH("RIGHT")
    bar:SetMinMaxValues(0, 1); bar:SetValue(1); bar:Hide()
    ic.bar = bar
    ic:Hide()
    procIcons[i] = ic
end

local previewActive = false   -- true while the settings window is open
local previewTab = 0          -- tab that is open in the settings window (the Runes tab shows a demo instead of the combo points)
local barsExtraY = 0          -- extra height taken by the optional 2nd resource bar

-- ============================================================================
--  COMBO POINTS  -  several visual styles, one engine
--
--  Styles (selectable in  Combo Points  settings):
--     forever  - WoW Forever orbs  (timings fitted frame-by-frame to the reference video)
--     retail   - Retail / Midnight orbs, rogue-style crescent sweep
--     claws    - Retail / Midnight orbs, feral-style claw slash
--     rogueBlue - Rogue orbs with a swirling blue crescent
--     chi      - Monk chi: glass disc, cream ring, teal orb, golden rim
--
--  Layers of one point (bottom -> top):
--     slot   empty socket (always visible)
--     orb1   swirly dark-red orb   (fades in first, optional)
--     orb2   bright solid red orb  (final state)
--     ring   ring drawn over the orb edge (optional)
--     sweep  flip-book animation (16 / 19 frames from one atlas)
--
--  Textures needed in Interface\AddOns\Gleam\Media\ :
--     forever        : cp_forever.tga  (the 1024x512 WoW Forever sheet)
--     retail / claws : cp_retail.tga   (the 1024x512 Retail sheet)
--     rogueBlue      : cp_rogue.tga    (1024x256: flip-book, socket, orbs)
--     chi            : cp_chi.tga      (512x512: 16-frame flip-book, socket, rim, orbs)
--
--  Losing points (spent / target died) resets the orbs instantly, no animation.
-- ============================================================================
local function Rc(x0, y0, x1, y1, W, H) return { x0 / W, x1 / W, y0 / H, y1 / H } end

-- Retail sheet geometry (pixels in the 1024x512 sheet). RING = width of the socket sprite,
-- everything is scaled so that this sprite becomes "Combo Points Size".
local RT, RW, RH, RING = MEDIA .. "cp_retail", 1024, 512, 42
local FT, FRING = MEDIA .. "cp_forever", 46   -- Forever sheet, same geometry; socket sprite is 46 px wide

local CP_STYLES = {
    forever = {
        -- WoW Forever sheet (cp_forever.tga, 1024x512): socket, orbs, ring + 16-frame crescent sweep
        name = "WoW Forever",
        slot = { tex = FT, rc = Rc(625, 0, 671, 45, RW, RH), w = 1, h = 45 / FRING },
        orb1 = { tex = FT, rc = Rc(753, 0, 783, 29, RW, RH) },   -- swirly orb
        orb2 = { tex = FT, rc = Rc(721, 0, 751, 29, RW, RH) },   -- solid orb
        ring = { tex = FT, rc = Rc(673, 0, 719, 45, RW, RH), alpha = 0.25 },
        orbDy = 0.5 / FRING,   -- socket's dark disc sits 0.5 sheet-px above its sprite centre: orbs follow it
        ringDesat = true,      -- reference ring is dark silver; false = original bronze
        ringBright = 0.62,
        sweep = { tex = FT, x0 = 0, y0 = 0, cw = RW / 12, ch = RW / 12, cols = 6, W = RW, H = RH,
                  frames = 16, fps = 30, w = (RW / 12) / FRING, h = (RW / 12) / FRING, blend = "BLEND" },
        keys = {
            orb1  = { {0, 0}, {0.10, 0.70}, {0.15, 0.70}, {0.50, 0} },
            orb2  = { {0, 0}, {0.53, 1} },
            sweep = { {0, 0.80}, {0.54, 0.80} },
        },
        sweepEnd = 16 / 30,
        duration = 0.534,
    },
    retail = {
        name = "WoW Retail",
        slot = { tex = RT, rc = Rc(621, 0, 663, 41, RW, RH), w = 1, h = 41 / RING },
        orbDy = 1.5 / RING,    -- socket's dark disc sits 1.5 sheet-px above its sprite centre: orbs follow it
        orb2 = { tex = RT, rc = Rc(715, 0, 745, 30, RW, RH) },
        sweep = { tex = RT, x0 = 0, y0 = 0, cw = RW / 12, ch = RW / 12, cols = 6, W = RW, H = RH,
                  frames = 16, fps = 30, w = (RW / 12) / RING, h = (RW / 12) / RING, blend = "BLEND" },
        keys = {
            orb2  = { {0, 0}, {0.40, 0}, {0.62, 1} },
            sweep = { {0, 1}, {0.45, 1}, {0.62, 0} },
        },
        sweepEnd = 0.62,
        duration = 0.62,
    },
}

local CP_STYLE_LIST = {
    { id = "forever", name = CP_STYLES.forever.name },
    { id = "retail",  name = CP_STYLES.retail.name },
}

-- Retail claws, Rogue and Monk chi styles: same engine, extra sheets (cp_claws.tga, cp_rogue.tga, cp_chi.tga)
do
    local function Sheet(name, W, H) return { tex = MEDIA .. name, W = W, H = H } end
    local function Rect(sh, x0, y0, x1, y1) return Rc(x0, y0, x1, y1, sh.W, sh.H) end

    local RG = Sheet("cp_rogue", 1024, 256)   -- blue flip-book (16 frames, 6 columns), socket and orbs
    CP_STYLES.rogueBlue = {
        name = "WoW Rogue Blue",
        slot = { tex = RG.tex, rc = Rect(RG, 591.5, 125.5, 633.5, 167.5), w = 1, h = 1 },
        orb1 = { tex = RG.tex, rc = Rect(RG, 591.5, 168.5, 621.5, 198) },                  -- swirly orb
        orb2 = { tex = RG.tex, rc = Rect(RG, 517.5, 224.5, 547.5, 254.5) },                -- solid orb
        sweep = { tex = RG.tex, x0 = 0, y0 = 0, cw = RG.W / 12, ch = RG.W / 12, cols = 6, W = RG.W, H = RG.H,
                  frames = 16, fps = 30, w = (RG.W / 12) / RING, h = (RG.W / 12) / RING, blend = "BLEND" },
        keys = {
            orb1  = { {0, 0}, {0.12, 0.8}, {0.30, 0.8}, {0.50, 0} },
            orb2  = { {0, 0}, {0.25, 0}, {0.52, 1} },
            sweep = { {0, 1}, {0.40, 1}, {0.53, 0} },
        },
        sweepEnd = 16 / 30,
        duration = 0.55,
    }

    -- Monk chi (cp_chi.tga 512x512). Built from the Blizzard reference: the empty socket lights up in a
    -- pale glass disc with a halo, a cream ring flares, a swirling orb fades in and is replaced by the solid
    -- one while the cream ring cools down into the golden rim.
    local CH = Sheet("cp_chi", 512, 512)
    CP_STYLES.chi = {
        name = "WoW Chi",
        slot  = { tex = CH.tex, rc = Rect(CH, 451, 82, 493, 124), w = 1, h = 1 },                       -- dark bronze socket
        orb1  = { tex = CH.tex, rc = Rect(CH, 29.5, 340, 59.5, 370) },                                  -- swirling orb
        orb2  = { tex = CH.tex, rc = Rect(CH, 29.5, 369.5, 59.5, 399.5) },                              -- solid orb with highlight
        ring  = { tex = CH.tex, rc = Rect(CH, 451, 240, 493, 282), alpha = 1 },                         -- golden rim (centre cut out)
        rim   = { tex = CH.tex, rc = Rect(CH, 0, 290, 50, 340), w = 50 / 42, h = 50 / 42 },             -- cream ring with a soft glow
        sweep = { tex = CH.tex, x0 = 4, y0 = 222, cw = 64, ch = 64, cols = 1, W = CH.W, H = CH.H,       -- glass disc with halo (single frame)
                  frames = 1, fps = 30, w = 64 / 42, h = 64 / 42, blend = "BLEND" },
        keys = {
            sweep = { {0, 0}, {0.10, 1}, {0.16, 1}, {0.45, 0} },
            rim   = { {0, 0}, {0.13, 1}, {0.55, 1}, {0.83, 0} },
            orb1  = { {0, 0}, {0.07, 0.5}, {0.20, 0.9}, {0.55, 0.9}, {0.83, 0} },
            orb2  = { {0, 0}, {0.50, 0}, {0.83, 1} },
            ring  = { {0, 0}, {0.40, 0}, {0.83, 1} },
        },
        sweepEnd = 0.45,
        duration = 0.85,
    }
    -- Retail claws (cp_claws.tga 256x256, the Retail atlas): flip-book of the claws and stripes, socket, final orb
    -- and a cream ring that lights the socket rim. 1 sheet px = sz / 21 (the socket is 21 px wide).
    local CL = Sheet("cp_claws", 256, 256)
    CP_STYLES.claws = {
        name = "WoW Retail Claws",
        slot  = { tex = CL.tex, rc = Rect(CL, 211.5, 89.5, 232.5, 110.5), w = 1, h = 1 },
        orb2  = { tex = CL.tex, rc = Rect(CL, 235.5, 72.5, 250.5, 87.5) },                              -- glossy red orb
        rim   = { tex = CL.tex, rc = Rect(CL, 2, 154, 23, 175), w = 1, h = 1 },                         -- cream ring on the socket rim
        sweep = { tex = CL.tex, x0 = 0, y0 = 0, cw = 26, ch = 256 / 6, cols = 8, W = CL.W, H = CL.H,
                  frames = 19, fps = 30, w = 26 / 21, h = (256 / 6) / 21, blend = "BLEND",
                  oxPx = 0.72 },   -- nudges the last cell's orb onto the final orb (units: 1/42 of sz)
        keys = {
            orb2  = { {0, 0}, {0.05, 0.38}, {0.10, 0.45}, {0.30, 0.60}, {0.47, 0.80}, {0.73, 1} },
            sweep = { {0, 1}, {0.55, 1}, {0.73, 0} },
            rim   = { {0, 0}, {0.13, 0}, {0.27, 1}, {0.40, 1}, {0.73, 0} },
        },
        sweepEnd = 0.73,
        duration = 0.80,
    }

    local list = { "claws", "rogueBlue", "chi" }
    for i = 1, #list do CP_STYLE_LIST[#CP_STYLE_LIST + 1] = { id = list[i], name = CP_STYLES[list[i]].name } end
end

local function CpStyle()
    local db = GleamDB or defaults
    return CP_STYLES[db.cpStyle or "forever"] or CP_STYLES.forever
end

local function KeyValue(keys, t, default)
    if not keys then return default or 0 end
    local n = #keys
    if t <= keys[1][1] then return keys[1][2] end
    if t >= keys[n][1] then return keys[n][2] end
    for i = 2, n do
        local a, b = keys[i - 1], keys[i]
        if t <= b[1] then
            return a[2] + (b[2] - a[2]) * ((t - a[1]) / (b[1] - a[1]))
        end
    end
    return keys[n][2]
end

-- 3.3.5-safe tint helpers (no SetColorTexture)
local function CpTint(tex, useCustom, r, g, b)
    if useCustom then
        tex:SetDesaturated(true)
        tex:SetVertexColor(r or 0.94, g or 0.12, b or 0.20, 1)
    else
        tex:SetDesaturated(false)
        tex:SetVertexColor(1, 1, 1, 1)
    end
end

local function CpRingTint(tex, st)
    if st.ringDesat then
        tex:SetDesaturated(true)
        local v = st.ringBright or 1
        tex:SetVertexColor(v, v, v, 1)
    else
        tex:SetDesaturated(false)
        tex:SetVertexColor(1, 1, 1, 1)
    end
end

local function CpSweepOffset(sw, idx)
    local oy = sw.oyPx
    if type(oy) == "table" then oy = oy[idx] or oy[#oy] end
    return (sw.oxPx or 0) / RING, (oy or 0) / RING
end

local function CpSweepFrame(p, sw, idx, sz)
    idx = math.max(1, math.min(sw.frames, idx))
    local i0 = idx - 1
    local col, row = i0 % sw.cols, math.floor(i0 / sw.cols)
    local x0, y0 = sw.x0 + col * sw.cw, sw.y0 + row * sw.ch
    p.sweep:SetTexCoord(x0 / sw.W, (x0 + sw.cw) / sw.W, y0 / sw.H, (y0 + sw.ch) / sw.H)
    if type(sw.oyPx) == "table" then
        local ox, oy = CpSweepOffset(sw, idx)
        p.sweep:SetPoint("CENTER", p, "CENTER", sz * ox, sz * oy)
    end
end

local function CpPlace(tex, owner, w, h, ox, oy)
    tex:ClearAllPoints()
    tex:SetPoint("CENTER", owner, "CENTER", ox or 0, oy or 0)
    tex:SetSize(w, h)
end

local cpHolder = CreateFrame("Frame", nil, f)
cpHolder:SetSize(140, 24)
cpHolder:SetPoint("CENTER", f, "CENTER", 0, -28)

local cpPoints = {}
for i = 1, 5 do
    local p = CreateFrame("Frame", nil, cpHolder)
    p:SetSize(20, 20)
    p.slot  = p:CreateTexture(nil, "BACKGROUND")
    p.orb1  = p:CreateTexture(nil, "ARTWORK");  p.orb1:SetDrawLayer("ARTWORK", 0)
    p.orb2  = p:CreateTexture(nil, "ARTWORK");  p.orb2:SetDrawLayer("ARTWORK", 1)
    p.ring  = p:CreateTexture(nil, "ARTWORK");  p.ring:SetDrawLayer("ARTWORK", 2)
    p.sweep = p:CreateTexture(nil, "OVERLAY");  p.sweep:SetDrawLayer("OVERLAY", 2)
    p.rim   = p:CreateTexture(nil, "OVERLAY");  p.rim:SetDrawLayer("OVERLAY", 3)     -- optional second ring that only shows during the animation
    p.orb1:Hide(); p.orb2:Hide(); p.ring:Hide(); p.sweep:Hide(); p.rim:Hide()
    p.wasActive = false
    p.animating = false
    p.t0 = 0
    cpPoints[i] = p
end

local function CpSetFinal(p, st)
    st = st or CpStyle()
    p.animating = false
    p.sweep:Hide(); p.rim:Hide()
    p.orb1:Hide()
    p.orb2:SetAlpha(1); p.orb2:Show()
    if st.ring then p.ring:SetAlpha(st.ring.alpha or 1); p.ring:Show() else p.ring:Hide() end
end

local function CpClear(p)
    p.animating = false
    p.sweep:Hide(); p.rim:Hide(); p.orb1:Hide(); p.orb2:Hide(); p.ring:Hide()
end

local function CpStartAnim(p)
    local st = CpStyle()
    local db = GleamDB or defaults
    if db.cpAnimEnable == false then CpSetFinal(p, st); return end
    p.animating = true
    p.t0 = GetTime()
    if st.orb1 then p.orb1:SetAlpha(0); p.orb1:Show() else p.orb1:Hide() end
    p.orb2:SetAlpha(0); p.orb2:Show()
    if st.ring then p.ring:SetAlpha(st.keys.ring and KeyValue(st.keys.ring, 0) or st.ring.alpha or 1); p.ring:Show() else p.ring:Hide() end
    if st.rim then p.rim:SetAlpha(KeyValue(st.keys.rim, 0)); p.rim:Show() else p.rim:Hide() end
    p.sweep:Hide()
end

-- time based (not frame-step based): correct at any FPS, safe if called twice
local function UpdateComboAnim()
    if not cpHolder:IsVisible() then return end
    local now = GetTime()
    local st = CpStyle()
    for i = 1, 5 do
        local p = cpPoints[i]
        if p.animating then
            local t = now - p.t0
            if t >= st.duration then
                CpSetFinal(p, st)
            else
                if st.orb1 then p.orb1:SetAlpha(KeyValue(st.keys.orb1, t)) end
                p.orb2:SetAlpha(KeyValue(st.keys.orb2, t))
                if st.keys.ring then p.ring:SetAlpha(KeyValue(st.keys.ring, t)) end
                if st.rim then p.rim:SetAlpha(KeyValue(st.keys.rim, t)) end
                if t < st.sweepEnd then
                    local sw = st.sweep
                    CpSweepFrame(p, sw, math.floor(t * sw.fps) + 1, p.cpSize or 28)
                    p.sweep:SetAlpha(KeyValue(st.keys.sweep, t, 1))
                    p.sweep:Show()
                else
                    p.sweep:Hide()
                end
            end
        end
    end
end

-- the driver is NOT a child of the bars frame, so the animation also runs while
-- the bars are faded out / hidden
local cpDriver = CreateFrame("Frame", nil, UIParent)
cpDriver:SetScript("OnUpdate", function() UpdateComboAnim() end)

local function ApplyComboPoints(count)
    local db = GleamDB or defaults
    -- no empty sockets under the runes: the Runes tab shows only runes, and a Death Knight has no combo points
    local noCombo
    if previewActive then
        noCombo = (previewTab == 7)
    else
        noCombo = (select(2, UnitClass("player")) == "DEATHKNIGHT") and (tonumber(count) or 0) == 0
    end
    if db.cpEnable == false or noCombo then
        cpHolder:Hide()
        return
    end

    local st = CpStyle()
    local maxPts = 5
    local activeCount = math.max(0, math.min(maxPts, tonumber(count) or 0))
    local sz = math.max(8, db.cpSize or 28)
    local gap = db.cpGap or 4
    local orb = math.max(4, sz * ((db.cpActiveScale or 72) / 100))
    local useCustom = db.cpUseCustomColor and true or false
    local r, g, b = db.cpR or 0.94, db.cpG or 0.12, db.cpB or 0.20

    local totalW = (maxPts * sz) + ((maxPts - 1) * gap)
    cpHolder:SetSize(totalW, sz)
    cpHolder:ClearAllPoints()
    cpHolder:SetPoint("CENTER", f, "CENTER", db.cpX or 0, (db.cpY or -28) - barsExtraY)
    cpHolder:SetAlpha((db.cpAlpha or 100) / 100)
    cpHolder:Show()

    local startX = -((totalW - sz) / 2)
    for i = 1, maxPts do
        local p = cpPoints[i]
        p.cpSize = sz
        p:SetSize(sz, sz)
        p:ClearAllPoints()
        p:SetPoint("CENTER", cpHolder, "CENTER", startX + (i - 1) * (sz + gap), 0)

        -- socket
        local s = st.slot
        p.slot:SetTexture(s.tex); p.slot:SetTexCoord(s.rc[1], s.rc[2], s.rc[3], s.rc[4])
        CpPlace(p.slot, p, sz * s.w, sz * s.h)
        if st.ringDesat then CpRingTint(p.slot, st) else p.slot:SetDesaturated(false); p.slot:SetVertexColor(1, 1, 1, 1) end
        p.slot:Show()

        -- orbs
        if st.orb1 then
            p.orb1:SetTexture(st.orb1.tex); p.orb1:SetTexCoord(st.orb1.rc[1], st.orb1.rc[2], st.orb1.rc[3], st.orb1.rc[4])
            CpPlace(p.orb1, p, orb, orb, 0, sz * (st.orbDy or 0)); CpTint(p.orb1, useCustom, r, g, b)
        end
        p.orb2:SetTexture(st.orb2.tex); p.orb2:SetTexCoord(st.orb2.rc[1], st.orb2.rc[2], st.orb2.rc[3], st.orb2.rc[4])
        CpPlace(p.orb2, p, orb, orb, 0, sz * (st.orbDy or 0)); CpTint(p.orb2, useCustom, r, g, b)

        -- ring over the orb (optional)
        if st.ring then
            p.ring:SetTexture(st.ring.tex); p.ring:SetTexCoord(st.ring.rc[1], st.ring.rc[2], st.ring.rc[3], st.ring.rc[4])
            CpPlace(p.ring, p, sz, sz); CpRingTint(p.ring, st)
        end

        if st.rim then
            p.rim:SetTexture(st.rim.tex); p.rim:SetTexCoord(st.rim.rc[1], st.rim.rc[2], st.rim.rc[3], st.rim.rc[4])
            CpPlace(p.rim, p, sz * st.rim.w, sz * st.rim.h, 0, sz * (st.orbDy or 0))
        end

        -- flip-book
        local sw = st.sweep
        p.sweep:SetTexture(sw.tex)
        p.sweep:SetBlendMode(sw.blend)
        local sox, soy = CpSweepOffset(sw, 1)
        CpPlace(p.sweep, p, sz * sw.w, sz * sw.h, sz * sox, sz * soy)
        CpTint(p.sweep, useCustom, r, g, b)

        if i <= activeCount then
            if not p.wasActive then
                p.wasActive = true
                CpStartAnim(p)
            elseif not p.animating then
                CpSetFinal(p, st)
            end
        else
            p.wasActive = false
            CpClear(p)
        end
    end
end

-- style changed in the options: replay the gain animation (shows 3 points as a preview)
local function CpRestyle()
    for i = 1, 5 do cpPoints[i].wasActive = false; CpClear(cpPoints[i]) end
    local n = GetComboPoints and GetComboPoints("player", "target") or 0
    if n == 0 and previewActive and previewTab ~= 7 then n = 3 end
    ApplyComboPoints(n)
end

-- ============================================================================
--  DEATH KNIGHT RUNES  -  six runes; a spent rune plays a smoke-skull animation, a recharged one a short glow
--     gleam_dk_runes.tga  256x256, 64 px cells centred on the rune ("Retail"): socket / skulls / flash rings / glow rings
--     gleam_dk_ring.tga   1024x512: cooldown arc (64 frames of 64x64, left half) and the spark on its head (right half)
--     gleam_dk_smoke.tga  1024x512, four colour blocks of 22 frames (40x72 each)
--     gleam_dk_icons.tga  128x128, 34 px cells: blood, frost, empty / glow, death, unholy ("Classic": emblem icons)
--     gleam_dk_sweep.tga  512x512, 64 frames (64x64): dark pie that shrinks clockwise (Classic "clock" recharge)
-- ============================================================================
local RN = { pts = {} }
do
    local RET, SMK, RNG, SWP = MEDIA .. "gleam_dk_runes.tga", MEDIA .. "gleam_dk_smoke.tga", MEDIA .. "gleam_dk_ring.tga", MEDIA .. "gleam_dk_sweep.tga"
    local SPR_ICONS = MEDIA .. "gleam_dk_icons.tga"
    local CELL = { blood = { 0, 0 }, frost = { 1, 0 }, empty = { 2, 0 }, glow = { 0, 1 }, death = { 1, 1 }, unholy = { 0, 2 } }   -- Classic sheet
    local COL = { blood = 0, frost = 1, unholy = 2, death = 3 }                                                                 -- Retail sheet: column of each rune
    local TINT = { blood = { 0.95, 0.20, 0.20 }, frost = { 0.25, 0.55, 1.00 }, unholy = { 0.55, 0.88, 0.20 }, death = { 0.72, 0.45, 0.95 } }   -- arc colours
    local RUNE_TYPE = { "blood", "unholy", "frost", "death" }          -- GetRuneType(): 1..4
    local SMK_GROUP = { blood = 0, death = 1, frost = 2, unholy = 3 }  -- colour block inside the smoke sheet
    local ORDER = { 1, 2, 5, 6, 3, 4 }                                  -- rune ids, left to right: the default UI order (Blood, Frost, Unholy)
    local DEMO_TYPES = { "blood", "blood", "frost", "frost", "unholy", "death" }
    local SMK_FRAMES, SMK_FPS, FX_TIME, ICON_FX_TIME = 22, 24, 0.92, 0.6
    local SWP_FRAMES = 64
    -- Retail: the socket is 46 px of its 64 px cell, the skull 33x35 px at (15,14); everything scales with rnSize / 46
    local CELL_PX, SOCKET_PX, SKULL_X, SKULL_Y, SKULL_W, SKULL_H = 64, 46, 15, 14, 33, 35
    local SPEND_FADE, SPEND_FX, READY_FX, DIM = 0.35, 0.5, 0.45, 0.2

    local function Cell(tex, name)
        local c = CELL[name]
        local x0, y0 = c[1] * 34, c[2] * 34
        tex:SetTexCoord(x0 / 128, (x0 + 34) / 128, y0 / 128, (y0 + 34) / 128)
    end

    local function RetailCell(tex, col, row)
        tex:SetTexCoord(col * CELL_PX / 256, (col + 1) * CELL_PX / 256, row * CELL_PX / 256, (row + 1) * CELL_PX / 256)
    end

    local holder = CreateFrame("Frame", nil, f)
    holder:SetSize(160, 26); holder:SetPoint("CENTER", f, "CENTER", 0, -28); holder:Hide()
    RN.holder = holder
    for i = 1, 6 do
        local p = CreateFrame("Frame", nil, holder)
        p:SetSize(26, 26)
        p.base = p:CreateTexture(nil, "BACKGROUND"); p.base:SetTexture(SPR_ICONS); Cell(p.base, "empty")
        p.dim = p:CreateTexture(nil, "ARTWORK");     p.dim:SetTexture(SPR_ICONS)                       -- dimmed rune: "charging"
        p.fill = p:CreateTexture(nil, "OVERLAY");    p.fill:SetTexture(SPR_ICONS)                      -- bright rune, revealed from the bottom up
        p.cd = CreateFrame("Frame", nil, p); p.cd:SetAllPoints(); p.cd:SetFrameLevel(p:GetFrameLevel() + 1)
        p.sweep = p.cd:CreateTexture(nil, "ARTWORK");  p.sweep:SetTexture(SWP); p.sweep:SetAllPoints(); p.sweep:Hide()       -- Classic: dark pie
        p.arc   = p.cd:CreateTexture(nil, "OVERLAY");  p.arc:SetTexture(RNG); p.arc:Hide()                                  -- Retail: recharge arc
        p.spark = p.cd:CreateTexture(nil, "OVERLAY");  p.spark:SetTexture(RNG); p.spark:SetDrawLayer("OVERLAY", 1); p.spark:SetBlendMode("ADD"); p.spark:Hide()
        p.fx = CreateFrame("Frame", nil, p); p.fx:SetAllPoints(); p.fx:SetFrameLevel(p:GetFrameLevel() + 2)
        p.glow = p.fx:CreateTexture(nil, "OVERLAY");  p.glow:SetTexture(SPR_ICONS); Cell(p.glow, "glow"); p.glow:SetBlendMode("ADD"); p.glow:Hide()
        p.smoke = p.fx:CreateTexture(nil, "OVERLAY"); p.smoke:SetTexture(SMK); p.smoke:Hide()
        p.flash = p.fx:CreateTexture(nil, "OVERLAY"); p.flash:SetTexture(SPR_ICONS); p.flash:SetBlendMode("ADD"); p.flash:Hide()
        p.size = 26
        RN.pts[i] = p
    end

    local function StopFx(p)
        p.fxOn = false; p.glow:Hide(); p.smoke:Hide(); p.flash:Hide()
    end

    -- the two looks use the same layers with different art and geometry
    local function Place(tex, p, w, h, dy)
        tex:ClearAllPoints(); tex:SetPoint("CENTER", p, "CENTER", 0, dy or 0); tex:SetSize(w, h)
    end

    local function Geometry(p, retail)
        local sz = p.size
        if retail then
            local s = sz / SOCKET_PX
            Place(p.base, p, CELL_PX * s, CELL_PX * s)
            Place(p.dim, p, SKULL_W * s, SKULL_H * s)
            p.fill:ClearAllPoints(); p.fill:SetPoint("BOTTOMLEFT", p.dim, "BOTTOMLEFT", 0, 0); p.fill:SetPoint("BOTTOMRIGHT", p.dim, "BOTTOMRIGHT", 0, 0)
            Place(p.arc, p, CELL_PX * s, CELL_PX * s); Place(p.spark, p, CELL_PX * s, CELL_PX * s)
            Place(p.flash, p, CELL_PX * s, CELL_PX * s); Place(p.glow, p, CELL_PX * s, CELL_PX * s)
            Place(p.smoke, p, 40 * s, 72 * s, sz * 0.33)
        else
            p.base:ClearAllPoints(); p.base:SetAllPoints()
            p.dim:ClearAllPoints(); p.dim:SetAllPoints()
            p.fill:ClearAllPoints()
            p.fill:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", 0, 0); p.fill:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 0, 0)
            p.flash:ClearAllPoints(); p.flash:SetAllPoints()
            p.glow:ClearAllPoints(); p.glow:SetPoint("CENTER", p, "CENTER", 0, 0)
            p.smoke:ClearAllPoints(); p.smoke:SetPoint("CENTER", p, "CENTER", 0, sz * 0.3); p.smoke:SetSize(sz, sz * 1.8)
        end
    end

    -- switches a rune between the two looks (textures, geometry, leftovers of the other look)
    local function SetLook(p, retail)
        if p.retail == retail then return end
        p.retail, p.kind, p.lastStep, p.lastK = retail, nil, nil, nil
        StopFx(p); p.sweep:Hide(); p.arc:Hide(); p.spark:Hide(); p.dim:SetVertexColor(1, 1, 1, 1)
        if retail then
            p.base:SetTexture(RET); RetailCell(p.base, 0, 0)
            p.dim:SetTexture(RET); p.fill:SetTexture(RET); p.glow:SetTexture(RET); p.flash:SetTexture(RET)
            p.fill:SetVertexColor(1, 1, 1, 1)
        else
            p.base:SetTexture(SPR_ICONS); p.dim:SetTexture(SPR_ICONS); p.fill:SetTexture(SPR_ICONS); p.glow:SetTexture(SPR_ICONS); p.flash:SetTexture(SPR_ICONS)
            Cell(p.base, "empty"); Cell(p.glow, "glow")
        end
        Geometry(p, retail)
    end

    local function SmokeFrame(p, t)
        local k = math.min(SMK_FRAMES, math.floor(t * SMK_FPS) + 1) - 1
        local x0 = 256 * (SMK_GROUP[p.fxKind] or 0) + 40 * (k % 6)
        local y0 = 72 * math.floor(k / 6)
        p.smoke:SetTexCoord(x0 / 1024, (x0 + 40) / 1024, y0 / 512, (y0 + 72) / 512)
        p.smoke:SetAlpha(0.95)
        p.smoke:Show()
    end

    local function PlayFx(p, kind, event)
        p.fxOn, p.fxT0, p.fxKind, p.fxEvent = true, GetTime(), kind, event
    end

    -- Classic: expanding glow ring + the rune's own icon flashing up (fx for a rune that became ready)
    local function TickFxIcons(p, now)
        local t = now - p.fxT0
        if t >= ICON_FX_TIME then StopFx(p); return end
        local sz = p.size
        if t < 0.45 then
            local a = (t < 0.08) and (t / 0.08) or (1 - (t - 0.08) / 0.37)
            local g = sz * (1.3 + 0.9 * (t / 0.45))
            p.glow:SetSize(g, g); p.glow:SetAlpha(a * 0.9); p.glow:Show()
        else
            p.glow:Hide()
        end
        local c = CELL[p.fxKind] or CELL.blood
        local u0, v0 = c[1] * 34 / 128, c[2] * 34 / 128
        p.flash:SetTexCoord(u0, u0 + 34 / 128, v0, v0 + 34 / 128)
        p.flash:SetAlpha(0.75 * (1 - t / ICON_FX_TIME)); p.flash:Show()
    end

    -- Retail: a spent rune flashes a ring and a smoke skull rises from it; a recharged one pulses the ring once
    local function TickFxRetail(p, now)
        local t = now - p.fxT0
        local spend = (p.fxEvent == "spend")
        if t >= (spend and FX_TIME or READY_FX) then StopFx(p); return end
        local len = spend and SPEND_FX or READY_FX
        if t < len then
            local a = (t < 0.07) and (t / 0.07) or (1 - (t - 0.07) / (len - 0.07))
            local s = p.size / SOCKET_PX
            local g = CELL_PX * s * (1 + 0.18 * (t / len))
            p.flash:SetAlpha(a * (spend and 1 or 0.8)); p.flash:Show()
            p.glow:SetSize(g, g); p.glow:SetAlpha(a * 0.7); p.glow:Show()
        else
            p.flash:Hide(); p.glow:Hide()
        end
        if spend then SmokeFrame(p, t) else p.smoke:Hide() end
    end

    -- A rune on cooldown stays coloured but dark. Two ways to show the recharge:
    --   "fill"  - the bright rune is revealed from the bottom up
    --   "clock" - Classic: a dark pie over the bright rune shrinks clockwise, starting at 12 o'clock
    local function PaintIcons(p, kind, ready, prog, style)
        local c = CELL[kind]
        local x0, y0 = c[1] * 34 / 128, c[2] * 34 / 128
        local x1, y1 = x0 + 34 / 128, y0 + 34 / 128
        if p.kind ~= kind then
            p.kind = kind
            p.dim:SetTexCoord(x0, x1, y0, y1)
        end
        if ready then prog = 1 end
        local step = math.floor(prog * SWP_FRAMES)
        if p.lastStep == step and p.lastKind == kind and p.lastSize == p.size and p.lastStyle == style and p.lastReady == ready then return end
        p.lastStep, p.lastKind, p.lastSize, p.lastStyle, p.lastReady = step, kind, p.size, style, ready
        if style == "clock" then
            p.dim:Hide()
            p.fill:SetTexCoord(x0, x1, y0, y1); p.fill:SetHeight(p.size); p.fill:Show()
            if ready then
                p.sweep:Hide()
            else
                local k = math.min(SWP_FRAMES - 1, step)
                local sx, sy = (k % 8) / 8, math.floor(k / 8) / 8
                p.sweep:SetTexCoord(sx, sx + 1 / 8, sy, sy + 1 / 8); p.sweep:Show()
            end
        else
            p.sweep:Hide()
            p.dim:SetVertexColor(0.34, 0.34, 0.34, 1); p.dim:Show()
            if prog <= 0.01 then
                p.fill:Hide()
            else
                p.fill:SetTexCoord(x0, x1, y1 - (y1 - y0) * prog, y1)
                p.fill:SetHeight(math.max(0.5, p.size * prog))
                p.fill:Show()
            end
        end
    end

    -- Retail: the skull dims after the rune is spent; the recharge is a coloured arc with a spark on its head
    -- ("clock") or the bright skull revealed from the bottom up ("fill")
    local function PaintRetail(p, kind, ready, prog, style, now)
        local col = COL[kind] or 0
        local dim = 1
        if not ready then
            dim = DIM
            if p.spendT0 then
                local t = now - p.spendT0
                if t < SPEND_FADE then dim = 1 - (1 - DIM) * (t / SPEND_FADE) else p.spendT0 = nil end
            end
        end
        dim = math.floor(dim * 50 + 0.5) / 50
        if p.kind ~= kind then
            p.kind, p.lastDim, p.lastK = kind, nil, nil
            local u0 = (col * CELL_PX + SKULL_X) / 256
            local v0 = (CELL_PX + SKULL_Y) / 256
            p.dimRect = { u0, u0 + SKULL_W / 256, v0, v0 + SKULL_H / 256 }
            p.dim:SetTexCoord(p.dimRect[1], p.dimRect[2], p.dimRect[3], p.dimRect[4]); p.dim:Show()
            RetailCell(p.flash, col, 2); RetailCell(p.glow, col, 3)
            local c = TINT[kind] or TINT.blood
            p.arc:SetVertexColor(c[1], c[2], c[3], 1)
        end
        if p.lastDim ~= dim then
            p.lastDim = dim
            p.dim:SetVertexColor(dim, dim, dim, 1)
        end
        if ready then prog = 1 end
        local step = math.min(SWP_FRAMES - 1, math.floor(prog * SWP_FRAMES))
        local mode = ready and 0 or ((style == "clock") and 1 or 2)
        if p.lastK == step and p.lastMode == mode and p.lastSize == p.size then return end
        p.lastK, p.lastMode, p.lastSize = step, mode, p.size
        if mode == 1 then
            local ax, ay = (step % 8) * CELL_PX / 1024, math.floor(step / 8) * CELL_PX / 512
            p.arc:SetTexCoord(ax, ax + CELL_PX / 1024, ay, ay + CELL_PX / 512); p.arc:Show()
            p.spark:SetTexCoord(0.5 + ax, 0.5 + ax + CELL_PX / 1024, ay, ay + CELL_PX / 512); p.spark:Show()
        else
            p.arc:Hide(); p.spark:Hide()
        end
        local r = p.dimRect
        if mode == 2 and prog > 0.01 then
            p.fill:SetTexCoord(r[1], r[2], r[4] - (r[4] - r[3]) * prog, r[4])
            p.fill:SetHeight(math.max(0.5, p.size / SOCKET_PX * SKULL_H * prog))
            p.fill:Show()
        else
            p.fill:Hide()
        end
    end

    local function IsDK()
        local _, cls = UnitClass("player")
        return cls == "DEATHKNIGHT"
    end

    -- shown for a Death Knight, or as a simulation on the Runes tab of the settings window
    function RN.Mode(db)
        if (db or GleamDB or defaults).rnEnable == false then return nil end
        if previewActive then return (previewTab == 7) and "demo" or nil end   -- settings window: runes only on their own tab
        if IsDK() then return "real" end
        return nil
    end

    function RN.Apply()
        local db = GleamDB or defaults
        local mode = RN.Mode(db)
        if not mode then holder:Hide(); return end
        local sz = math.max(8, db.rnSize or 26)
        local gap = db.rnGap or 3
        local totalW = 6 * sz + 5 * gap
        holder:SetSize(totalW, sz)
        holder:ClearAllPoints()
        holder:SetPoint("CENTER", f, "CENTER", db.rnX or 0, (db.rnY or -28) - barsExtraY)
        holder:SetAlpha((db.rnAlpha or 100) / 100)
        local startX = -((totalW - sz) / 2)
        for i = 1, 6 do
            local p = RN.pts[i]
            p.size = sz
            p:SetSize(sz, sz)
            p:ClearAllPoints()
            p:SetPoint("CENTER", holder, "CENTER", startX + (i - 1) * (sz + gap), 0)
            p.lastStep, p.lastK = nil, nil
            if p.retail ~= nil then Geometry(p, p.retail) end
            if db.rnAnim == false and p.fxOn then StopFx(p) end
        end
        if RN.mode ~= mode then
            RN.mode = mode
            for i = 1, 6 do RN.pts[i].inited = false; StopFx(RN.pts[i]) end
        end
        holder:Show()
    end

    -- forget the previous state (settings changed): nothing "becomes ready" because of that
    function RN.Reset()
        for i = 1, 6 do local p = RN.pts[i]; p.inited, p.spendT0 = false, nil; StopFx(p) end
    end

    -- polls the rune state every frame (6 cheap calls): no dependence on rune events, and it
    -- is NOT a child of the bars frame, so a running animation also finishes while the bars fade out
    local driver = CreateFrame("Frame", nil, UIParent)
    driver:SetScript("OnUpdate", function()
        if not holder:IsVisible() then RN.wasShown = false; return end
        local db = GleamDB or defaults
        local now = GetTime()
        local demo = (RN.mode == "demo")
        local style = (db.rnCdStyle == "fill") and "fill" or "clock"
        local retail = (db.rnStyle ~= "icons")
        if not RN.wasShown then RN.wasShown = true; RN.Reset() end
        for i = 1, 6 do
            local p = RN.pts[i]
            local kind, ready, prog
            if demo then
                kind = DEMO_TYPES[i]
                local ph = (now + (i - 1) * 1.2) % 7.2
                if ph < 4.5 then ready, prog = false, ph / 4.5 else ready, prog = true, 1 end
            else
                local id = ORDER[i]
                kind = RUNE_TYPE[(GetRuneType and GetRuneType(id)) or 1] or "blood"
                local start, dur, rd
                if GetRuneCooldown then start, dur, rd = GetRuneCooldown(id) end
                if rd or not start then
                    ready, prog = true, 1
                else
                    ready = false
                    prog = (dur and dur > 0) and math.max(0, math.min(1, (now - start) / dur)) or 0
                end
            end
            SetLook(p, retail)
            if retail then
                -- Retail plays its effect when the rune is spent, and a short glow when it is recharged
                if p.inited and db.rnAnim ~= false then
                    if p.wasReady and not ready then p.spendT0 = now; PlayFx(p, kind, "spend")
                    elseif p.wasReady == false and ready then PlayFx(p, kind, "ready") end
                end
                PaintRetail(p, kind, ready, prog, style, now)
                p.wasReady, p.inited = ready, true
                if p.fxOn then TickFxRetail(p, now) end
            else
                PaintIcons(p, kind, ready, prog, style)
                if ready and p.inited and p.wasReady == false and db.rnAnim ~= false then PlayFx(p, kind, "ready") end
                p.wasReady, p.inited = ready, true
                if p.fxOn then TickFxIcons(p, now) end
            end
        end
    end)
end

local dragLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
dragLabel:SetPoint("BOTTOM", procHolder, "TOP", 0, 4); dragLabel:SetText(T("dragMe")); dragLabel:Hide()

local function FindByName(list, name)
    for _, v in ipairs(list) do if v.name == name or v.id == name then return v end end
    return list[1]
end

local previewDock = nil   -- while the settings window is open the bars are shown inside its preview box
local WHITE = "Interface\\Buttons\\WHITE8X8"

-- Proc icon look: sharp (one texture + solid border) or rounded (art + border cut into whole-pixel strips, so corners stay crisp)
local function StyleIcon(ic, w, h, db, icon, desat, tc)
    local border = db.procBorder ~= false
    local br, bgc, bb = db.procBrdR or 0, db.procBrdG or 0, db.procBrdB or 0
    ic.tex:SetTexture(icon); ic.tex:SetDesaturated(desat)
    ic.tex:ClearAllPoints(); ic.brd:ClearAllPoints()
    if ic.bar and ic.bar.edge then
        SetSolidBg(ic.bar.edge, br, bgc, bb, 1)
        if border then ic.bar.edge:Show() else ic.bar.edge:Hide() end
    end
    if db.procCorners ~= "round" then
        ic.tex:SetAllPoints(); ic.tex:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
        for k = 1, 10 do ic.sa[k]:Hide(); ic.sb[k]:Hide() end
        ic.brd:SetPoint("TOPLEFT", -1, 1); ic.brd:SetPoint("BOTTOMRIGHT", 1, -1); SetSolidBg(ic.brd, br, bgc, bb, 1)
        if border then ic.brd:Show() else ic.brd:Hide() end
        return
    end
    -- corner profile: inset (in pixels) of each of the first r rows, equal neighbours merged into one strip
    local r = math.max(2, math.min(6, math.floor(math.min(w, h) * 0.14 + 0.5)))
    local strips, prevI = {}, nil
    for y = 0, r - 1 do
        local d = r - y - 0.5
        local ins = math.floor(r - math.sqrt(r * r - d * d) + 0.5)
        if ins > 0 then
            if prevI == ins then strips[#strips][3] = y + 1 else strips[#strips + 1] = { ins, y, y + 1 }; prevI = ins end
        end
    end
    local inner = strips[#strips] and strips[#strips][3] or 0         -- rows above this belong to the corner
    local function Place(t, L, T, R, B)
        t:ClearAllPoints(); t:SetPoint("TOPLEFT", ic, "TOPLEFT", L, -T); t:SetPoint("BOTTOMRIGHT", ic, "TOPLEFT", R, -B)
    end
    local u0, u1, v0, v1 = tc[1], tc[2], tc[3], tc[4]
    local function Art(t, inset, y0, y1)
        t:SetTexture(icon); t:SetDesaturated(desat)
        t:SetTexCoord(u0 + (u1 - u0) * inset / w, u1 - (u1 - u0) * inset / w, v0 + (v1 - v0) * y0 / h, v0 + (v1 - v0) * y1 / h)
        Place(t, inset, y0, w - inset, y1); t:Show()
    end
    Art(ic.tex, 0, inner, h - inner)
    local n = 0
    local function Solid(L, T, R, B)
        n = n + 1; local t = ic.sb[n]; Place(t, L, T, R, B); SetSolidBg(t, br, bgc, bb, 1); t:Show()
    end
    local a = 0
    for _, st in ipairs(strips) do
        a = a + 1; Art(ic.sa[a], st[1], st[2], st[3])
        a = a + 1; Art(ic.sa[a], st[1], h - st[3], h - st[2])
    end
    for k = a + 1, 10 do ic.sa[k]:Hide() end
    if border then
        Place(ic.brd, -1, inner, w + 1, h - inner); SetSolidBg(ic.brd, br, bgc, bb, 1); ic.brd:Show()
        local top = strips[1] and strips[1][1] or 0
        Solid(top, -1, w - top, 0); Solid(top, h, w - top, h + 1)                  -- straight top / bottom lines
        for _, st in ipairs(strips) do
            Solid(st[1] - 1, st[2], w - st[1] + 1, st[3]); Solid(st[1] - 1, h - st[3], w - st[1] + 1, h - st[2])
        end
    else ic.brd:Hide() end
    for k = n + 1, 10 do ic.sb[k]:Hide() end
end

local function VisibleBars(db)
    local a = { bar = hp, h = db.hpHeight, hidden = db.hideHp }
    local b = { bar = pp, h = db.ppHeight, hidden = db.hidePp }
    local order = db.hpOnTop and { a, b } or { b, a }
    local list, total = {}, 0
    for _, it in ipairs(order) do
        if not it.hidden then list[#list + 1] = it; total = total + it.h end
    end
    if #list > 1 then total = total + db.gap end
    return list, total
end

local function ApplyLayout()
    local db = GleamDB; if not db then return end
    dragLabel:SetText(T("dragMe"))
    local pp2H = db.pp2Height or 5
    local list, total = VisibleBars(db)
    f:SetSize(db.width, math.max(1, total))
    f:ClearAllPoints()
    if previewDock then
        -- centre everything (procs above, combo points below) in the preview box and shrink if it does not fit
        local fh = math.max(1, total) / 2
        local mode = db.procMode or "icons"
        local rowH2 = db.procRowH or 16
        local procH
        if mode == "bars" then procH = 3 * (rowH2 + (db.procGap or 4))
        else procH = (db.procSize or 26) + ((mode == "iconbar") and ((db.procBarH or 4) + 2) or 0) + 4 end
        local top = fh + math.max(0, db.procY or 2) + procH
        local pp2Ext = pp2H + db.gap
        local bottom = fh + (db.secondBar and pp2Ext or 0)
        local halfW = db.width / 2
        if db.cpEnable ~= false and previewTab ~= 7 then
            local cs = db.cpSize or 28
            bottom = math.max(bottom, -(db.cpY or -28) + cs / 2 + (db.secondBar and pp2Ext or 0))
            top = math.max(top, (db.cpY or -28) + cs / 2 + 4)
            halfW = math.max(halfW, math.abs(db.cpX or 0) + (5 * cs + 4 * (db.cpGap or 4)) / 2)
        end
        if RN.Mode(db) then
            local rs = db.rnSize or 26
            bottom = math.max(bottom, -(db.rnY or -28) + rs / 2 + (db.secondBar and pp2Ext or 0))
            top = math.max(top, (db.rnY or -28) + rs / 2 + 4)
            halfW = math.max(halfW, math.abs(db.rnX or 0) + (6 * rs + 5 * (db.rnGap or 3)) / 2)
        end
        local avail = (previewDock:GetHeight() or 124) * WIN_SCALE - 14
        local availW = ((previewDock.GetWidth and previewDock:GetWidth()) or 560) * WIN_SCALE - 14
        local sc = math.min(1, avail / (math.max(1, top + bottom) * 1.5),   -- headroom so sizes up to 150% stay visible
                            availW / (2 * halfW * math.max(1, (db.scale or 100) / 100)))
        sc = sc * ((db.scale or 100) / 100)
        f:SetScale(sc)
        f:SetPoint("CENTER", previewDock, "CENTER", 0, (bottom - top) / 2)
    else
        local sc = math.max(0.3, (db.scale or 100) / 100)
        f:SetScale(sc)
        f:SetPoint("CENTER", UIParent, "CENTER", db.x / sc, db.y / sc)
    end

    hp:Hide(); pp:Hide()
    local prev
    for _, it in ipairs(list) do
        it.bar:SetSize(db.width, it.h); it.bar:ClearAllPoints()
        if prev then it.bar:SetPoint("TOP", prev, "BOTTOM", 0, -db.gap) else it.bar:SetPoint("TOP", f, "TOP", 0, 0) end
        it.bar:Show(); prev = it.bar
    end
    pp2:SetSize(db.width, pp2H); pp2:ClearAllPoints()
    if prev then pp2:SetPoint("TOP", prev, "BOTTOM", 0, -db.gap) else pp2:SetPoint("TOP", f, "TOP", 0, 0) end
    pp2.curH = pp2H

    procHolder:ClearAllPoints()
    procHolder:SetPoint("BOTTOMLEFT", f, "TOPLEFT", db.procX or 0, db.procY or 2)
    procHolder:SetSize(db.width, db.procSize or 26)
    procHolder:SetAlpha((db.procAlpha or 100) / 100)

    local tData = FindByName(textures, db.tex)
    local fData = FindByName(fonts, db.font)
    local bData = FindByName(borders, db.border)

    local pSize = db.procSize or 26
    local rowH = db.procRowH or 16
    for _, ic in ipairs(procIcons) do
        local isRow = (db.procMode == "bars")
        ic.timer:SetFont(fData.path, math.max(9, math.floor(pSize * 0.45)), "OUTLINE")
        ic.stacks:SetFont(fData.path, math.max(9, math.floor((isRow and rowH or pSize) * 0.48)), "OUTLINE")
        ic.stacks:ClearAllPoints()
        local sp = db.stackPos
        if sp == "bottomright" then ic.stacks:SetPoint("BOTTOMRIGHT", ic, "BOTTOMRIGHT", 2, -1)
        elseif sp == "bottomleft" then ic.stacks:SetPoint("BOTTOMLEFT", ic, "BOTTOMLEFT", -2, -1)
        elseif sp == "topright" then ic.stacks:SetPoint("TOPRIGHT", ic, "TOPRIGHT", 2, 4)
        elseif sp == "center" then ic.stacks:SetPoint("CENTER", ic, "CENTER", 0, 0)
        else ic.stacks:SetPoint("TOPLEFT", ic, "TOPLEFT", -2, 4) end
        ic.bar:SetStatusBarTexture(tData.path)
        local ts = math.max(8, math.floor(rowH * 0.62))
        ic.bar.nameTxt:SetFont(fData.path, ts, "OUTLINE")
        ic.bar.timeTxt:SetFont(fData.path, ts, "OUTLINE")
    end

    if db.showHpText then hp.txt:Show() else hp.txt:Hide() end
    if db.showPpText then pp.txt:Show() else pp.txt:Hide() end
    if db.showPp2Text then pp2.txt:Show() else pp2.txt:Hide() end

    local _, cls = UnitClass("player")
    local clsCol = RAID_CLASS_COLORS[cls] or {r=1, g=1, b=1}

    for _, bar in ipairs({hp, pp, pp2}) do
        local h = (bar == hp) and db.hpHeight or ((bar == pp) and db.ppHeight or pp2H)
        bar.txt:SetFont(fData.path, db.fontSize or 9, "OUTLINE")
        bar:SetStatusBarTexture(tData.path)
        if db.gloss then
            -- light top highlight + soft shade at the bottom = the "glassy" look
            bar.gloss:ClearAllPoints()
            bar.gloss:SetPoint("TOPLEFT", 0, 0); bar.gloss:SetPoint("TOPRIGHT", 0, 0)
            bar.gloss:SetHeight(math.max(1, h * 0.55))
            bar.gloss:SetTexture(WHITE); bar.gloss:SetVertexColor(1, 1, 1, 1)
            bar.shade:ClearAllPoints()
            bar.shade:SetPoint("BOTTOMLEFT", 0, 0); bar.shade:SetPoint("BOTTOMRIGHT", 0, 0)
            bar.shade:SetHeight(math.max(1, h * 0.5))
            bar.shade:SetTexture(WHITE); bar.shade:SetVertexColor(1, 1, 1, 1)
            if bar.gloss.SetGradientAlpha then
                bar.gloss:SetGradientAlpha("VERTICAL", 1, 1, 1, 0.03, 1, 1, 1, 0.34)
                bar.shade:SetGradientAlpha("VERTICAL", 0, 0, 0, 0.32, 0, 0, 0, 0.0)
            else
                bar.gloss:SetVertexColor(1, 1, 1, 0.14); bar.shade:SetVertexColor(0, 0, 0, 0.15)
            end
            bar.gloss:Show(); bar.shade:Show()
        else
            bar.gloss:Hide(); bar.shade:Hide()
        end

        bar.spark:SetSize(10, math.max(8, h * 2.4))
        bar.spark:SetVertexColor(1, 1, 1, 0.95)
        bar.glintBase = math.max(0.8, h / 8)
        bar.curH = h

        bar.brd:SetFrameLevel(bar:GetFrameLevel() + 2)
        bar.brd:ClearAllPoints()
        bar.brd:SetPoint("TOPLEFT", -bData.off, bData.off)
        bar.brd:SetPoint("BOTTOMRIGHT", bData.off, -bData.off)
        if bar.brd.SetBackdrop then
            bar.brd:SetBackdrop(nil)
            if bData.edge then
                bar.brd:SetBackdrop({ edgeFile = bData.edge, edgeSize = bData.size })
                if bData.class then
                    bar.brd:SetBackdropBorderColor(clsCol.r, clsCol.g, clsCol.b, 1)
                else
                    bar.brd:SetBackdropBorderColor(bData.r or 0.05, bData.g or 0.05, bData.b or 0.07, 1)
                end
            end
        end
    end
end

local QMARK = "Interface\\Icons\\INV_Misc_QuestionMark"

local function FindPlayerProc(entry)
    local targetId = tonumber(entry.query)
    local targetName = (not targetId and entry.query ~= "") and string.lower(entry.query) or nil
    for _, filter in ipairs({"HELPFUL", "HARMFUL"}) do
        for i = 1, 40 do
            local name, _, icon, count, _, duration, expirationTime, _, _, _, spellId = UnitAura("player", i, filter)
            if not name then break end
            if (targetId and spellId == targetId) or (targetName and string.lower(name) == targetName) then
                return icon, count, duration, expirationTime, name
            end
        end
    end
    return nil
end

local function ProcSpellInfo(entry)
    local q = tonumber(entry.query) or entry.query
    local name, _, icon = GetSpellInfo(q)
    return name, icon
end

local function ProcColor(db, entry)
    local c = entry and entry.color
    if c then return c[1], c[2], c[3] end
    return db.procR or 0.31, db.procG or 0.66, db.procB or 1.0
end

local SAMPLE_PROCS = {
    { icon = "Interface\\Icons\\Spell_Shadow_DeathCoil",   name = "Death Coil",  frac = 0.65, dur = 12 },
    { icon = "Interface\\Icons\\Ability_Warrior_Rampage",  name = "Rampage",     frac = 0.30, dur = 12, count = 3 },
    { icon = "Interface\\Icons\\Spell_Nature_Lightning",   name = "Lightning Shield", frac = 0.12, dur = 12 },
    { icon = "Interface\\Icons\\Spell_Holy_PowerWordShield", name = "Inactive proc" },
}

local function UpdateProcs()
    local cpNow = GetComboPoints and GetComboPoints("player", "target") or 0
    if cpNow == 0 and previewActive and previewTab ~= 7 then cpNow = 3 end
    ApplyComboPoints(cpNow)
    RN.Apply()
    local db = GleamDB; if not db then return end
    local mode = db.procMode or "icons"
    local pSize, pGap = db.procSize or 26, db.procGap or 4
    local rowH, barH = db.procRowH or 16, db.procBarH or 4
    local grow = db.procGrow or "right"
    local bw = db.width or 162

    -- 1. what do we show?
    local list = {}
    if previewActive then
        -- settings window open: show a simulated set so EVERY proc option is visible
        -- (your tracked procs with their own icons/colors, or three samples)
        local fr = { 0.65, 0.30, 0.12, 0.8, 0.5, 0.4 }     -- 0.12 of 12s = 1.4s -> shows the "flash before expiring"
        local n = 0
        for _, entry in ipairs(db.procs or {}) do
            if n >= 6 then break end
            if entry.enabled ~= false then
                n = n + 1
                local nm, ic = ProcSpellInfo(entry)
                list[#list + 1] = { icon = ic or QMARK, name = nm or entry.query, count = (n == 2) and 3 or nil,
                                    dur = 12, exp = 0, preview = fr[n], entry = entry }
            end
        end
        if n == 0 then
            for i = 1, 3 do
                local sm = SAMPLE_PROCS[i]
                list[#list + 1] = { icon = sm.icon, name = sm.name, count = sm.count, dur = sm.dur, exp = 0, preview = sm.frac, entry = nil }
            end
        end
        if db.procShowInactive then
            list[#list + 1] = { icon = SAMPLE_PROCS[4].icon, name = SAMPLE_PROCS[4].name, inactive = true, dur = 0, exp = 0, entry = nil }
        end
    else
        for _, entry in ipairs(db.procs or {}) do
            if #list >= 8 then break end
            if entry.enabled ~= false then
                local icon, count, duration, expTime, name = FindPlayerProc(entry)
                if icon then
                    list[#list + 1] = { icon = icon, count = count, dur = duration or 0, exp = expTime or 0, name = name, entry = entry }
                elseif db.procShowInactive then
                    local nm, ic = ProcSpellInfo(entry)
                    list[#list + 1] = { icon = ic or QMARK, name = nm or entry.query, inactive = true, dur = 0, exp = 0, entry = entry }
                end
            end
        end
    end

    -- 2. lay the slots out
    local n = #list
    local rect = (db.procShape == "rect")
    local pW = rect and math.floor(pSize * 4 / 3 + 0.5) or pSize      -- icon width (height stays pSize)
    local iconW = (mode == "bars") and rowH or pW
    local totalW = n * iconW + math.max(0, n - 1) * pGap
    for i, it in ipairs(list) do
        local ic = procIcons[i]
        ic.mode = mode
        local tc = (rect and mode ~= "bars") and { 0.08, 0.92, 0.185, 0.815 } or { 0.08, 0.92, 0.08, 0.92 }
        ic:SetAlpha(it.inactive and 0.45 or 1)
        ic.expTime, ic.duration = it.exp, it.dur
        ic.inactive = it.inactive
        ic.previewFrac = it.preview
        ic.previewDur = it.dur
        ic.stacks:SetText((it.count and it.count > 1) and tostring(it.count) or "")
        if it.dur > 0 and it.exp > 0 and mode == "icons" then ic.cd:SetCooldown(it.exp - it.dur, it.dur) else ic.cd:Hide() end

        ic:ClearAllPoints(); ic.bar:ClearAllPoints()
        if mode == "bars" then
            ic:SetSize(rowH, rowH)
            ic:SetPoint("BOTTOMLEFT", procHolder, "BOTTOMLEFT", 0, (i - 1) * (rowH + pGap))
            ic.bar:SetPoint("TOPLEFT", ic, "TOPRIGHT", 2, 0)
            ic.bar:SetSize(math.max(10, ((db.procBarW or 0) > 0 and db.procBarW or bw) - rowH - 2), rowH)
            ic.bar.nameTxt:SetText(it.name or "")
            if db.procShowName ~= false then ic.bar.nameTxt:Show() else ic.bar.nameTxt:Hide() end
            ic.bar.timeTxt:Show(); ic.timer:Hide()
            ic.bar:Show()
        else
            local x
            if grow == "left" then x = bw - i * pW - (i - 1) * pGap
            elseif grow == "center" then x = (bw - totalW) / 2 + (i - 1) * (pW + pGap)
            else x = (i - 1) * (pW + pGap) end
            ic:SetSize(pW, pSize)
            ic.timer:Show(); ic.bar.timeTxt:Hide(); ic.bar.nameTxt:Hide()
            if mode == "iconbar" then
                ic:SetPoint("BOTTOMLEFT", procHolder, "BOTTOMLEFT", x, barH + 2)
                ic.bar:SetPoint("TOPLEFT", ic, "BOTTOMLEFT", 0, -2)
                ic.bar:SetSize(pW, barH)
                ic.bar:Show()
            else
                ic:SetPoint("BOTTOMLEFT", procHolder, "BOTTOMLEFT", x, 0)
                ic.bar:Hide()
            end
        end
        StyleIcon(ic, (mode == "bars") and rowH or pW, (mode == "bars") and rowH or pSize, db, it.icon, it.inactive and true or false, tc)
        local r, g, b = ProcColor(db, it.entry)
        local rawT = FindByName(textures, db.tex).raw
        if rawT then ic.bar:SetStatusBarColor(1, 1, 1) else ic.bar:SetStatusBarColor(r, g, b) end
        ic:Show()
    end
    for j = n + 1, 8 do procIcons[j]:Hide() end
end

local targetAlpha, hideTimer, inCombat = 0, 0, false
local function GetMaxAlpha() return ((GleamDB and GleamDB.alpha) or 75) / 100 end
local function IsActiveCombat() return (inCombat or InCombatLockdown()) and true or false end

-- Glint: a short star flash at the end of the PRIMARY resource bar, only at the moment it becomes full.
-- Never on health, never on mana (neither the main bar nor the second bar).
local function TriggerGlint(bar) bar.glintT = 0 end
local function CheckFull(bar, cur, max, allowed)
    local full = allowed and max > 0 and cur >= max
    if bar.wasFull == nil then bar.wasFull = full and true or false; return end   -- first update: no flash
    if full and not bar.wasFull and GleamDB and GleamDB.spark then TriggerGlint(bar) end
    bar.wasFull = full and true or false
end
local function GlintStop(bar)
    bar.glintT = nil; bar.glint:Hide()
end
local function GlintTick(bar, el)
    local t = bar.glintT
    if not t then return end
    local db = GleamDB
    t = t + el
    if t >= 0.7 or not (db and db.spark) or not bar:IsVisible() then GlintStop(bar); return end
    bar.glintT = t
    local k = t / 0.7
    local a = (1 - k) ^ 1.5
    local sc = (bar.glintBase or 1) * (0.6 + 0.6 * math.sqrt(k))
    local gw, gh = 32 * sc, 22 * sc
    bar.glint:ClearAllPoints(); bar.glint:SetPoint("TOPLEFT", bar, "RIGHT", -0.63 * gw, 0.43 * gh)   -- star centre sits exactly on the bar end
    bar.glint:SetSize(gw, gh); bar.glint:SetVertexColor(1, 1, 0.92, a); bar.glint:Show()
end

local previewGlintCD = 0
local function WantShown()
    local db = GleamDB
    if not db then return false end
    local m = db.displayMode
    if m == "always" then return true end
    if m == "target" and UnitExists and UnitExists("target") then return true end
    return false
end

local function UpdateBars()
    local db = GleamDB; if not db then return end
    local curHP, maxHP = UnitHealth("player"), UnitHealthMax("player")
    if maxHP == 0 then maxHP = 1 end
    if previewActive then curHP = math.floor(maxHP * 0.78) end   -- demo fill
    hp:SetMinMaxValues(0, maxHP); hp:SetValue(curHP);
    hp.txt:SetText(FormatBarText(curHP, maxHP, db.textFormat, false))
    if db.useClassColor then
        local _, c = UnitClass("player"); local col = RAID_CLASS_COLORS[c] or {r=0.18, g=0.72, b=0.24}
        hp:SetStatusBarColor(col.r, col.g, col.b)
    else
        hp:SetStatusBarColor(db.hpR, db.hpG, db.hpB)
    end

    local curPP, maxPP = UnitPower("player"), UnitPowerMax("player")
    if maxPP == 0 then maxPP = 1 end
    if previewActive then curPP = pp.glintT and maxPP or math.floor(maxPP * 0.58) end   -- full while the demo glint plays
    pp:SetMinMaxValues(0, maxPP); pp:SetValue(curPP);
    pp.txt:SetText(FormatBarText(curPP, maxPP, db.textFormat, true))
    local pType, pToken = UnitPowerType("player")
    if not previewActive then CheckFull(pp, curPP, maxPP, pType ~= 0 and pToken ~= "MANA") end
    if db.autoPowerColor then
        if pType == 0 or pToken == "MANA" then pp:SetStatusBarColor(0.0, 0.44, 0.87)
        elseif pType == 1 or pToken == "RAGE" then pp:SetStatusBarColor(0.85, 0.12, 0.12)
        elseif pType == 2 or pToken == "FOCUS" then pp:SetStatusBarColor(1.0, 0.50, 0.25)
        elseif pType == 3 or pToken == "ENERGY" then pp:SetStatusBarColor(1.0, 0.85, 0.10)
        elseif pType == 6 or pToken == "RUNIC_POWER" then pp:SetStatusBarColor(0.0, 0.82, 1.0)
        else
            local pc = PowerBarColor[pToken] or PowerBarColor[pType] or {r=0.1, g=0.5, b=1}
            pp:SetStatusBarColor(pc.r, pc.g, pc.b)
        end
    else
        pp:SetStatusBarColor(db.ppR, db.ppG, db.ppB)
    end

    -- optional second bar: mana while the main resource is something else (Druid forms)
    local manaMax = UnitPowerMax("player", 0) or 0
    if db.secondBar and ((pType ~= 0 and manaMax > 0) or previewActive) then
        local mCur, mMax = UnitPower("player", 0) or 0, manaMax
        if mMax <= 0 then mCur, mMax = 100, 100 end
        if previewActive then mCur = math.floor(mMax * 0.7) end
        pp2:SetMinMaxValues(0, mMax); pp2:SetValue(mCur);
        if db.pp2Auto ~= false then pp2:SetStatusBarColor(0.0, 0.44, 0.87) else pp2:SetStatusBarColor(db.pp2R, db.pp2G, db.pp2B) end
        pp2.txt:SetText(FormatBarText(mCur, mMax, db.textFormat, true))
        pp2:Show()
        barsExtraY = (pp2.curH or 6) + (db.gap or 1)
    else
        pp2:Hide()
        barsExtraY = 0
    end

    if FindByName(textures, db.tex).raw then   -- coloured texture: show it untinted
        hp:SetStatusBarColor(1, 1, 1); pp:SetStatusBarColor(1, 1, 1); pp2:SetStatusBarColor(1, 1, 1)
    end
    UpdateProcs()

    if WantShown() or previewActive or IsActiveCombat() then
        targetAlpha = GetMaxAlpha(); hideTimer = 4
        if not f:IsShown() then ApplyLayout(); f:Show() end
    elseif hideTimer <= 0 then
        hideTimer = 0; targetAlpha = 0
    end
end

f:SetScript("OnUpdate", function(self, el)
    local db = GleamDB
    if previewActive and db and db.spark then
        previewGlintCD = (previewGlintCD or 0) - el
        if previewGlintCD <= 0 then previewGlintCD = 2.4; TriggerGlint(pp); UpdateBars() end   -- demo of the "resource just filled up" glint
    end
    local hadGlint = pp.glintT ~= nil
    GlintTick(pp, el)
    if previewActive and hadGlint and pp.glintT == nil then UpdateBars() end   -- demo bar goes back to its normal fill
    if db then
        local now = GetTime()
        local showT = db.showProcTimer
        for i = 1, 8 do
            local ic = procIcons[i]
            if ic:IsShown() then
                local rem
                if ic.previewFrac then rem = ic.previewFrac * ic.previewDur
                elseif ic.expTime and ic.expTime > now then rem = ic.expTime - now
                elseif ic.expTime and ic.expTime > 0 then ic.expTime = 0 end
                if not ic.inactive then
                    if db.procFlash and rem and rem <= 3 then ic:SetAlpha(0.42 + 0.58 * (0.5 + 0.5 * math.sin(now * 4.2))) else ic:SetAlpha(1) end
                end
                local txt = ""
                if rem and showT then txt = (rem >= 3) and string.format("%.0f", rem) or string.format("%.1f", rem) end
                if ic.mode == "bars" then ic.bar.timeTxt:SetText(txt); ic.timer:SetText("")
                else ic.timer:SetText(txt) end
                if ic.mode ~= "icons" then
                    if rem and ic.duration and ic.duration > 0 then
                        ic.bar:SetMinMaxValues(0, ic.duration); ic.bar:SetValue(rem)
                    elseif ic.previewFrac then
                        ic.bar:SetMinMaxValues(0, ic.previewDur); ic.bar:SetValue(rem or 0)
                    else
                        ic.bar:SetMinMaxValues(0, 1); ic.bar:SetValue(ic.inactive and 0 or 1)
                    end
                end
            end
        end
    end

    local combatNow = IsActiveCombat()
    if combatNow then
        inCombat = true; hideTimer = 4; targetAlpha = GetMaxAlpha()
    elseif not WantShown() and not previewActive then
        if hideTimer > 0 then
            hideTimer = math.max(0, hideTimer - el); targetAlpha = GetMaxAlpha()
        else
            hideTimer = 0; targetAlpha = 0
        end
    end

    local cur = self:GetAlpha()
    if math.abs(cur - targetAlpha) > 0.01 then
        local nextA = cur + (targetAlpha - cur) * math.min(1, el * ((targetAlpha > cur) and 8 or 3))
        self:SetAlpha(nextA)
        if nextA > 0.01 and not self:IsShown() then self:Show() end
    else
        self:SetAlpha(targetAlpha)
        if targetAlpha == 0 and self:IsShown() then self:Hide() end
    end
end)

local openMenu = nil
local isSyncing = false
local moveMode = false

-- ============================================================================
--  SETTINGS WINDOW  (/gleam)
-- ============================================================================
local function PixelSize()
    -- size of one physical screen pixel in UI units (keeps 1px borders crisp at any UI scale)
    local h
    if GetCVar then
        local res = (GetCVar("gxWindow") == "1") and GetCVar("gxWindowedResolution") or GetCVar("gxResolution")
        h = res and tonumber(string.match(res, "%d+[xX](%d+)"))
    end
    local sc = UIParent:GetScale()
    if not h or h == 0 or type(sc) ~= "number" or sc == 0 then return 1 end
    return (768 / h) / sc
end
local PX = PixelSize() / WIN_SCALE
local BT = math.max(2 * PX, 1.5)           -- "visible" border: at least 2 physical pixels
local ACC = { 0.34, 0.60, 0.90 }
local function Flat(tex, r, g, b, a) SetSolidBg(tex, r, g, b, a) end

local controls, labelFns, RANGE = {}, {}, {}
local C = {}                       -- named controls
local win, pv, RefreshCards        -- forward declarations
local SyncUI
local MMApply = function() end

local function AddLabel(fs, key)
    fs:SetText(T(key))
    labelFns[#labelFns + 1] = function() fs:SetText(T(key)) end
end

local function RefreshAllTexts()
    for _, fn in ipairs(labelFns) do fn() end
    for _, c in ipairs(controls) do if c.RefreshLabel then c:RefreshLabel() end end
    dragLabel:SetText(T("dragMe"))
end

local function MarkCustom()
    if GleamDB and GleamDB.skin ~= "custom" then
        GleamDB.skin = "custom"
        if RefreshCards then RefreshCards() end
    end
end

-- presets may name a texture from a media pack (e.g. "ElvUI Norm"); without that pack a built-in one is used instead
local function PresetValue(pr, k)
    local v = pr.v[k]
    if k == "tex" and FindByName(textures, v).name ~= v then return "Flat (Solid)" end
    return v
end

local function DetectSkin()
    for _, pr in ipairs(PRESETS) do
        local same = true
        for _, k in ipairs(SKIN_KEYS) do if GleamDB[k] ~= PresetValue(pr, k) then same = false; break end end
        if same then return pr.id end
    end
    return "custom"
end

local function MakeDetailsDropdown(parent, labelKey, x, y, width, items, mode, onSelect)
    local lbl = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetPoint("TOPLEFT", x, y); lbl:SetText(T(labelKey)); lbl:SetTextColor(0.80, 0.82, 0.90)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(width, 21); btn:SetPoint("TOPLEFT", x, y - 18)
    btn.lbl = lbl; btn.labelKey = labelKey; btn.items = items; btn.mode = mode
    local brd = btn:CreateTexture(nil, "BACKGROUND"); brd:SetPoint("TOPLEFT", -BT, BT); brd:SetPoint("BOTTOMRIGHT", BT, -BT); SetSolidBg(brd, 0.33, 0.35, 0.42, 1)
    local bg = btn:CreateTexture(nil, "BORDER"); bg:SetAllPoints(); SetSolidBg(bg, 0.08, 0.08, 0.1, 1)
    local previewTex = btn:CreateTexture(nil, "ARTWORK"); previewTex:SetAllPoints(); previewTex:SetVertexColor(0.35, 0.35, 0.4, 0.65)
    if mode ~= "texture" then previewTex:Hide() end
    btn.previewTex = previewTex
    local valTxt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); valTxt:SetPoint("LEFT", 7, 0); btn.valTxt = valTxt
    local arrow = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); arrow:SetPoint("RIGHT", -7, 0); arrow:SetText("v"); arrow:SetTextColor(0.62, 0.70, 0.86)
    local maxVisible = math.min(#items, 9)
    local rowH = 21
    local menu = CreateFrame("Frame", nil, UIParent)
    menu:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2); menu:SetSize(width, maxVisible * rowH + 6)
    menu:SetScale(WIN_SCALE); menu:SetFrameStrata("TOOLTIP"); menu:SetFrameLevel(120); menu:EnableMouseWheel(true); menu:Hide()
    local mBrd = menu:CreateTexture(nil, "BACKGROUND"); mBrd:SetAllPoints(); SetSolidBg(mBrd, 0.30, 0.32, 0.38, 1)
    local mBg = menu:CreateTexture(nil, "BORDER"); mBg:SetPoint("TOPLEFT", PX, -PX); mBg:SetPoint("BOTTOMRIGHT", -PX, PX); SetSolidBg(mBg, 0.10, 0.10, 0.12, 1)
    local offset = 0
    local rows = {}
    for i = 1, maxVisible do
        local opt = CreateFrame("Button", nil, menu)
        opt:SetSize(width - 6, rowH - 2); opt:SetPoint("TOPLEFT", 3, -3 - (i - 1) * rowH)
        local barTex = opt:CreateTexture(nil, "ARTWORK"); barTex:SetAllPoints(); opt.barTex = barTex
        local hl = opt:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); SetSolidBg(hl, ACC[1], ACC[2], ACC[3], 0.25)
        local ot = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); ot:SetPoint("LEFT", 6, 0); opt.ot = ot
        opt:SetScript("OnClick", function()
            if opt.item then
                local disp = (mode == "format") and GetFormatLabel(opt.item) or opt.item.name
                valTxt:SetText(disp)
                if mode == "texture" then previewTex:SetTexture(opt.item.path) end
                if mode == "font" then valTxt:SetFont(opt.item.path, 11, "OUTLINE") end
                menu:Hide(); onSelect(opt.item)
            end
        end)
        rows[i] = opt
    end
    local function RefreshList()
        for i = 1, maxVisible do
            local item = items[offset + i]; local opt = rows[i]
            if item then
                opt.item = item; opt:Show()
                opt.ot:SetText((mode == "format") and GetFormatLabel(item) or item.name)
                if mode == "texture" then
                    opt.barTex:SetTexture(item.path); opt.barTex:SetVertexColor(0.38, 0.38, 0.42, 0.90); opt.barTex:Show()
                    opt.ot:SetFont("Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
                elseif mode == "font" then
                    opt.barTex:Hide(); opt.ot:SetFont(item.path, 12, "OUTLINE")
                else
                    opt.barTex:Hide(); opt.ot:SetFont("Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
                end
            else opt:Hide() end
        end
    end
    btn.RefreshLabel = function(self)
        self.lbl:SetText(T(self.labelKey))
        if menu:IsShown() then RefreshList() end
    end
    menu:SetScript("OnMouseWheel", function(_, delta)
        local maxOff = math.max(0, #items - maxVisible)
        offset = math.max(0, math.min(maxOff, offset - delta)); RefreshList()
    end)
    btn:SetScript("OnClick", function()
        if openMenu and openMenu ~= menu then openMenu:Hide() end
        if menu:IsShown() then menu:Hide() else offset = 0; RefreshList(); menu:Show(); openMenu = menu end
    end)
    return btn
end


local function NewDropdown(parent, labelKey, x, y, w, items, mode, onSelect, syncFn)
    local d = MakeDetailsDropdown(parent, labelKey, x, y, w, items, mode, onSelect)
    d.Sync = function(self) syncFn(self) end
    controls[#controls + 1] = d
    return d
end

local function FormatVal(key, v)
    if key == "alpha" or key == "cpAlpha" or key == "cpActiveScale" then return tostring(v) .. "%" end
    if key == "procBarW" and v == 0 then return T("autoWord") end
    return tostring(v)
end

-- one row:  label ........ [----o----] value
local function NewSlider(parent, labelKey, minV, maxV, step, x, y, key, opts)
    opts = opts or {}
    local rowW = opts.w or 300
    local c = CreateFrame("Frame", nil, parent); c:SetSize(rowW, 22); c:SetPoint("TOPLEFT", x, y)
    local lbl = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lbl:SetPoint("LEFT", 0, 0); lbl:SetWidth(opts.lblW or 120); lbl:SetJustifyH("LEFT"); lbl:SetTextColor(0.78, 0.80, 0.84)
    local val = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    val:SetPoint("RIGHT", 0, 0); val:SetWidth(42); val:SetJustifyH("RIGHT"); val:SetTextColor(1, 1, 1)
    local s = CreateFrame("Slider", nil, c)
    local lw = (opts.lblW or 120) + 6
    s:SetPoint("LEFT", lw, 0); s:SetSize(rowW - lw - 48, 14); s:SetOrientation("HORIZONTAL")
    local tr = s:CreateTexture(nil, "BACKGROUND"); tr:SetPoint("LEFT", s, "LEFT", 0, 0); tr:SetPoint("RIGHT", s, "RIGHT", 0, 0); tr:SetHeight(3); Flat(tr, 0.22, 0.22, 0.24, 1)
    s:SetThumbTexture(WHITE)
    local th = s:GetThumbTexture(); th:SetSize(10, 14); th:SetVertexColor(0.58, 0.64, 0.74, 1)
    s:SetMinMaxValues(minV, maxV); s:SetValueStep(step)
    if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
    s:EnableMouse(true); s:EnableMouseWheel(true)
    RANGE[key] = { minV, maxV }

    c.slider, c.labelKey = s, labelKey
    s:SetScript("OnValueChanged", function(self, v)
        v = math.floor(v + 0.5)
        val:SetText(FormatVal(key, v))
        if isSyncing or not GleamDB then return end
        GleamDB[key] = v
        if opts.custom then MarkCustom() end
        if opts.onChange then opts.onChange(v) else ApplyLayout(); UpdateBars() end
    end)
    s:SetScript("OnMouseWheel", function(self, d) self:SetValue(self:GetValue() + d * step) end)
    s:SetScript("OnEnter", function() th:SetVertexColor(ACC[1], ACC[2], ACC[3], 1) end)
    s:SetScript("OnLeave", function() th:SetVertexColor(0.58, 0.64, 0.74, 1) end)
    c.RefreshLabel = function(self) lbl:SetText(T(self.labelKey)) end
    c.Sync = function(self)
        local v = (GleamDB and GleamDB[key]) or defaults[key] or minV
        s:SetValue(v); val:SetText(FormatVal(key, math.floor(v + 0.5)))
    end
    controls[#controls + 1] = c
    return c
end

local function NewCheck(parent, labelKey, x, y, key, opts)
    opts = opts or {}
    local b = CreateFrame("Button", nil, parent); b:SetSize(opts.w or 240, 24); b:SetPoint("TOPLEFT", x, y)
    -- every size is a whole number of physical pixels, so the border never gets clipped
    local box = b:CreateTexture(nil, "BACKGROUND"); box:SetPoint("LEFT", 0, 0); box:SetSize(18 * PX, 18 * PX); Flat(box, 0.36, 0.37, 0.40, 1)
    local inner = b:CreateTexture(nil, "BORDER"); inner:SetPoint("TOPLEFT", box, "TOPLEFT", 2 * PX, -2 * PX); inner:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -2 * PX, 2 * PX); Flat(inner, 0.10, 0.10, 0.11, 1)
    local mark = b:CreateTexture(nil, "ARTWORK"); mark:SetPoint("CENTER", box, "CENTER", 0, 0); mark:SetSize(8 * PX, 8 * PX); Flat(mark, ACC[1], ACC[2], ACC[3], 1); mark:Hide()
    local txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    txt:SetPoint("LEFT", box, "RIGHT", 8, 0); txt:SetTextColor(0.9, 0.91, 0.94); txt:SetWidth((opts.w or 240) - 26); txt:SetJustifyH("LEFT")
    b.labelKey, b.checked = labelKey, false
    b.SetChecked = function(self, v) self.checked = v and true or false; if self.checked then mark:Show() else mark:Hide() end end
    b.GetChecked = function(self) return self.checked end
    b.RefreshLabel = function(self) txt:SetText(T(self.labelKey)) end
    b.Sync = function(self)
        local v = GleamDB and GleamDB[key]
        if v == nil then v = defaults[key] end
        self:SetChecked(v)
    end
    b:SetScript("OnEnter", function() Flat(box, ACC[1], ACC[2], ACC[3], 1) end)
    b:SetScript("OnLeave", function() Flat(box, 0.36, 0.37, 0.40, 1) end)
    b:SetScript("OnClick", function(self)
        self:SetChecked(not self.checked)
        GleamDB[key] = self.checked
        if opts.custom then MarkCustom() end
        if opts.onChange then opts.onChange(self.checked) else ApplyLayout(); UpdateBars() end
    end)
    controls[#controls + 1] = b
    return b
end

local function NewButton(parent, labelKey, w, h, onClick)
    local b = CreateFrame("Button", nil, parent); b:SetSize(w, h)
    local brd = b:CreateTexture(nil, "BACKGROUND"); brd:SetAllPoints(); Flat(brd, 0.34, 0.36, 0.43, 1)
    local bg = b:CreateTexture(nil, "BORDER"); bg:SetPoint("TOPLEFT", BT, -BT); bg:SetPoint("BOTTOMRIGHT", -BT, BT); Flat(bg, 0.11, 0.11, 0.12, 1)
    local hl = b:CreateTexture(nil, "HIGHLIGHT"); hl:SetPoint("TOPLEFT", BT, -BT); hl:SetPoint("BOTTOMRIGHT", -BT, BT); Flat(hl, ACC[1], ACC[2], ACC[3], 0.18)
    b.label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.label:SetPoint("CENTER")
    b.labelKey = labelKey
    b.RefreshLabel = function(self) if self.labelKey then self.label:SetText(T(self.labelKey)) end end
    if labelKey then b.label:SetText(T(labelKey)) end
    b:SetScript("OnClick", onClick)
    controls[#controls + 1] = b
    return b
end

local function NewColor(parent, labelKey, x, y, rK, gK, bK, after)
    local b = CreateFrame("Button", nil, parent); b:SetSize(18, 18); b:SetPoint("TOPLEFT", x, y)
    local brd = b:CreateTexture(nil, "BACKGROUND"); brd:SetPoint("TOPLEFT", -BT, BT); brd:SetPoint("BOTTOMRIGHT", BT, -BT); Flat(brd, 0.40, 0.42, 0.48, 1)
    b.tex = b:CreateTexture(nil, "ARTWORK"); b.tex:SetAllPoints()
    local t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); t:SetPoint("LEFT", b, "RIGHT", 8, 0); t:SetTextColor(0.9, 0.91, 0.94)
    b.labelKey = labelKey
    b.RefreshLabel = function(self) t:SetText(T(self.labelKey)) end
    b.Sync = function(self) Flat(self.tex, GleamDB[rK], GleamDB[gK], GleamDB[bK], 1) end
    b:SetScript("OnClick", function()
        local r, g, bl = GleamDB[rK], GleamDB[gK], GleamDB[bK]
        ColorPickerFrame.hasOpacity = false; ColorPickerFrame.opacityFunc = nil
        ColorPickerFrame.func = function()
            local nr, ng, nb = ColorPickerFrame:GetColorRGB()
            GleamDB[rK], GleamDB[gK], GleamDB[bK] = nr, ng, nb
            Flat(b.tex, nr, ng, nb, 1); (after or UpdateBars)()
        end
        ColorPickerFrame.cancelFunc = function(p)
            GleamDB[rK], GleamDB[gK], GleamDB[bK] = p.r, p.g, p.b
            Flat(b.tex, p.r, p.g, p.b, 1); (after or UpdateBars)()
        end
        ColorPickerFrame.previousValues = { r = r, g = g, b = bl }
        ColorPickerFrame:SetColorRGB(r, g, bl); ColorPickerFrame:Show()
    end)
    controls[#controls + 1] = b
    return b
end

local function NewEdit(parent, w, h)
    local eb = CreateFrame("EditBox", nil, parent)
    eb:SetSize(w, h); eb:SetFontObject(GameFontHighlightSmall); eb:SetAutoFocus(false); eb:SetTextInsets(6, 6, 0, 0)
    eb:SetTextColor(0.92, 0.92, 0.95, 1)
    if eb.SetBackdrop then eb:SetBackdrop(nil) end
    local brd = eb:CreateTexture(nil, "BACKGROUND"); brd:SetPoint("TOPLEFT", -BT, BT); brd:SetPoint("BOTTOMRIGHT", BT, -BT); Flat(brd, 0.33, 0.35, 0.42, 1)
    local bg = eb:CreateTexture(nil, "BORDER"); bg:SetAllPoints(); Flat(bg, 0.05, 0.05, 0.055, 1)   -- own layer: always above the border
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    return eb
end

local function Header(parent, key, x, y, w)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("TOPLEFT", x, y); fs:SetTextColor(0.62, 0.64, 0.70); AddLabel(fs, key)
    return fs
end

local function Hint(parent, key, x, y, w)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("TOPLEFT", x, y); fs:SetWidth(w or 260); fs:SetJustifyH("LEFT"); fs:SetJustifyV("TOP")
    fs:SetTextColor(0.5, 0.52, 0.57); AddLabel(fs, key)
    return fs
end

-- ---------------------------------------------------------------------------
--  raise / restore the real bar frames so they can live inside the preview box
-- ---------------------------------------------------------------------------
local F_STRATA, F_LEVEL = f:GetFrameStrata(), f:GetFrameLevel()
local function RaiseTo(base, strata)
    f:SetFrameStrata(strata); f:SetFrameLevel(base)
    for _, fr in ipairs({ hp, pp, pp2, procHolder, cpHolder }) do
        fr:SetFrameStrata(strata); fr:SetFrameLevel(base + 1)
    end
    for _, bar in ipairs({ hp, pp, pp2 }) do bar.brd:SetFrameStrata(strata) end
    for _, ic in ipairs(procIcons) do
        ic:SetFrameStrata(strata); ic:SetFrameLevel(base + 2)
        ic.cd:SetFrameStrata(strata); ic.cd:SetFrameLevel(base + 3)
        ic.bar:SetFrameStrata(strata); ic.bar:SetFrameLevel(base + 3)
    end
    for _, p in ipairs(cpPoints) do p:SetFrameStrata(strata); p:SetFrameLevel(base + 2) end
end

-- ---------------------------------------------------------------------------
--  window frame
-- ---------------------------------------------------------------------------
win = CreateFrame("Frame", "GleamConfig", UIParent)
win:SetSize(600, 632); win:SetScale(WIN_SCALE); win:SetPoint("CENTER", UIParent, "CENTER", 0, 10)
win:SetFrameStrata("HIGH"); win:SetFrameLevel(20)
win:SetMovable(true); win:EnableMouse(true); win:SetClampedToScreen(true)
win:Hide()
do
    local b = win:CreateTexture(nil, "BACKGROUND"); b:SetAllPoints(); Flat(b, 0.22, 0.22, 0.24, 1)
    local g = win:CreateTexture(nil, "BORDER"); g:SetPoint("TOPLEFT", BT, -BT); g:SetPoint("BOTTOMRIGHT", -BT, BT); Flat(g, 0.085, 0.085, 0.09, 0.98)
end

-- drag the window by any empty area (buttons and sliders keep their own clicks)
win:RegisterForDrag("LeftButton")
win:SetScript("OnDragStart", function(self) self:StartMoving() end)
win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

local closeBtn = NewButton(win, nil, 22, 22, function() win:Hide() end)
closeBtn:SetPoint("TOPRIGHT", -10, -11); closeBtn.label:SetText("x")
local langBtn = NewButton(win, nil, 64, 24, function()
    GleamDB.lang = (GetLang() == "ru") and "en" or "ru"
    SyncUI()
end)
langBtn:SetPoint("BOTTOMLEFT", 16, 36)
langBtn.RefreshLabel = function(self)
    self.label:SetText(GetLang() == "ru" and "|cff4fa8ffRU|r | EN" or "RU | |cff4fa8ffEN|r")
end

local TAB_ORDER = { 1, 2, 3, 5, 4, 7, 6 }   -- left-to-right order of the tab buttons (frame indices stay the same)
local TAB_KEYS = { "tabAppearance", "tabBars", "tabIcons", "tabResources", "tabProcs", "tabProfiles", "tabRunes" }
local tabBtns, tabFrames = {}, {}
local curTab = 1
local tabLine = win:CreateTexture(nil, "ARTWORK"); tabLine:SetPoint("TOPLEFT", 14, -44); tabLine:SetPoint("TOPRIGHT", -14, -44); tabLine:SetHeight(1); Flat(tabLine, 0.20, 0.20, 0.22, 1)
do
    local x = 14
    for i, key in ipairs(TAB_KEYS) do
        local b = CreateFrame("Button", nil, win)
        b:SetSize(80, 32); b:SetPoint("TOPLEFT", x, -12)
        b.txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER", 0, 1)
        b.line = b:CreateTexture(nil, "ARTWORK"); b.line:SetPoint("BOTTOMLEFT", 6, 0); b.line:SetPoint("BOTTOMRIGHT", -6, 0); b.line:SetHeight(2); Flat(b.line, ACC[1], ACC[2], ACC[3], 1); b.line:Hide()
        AddLabel(b.txt, key)
        tabBtns[i] = b
        local fr = CreateFrame("Frame", nil, win)
        fr:SetSize(568, 346); fr:SetPoint("TOPLEFT", 16, -208); fr:Hide()
        tabFrames[i] = fr
        x = x + 82
    end
end
-- the tab row always spans the same width (x 14..528, left of the close button): in a language with
-- shorter words (English) the free space goes into wider tab buttons instead of an empty strip
local function LayoutTabs()
    local widths, sum = {}, 0
    for k, idx in ipairs(TAB_ORDER) do
        local w = tabBtns[idx].txt:GetStringWidth()
        if type(w) ~= "number" or w <= 0 then w = 64 end
        widths[k] = w; sum = sum + w
    end
    local n = #TAB_ORDER
    local pad = math.max(12, math.floor((514 - 2 * (n - 1) - sum) / n))
    local x = 14
    for k, idx in ipairs(TAB_ORDER) do
        local b = tabBtns[idx]
        local w = math.floor(widths[k] + pad)
        b:SetSize(w, 32); b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, -12)
        x = x + w + 2
    end
end
labelFns[#labelFns + 1] = LayoutTabs
LayoutTabs()

-- preview box: the REAL bars are docked here while the window is open
pv = CreateFrame("Frame", nil, win)
pv:SetSize(568, 124); pv:SetPoint("TOPLEFT", 16, -56)
do
    local b = pv:CreateTexture(nil, "BACKGROUND"); b:SetAllPoints(); Flat(b, 0.055, 0.055, 0.06, 1)
    local cap = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cap:SetPoint("TOP", pv, "BOTTOM", 0, -6); cap:SetTextColor(0.45, 0.46, 0.5); AddLabel(cap, "previewHint")
end

local moveBtn = NewButton(win, "moveOnScreen", 130, 22, function() end)
moveBtn:SetPoint("BOTTOMRIGHT", pv, "BOTTOMRIGHT", -8, 8)
moveBtn:SetFrameLevel(win:GetFrameLevel() + 40)

-- footer
local footLine = win:CreateTexture(nil, "ARTWORK"); footLine:SetPoint("BOTTOMLEFT", 14, 66); footLine:SetPoint("BOTTOMRIGHT", -14, 66); footLine:SetHeight(1); Flat(footLine, 0.20, 0.20, 0.22, 1)
local footTxt = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
footTxt:SetPoint("BOTTOMLEFT", 20, 13); footTxt:SetTextColor(0.45, 0.46, 0.5); AddLabel(footTxt, "autosave")
local exportBtn = NewButton(win, "exportStyle", 112, 24, function() end)
exportBtn:SetPoint("BOTTOMRIGHT", -16, 36)
local resetBtn = NewButton(win, "resetTab", 124, 24, function() end)
resetBtn:SetPoint("RIGHT", exportBtn, "LEFT", -8, 0)

local function SelectTab(i)
    curTab = i
    previewTab = i
    if openMenu then openMenu:Hide() end
    for j, fr in ipairs(tabFrames) do
        local b = tabBtns[j]
        if j == i then fr:Show(); b.line:Show(); b.txt:SetTextColor(1, 1, 1)
        else fr:Hide(); b.line:Hide(); b.txt:SetTextColor(0.62, 0.64, 0.70) end
    end
    if i <= 4 or i == 7 then resetBtn:Show() else resetBtn:Hide() end
    if previewActive then RN.Reset(); UpdateBars() end   -- the Runes tab swaps the demo combo points for demo runes
end
for i, b in ipairs(tabBtns) do
    b:SetScript("OnClick", function() SelectTab(i) end)
    b:SetFrameLevel(win:GetFrameLevel() + 6)
end
closeBtn:SetFrameLevel(win:GetFrameLevel() + 6)
langBtn:SetFrameLevel(win:GetFrameLevel() + 6)

-- ---------------------------------------------------------------------------
--  TAB 1  Appearance
-- ---------------------------------------------------------------------------
local t1 = tabFrames[1]
Header(t1, "presetsTitle", 0, 0)

local cards = {}
local function MiniBar(card, y, w, h, frac, col, brdCol, brdPx, spark, glossy, grad, label)
    if brdPx > 0 then
        local bo = card:CreateTexture(nil, "ARTWORK"); bo:SetPoint("TOP", card, "TOP", 0, y + brdPx); bo:SetSize(w + 2 * brdPx, h + 2 * brdPx)
        Flat(bo, brdCol[1], brdCol[2], brdCol[3], 1)
    end
    local bg = card:CreateTexture(nil, "ARTWORK"); bg:SetDrawLayer("ARTWORK", 1)
    bg:SetPoint("TOP", card, "TOP", 0, y); bg:SetSize(w, h); Flat(bg, 0.05, 0.05, 0.06, 1)
    local fill = card:CreateTexture(nil, "ARTWORK"); fill:SetDrawLayer("ARTWORK", 2)
    fill:SetPoint("TOPLEFT", bg, "TOPLEFT", 0, 0); fill:SetSize(math.max(1, w * frac), h); Flat(fill, col[1], col[2], col[3], 1)
    if grad and fill.SetGradientAlpha then fill:SetGradientAlpha("HORIZONTAL", col[1] * 0.5, col[2] * 0.5, col[3] * 0.5, 1, col[1], col[2], col[3], 1) end
    if glossy then
        local gl = card:CreateTexture(nil, "ARTWORK"); gl:SetDrawLayer("ARTWORK", 3)
        gl:SetPoint("TOPLEFT", fill, "TOPLEFT", 0, 0); gl:SetSize(math.max(1, w * frac), math.max(1, h / 2)); Flat(gl, 1, 1, 1, 0.16)
    end
    if spark then
        local sp = card:CreateTexture(nil, "ARTWORK"); sp:SetDrawLayer("ARTWORK", 4)
        sp:SetPoint("CENTER", fill, "RIGHT", 0, 0); sp:SetSize(2, h + 3); Flat(sp, 0.78, 0.88, 1, 0.80)
    end
    if label then
        local t = card:CreateFontString(nil, "OVERLAY"); t:SetFont("Fonts\\FRIZQT__.TTF", 8, "OUTLINE")
        t:SetPoint("CENTER", bg, "CENTER", 0, 0); t:SetText(label); t:SetTextColor(1, 1, 1)
    end
end

local GREEN, BLUE, ORANGE = { 0.18, 0.72, 0.24 }, { 0.12, 0.45, 0.88 }, { 0.95, 0.55, 0.15 }
local BLACK, GREYB = { 0, 0, 0 }, { 0.36, 0.42, 0.54 }
local CARD_DEF = {
    -- Glass: slim glossy bars, light rounded edge, glint on a full resource
    { id = "aurora",   draw = function(c) MiniBar(c, -16, 110, 7, 0.78, GREEN, GREYB, 1, false, true); MiniBar(c, -27, 110, 5, 1.00, BLUE, GREYB, 1, true, true) end },
    -- Carbon: flat bars stacked without a gap in a heavy black frame, with numbers
    { id = "carbon",   draw = function(c) MiniBar(c, -13, 110, 11, 0.78, GREEN, BLACK, 2, false, false, false, "4195"); MiniBar(c, -24, 110, 9, 0.60, BLUE, BLACK, 2, false, false, false, "75") end },
    { id = "custom",   draw = function(c) MiniBar(c, -16, 110, 8, 0.70, ORANGE, BLACK, 1, true, false); MiniBar(c, -29, 110, 5, 0.50, BLUE, BLACK, 1, false, false) end },
}

local function ApplyPreset(id)
    if id == "custom" then
        GleamDB.skin = "custom"; RefreshCards(); return
    end
    for _, pr in ipairs(PRESETS) do
        if pr.id == id then for k in pairs(pr.v) do GleamDB[k] = PresetValue(pr, k) end end
    end
    GleamDB.skin = id
    SyncUI(); UpdateBars()
end

for i, def in ipairs(CARD_DEF) do
    local c = CreateFrame("Button", nil, t1)
    c:SetSize(184, 86); c:SetPoint("TOPLEFT", (i - 1) * 192, -20)
    c.brd = c:CreateTexture(nil, "BACKGROUND"); c.brd:SetAllPoints(); Flat(c.brd, 0.22, 0.23, 0.27, 1)
    local bg = c:CreateTexture(nil, "BORDER"); bg:SetPoint("TOPLEFT", BT, -BT); bg:SetPoint("BOTTOMRIGHT", -BT, BT); Flat(bg, 0.105, 0.105, 0.11, 1)
    local hl = c:CreateTexture(nil, "HIGHLIGHT"); hl:SetPoint("TOPLEFT", BT, -BT); hl:SetPoint("BOTTOMRIGHT", -BT, BT); Flat(hl, 1, 1, 1, 0.04)
    def.draw(c)
    c.name = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); c.name:SetPoint("BOTTOMLEFT", 10, 26); c.name:SetTextColor(1, 1, 1)
    c.desc = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); c.desc:SetPoint("BOTTOMLEFT", 10, 10); c.desc:SetTextColor(0.6, 0.62, 0.67)
    c.id = def.id
    c.RefreshLabel = function(self) self.name:SetText(T("skin_" .. self.id)); self.desc:SetText(T("skinD_" .. self.id)) end
    c:SetScript("OnClick", function(self) ApplyPreset(self.id) end)
    cards[i] = c
    controls[#controls + 1] = c
end
RefreshCards = function()
    for _, c in ipairs(cards) do
        if GleamDB and GleamDB.skin == c.id then Flat(c.brd, 0.27, 0.45, 0.72, 1)
        else Flat(c.brd, 0.22, 0.23, 0.27, 1) end
    end
end

Header(t1, "barsTitle", 0, -122)
C.width    = NewSlider(t1, "width",    60, 300, 2, 0, -148, "width")
C.hpHeight = NewSlider(t1, "hpHeight",  4,  30, 1, 0, -176, "hpHeight", { custom = true })
C.ppHeight = NewSlider(t1, "ppHeight",  3,  25, 1, 0, -204, "ppHeight", { custom = true })
C.gap      = NewSlider(t1, "gap",       0, 10, 1, 0, -232, "gap", { custom = true })
C.scale    = NewSlider(t1, "scale",    50, 150, 5, 0, -260, "scale")
C.fontSize = NewSlider(t1, "fontSize",  8, 20, 1, 0, -288, "fontSize", { custom = true })
C.alpha    = NewSlider(t1, "s_opacity", 10, 100, 5, 0, -316, "alpha", { custom = true })
Header(t1, "posTitle", 330, -122)
C.posX     = NewSlider(t1, "posX", -600, 600, 2, 330, -148, "x", { w = 238, lblW = 90 })
C.posY     = NewSlider(t1, "posY", -450, 450, 2, 330, -176, "y", { w = 238, lblW = 90 })
NewButton(t1, "resetPos", 130, 24, function()
    GleamDB.x = defaults.x; GleamDB.y = defaults.y
    C.posX:Sync(); C.posY:Sync(); ApplyLayout()
end):SetPoint("TOPLEFT", 330, -206)
Hint(t1, "posHint", 330, -236, 238)
C.spark    = NewCheck(t1, "spark",      330, -266, "spark",     { custom = true })
C.gloss    = NewCheck(t1, "glossLight", 330, -292, "gloss",     { custom = true })
C.minimap  = NewCheck(t1, "minimapShow", 330, -318, "minimapShow", { w = 238, onChange = function() MMApply() end })

-- ---------------------------------------------------------------------------
--  TAB 2  Bars
-- ---------------------------------------------------------------------------
local t2 = tabFrames[2]
C.tex = NewDropdown(t2, "barTexture", 0, 0, 262, textures, "texture", function(item)
    GleamDB.tex = item.name; MarkCustom(); ApplyLayout()
end, function(d)
    local td = FindByName(textures, GleamDB.tex); d.valTxt:SetText(td.name); d.previewTex:SetTexture(td.path)
end)
C.border = NewDropdown(t2, "borderStyle", 0, -46, 262, borders, "border", function(item)
    GleamDB.border = item.id; MarkCustom(); ApplyLayout()
end, function(d) d.valTxt:SetText(FindByName(borders, GleamDB.border).name) end)
C.font = NewDropdown(t2, "textFont", 0, -92, 262, fonts, "font", function(item)
    GleamDB.font = item.name; MarkCustom(); ApplyLayout()
end, function(d)
    local fd = FindByName(fonts, GleamDB.font); d.valTxt:SetText(fd.name); d.valTxt:SetFont(fd.path, 11, "OUTLINE")
end)
C.format = NewDropdown(t2, "numFormat", 0, -138, 262, textFormats, "format", function(item)
    GleamDB.textFormat = item.id; MarkCustom(); UpdateBars()
end, function(d) d.valTxt:SetText(GetFormatLabel(FindByName(textFormats, GleamDB.textFormat))) end)

C.hpOnTop  = NewCheck(t2, "c_hpOnTop",    330, 0,    "hpOnTop")
C.classCol = NewCheck(t2, "c_classColor", 330, -26,  "useClassColor")
C.autoPow  = NewCheck(t2, "c_autoPower",  330, -52,  "autoPowerColor")
C.hpNums   = NewCheck(t2, "c_hpNums",     330, -78,  "showHpText", { custom = true })
C.ppNums   = NewCheck(t2, "c_ppNums",     330, -104, "showPpText", { custom = true })
C.hpCol    = NewColor(t2, "hpBarColor",    330, -134, "hpR", "hpG", "hpB")
C.ppCol    = NewColor(t2, "customPpColor", 330, -160, "ppR", "ppG", "ppB")
-- second resource bar (mana in druid forms): same options as the main resource bar
C.second   = NewCheck(t2, "secondBar",  330, -188, "secondBar")
Hint(t2, "secondBarHint", 330, -214, 238)
C.pp2H     = NewSlider(t2, "pp2Height", 3, 25, 1, 330, -244, "pp2Height", { custom = true, w = 238, lblW = 90 })
C.pp2Nums  = NewCheck(t2, "c_pp2Nums", 330, -270, "showPp2Text", { custom = true })
C.pp2Auto  = NewCheck(t2, "pp2Auto",   330, -296, "pp2Auto")
C.pp2Col   = NewColor(t2, "pp2Color",  330, -322, "pp2R", "pp2G", "pp2B")
C.hideHp   = NewCheck(t2, "hideHp",    0, -240, "hideHp")
C.hidePp   = NewCheck(t2, "hidePp",    0, -266, "hidePp")
do
    local displayItems = {
        { id = "combat", key = "dm_combat", name = "Only in combat" },
        { id = "always", key = "dm_always", name = "Always" },
        { id = "target", key = "dm_target", name = "Combat or target" },
    }
    C.display = NewDropdown(t2, "displayMode", 0, -184, 262, displayItems, "format", function(item)
        GleamDB.displayMode = item.id; UpdateBars()
    end, function(d) d.valTxt:SetText(GetFormatLabel(FindByName(displayItems, GleamDB.displayMode))) end)
end
Hint(t2, "dimHint", 0, -300, 300)

-- ---------------------------------------------------------------------------
--  TAB 3  Icons
-- ---------------------------------------------------------------------------
local t3 = tabFrames[3]
local procModeItems = {
    { id = "icons",   key = "pm_icons",   name = "Icons" },
    { id = "iconbar", key = "pm_iconbar", name = "Icons + timer bar" },
    { id = "bars",    key = "pm_bars",    name = "Bars" },
}
local procGrowItems = {
    { id = "right",  key = "pg_right",  name = "Right" },
    { id = "left",   key = "pg_left",   name = "Left" },
    { id = "center", key = "pg_center", name = "Center" },
}
local stackItems = {
    { id = "topleft",     key = "stk_topleft",     name = "Top-left" },
    { id = "topright",    key = "stk_topright",    name = "Top-right" },
    { id = "bottomleft",  key = "stk_bottomleft",  name = "Bottom-left" },
    { id = "bottomright", key = "stk_bottomright", name = "Bottom-right" },
    { id = "center",      key = "stk_center",      name = "Center" },
}
C.procMode = NewDropdown(t3, "procMode", 0, 0, 262, procModeItems, "format", function(item)
    GleamDB.procMode = item.id; ApplyLayout(); UpdateBars()
end, function(d) d.valTxt:SetText(GetFormatLabel(FindByName(procModeItems, GleamDB.procMode))) end)
C.procGrow = NewDropdown(t3, "procGrow", 0, -46, 262, procGrowItems, "format", function(item)
    GleamDB.procGrow = item.id; UpdateBars()
end, function(d) d.valTxt:SetText(GetFormatLabel(FindByName(procGrowItems, GleamDB.procGrow))) end)
do
    local shapeItems = {
        { id = "square", key = "shp_square", name = "Square" },
        { id = "rect",   key = "shp_rect",   name = "Rectangle" },
    }
    C.procShape = NewDropdown(t3, "procShape", 0, -92, 126, shapeItems, "format", function(item)
        GleamDB.procShape = item.id; UpdateBars()
    end, function(d) d.valTxt:SetText(GetFormatLabel(FindByName(shapeItems, GleamDB.procShape))) end)
    local cornerItems = {
        { id = "sharp", key = "crn_sharp", name = "Sharp" },
        { id = "round", key = "crn_round", name = "Rounded" },
    }
    C.procCorners = NewDropdown(t3, "procCorners", 136, -92, 126, cornerItems, "format", function(item)
        GleamDB.procCorners = item.id; UpdateBars()
    end, function(d) d.valTxt:SetText(GetFormatLabel(FindByName(cornerItems, GleamDB.procCorners))) end)
end
C.procSize = NewSlider(t3, "procSize", 16, 48, 1, 0, -146, "procSize", { custom = true, lblW = 130 })
C.procGap  = NewSlider(t3, "procGap",   0, 15, 1, 0, -174, "procGap",  { lblW = 130 })
C.procX    = NewSlider(t3, "procX", -200, 200, 1, 0, -202, "procX", { lblW = 130 })
C.procY    = NewSlider(t3, "procY", -200, 200, 1, 0, -230, "procY", { lblW = 130 })
C.procBarH = NewSlider(t3, "procBarH",  2, 12, 1, 0, -258, "procBarH", { lblW = 130 })
C.procRowH = NewSlider(t3, "procRowH", 10, 32, 1, 0, -286, "procRowH", { lblW = 130 })
C.procBarW = NewSlider(t3, "procBarW", 0, 300, 2, 0, -314, "procBarW", { lblW = 130 })
C.procTmr  = NewCheck(t3, "showProcTimer",   330, 0,   "showProcTimer")
C.procName = NewCheck(t3, "procShowName",    330, -26, "procShowName")
C.procInact= NewCheck(t3, "procShowInactive",330, -52, "procShowInactive")
C.procFlash= NewCheck(t3, "procFlash",       330, -78, "procFlash")
C.procBrd  = NewCheck(t3, "procBorder",      330, -104, "procBorder")
C.procBrdCol = NewColor(t3, "procBorderCol", 330, -132, "procBrdR", "procBrdG", "procBrdB")
C.stackPos = NewDropdown(t3, "stackPos", 330, -164, 238, stackItems, "format", function(item)
    GleamDB.stackPos = item.id; MarkCustom(); ApplyLayout(); UpdateBars()
end, function(d) d.valTxt:SetText(GetFormatLabel(FindByName(stackItems, GleamDB.stackPos))) end)
C.procCol  = NewColor(t3, "procColor", 330, -218, "procR", "procG", "procB")
C.procAlpha = NewSlider(t3, "procAlpha", 20, 100, 5, 330, -248, "procAlpha", { w = 238, lblW = 90 })
Hint(t3, "iconsHint", 330, -280, 238)
Hint(t3, "dimHint", 330, -312, 238)

-- ---------------------------------------------------------------------------
--  TAB 4  Resources (combo points)
-- ---------------------------------------------------------------------------
local t4 = tabFrames[4]
C.cpEnable = NewCheck(t4, "cpEnableShort", 0, 0, "cpEnable", { onChange = function() ApplyLayout(); UpdateBars() end })
C.cpAnim   = NewCheck(t4, "cpAnim", 330, 0, "cpAnimEnable", { onChange = function() CpRestyle() end })
C.cpSize   = NewSlider(t4, "s_cpSize",  12, 48, 1, 0, -36,  "cpSize")
C.cpGap    = NewSlider(t4, "s_cpGap",    0, 24, 1, 0, -64,  "cpGap")
C.cpOrb    = NewSlider(t4, "cpOrbSize", 40, 100, 2, 0, -92, "cpActiveScale")
C.cpAlpha  = NewSlider(t4, "s_cpAlpha", 10, 100, 5, 0, -120, "cpAlpha")
C.cpX      = NewSlider(t4, "posX", -600, 600, 2, 330, -36, "cpX", { w = 238, lblW = 90 })
C.cpY      = NewSlider(t4, "posY", -450, 450, 2, 330, -64, "cpY", { w = 238, lblW = 90 })
Hint(t4, "cpPosHint", 330, -94, 238)
C.cpStyle = NewDropdown(t4, "cpStyle", 0, -164, 262, CP_STYLE_LIST, "style", function(item)
    GleamDB.cpStyle = item.id; CpRestyle()
end, function(d) d.valTxt:SetText(FindByName(CP_STYLE_LIST, GleamDB.cpStyle or "forever").name) end)
C.cpCustom = NewCheck(t4, "cpCustomColor", 330, -168, "cpUseCustomColor", { onChange = function() CpRestyle() end })
C.cpCol    = NewColor(t4, "cpColorPick", 330, -196, "cpR", "cpG", "cpB", function() CpRestyle() end)
Hint(t4, "dimHint", 0, -232, 300)

-- ---------------------------------------------------------------------------
--  TAB 7  Runes (Death Knight)
-- ---------------------------------------------------------------------------
local t7 = tabFrames[7]
C.rnEnable = NewCheck(t7, "rnEnableShort", 0, 0, "rnEnable", { onChange = function() ApplyLayout(); UpdateBars() end })
C.rnAnim   = NewCheck(t7, "rnAnim", 330, 0, "rnAnim", { onChange = function() RN.Reset(); UpdateBars() end })
C.rnSize   = NewSlider(t7, "s_cpSize",  12, 48, 1, 0, -36,  "rnSize")
C.rnGap    = NewSlider(t7, "s_cpGap",    0, 24, 1, 0, -64,  "rnGap")
C.rnAlpha  = NewSlider(t7, "s_cpAlpha", 10, 100, 5, 0, -92, "rnAlpha")
C.rnX      = NewSlider(t7, "posX", -600, 600, 2, 330, -36, "rnX", { w = 238, lblW = 90 })
C.rnY      = NewSlider(t7, "posY", -450, 450, 2, 330, -64, "rnY", { w = 238, lblW = 90 })
Hint(t7, "cpPosHint", 330, -94, 238)
do
    local cdItems = {
        { id = "fill",  key = "rcd_fill",  name = "Bottom to top" },
        { id = "clock", key = "rcd_clock", name = "Clockwise" },
    }
    local styleItems = {
        { id = "retail", key = "rst_retail", name = "Retail" },
        { id = "icons",  key = "rst_icons",  name = "Classic" },
    }
    C.rnStyle = NewDropdown(t7, "rnStyle", 0, -138, 262, styleItems, "format", function(item)
        GleamDB.rnStyle = item.id; RN.Reset(); UpdateBars()
    end, function(d) d.valTxt:SetText(GetFormatLabel(FindByName(styleItems, GleamDB.rnStyle or "retail"))) end)
    C.rnCdStyle = NewDropdown(t7, "rnCdStyle", 0, -196, 262, cdItems, "format", function(item)
        GleamDB.rnCdStyle = item.id; UpdateBars()
    end, function(d) d.valTxt:SetText(GetFormatLabel(FindByName(cdItems, GleamDB.rnCdStyle or "clock"))) end)
end
Hint(t7, "runesHint", 330, -138, 238)
Hint(t7, "dimHint", 0, -254, 300)

-- ---------------------------------------------------------------------------
--  TAB 5  Procs
-- ---------------------------------------------------------------------------
local t5 = tabFrames[5]
local box = CreateFrame("Frame", nil, t5); box:SetPoint("TOPLEFT", 0, 0); box:SetSize(568, 66)
local idLbl = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); idLbl:SetPoint("TOPLEFT", 0, 0); idLbl:SetTextColor(0.62, 0.64, 0.70); AddLabel(idLbl, "spellIdOrName")
local prevIcon = box:CreateTexture(nil, "ARTWORK"); prevIcon:SetSize(24, 24); prevIcon:SetPoint("TOPLEFT", 0, -20)
prevIcon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
local eb = NewEdit(box, 330, 24); eb:SetPoint("LEFT", prevIcon, "RIGHT", 8, 0)
local prevName = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
prevName:SetPoint("TOPLEFT", prevIcon, "BOTTOMLEFT", 0, -5)

local function RefreshSpellPreview()
    local txt = eb:GetText() or ""
    local num = tonumber(txt)
    if num then
        local name, _, icon = GetSpellInfo(num)
        if name then
            prevIcon:SetTexture(icon)
            prevName:SetText("|cff00ff00" .. T("foundSpell") .. "|r " .. num .. " (" .. name .. ")")
            return
        end
    end
    prevIcon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    prevName:SetText(txt ~= "" and (T("namePrefix") .. txt) or ("|cff888888" .. T("enterSpellHint") .. "|r"))
end
eb:SetScript("OnTextChanged", RefreshSpellPreview)

local procRows = {}
local function RefreshProcList()
    local list = (GleamDB and GleamDB.procs) or {}
    for i = 1, 8 do
        local row, item = procRows[i], list[i]
        if item then
            row:Show()
            local num = tonumber(item.query)
            local sName, _, sIcon
            if num then sName, _, sIcon = GetSpellInfo(num) end
            row.icon:SetTexture(sIcon or "Interface\\Icons\\INV_Misc_QuestionMark")
            row.txt:SetText(i .. ". " .. (sName and (num .. " (" .. sName .. ")") or item.query))
            local r, g, b = ProcColor(GleamDB, item)
            Flat(row.sw.tex, r, g, b, 1)
            if item.color then Flat(row.sw.edge, ACC[1], ACC[2], ACC[3], 1) else Flat(row.sw.edge, 0.34, 0.35, 0.40, 1) end
            if item.enabled ~= false then row.en.mark:Show(); row.txt:SetTextColor(0.9, 0.91, 0.94)
            else row.en.mark:Hide(); row.txt:SetTextColor(0.45, 0.46, 0.5) end
            row.up:SetAlpha(i > 1 and 1 or 0.3); row.dn:SetAlpha(list[i + 1] and 1 or 0.3)
        else
            row:Hide()
        end
    end
end

local function AddProc()
    local q = strtrim(eb:GetText() or "")
    if q == "" then return end
    GleamDB.procs = GleamDB.procs or {}
    if #GleamDB.procs < 8 then
        table.insert(GleamDB.procs, { query = q, enabled = true })
        eb:SetText(""); eb:ClearFocus()
        RefreshProcList(); UpdateBars()
    end
end
NewButton(box, "addProc", 120, 24, AddProc):SetPoint("LEFT", eb, "RIGHT", 10, 0)
eb:SetScript("OnEnterPressed", AddProc)

Header(t5, "trackedProcs", 0, -84)
Hint(t5, "procListHint", 230, -84, 338)

local function SwapProc(a, b)
    local l = GleamDB.procs
    if l[a] and l[b] then l[a], l[b] = l[b], l[a]; RefreshProcList(); UpdateBars() end
end

local function PickProcColor(i)
    local entry = GleamDB.procs[i]; if not entry then return end
    local r, g, b = ProcColor(GleamDB, entry)
    local prev = entry.color and { entry.color[1], entry.color[2], entry.color[3] } or nil
    ColorPickerFrame.hasOpacity = false; ColorPickerFrame.opacityFunc = nil
    ColorPickerFrame.func = function()
        local nr, ng, nb = ColorPickerFrame:GetColorRGB()
        entry.color = { nr, ng, nb }; RefreshProcList(); UpdateBars()
    end
    ColorPickerFrame.cancelFunc = function() entry.color = prev; RefreshProcList(); UpdateBars() end
    ColorPickerFrame.previousValues = { r = r, g = g, b = b }
    ColorPickerFrame:SetColorRGB(r, g, b); ColorPickerFrame:Show()
end

for i = 1, 8 do
    local row = CreateFrame("Frame", nil, t5)
    row:SetSize(568, 22); row:SetPoint("TOPLEFT", 0, -102 - (i - 1) * 24)
    local rBg = row:CreateTexture(nil, "BACKGROUND"); rBg:SetAllPoints(); Flat(rBg, 0.11, 0.11, 0.12, 1)
    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(18, 18); row.icon:SetPoint("LEFT", 5, 0)
    row.txt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); row.txt:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
    row.txt:SetWidth(300); row.txt:SetJustifyH("LEFT")
    local del = NewButton(row, "deleteBtn", 72, 18, function()
        table.remove(GleamDB.procs, i); RefreshProcList(); UpdateBars()
    end)
    del:SetPoint("RIGHT", -4, 0)
    row.dn = NewButton(row, nil, 20, 18, function() SwapProc(i, i + 1) end); row.dn.label:SetText("v"); row.dn:SetPoint("RIGHT", del, "LEFT", -6, 0)
    row.up = NewButton(row, nil, 20, 18, function() SwapProc(i, i - 1) end); row.up.label:SetText("^"); row.up:SetPoint("RIGHT", row.dn, "LEFT", -2, 0)
    -- colour swatch (left click = pick, right click = back to the default colour)
    local sw = CreateFrame("Button", nil, row); sw:SetSize(18, 18); sw:SetPoint("RIGHT", row.up, "LEFT", -12, 0)
    sw.edge = sw:CreateTexture(nil, "BACKGROUND"); sw.edge:SetPoint("TOPLEFT", -PX, PX); sw.edge:SetPoint("BOTTOMRIGHT", PX, -PX)
    sw.tex = sw:CreateTexture(nil, "ARTWORK"); sw.tex:SetAllPoints()
    sw:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    sw:SetScript("OnClick", function(self, btn)
        if btn == "RightButton" then
            if GleamDB.procs[i] then GleamDB.procs[i].color = nil; RefreshProcList(); UpdateBars() end
        else
            PickProcColor(i)
        end
    end)
    row.sw = sw
    -- on / off
    local en = CreateFrame("Button", nil, row); en:SetSize(16 * PX, 16 * PX); en:SetPoint("RIGHT", sw, "LEFT", -12, 0)
    local eb1 = en:CreateTexture(nil, "BACKGROUND"); eb1:SetAllPoints(); Flat(eb1, 0.36, 0.37, 0.40, 1)
    local eb2 = en:CreateTexture(nil, "BORDER"); eb2:SetPoint("TOPLEFT", PX, -PX); eb2:SetPoint("BOTTOMRIGHT", -PX, PX); Flat(eb2, 0.10, 0.10, 0.11, 1)
    en.mark = en:CreateTexture(nil, "ARTWORK"); en.mark:SetPoint("CENTER", 0, 0); en.mark:SetSize(8 * PX, 8 * PX); Flat(en.mark, ACC[1], ACC[2], ACC[3], 1)
    en:SetScript("OnClick", function()
        local e = GleamDB.procs[i]
        if e then e.enabled = not (e.enabled ~= false); RefreshProcList(); UpdateBars() end
    end)
    row.en = en
    row:Hide(); procRows[i] = row
end
controls[#controls + 1] = { Sync = function() RefreshProcList(); RefreshSpellPreview() end }

-- ---------------------------------------------------------------------------
--  TAB 6  Profiles  (style code export / import)
-- ---------------------------------------------------------------------------
local STYLE_KEYS = {}
for _, k in ipairs(SKIN_KEYS) do STYLE_KEYS[#STYLE_KEYS + 1] = k end
for _, k in ipairs({ "skin", "secondBar", "scale", "hideHp", "hidePp", "width", "font", "fontSize", "alpha", "hpOnTop", "useClassColor", "autoPowerColor",
    "textFormat", "hpR", "hpG", "hpB", "ppR", "ppG", "ppB", "procGap", "procY", "showProcTimer",
    "procMode", "procGrow", "procShape", "procBarH", "procRowH", "procR", "procG", "procB", "procShowName", "procShowInactive", "procBorder", "procFlash", "procBarW", "procX", "procAlpha", "procCorners", "procBrdR", "procBrdG", "procBrdB",
    "pp2Auto", "pp2R", "pp2G", "pp2B",
    "cpEnable", "cpSize", "cpGap", "cpX", "cpY", "cpAlpha", "cpActiveScale", "cpUseCustomColor", "cpR", "cpG", "cpB",
    "cpAnimEnable", "cpStyle",
    "rnEnable", "rnSize", "rnGap", "rnX", "rnY", "rnAlpha", "rnAnim", "rnCdStyle", "rnStyle" }) do STYLE_KEYS[#STYLE_KEYS + 1] = k end
local COLOR_KEY = { hpR = 1, hpG = 1, hpB = 1, ppR = 1, ppG = 1, ppB = 1, cpR = 1, cpG = 1, cpB = 1, procR = 1, procG = 1, procB = 1, procBrdR = 1, procBrdG = 1, procBrdB = 1, pp2R = 1, pp2G = 1, pp2B = 1 }

local function Enc(s) return (string.gsub(s, "[^%w%.%-_ ()]", function(c) return string.format("%%%02X", string.byte(c)) end)) end
local function Dec(s) return (string.gsub(s, "%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)) end

local function ExportStyle()
    local parts = {}
    for _, k in ipairs(STYLE_KEYS) do
        local v = GleamDB[k]
        if type(v) == "boolean" then parts[#parts + 1] = k .. "=b" .. (v and 1 or 0)
        elseif type(v) == "number" then parts[#parts + 1] = k .. "=n" .. string.format("%.4g", v)
        elseif type(v) == "string" then parts[#parts + 1] = k .. "=s" .. Enc(v) end
    end
    return "GLEAM1:" .. table.concat(parts, ";")
end

local function ValidValue(k, v)
    if type(v) ~= type(defaults[k]) then return nil end
    if type(v) == "number" then
        if COLOR_KEY[k] then return math.max(0, math.min(1, v)) end
        local r = RANGE[k]
        if r then return math.max(r[1], math.min(r[2], v)) end
        return v
    end
    if k == "border" and FindByName(borders, v).id ~= v then return nil end
    if k == "textFormat" and FindByName(textFormats, v).id ~= v then return nil end
    if k == "cpStyle" and FindByName(CP_STYLE_LIST, v).id ~= v then return nil end
    if k == "stackPos" and v ~= "topleft" and v ~= "bottomright" and v ~= "topright" and v ~= "bottomleft" and v ~= "center" then return nil end
    if k == "rnCdStyle" and v ~= "fill" and v ~= "clock" then return nil end
    if k == "rnStyle" and v ~= "retail" and v ~= "icons" then return nil end
    if k == "procShape" and v ~= "square" and v ~= "rect" then return nil end
    if k == "procCorners" and v ~= "sharp" and v ~= "round" then return nil end
    if k == "procMode" and v ~= "icons" and v ~= "iconbar" and v ~= "bars" then return nil end
    if k == "procGrow" and v ~= "right" and v ~= "left" and v ~= "center" then return nil end
    if k == "skin" then
        if v == "dragonflight" or v == "tww" or v == "legion" then return "custom" end   -- removed presets
        if v == "midnight" then return "custom" end   -- Retail preset was removed
        if v ~= "custom" and v ~= "aurora" and v ~= "carbon" then return nil end
    end
    if k == "tex" or k == "font" then
        local list = (k == "tex") and textures or fonts
        if FindByName(list, v).name ~= v then return nil end
    end
    return v
end

local function ImportStyle(str)
    str = strtrim(str or "")
    local head = string.sub(str, 1, 7)
    if head ~= "GLEAM1:" then return false end
    local allowed = {}
    for _, k in ipairs(STYLE_KEYS) do allowed[k] = true end
    local n = 0
    for pair in string.gmatch(string.sub(str, 8), "[^;]+") do
        local k, t, v = string.match(pair, "^([%w_]+)=(%a)(.*)$")
        if k and allowed[k] then
            local val
            if t == "b" then val = (v == "1") elseif t == "n" then val = tonumber(v) elseif t == "s" then val = Dec(v) end
            if val ~= nil then
                val = ValidValue(k, val)
                if val ~= nil then GleamDB[k] = val; n = n + 1 end
            end
        end
    end
    if n == 0 then return false end
    SyncUI(); CpRestyle(); UpdateBars()
    return true
end

local t6 = tabFrames[6]
Header(t6, "profilesTitle", 0, 0)
Hint(t6, "profilesText", 0, -20, 568)
local exLbl = t6:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); exLbl:SetPoint("TOPLEFT", 0, -66); exLbl:SetTextColor(0.78, 0.80, 0.84); AddLabel(exLbl, "exportLabel")
local exBox = NewEdit(t6, 568, 24); exBox:SetPoint("TOPLEFT", 0, -86)
local function FillExport() exBox:SetText(ExportStyle()); exBox:SetCursorPosition(0) end
exBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
exBox:SetScript("OnChar", function(self) FillExport(); self:HighlightText() end)
t6:SetScript("OnShow", FillExport)
local imLbl = t6:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); imLbl:SetPoint("TOPLEFT", 0, -132); imLbl:SetTextColor(0.78, 0.80, 0.84); AddLabel(imLbl, "importLabel")
local imBox = NewEdit(t6, 430, 24); imBox:SetPoint("TOPLEFT", 0, -152)
local imStatus = t6:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); imStatus:SetPoint("TOPLEFT", 0, -186)
local function DoImport()
    if ImportStyle(imBox:GetText()) then
        imStatus:SetText("|cff55dd55" .. T("importOk") .. "|r"); imBox:SetText(""); imBox:ClearFocus(); FillExport()
    else
        imStatus:SetText("|cffff6655" .. T("importBad") .. "|r")
    end
end
imBox:SetScript("OnEnterPressed", DoImport)
NewButton(t6, "importBtn", 128, 24, DoImport):SetPoint("LEFT", imBox, "RIGHT", 10, 0)
C.loginMsg = NewCheck(t6, "loginMsg", 0, -196, "loginMsg", { w = 330 })
Hint(t6, "profilesSoon", 0, -240, 400)

-- ---------------------------------------------------------------------------
--  footer buttons
-- ---------------------------------------------------------------------------
local TAB_RESET = {
    [1] = { "skin", "width", "scale", "x", "y", unpack(SKIN_KEYS) },
    [2] = { "font", "hpOnTop", "useClassColor", "autoPowerColor", "displayMode", "textFormat", "secondBar", "hideHp", "hidePp",
            "hpR", "hpG", "hpB", "ppR", "ppG", "ppB", "tex", "border", "showHpText", "showPpText", "showPp2Text", "pp2Height",
            "pp2Auto", "pp2R", "pp2G", "pp2B" },
    [3] = { "procSize", "procGap", "procY", "showProcTimer", "stackPos", "procMode", "procGrow", "procBarH", "procRowH",
            "procR", "procG", "procB", "procShowName", "procShowInactive", "procBorder", "procFlash", "procBarW", "procX", "procShape", "procAlpha", "procCorners", "procBrdR", "procBrdG", "procBrdB" },
    [4] = { "cpEnable", "cpSize", "cpGap", "cpX", "cpY", "cpAlpha", "cpActiveScale", "cpUseCustomColor", "cpR", "cpG", "cpB",
            "cpAnimEnable", "cpStyle" },
    [7] = { "rnEnable", "rnSize", "rnGap", "rnX", "rnY", "rnAlpha", "rnAnim", "rnCdStyle", "rnStyle" },
}
resetBtn:SetScript("OnClick", function()
    local keys = TAB_RESET[curTab]
    if not keys then return end
    for _, k in ipairs(keys) do GleamDB[k] = defaults[k] end
    GleamDB.skin = DetectSkin()
    SyncUI(); CpRestyle(); UpdateBars()
end)
exportBtn:SetScript("OnClick", function() SelectTab(6); FillExport(); exBox:SetFocus() end)

-- ---------------------------------------------------------------------------
--  options that do not apply to the current choice are greyed out
-- ---------------------------------------------------------------------------
local function En(c, on)
    if not c then return end
    on = on and true or false
    if c._en == on then return end
    c._en = on
    c:SetAlpha(on and 1 or 0.35)
    c:EnableMouse(on)
    if c.slider then c.slider:EnableMouse(on); c.slider:EnableMouseWheel(on) end
    if c.lbl then c.lbl:SetAlpha(on and 1 or 0.35) end       -- dropdown captions live outside the button
end

local function RefreshEnabled()
    local db = GleamDB; if not db then return end
    local mode = db.procMode or "icons"
    local barsMode, iconbar = (mode == "bars"), (mode == "iconbar")
    En(C.procShape, not barsMode); En(C.procSize, not barsMode); En(C.procGrow, not barsMode); En(C.procBarH, iconbar)
    En(C.procRowH, barsMode); En(C.procBarW, barsMode); En(C.procName, barsMode); En(C.procCol, iconbar or barsMode)
    local txt = db.showHpText or db.showPpText or (db.secondBar and db.showPp2Text)
    En(C.fontSize, txt); En(C.font, txt); En(C.format, txt)
    for _, k in ipairs({ "pp2H", "pp2Nums", "pp2Auto" }) do En(C[k], db.secondBar) end
    En(C.pp2Col, db.secondBar and db.pp2Auto == false)
    En(C.hpCol, not db.useClassColor); En(C.ppCol, not db.autoPowerColor)
    local cp = db.cpEnable ~= false
    for _, k in ipairs({ "cpAnim", "cpSize", "cpGap", "cpOrb", "cpAlpha", "cpX", "cpY", "cpStyle", "cpCustom" }) do En(C[k], cp) end
    En(C.cpCol, cp and db.cpUseCustomColor)
    local rn = db.rnEnable ~= false
    for _, k in ipairs({ "rnAnim", "rnStyle", "rnCdStyle", "rnSize", "rnGap", "rnAlpha", "rnX", "rnY" }) do En(C[k], rn) end
    En(C.spark, not db.hidePp)
    En(C.procBrdCol, db.procBorder ~= false)
end

local enAcc = 0
win:SetScript("OnUpdate", function(_, el)
    enAcc = enAcc + el
    if enAcc > 0.15 then enAcc = 0; RefreshEnabled() end
end)

-- ---------------------------------------------------------------------------
--  sync / texts
-- ---------------------------------------------------------------------------
SyncUI = function()
    if not GleamDB then return end
    isSyncing = true
    for _, c in ipairs(controls) do if c.Sync then c:Sync() end end
    RefreshAllTexts()
    RefreshCards()
    isSyncing = false
    RefreshEnabled()
    MMApply()
    ApplyLayout()
end

-- ---------------------------------------------------------------------------
--  preview docking + "move on screen" mode
-- ---------------------------------------------------------------------------
local function EnterPreview()
    previewActive = true; previewDock = pv
    RaiseTo(win:GetFrameLevel() + 12, "HIGH")
    f:EnableMouse(false); dragLabel:Hide()
    hideTimer = 4
    ApplyLayout(); UpdateBars()
end

local function LeavePreview()
    previewActive = false; previewDock = nil
    RaiseTo(F_LEVEL, F_STRATA)
    f:EnableMouse(false); dragLabel:Hide()
    if openMenu then openMenu:Hide() end
    hideTimer = 0
    ApplyLayout(); UpdateBars()
end

local moveBar = CreateFrame("Frame", "GleamMoveBar", UIParent)
moveBar:SetSize(380, 50); moveBar:SetPoint("TOP", UIParent, "TOP", 0, -90)
moveBar:SetFrameStrata("FULLSCREEN_DIALOG"); moveBar:Hide()
do
    local b = moveBar:CreateTexture(nil, "BACKGROUND"); b:SetAllPoints(); Flat(b, 0.25, 0.25, 0.28, 1)
    local g = moveBar:CreateTexture(nil, "BORDER"); g:SetPoint("TOPLEFT", PX, -PX); g:SetPoint("BOTTOMRIGHT", -PX, PX); Flat(g, 0.085, 0.085, 0.09, 0.97)
end
local moveTxt = moveBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
moveTxt:SetPoint("LEFT", 14, 0); moveTxt:SetWidth(230); moveTxt:SetJustifyH("LEFT"); AddLabel(moveTxt, "moveHint")
local ExitMove
NewButton(moveBar, "moveDone", 90, 26, function() ExitMove() end):SetPoint("RIGHT", -12, 0)

local function EnterMove()
    moveMode = true; previewDock = nil
    RaiseTo(F_LEVEL, F_STRATA)
    f:EnableMouse(true); dragLabel:Show()
    win:Hide()
    moveBar:Show()
    hideTimer = 4
    ApplyLayout(); UpdateBars()
end
ExitMove = function()
    moveMode = false
    moveBar:Hide()
    f:EnableMouse(false); dragLabel:Hide()
    win:Show()
end
moveBtn:SetScript("OnClick", EnterMove)
moveBar:SetScript("OnHide", function() if moveMode then ExitMove() end end)

win:SetScript("OnShow", function()
    SyncUI()
    SelectTab(curTab)
    EnterPreview()
end)
win:SetScript("OnHide", function()
    if moveMode then return end
    LeavePreview()
end)
table.insert(UISpecialFrames, "GleamConfig")
table.insert(UISpecialFrames, "GleamMoveBar")

f:SetScript("OnDragStart", function(self) self:StartMoving() end)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local cx, cy = self:GetCenter(); local ux, uy = UIParent:GetCenter()
    local sc = self:GetScale() or 1
    GleamDB.x = math.floor(cx * sc - ux); GleamDB.y = math.floor(cy * sc - uy)
    ApplyLayout()
end)


-- ---------------------------------------------------------------------------
--  minimap button (click = settings, drag = move around the minimap)
-- ---------------------------------------------------------------------------
if Minimap then
    local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
    -- built like a LibDBIcon button (name, .icon, background + tracking border) so button-collector addons recognise it
    local mmBtn = CreateFrame("Button", "LibDBIcon10_Gleam", Minimap)
    mmBtn:SetSize(31, 31); mmBtn:SetFrameStrata("MEDIUM"); mmBtn:SetFrameLevel(8)
    mmBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp"); mmBtn:RegisterForDrag("LeftButton")
    mmBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local bg = mmBtn:CreateTexture(nil, "BACKGROUND"); bg:SetSize(20, 20); bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background"); bg:SetPoint("TOPLEFT", 7, -5)
    mmBtn.icon = mmBtn:CreateTexture(nil, "ARTWORK"); mmBtn.icon:SetSize(20, 20); mmBtn.icon:SetPoint("TOPLEFT", 7, -5)
    mmBtn.icon:SetTexture(MEDIA .. "gleam_logo.tga")      -- two bars with a glint (own art, needs a full game restart the first time)
    local ov = mmBtn:CreateTexture(nil, "OVERLAY"); ov:SetSize(53, 53); ov:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder"); ov:SetPoint("TOPLEFT", 0, 0)

    local function MMPlace()
        local a = math.rad((GleamDB and GleamDB.minimapAngle) or 200)
        local r = 80
        local x, y = math.cos(a) * r, math.sin(a) * r
        if GetMinimapShape and GetMinimapShape() == "SQUARE" then
            local h = (Minimap:GetWidth() / 2) + 5
            x = math.max(-h, math.min(h, x * 1.414)); y = math.max(-h, math.min(h, y * 1.414))
        end
        mmBtn:ClearAllPoints(); mmBtn:SetPoint("CENTER", Minimap, "CENTER", x, y)
    end
    MMApply = function()
        if GleamDB and GleamDB.minimapShow == false then mmBtn:Hide() else MMPlace(); mmBtn:Show() end
    end
    mmBtn:SetScript("OnClick", function()
        if moveMode then ExitMove() elseif win:IsShown() then win:Hide() else win:Show() end
    end)
    mmBtn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local px, py = GetCursorPosition()
            local sc = Minimap:GetEffectiveScale()
            GleamDB.minimapAngle = math.deg(atan2(py / sc - my, px / sc - mx)) % 360
            MMPlace()
        end)
    end)
    mmBtn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    mmBtn:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine("Gleam " .. VERSION, 1, 0.82, 0)
            GameTooltip:AddLine(T("mmHint"), 1, 1, 1)
            GameTooltip:Show()
        end
    end)
    mmBtn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
end

-- ---------------------------------------------------------------------------
--  Interface Options entry: just a door to the real window
-- ---------------------------------------------------------------------------
local panel = CreateFrame("Frame", "GleamOptionsPanel", UIParent); panel.name = "Gleam"
panel:Hide()
do
    local pTitle = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    pTitle:SetPoint("TOPLEFT", 16, -16); pTitle:SetText("Gleam " .. VERSION)
end
local pHint = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
pHint:SetPoint("TOPLEFT", 16, -48); pHint:SetWidth(420); pHint:SetJustifyH("LEFT"); AddLabel(pHint, "optionsHint")
NewButton(panel, "openSettings", 180, 28, function()
    if InterfaceOptionsFrame then InterfaceOptionsFrame:Hide() end
    if HideUIPanel and GameMenuFrame then pcall(HideUIPanel, GameMenuFrame) end
    win:Show()
end):SetPoint("TOPLEFT", 16, -96)

if InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
elseif Settings and Settings.RegisterCanvasLayoutCategory then
    local cat = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(cat); panel.settingsCategory = cat
end

-- title inside the window (small, left of the tabs would not fit) -> version in the footer
local verTxt = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
verTxt:SetPoint("LEFT", langBtn, "RIGHT", 12, 0); verTxt:SetTextColor(0.35, 0.36, 0.4); verTxt:SetText("Gleam " .. VERSION)

-- "buy the author a coffee": a quiet button in the footer; an addon cannot open a browser, so the
-- link is shown in a small window, selected and ready to copy (Ctrl+C)
do
    local DONATE_URL = "https://ko-fi.com/razered"
    local coffee = CreateFrame("Frame", "GleamCoffee", UIParent)
    coffee:SetSize(540, 224); coffee:SetPoint("CENTER", win, "CENTER", 0, 20)
    coffee:SetFrameStrata("FULLSCREEN_DIALOG"); coffee:EnableMouse(true); coffee:Hide()
    local cb = coffee:CreateTexture(nil, "BACKGROUND"); cb:SetAllPoints(); Flat(cb, 0.30, 0.32, 0.38, 1)
    local cg = coffee:CreateTexture(nil, "BORDER"); cg:SetPoint("TOPLEFT", BT, -BT); cg:SetPoint("BOTTOMRIGHT", -BT, BT); Flat(cg, 0.085, 0.085, 0.09, 1)

    local title = coffee:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 24, -22); title:SetTextColor(0.90, 0.78, 0.55); AddLabel(title, "coffeeTitle")
    local body = coffee:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    body:SetPoint("TOPLEFT", 24, -56); body:SetWidth(492); body:SetJustifyH("LEFT"); body:SetJustifyV("TOP")
    body:SetTextColor(0.80, 0.82, 0.88); AddLabel(body, "coffeeText")

    local eb = NewEdit(coffee, 492, 32)
    eb:SetFontObject(GameFontHighlight); eb:SetTextInsets(10, 10, 0, 0)
    eb:SetPoint("TOPLEFT", 24, -126)
    eb:SetScript("OnEscapePressed", function() coffee:Hide() end)
    eb:SetScript("OnTextChanged", function(self)   -- read-only: any edit snaps back to the link
        if self:GetText() ~= DONATE_URL then self:SetText(DONATE_URL); self:HighlightText() end
    end)
    eb:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    coffee:SetScript("OnShow", function()
        eb:SetText(DONATE_URL); eb:SetFocus(); eb:HighlightText()
    end)

    local close = NewButton(coffee, "coffeeClose", 120, 28, function() coffee:Hide() end)
    close:SetPoint("BOTTOMRIGHT", -24, 20)
    table.insert(UISpecialFrames, "GleamCoffee")

    -- footer chip: a small warm outlined pill - visible, but quieter than the real buttons
    local btn = CreateFrame("Button", nil, win)
    btn:SetHeight(22)
    btn.labelKey = "coffeeBtn"
    local cBrd = btn:CreateTexture(nil, "BACKGROUND"); cBrd:SetAllPoints(); Flat(cBrd, 0.52, 0.42, 0.26, 1)
    local cBg = btn:CreateTexture(nil, "BORDER"); cBg:SetPoint("TOPLEFT", BT, -BT); cBg:SetPoint("BOTTOMRIGHT", -BT, BT); Flat(cBg, 0.16, 0.13, 0.09, 1)
    btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.label:SetPoint("CENTER", 0, 0); btn.label:SetTextColor(0.90, 0.78, 0.55)
    btn.RefreshLabel = function(self) self.label:SetText(T(self.labelKey)); self:SetWidth(math.floor(self.label:GetStringWidth()) + 28) end
    btn:RefreshLabel()
    btn:SetPoint("TOP", resetBtn, "BOTTOMRIGHT", -2, -5)   -- centred under the Reset / Export pair (reset's right edge is 2 px right of the pair's centre)
    btn:SetScript("OnEnter", function() Flat(cBrd, 0.78, 0.64, 0.38, 1); Flat(cBg, 0.24, 0.19, 0.11, 1); btn.label:SetTextColor(1, 0.90, 0.68) end)
    btn:SetScript("OnLeave", function() Flat(cBrd, 0.52, 0.42, 0.26, 1); Flat(cBg, 0.16, 0.13, 0.09, 1); btn.label:SetTextColor(0.90, 0.78, 0.55) end)
    btn:SetScript("OnClick", function()
        if coffee:IsShown() then coffee:Hide() else coffee:Show() end
    end)
    controls[#controls + 1] = btn   -- gets RefreshLabel on language change like the other buttons
    btn:SetFrameLevel(win:GetFrameLevel() + 6)
    win:HookScript("OnHide", function() coffee:Hide() end)
end

-- ---------------------------------------------------------------------------
--  events
-- ---------------------------------------------------------------------------
local events = {
    "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "UNIT_AURA",
    "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER", "UNIT_MAXPOWER", "UNIT_POWER_UPDATE",
    "UNIT_RUNIC_POWER", "UNIT_MAXRUNIC_POWER", "UNIT_RAGE", "UNIT_ENERGY", "UNIT_MANA", "UNIT_DISPLAYPOWER",
    "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UNIT_COMBO_POINTS", "PLAYER_TARGET_CHANGED", "PLAYER_LOGIN",
}
for _, ev in ipairs(events) do pcall(function() f:RegisterEvent(ev) end) end

f:SetScript("OnEvent", function(_, event, arg1)
    if string.sub(event, 1, 5) == "UNIT_" and arg1 ~= "player" then return end   -- party / raid / target updates are irrelevant here
    if event == "ADDON_LOADED" and arg1 == "Gleam" then
        GleamDB = GleamDB or {}
        local sk = GleamDB.skin
        if sk ~= nil and sk ~= "aurora" and sk ~= "carbon" and sk ~= "custom" then GleamDB.skin = "custom" end   -- unknown style name: keep the saved values
        if GleamDB.lang == nil then
            GleamDB.lang = (GetLocale and GetLocale() == "ruRU") and "ru" or "en"
        end
        for k, v in pairs(defaults) do
            if GleamDB[k] == nil then GleamDB[k] = (type(v) == "table") and {} or v end
        end
        SyncUI(); ApplyLayout()
        inCombat = IsActiveCombat()
        hideTimer = 0
        targetAlpha = 0
        if not inCombat and not WantShown() then
            f:SetAlpha(0); f:Hide()
        end
    elseif event == "PLAYER_LOGIN" then
        -- one quiet line at login (can be switched off in Profiles)
        if GleamDB and GleamDB.loginMsg ~= false and DEFAULT_CHAT_FRAME then
            DEFAULT_CHAT_FRAME:AddMessage("|cff7aa6d9Gleam|r " .. VERSION .. " " .. T("loginLoaded") .. " " .. T("loginAuthor")
                .. " |cffffd100Razered|r. " .. T("loginHint") .. " |cff7aa6d9/gleam|r")
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        inCombat = IsActiveCombat()
        hideTimer = 0
        targetAlpha = inCombat and GetMaxAlpha() or 0
        ApplyLayout()
        if not previewActive and not inCombat and not WantShown() then
            f:SetAlpha(0); f:Hide()
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        inCombat = true; hideTimer = 4
    elseif event == "PLAYER_REGEN_ENABLED" then
        inCombat = false; hideTimer = 4
    end
    UpdateBars()
end)

SLASH_GLEAM1 = "/gleam"
SlashCmdList["GLEAM"] = function()
    if not GleamDB then return end
    if moveMode then ExitMove(); return end
    if win:IsShown() then win:Hide() else win:Show() end
end
