# CrystallUIBB

Современная модульная UI-библиотека для Roblox (Luau) без внешних зависимостей. Построена на чистом векторном интерфейсе, многослойной системе тем с живым переключением и плавных микро-анимациях через `TweenService`.

---

## Ключевые преимущества

- **Визуальная глубина и чистая геометрия:** чёткая иерархия слоёв (`Background` → `TopBar` → `Surface` → `SurfaceHover` → `Elevated` → `Muted`), сбалансированные отступы (`UIPadding`, `UIListLayout`), аккуратные скругления (`UICorner`) и тонкие обводки (`UIStroke`), реагирующие на наведение, нажатие и фокус.
- **Многотемность с живым переключением:** 6 встроенных палитр (4 базовые и 2 акцентные) и 3 профиля анимации. Смена палитры плавно перекрашивает все уже созданные окна, контролы, диалоги и уведомления, включая активные состояния `Hover`, `Pressed`, `Focused` и `Disabled`.
- **Контрастность уровня WCAG AA/AAA:** каждая палитра откалибрована по читаемости основного текста, подписей, акцентных и опасных кнопок.
- **Плавные микро-анимации без конфликтов:** встроенный `Animator` отслеживает активные твины по каждому свойству инстанса, исключая наложение анимаций при быстрых повторных кликах и наведениях.
- **Векторная графика вместо символов шрифта:** все иконки (кристалл, стрелки, крестик, плюс/минус, галочка, значки уровней) строятся из скруглённых примитивов и одинаково чётко выглядят на ПК и мобильных устройствах.
- **Готовые подсистемы из коробки:** 11 контролов, всплывающие списки и HSV-палитра поверх окна, очередь уведомлений, модальные диалоги, система предупреждений (`Before` / `Check` / `After`), система ключей (фиксированные ключи, кастомный валидатор, HTTP API) и сохранение конфигов в JSON.
- **Надёжное управление ресурсами:** единый `Maid` очищает соединения, потоки, инстансы и биндинги тем при уничтожении контрола, окна или всей библиотеки.

---

## Структура проекта

```text
Init.luau             Точка входа, загрузчик модулей, публичный API
src/ThemeEngine.luau  Палитры, профили анимации, Animator, биндинг тем
src/Core.luau         Окно, вкладки, секции, модальные диалоги, конфиги, Maid
src/Controls.luau     Все 11 контролов, всплывающие панели (Popup)
src/Notifications.luau Очередь всплывающих уведомлений
src/Warnings.luau     Предупреждения (Before / Check / After), журнал и хуки
src/KeySystem.luau    Окно проверки ключа (Keys, Validate, HTTP Api)
Example.luau          Полная демонстрация всех возможностей библиотеки
Tests.luau            Набор автоматических тестов публичного API
tests/                Мок Roblox API и раннер для headless-тестирования
```

---

## Установка и быстрый старт

### Подключение одной строкой

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/TerraKill765747646/CrystallUIBB/main/Init.luau"))()
```

### Параметры загрузки

При инициализации в загруженную функцию можно передать таблицу конфигурации (или строку URL):

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/TerraKill765747646/CrystallUIBB/main/Init.luau"))({
	Theme = { Palette = "Sapphire", Motion = "Minimal" },
})
```

| Параметр | Тип | Описание |
|---|---|---|
| `RepoUrl` | `string` | Базовый URL репозитория (по умолчанию `https://raw.githubusercontent.com/TerraKill765747646/CrystallUIBB/main/`). Слэш в конце добавляется автоматически. |
| `Theme` | `table` | Начальная тема `{ Palette = "...", Motion = "..." }`, применяется сразу после загрузки модулей. |
| `LocalPath` | `string` | Папка в workspace экзекьютора для чтения модулей через `readfile` без сетевых запросов. |
| `Loader` | `function(path) -> string` | Пользовательская функция загрузки исходников по пути вида `"src/Core"`. |

### Минимальный пример

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/TerraKill765747646/CrystallUIBB/main/Init.luau"))()

local Window = Library:CreateWindow({
	Name = "CrystallUIBB",
	Subtitle = "v" .. Library.Version,
	ToggleKey = "RightShift",
})

local MainTab = Window:CreateTab("Main")
local Combat = MainTab:CreateSection("Combat")

