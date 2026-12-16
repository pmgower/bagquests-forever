-- App: use cases and event wiring. Adapters and UI call in here; Domain never
-- calls out. Other addons (BagQuests_Alts) subscribe with BagQuests.OnRefresh.
local _, ns = ...

local App = {}
ns.App = App
_G.BagQuests = App

App.VERSION = "0.3.0"
local Domain = ns.Domain
App.Domain = Domain
local db
local listeners, commands = {}, {}

App.DEFAULTS = { errorPrompt = true, tracker = true, minimapPins = true, showLaterPins = true, locked = false,
  minimapButton = true, theme = "dusk", themeVersion = 2 }

function App.Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cffe0a040BagQuests|r " .. tostring(msg)) end

-- The last few module errors this session, for /bq feedback. Kept in memory
-- only, never saved.
App.errors = {}
function App.RecordError(msg)
  table.insert(App.errors, tostring(msg))
  local max = ns.Feedback and ns.Feedback.MAX_ERRORS or 5
  while #App.errors > max do table.remove(App.errors, 1) end
end

function App.Settings() return db.settings end
function App.DB() return db end

-- Modules add rows to the settings page: fn(addCheckbox) runs when it's built.
local settingsHooks = {}
function App.OnSettings(fn) table.insert(settingsHooks, fn) end
function App.SettingsHooks() return settingsHooks end

-- fn(snapshot, results, character) runs after every refresh.
function App.OnRefresh(fn) table.insert(listeners, fn) end

-- Lets modules add slash subcommands: App.RegisterCommand("alts", fn, "help text").
function App.RegisterCommand(name, fn, help) commands[name] = { fn = fn, help = help } end
function App.Commands() return commands end

local function plain(v)
  if v == nil then return nil end
  if issecretvalue and issecretvalue(v) then return nil end -- Forever can return secret strings
  if v == "" then return nil end
  return v
end

