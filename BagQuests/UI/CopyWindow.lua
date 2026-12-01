-- CopyWindow: one read-only text box in the shared themed window, for output
-- the player wants to paste somewhere else (/bq verify). WoW chat can't be
-- copied, so the text opens here already selected: Ctrl+C and done.
local _, ns = ...
local CopyWindow = {}
ns.CopyWindow = CopyWindow

local win, intro, box, bg
local INTRO_H, GAP = 16, 6

local function applyTheme(theme)
  if not (intro and bg) then return end -- Window.New themes the frame before these exist
  local r, g, b = ns.Window.Rgb(theme.title)
  intro:SetTextColor(r, g, b)
  bg:SetColorTexture(theme.edge[1], theme.edge[2], theme.edge[3], 0.12)
end

function CopyWindow.Relayout()
  if not (win and box) then return end
  local w, c = win:ContentWidth(), win.content
  intro:ClearAllPoints(); intro:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -2); intro:SetWidth(w)
  box:ClearAllPoints(); box:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -2 - INTRO_H); box:SetWidth(w)
  c:SetSize(w, 2 + INTRO_H + ns.Window.Num(box:GetHeight(), 200) + GAP)
end

local function build()
  win = ns.Window.New({
    name = "BagQuestsCopyWindow", title = "BagQuests: copy", store = {},
    defaultPoint = { "CENTER", "CENTER", 0, 0 }, defaultSize = { 520, 420 },
    bounds = { 320, 200, 1000, 900 },
    onResize = function() CopyWindow.Relayout() end,
    onTheme = function(theme) applyTheme(theme) end,
  })
  win.frame:SetFrameStrata("DIALOG")
  tinsert(UISpecialFrames, "BagQuestsCopyWindow") -- Esc closes it

  intro = win.content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  intro:SetJustifyH("LEFT")
  box = CreateFrame("EditBox", nil, win.content)
  box:SetMultiLine(true)
  box:SetAutoFocus(false)
  box:SetMaxLetters(0)
  box:SetFontObject("ChatFontNormal")
  box:SetTextInsets(4, 4, 3, 3)
  -- Read-only: select everything on focus or click, and undo any typing.
  box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
  box:SetScript("OnMouseUp", function(self) self:HighlightText() end)
  box:SetScript("OnEscapePressed", function(self) self:ClearFocus(); win.frame:Hide() end)
  box:SetScript("OnTextChanged", function(self, userInput)
    if userInput then self:SetText(CopyWindow.text or ""); self:HighlightText() end
    CopyWindow.Relayout()
  end)
  bg = box:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  applyTheme(ns.Window.Current())
  win.frame:Hide()
end

-- Opens the window with text selected and focused, ready for Ctrl+C.
function CopyWindow.Show(heading, text)
  if not win then build() end
  CopyWindow.heading, CopyWindow.text = heading, text -- for tests and the undo above
  intro:SetText(heading)
  box:SetText(text)
  CopyWindow.Relayout()
  win.frame:Show()
  box:SetFocus()
  box:HighlightText()
end

function CopyWindow.IsShown() return win ~= nil and win.frame:IsShown() end