Combat:CreateToggle({
	Name = "Auto Farm",
	Flag = "autofarm",
	CurrentValue = false,
	Callback = function(value)
		print("Auto Farm:", value)
	end,
})

Combat:CreateSlider({
	Name = "WalkSpeed",
	Flag = "walkspeed",
	Range = { 16, 100 },
	Increment = 2,
	Suffix = "studs/s",
	CurrentValue = 16,
	Callback = function(value)
		print("WalkSpeed:", value)
	end,
})

Library:Notify({
	Title = "CrystallUIBB",
	Content = "Интерфейс успешно загружен.",
	Type = "Success",
})
```

Полный интерактивный пример со всеми компонентами находится в [`Example.luau`](Example.luau).

---

## Документация API

### Окно (`Library:CreateWindow`)

```lua
local Window = Library:CreateWindow({
	Name = "CrystallUIBB",             -- Заголовок окна
	Subtitle = "v2.0.0",               -- Подзаголовок (необязательно)
	Size = UDim2.fromOffset(580, 400), -- Начальный размер окна
	ToggleKey = "RightShift",          -- Имя KeyCode, Enum.KeyCode или false (без хоткея)
	Search = true,                     -- Поиск по вкладкам в сайдбаре (false скрывает поле)
	MobileButton = nil,                -- nil = авто на тач-устройствах, true/false = принудительно
	ToggleIcon = nil,                  -- Символ для плавающей кнопки (по умолчанию векторный ромб)
	Icon = nil,                        -- Символ слева от заголовка (nil = ромб, false = скрыть)
	Theme = { Palette = "Amethyst", Motion = "Minimal" },
})
```

Окно перетаскивается за верхнюю панель и автоматически ограничивается границами экрана.

| Метод | Описание |
|---|---|
| `Window:CreateTab(name, icon?)` | Создаёт вкладку. `icon` — необязательный строковый префикс. Первая вкладка активируется автоматически. |
| `Window:SelectTab(tab \| name \| index)` | Переключает активную вкладку по объекту, имени или индексу. Возвращает вкладку или `nil`. |
| `Window:Toggle(state?)` | Показывает или скрывает окно (без аргумента инвертирует состояние). |
| `Window:Minimize(state?)` | Сворачивает окно до заголовка или разворачивает обратно. |
| `Window:SetToggleKey(key)` | Меняет клавишу скрытия/показа. Невалидное имя или `nil` отключает хоткей. |
| `Window:SetMobileButton(bool)` | Показывает или скрывает плавающую кнопку переключения (при `true` создаёт её, если ранее не была создана). |
| `Window:Destroy()` | Уничтожает окно, очищает все подключения и удаляет его из `Library.Windows`. |

**Плавающая кнопка (`MobileButton`):** на сенсорных устройствах (или при `MobileButton = true`) отображается круглая кнопка с акцентной обводкой (`Window.ToggleButton`). Короткий тап открывает/скрывает окно, перетаскивание перемещает кнопку, а после отпускания она плавно примагничивается к ближайшему краю экрана и адаптируется к изменению разрешения.

---

### Вкладки и секции

```lua
local Tab = Window:CreateTab("Settings")
local Section = Tab:CreateSection("General", {
	Collapsible = true,
	Collapsed = false,
})

Section:SetTitle("Основные настройки")
Section:SetCollapsed(true)
Section:Destroy()
```

Контролы можно создавать как внутри секции (`Section:Create...`), так и напрямую на вкладке (`Tab:Create...`).

---

### Контролы

Все контролы разделяют единый базовый API:

- **Общие опции:** `Name` (подпись), `Flag` (ключ для конфигов и `Library:GetFlag`), `Callback` (выполняется в отдельном потоке с перехватом ошибок), `Locked` (начальная блокировка ввода).
- **Общие методы и поля:** `api:SetTitle(text)`, `api:SetVisible(bool)`, `api:SetLocked(bool)`, `api:Destroy()`, `api.Instance` (корневой `Frame`), `api.Flag`, `api.Locked`.
- У всех контролов со значением метод `api:Set(value, silent)` при `silent == true` обновляет состояние без вызова `Callback`.

#### Кнопка (`CreateButton`)

```lua
Section:CreateButton({
	Name = "Выполнить действие",
	Callback = function()
		print("Нажато")
	end,
})
```

#### Переключатель (`CreateToggle`)

```lua
local Toggle = Section:CreateToggle({
	Name = "Режим полёта",
	Flag = "fly",
	CurrentValue = false, -- также поддерживается Default
	Callback = function(enabled)
		print("Fly:", enabled)
	end,
})