-- Forever names have two parts. There UnitName's second value is the
-- surname, not a realm (AllTheThings issue #2630), and the realm comes
-- from GetRealmName.
function App.Character()
  local first, second
  if UnitName then first, second = UnitName("player") end -- "a and f()" would drop the 2nd value
  local realm = GetRealmName and GetRealmName() or "?"
  local class
  if UnitClass then class = select(2, UnitClass("player")) end -- class token, e.g. "WARLOCK"
  return { name = plain(first) or "?", surname = plain(second), realm = realm, class = class }
end

---------------------------------------------------------------- use cases

-- Questlines the player chose to track (Settings: "Track: ..."; /bq track).
-- A line with trackedByDefault = false (the Darkmoon ticket bag) stays off
-- until the player ticks it.
function App.IsTracked(line)
  local choice = db and db.settings["track_" .. line.id]
  if choice == nil then return line.trackedByDefault ~= false end
  return choice
end
function App.SetTracked(line, on) db.settings["track_" .. line.id] = on and true or false end

function App.Lines()
  local list = {}
  for _, line in ipairs(Domain.All()) do
    if App.IsTracked(line) then table.insert(list, line) end
  end
  return list
end

function App.Evaluate(snap)
  local results = {}
  for _, line in ipairs(App.Lines()) do table.insert(results, Domain.Evaluate(line, snap)) end
  return results
end

-- Skipped steps are per character: { [lineID] = last skipped step index }.
function App.Skips()
  local who = App.Character()
  local key = tostring(who.name) .. "-" .. tostring(who.realm)
  db.skips[key] = db.skips[key] or {}
  return db.skips[key]
end

-- Marks the current step of a result as done and moves to the next one.
function App.SkipStep(r)
  if not (r and r.current) then return false end
  App.Skips()[r.line.id] = r.current
  App.Print(string.format("skipped \"%s\" (%s step %d). /bq unskip to undo.",
    r.steps[r.current].step.title, r.line.title, r.current))
  App.Refresh()
  return true
end

-- Undoes the last skipped step on one questline (shift-right-click).
function App.UnskipStep(r)
  if not r then return false end
  local skips = App.Skips()
  local to = skips[r.line.id]
  if not to or to <= (r.gameDone or 0) then return false end
  to = to - 1
  skips[r.line.id] = to > (r.gameDone or 0) and to or nil
  App.Print(string.format("unskipped %s step %d", r.line.title, to + 1))
  App.Refresh()
  return true
end

function App.Unskip()
  local skips, n = App.Skips(), 0
  for id in pairs(skips) do skips[id] = nil; n = n + 1 end
  App.Refresh()
  return n
end

-- Lines this character can work on right now, current step first.
function App.Workable(results)
  local list = {}
  for _, r in ipairs(results) do
    if r.current and (r.status == Domain.LINE.IN_PROGRESS or r.status == Domain.LINE.AVAILABLE) then
      table.insert(list, r)
    end
  end
  return list
end

App.last = nil -- { snap, results }

-- Lines this character can't start yet (below the required level).
function App.Locked(results)
  local list = {}
  for _, r in ipairs(results) do
    if r.status == Domain.LINE.TOO_LOW then table.insert(list, r) end
  end
  return list
end

function App.Refresh()
  if not db then return end
  local snap = ns.QuestState.Snapshot()
  snap.skipped = App.Skips()
  local results = App.Evaluate(snap)
  App.last = { snap = snap, results = results }
  if ns.Tracker then ns.Tracker.Render(App.Workable(results), db.settings, snap.level, App.Locked(results)) end
  if ns.Pins then ns.Pins.Refresh(results, db.settings, snap.level) end
  local who = App.Character()
  for _, fn in ipairs(listeners) do
    local ok, err = pcall(fn, snap, results, who)
    if not ok then App.RecordError(err); App.Print("module error: " .. tostring(err)) end
  end
end

local pending = false
function App.RequestRefresh(delay)
  if pending then return end
  pending = true
  local function run() pending = false; App.Refresh() end
  if C_Timer and C_Timer.After then C_Timer.After(delay or 0.5, run) else run() end
end

-- Record when Forever uses a different quest ID than our data file.
function App.CheckAccepted(questID)
  local title = ns.QuestState.Title(questID)
  local m = Domain.CheckQuestID(questID, title)
  if m then
    db.mismatches[m.name] = { expected = m.expected, actual = m.actual }
    App.Print(string.format("|cffff6060Quest ID mismatch:|r \"%s\" is %d in Forever, data file says %d. Tell Claude (/bq verify).",
      m.name, m.actual, m.expected))
  end
end

function App.NextStep()
  if not App.last then return nil end
  local r = App.Workable(App.last.results)[1]
  if r then return r.steps[r.current].step, r end
end

-- Everything /bq feedback reports, read from the game (see Core/Feedback.lua).
function App.FeedbackContext()
  App.Refresh()
  local who, snap = App.Character(), App.last and App.last.snap or ns.QuestState.Snapshot()
  local client = {}
  if GetBuildInfo then client.version, client.build, client.date, client.interface = GetBuildInfo() end
  client.locale = GetLocale and GetLocale() or nil
  local race
  if UnitRace then race = select(2, UnitRace("player")) end -- race token, e.g. "Scourge"

  local untracked = {}
  for _, line in ipairs(Domain.All()) do
    if not App.IsTracked(line) then table.insert(untracked, line.id) end
  end
  local ours, inLog = Domain.TrackedQuestIDs(), {}
  for id in pairs(snap.active or {}) do if ours[id] then table.insert(inLog, id) end end
  table.sort(inLog)

  return {
    version = App.VERSION,
    altsLoaded = App.Commands().alts ~= nil,
    client = client,
    character = { level = snap.level, race = race, class = who.class, faction = snap.faction, realm = who.realm },
    settings = db and db.settings or {},
    untracked = untracked,
    results = App.last and App.last.results or {},
    questsInLog = inLog,
    mismatches = db and db.mismatches or {},
    addons = { TomTom = TomTom ~= nil, Questie = QuestieLoader ~= nil },
    errors = App.errors,
  }
end

function App.FeedbackReport() return ns.Feedback.Report(App.FeedbackContext()) end

-- Opens the feedback window. Shared by /bq feedback, the settings button,
-- the minimap button and the error prompt.
function App.OpenFeedback()
  local report = App.FeedbackReport()
  local url, prefilled = ns.Feedback.IssueUrl(report)
  ns.FeedbackWindow.Show(url, report, prefilled)
  App.Print(prefilled and "Copy the link from the window (Ctrl+C) into your browser: it opens a bug report with the details filled in."
    or "Copy the link and the report from the window (Ctrl+C), then paste the report into the issue.")
end

-- Lua errors: we chain onto the game's error handler (so WoW's popup, BugSack
-- and friends still see every error first) and only react to errors from our
-- own files. The first one each session offers a bug report.
App.errorPrompted = false
function App.OnLuaError(msg, stack)
  if not ns.Feedback.IsOurs(msg, stack) then return end
  App.RecordError(ns.Feedback.ShortError(msg, stack))
  if App.errorPrompted or not db or db.settings.errorPrompt == false or not ns.FeedbackWindow then return end
  App.errorPrompted = true
  local function show() ns.FeedbackWindow.ShowErrorPrompt(tostring(msg)) end
  if C_Timer and C_Timer.After then C_Timer.After(0, show) else show() end -- not from inside the error
end

if geterrorhandler and seterrorhandler then
  local previous = geterrorhandler()
  seterrorhandler(function(msg, ...)
    local stack = debugstack and debugstack(3, 20, 0) or nil
    pcall(App.OnLuaError, msg, stack) -- never let our handler cause another error
    if previous then return previous(msg, ...) end
  end)
end

---------------------------------------------------------------- events

local frame = CreateFrame("Frame")
App.frame = frame
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, arg1)
  if event == "PLAYER_LOGIN" then
    BagQuestsDB = BagQuestsDB or {}
    db = BagQuestsDB
    db.settings = db.settings or {}
    -- Frost Steel was the default before Pheubar Dusk. Someone still on it never picked it, so move
    -- them to the new default once; a scheme picked after that is kept.
    if db.settings.themeVersion == nil and db.settings.theme == "frost" then db.settings.theme = App.DEFAULTS.theme end
    for k, v in pairs(App.DEFAULTS) do if db.settings[k] == nil then db.settings[k] = v end end
    db.mismatches = db.mismatches or {}
    db.skips = db.skips or {}
    for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED",
      "QUEST_LOG_UPDATE", "BAG_UPDATE_DELAYED", "PLAYER_LEVEL_UP" }) do frame:RegisterEvent(e) end
    if ns.Tracker then ns.Tracker.Init(db.settings) end
    if ns.SettingsPanel then ns.SettingsPanel.Init(db.settings) end
    if ns.MinimapButton then ns.MinimapButton.Init(db) end
    App.Refresh()
  elseif event == "QUEST_ACCEPTED" then
    App.CheckAccepted(arg1)
    App.RequestRefresh(0.5)
  elseif event == "QUEST_TURNED_IN" then
    App.RequestRefresh(1.5) -- completion flag lags the event slightly
  else
    App.RequestRefresh(0.5)
  end
end)