Toggle:Set(true)
local state = Toggle:Get()
```

#### Слайдер (`CreateSlider`)

Поддерживает перетаскивание мышью/касанием (с автоматической блокировкой прокрутки страницы во время перетаскивания), ручной ввод числа в поле значения, округление до `Increment` и автоматическое выравнивание перевёрнутого `Range`.

```lua
local Slider = Section:CreateSlider({
	Name = "Скорость",
	Flag = "speed",
	Range = { 0, 100 },
	Increment = 5,
	Suffix = "%",
	CurrentValue = 50, -- также поддерживается Default
	Callback = function(value)
		print("Speed:", value)
	end,
})

Slider:Set(75)
local speed = Slider:Get()
```

#### Выпадающий список (`CreateDropdown`)

Открывается всплывающей панелью поверх окна (`api.Popup`), следует за строкой при скролле и перетаскивании окна, автоматически переворачивается вверх при нехватке места снизу и закрывается по клику вне панели, при смене вкладки или скрытии окна.

```lua
local Dropdown = Section:CreateDropdown({
	Name = "Режим",
	Flag = "mode",
	Options = { "Legit", "Semi", "Rage" },
	CurrentOption = "Legit", -- или таблица при Multi = true
	Multi = false,           -- также поддерживается MultipleOptions
	Search = true,           -- встроенный поиск по пунктам
	Callback = function(selected)
		print("Selected:", selected)
	end,
})

Dropdown:Set("Semi")
Dropdown:Refresh({ "Legit", "Custom" }, true) -- true сохраняет совпадающий выбор
Dropdown:SetOpen(true)
local current = Dropdown:Get()
```

#### Чек-лист (`CreateChecklist`)

```lua
local Checklist = Section:CreateChecklist({
	Name = "Элементы ESP",
	Flag = "esp_parts",
	Options = { "Boxes", "Names", "Tracers", "Health" },
	CurrentValue = { "Boxes", "Names" }, -- также поддерживается Default
	Callback = function(list)
		print("ESP:", table.concat(list, ", "))
	end,
})

Checklist:Set({ "Boxes", "Health" })
local selected = Checklist:Get() -- также доступен Checklist:GetSelected()
```

#### Выбор клавиши (`CreateKeybind`)

После клика по чипу переходит в режим ожидания клавиши (`...`). Нажатие `Escape` или `Backspace` сбрасывает привязку на `"None"`.

```lua
local Keybind = Section:CreateKeybind({
	Name = "Активация",
	Flag = "action_key",
	CurrentKeybind = "F", -- имя KeyCode или Enum.KeyCode
	Callback = function(keyCode)
		print("Нажата клавиша:", keyCode.Name)
	end,
	ChangedCallback = function(newKeyCode)
		print("Новая привязка:", newKeyCode and newKeyCode.Name or "None")
	end,
})

Keybind:Set("G")
local keyName = Keybind:Get() -- имя клавиши или "None"
```

#### Текстовое поле (`CreateInput`)

```lua
local Input = Section:CreateInput({
	Name = "Никнейм цели",
	Flag = "target_name",
	CurrentValue = "",
	PlaceholderText = "Введите имя...",
	RemoveTextAfterFocusLost = false,
	Callback = function(text, enterPressed)
		print("Input:", text, enterPressed)
	end,
})

Input:Set("Player1")
local value = Input:Get()
```

#### Палитра цветов (`CreateColorPicker`)

Отображает текущий HEX-код и образец цвета в строке; по клику открывает всплывающую панель с HSV-квадратом, полосой оттенка и полем ввода HEX (`#RRGGBB` или `#RGB`). В конфиги экспортируется как HEX-строка.

```lua
local Picker = Section:CreateColorPicker({
	Name = "Цвет подсветки",
	Flag = "highlight_color",
	CurrentValue = "#8056F2", -- Color3 или HEX-строка
	Callback = function(color3)
		print("Color:", color3)
	end,
})

Picker:Set(Color3.fromRGB(50, 204, 148))
local c3 = Picker:Get()
local hex = Picker:GetHex()
```

#### Метка, параграф и разделитель (`CreateLabel`, `CreateParagraph`, `CreateDivider`)

```lua
local Label = Section:CreateLabel("Длинный текст автоматически переносится по строкам.")
Label:Set("Обновлённый текст метки")

local Paragraph = Section:CreateParagraph({
	Title = "Справка",
	Content = "Описание блока с поддержкой переноса строк.",
})
Paragraph:Set({ Title = "Новый заголовок", Content = "Новый текст." })
-- или Paragraph:Set("Только новый текст")

Section:CreateDivider()
```

---

### Уведомления (`Library:Notify`)

Очередь отображает до `Library.Notifications.Max` карточек одновременно (по умолчанию `4`), остальные ждут освобождения слота.

```lua
local handle = Library:Notify({
	Title = "Обновление",
	Content = "Доступна новая конфигурация.",
	Type = "Info", -- Info | Success | Warning | Error (по умолчанию Accent)
	Duration = 5,  -- секунды; 0, false или math.huge — не закрывать автоматически
	Actions = {
		{ Name = "Применить", Callback = function() print("Applied") end },
		{ Name = "Позже" },
	},
})

-- Краткая форма:
Library:Notify("Готово!")

-- Программное закрытие:
handle:Close()
```

---

### Диалоги (`Library:Dialog`, `Library:Confirm`)

```lua
local modal = Library:Dialog({
	Title = "Сбросить настройки?",
	Content = "Все текущие параметры будут возвращены к значениям по умолчанию.",
	Level = "Warning", -- Info | Success | Warning | Danger
	Checkbox = "Больше не спрашивать",
	Buttons = {
		{ Name = "Отмена" },
		{ Name = "Подробнее", Keep = true, Callback = function() print("Info") end },
		{ Name = "Сбросить", Style = "Danger", Delay = 3, Callback = function() print("Reset") end },
	},
	OnClose = function() end,
})
-- Состояние чекбокса: modal.Checked
-- Программное нажатие кнопки: modal:Press("Сбросить")
-- Закрытие: modal:Close()
```

Блокирующий диалог подтверждения (вызывается из потока, который может уступать выполнение — например, из колбэка кнопки):

```lua
if Library:Confirm({
	Title = "Выгрузить интерфейс?",
	Content = "Окно и все активные подключения будут удалены.",
	Yes = "Выгрузить",
	No = "Отмена",
	Danger = true,
}) then
	Library:Destroy()
end
```

---

### Система предупреждений (`Warning`, `Library:Warn`, `Library:Guard`)

Опция `Warning` поддерживается в `CreateButton`, `CreateToggle`, `CreateDropdown` и `CreateChecklist`. Она срабатывает только при действиях пользователя в интерфейсе (`Set()` и `ImportConfig()` предупреждений не вызывают).

```lua
Section:CreateToggle({
	Name = "Опасная функция",
	Warning = {
		Id = "risky_feature",
		Mode = "Before", -- Before (по умолчанию) | Check | After
		Level = "Danger",
		Title = "Подтвердите действие",
		Content = "Использование этой опции может быть небезопасно.",
		Delay = 3,
		Remember = true, -- сохраняет выбор в CrystallUI/acknowledged.json
	},
	Callback = function(value)
		print("Risky:", value)
	end,
})
```

| Режим `Mode` | Поведение |
|---|---|
| `"Before"` | Запрашивает подтверждение диалогом до выполнения действия. |
| `"Check"` | Запускает `Check(ctx) -> ok, message` до действия; при `false` блокирует действие (если `Block ~= false`) и выводит причину. Выбирается автоматически, если передана функция `Check`. |
| `"After"` | Выполняет действие, затем показывает уведомление (`Display = "Toast"` или `"Dialog"`). |

Дополнительные поля правила: `Trigger` (`"Enable"`, `"Disable"`, `"Any"`, `"Select"`, `"Deselect"`), `When(ctx) -> boolean`, `Once`, `Remember`, `RememberText`, `Cooldown`, `Delay`, `Display` (`"Toast"` | `"Dialog"`), `Yes`, `No`, `Ok`, `Duration`, `Id`. Можно передать массив правил `Warning = { { ... }, { ... } }`.

Вспомогательные методы библиотеки:

```lua
Library:Warn({ Title = "Внимание", Content = "Разовое уведомление.", Level = "Info" })
local ran = Library:Guard({ Title = "Удалить?", Level = "Danger", Yes = "Удалить" }, function()
	-- выполнится после подтверждения
end, { Name = "delete_action" })

Library:SetWarnings(false) -- пропускает Before/After, но сохраняет блокирующие Check
local hook = Library:OnWarning(function(entry) print(entry.Decision, entry.Source) end)
local log = Library:GetWarningLog() -- копия последних 100 событий
Library.Warnings:ClearRemembered()  -- сбросить сохранённые "Don't ask again"
```

---

### Система ключей (`Library:KeySystem`, `Library:ForgetKey`)

```lua
local ok, key = Library:KeySystem({
	Title = "CrystallUIBB",
	Subtitle = "Введите ключ для продолжения.",
	Note = "Получить ключ можно по ссылке ниже.",
	Keys = { "KEY-1111", "KEY-2222" }, -- или Key = "ONE-KEY", CaseSensitive = true
	Validate = function(candidate)
		return candidate:sub(1, 4) == "PRO-", "Неверный формат ключа"
	end,
	Api = {
		Url = "https://example.com/api/verify?key={key}&hwid={hwid}",
		Method = "POST", -- по умолчанию GET, с Body — POST
		Headers = { Authorization = "Bearer token" },
		Body = { key = "{key}", hwid = "{hwid}" },
		Success = function(response)
			return response.Json and response.Json.valid == true, response.Json and response.Json.message
		end,
		Timeout = 10,
	},
	Links = { { Name = "Получить ключ", Url = "https://example.com/key" } },
	SaveKey = true,
	Id = "my_hub",
	MaxAttempts = 5,
	Cooldown = 1,
	Closable = true,
})

if not ok then
	return
end
```

Источники проверки можно комбинировать — они проверяются по порядку: `Key`/`Keys` → `Validate` → `Api`. При `Async = true` метод возвращает объект `handle` (`Finished`, `Ok`, `Key`, `Reason`, `Attempts`, `Modal`, `:Submit(text)`, `:Close()`). Удалить сохранённый ключ можно вызовом `Library:ForgetKey("my_hub")`.

---

### Флаги и конфигурация

```lua
local speed = Library:GetFlag("speed")

local json = Library:ExportConfig()      -- JSON-строка (включая __theme)
local tbl  = Library:ExportConfig(true)  -- Luau-таблица
local ok, err = Library:ImportConfig(json)

-- Сохранение на диск (при наличии файлового API экзекьютора, папка CrystallUI/configs/):
Library:SaveConfig("default")
Library:LoadConfig("default")
local list = Library:ListConfigs()
```

---

## Система тем

**CrystallUIBB** разделяет оформление на **палитры** (`Palettes`) и **профили анимации** (`Motions`). Все живые элементы интерфейса привязаны к движку тем через `Theme:Bind` и плавно перекрашиваются при переключении без пересоздания UI.

### Встроенные палитры

#### Базовые темы (4)

| Палитра | Характер и слои | Акцент | Профиль анимации по умолчанию |
|---|---|---|---|
| `Amethyst` *(по умолчанию)* | Глубокий тёмный обсидиан с фиолетовым подтоном и мягкой иерархией карточек | Благородный аметист | `Minimal` |
| `RoyalTopaz` | Тёмно-синяя имперская палитра с тёплым текстом слоновой кости | Матовое золото / топаз | `Brutal` |
| `Emerald` | Глубокий тёмно-хвойный фон с чистой мятной читаемостью | Сбалансированный изумруд | `Minimal` |
| `Quartz` | Светлая минеральная тема с белоснежными карточками поверх мягкого фона | Королевский индиго-фиолетовый | `Minimal` |

#### Акцентные темы (2)

| Палитра | Характер и слои | Акцент | Профиль анимации по умолчанию |
|---|---|---|---|
| `Ruby` | Глубокий графитово-гранатовый фон с тёплым жемчужным текстом | Бархатный рубиново-малиновый | `Minimal` |
| `Sapphire` | Ночной океанический сланец с прохладной стальной геометрией | Насыщенный сапфирово-кобальтовый | `Minimal` |

### Профили анимации (3)

| Профиль | Описание |
|---|---|
| `Minimal` | Плавные и быстрые переходы (`Quint` / `Quad`, `0.24s` / `0.13s`). По умолчанию для большинства тем. |
| `Brutal` | Энергичные пружинистые переходы с лёгким перелётом (`Back`, `0.18s` / `0.08s`). По умолчанию для `RoyalTopaz`. |
| `Instant` | Мгновенные переходы без длительности (`0s`) для максимальной отзывчивости. |

### Переключение и подписка на изменения

```lua
Library:SetPalette("RoyalTopaz")        -- меняет палитру и применяет её DefaultMotion
Library:SetPalette("RoyalTopaz", true)  -- меняет палитру, сохраняя текущий профиль анимации
Library:SetMotion("Minimal")            -- меняет только профиль анимации
Library:SetTheme({ Palette = "Sapphire", Motion = "Minimal" })

local palettes = Library.Theme:ListPalettes()
local motions  = Library.Theme:ListMotions()
local accent   = Library.Theme:Get("Accent")

local conn = Library.Theme:OnChanged(function(kind, name)
	print("Изменено:", kind, name) -- "Palette" | "Motion"
end)
conn:Disconnect()
```

### Создание собственных палитр и профилей

`RegisterPalette` наследует недостающие ключи от `Amethyst`, проверяет типы (`Color3`) и **автоматически рассчитывает** производные состояния (`TopBar`, `Muted`, `SurfaceHover`, `SurfaceActive`, `StrokeHover`, `AccentHover`, `AccentActive`, `DangerHover`, `DangerActive`, `Disabled`, `DisabledText`), если они не заданы явно:

```lua
Library:RegisterPalette("Rose", {
	Accent = Color3.fromRGB(224, 92, 160),
	AccentText = Color3.fromRGB(255, 252, 254),
	Elevated = Color3.fromRGB(48, 30, 48),
	DefaultMotion = "Minimal",
})
Library:SetPalette("Rose")

Library:RegisterMotion("Smooth", {
	Duration = 0.35,
	Fast = 0.18,
	Style = Enum.EasingStyle.Quint,
})
Library:SetMotion("Smooth")
```

**Все 23 цветовых токена палитры:**
- **Базовые (12):** `Background`, `Surface`, `Elevated`, `Stroke`, `Accent`, `AccentText`, `Text`, `SubText`, `Success`, `Warning`, `Error`, `Info` (+ необязательный `DefaultMotion`).
- **Слои и интерактивные состояния (11):** `TopBar`, `Muted`, `SurfaceHover`, `SurfaceActive`, `StrokeHover`, `AccentHover`, `AccentActive`, `DangerHover`, `DangerActive`, `Disabled`, `DisabledText`.

### Привязка пользовательских инстансов к теме

```lua
local Core = Library.Core
Core.New("Frame", {
	Theme = { BackgroundColor3 = "Surface" },
	Parent = container,
})
Core.New("TextLabel", {
	Theme = {
		TextColor3 = function(palette)
			return isActive and palette.Accent or palette.SubText
		end,
	},
	Parent = container,
})
```

Привязка автоматически удаляется при `Destroy()` инстанса.

---

## Жизненный цикл и тестирование

- `Library:Destroy()` закрывает все окна, модальные диалоги и уведомления, отключает все соединения, очищает флаги и биндинги тем.
- В игре тесты запускаются через публичный API:

```lua
local repo = "https://raw.githubusercontent.com/TerraKill765747646/CrystallUIBB/main/"
local Library = loadstring(game:HttpGet(repo .. "Init.luau"))()
loadstring(game:HttpGet(repo .. "Tests.luau"))()(Library)
```

- Для локального headless-прогона (требуются Python 3 и бинарник `luau` в `PATH`):

```bash
python3 tests/run.py
```

---

## Благодарности (Credits)

**CrystallUIBB** основан на архитектуре и оригинальной кодовой базе **[CrystallUI](https://github.com/TerraKill765747646/CrystallUI)** от **TerraKill765747646**. Все публичные методы, имена базовых палитр и структура конфигов сохранены для полной обратной совместимости с оригинальным проектом.
