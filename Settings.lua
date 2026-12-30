--[[
================================================================================
Dirty Tricks - Settings Module
================================================================================
Settings window: shows who the macro points at, lets the player choose a
target, and holds the addon options.

Copyright (c) 2026 Dirty Tricks
Licensed under the MIT License. See LICENSE for full text.
================================================================================
--]]

local ADDON_NAME, ns = ...

-- Core.lua only loads for Rogue and Hunter, and the dialog can't be opened without it
local _, playerClass = UnitClass("player")
if playerClass ~= "ROGUE" and playerClass ~= "HUNTER" then
  return
end

local EnsureSavedVars = ns.EnsureSavedVars
local NotifyPrint = ns.NotifyPrint

local ADDON_VERSION = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version")

local WIDTH, HEIGHT = 460, 582
local MARGIN = 20
local CONTENT_WIDTH = WIDTH - 2 * MARGIN
local BUTTON_GAP = 8
local MAX_TANK_BUTTONS = 2

local COLORS = {
  accent = { 1, 0.96, 0.41 },
  white = { 1, 1, 1 },
  muted = { 0.79, 0.79, 0.82 },
  forced = { 1, 0.69, 0.29 },
  off = { 1, 0.5, 0.5 },
  edge = { 0.30, 0.27, 0.12 },
  inputEdge = { 0.48, 0.43, 0.21 },
  button = { 0.16, 0.16, 0.20 },
  buttonHover = { 0.24, 0.23, 0.14 },
  buttonDown = { 0.32, 0.30, 0.12 },
  buttonSelected = { 0.29, 0.27, 0.09 },
  input = { 0.04, 0.04, 0.05 },
  bar = { 0.11, 0.11, 0.14 },
}

local function SetColor(texture, color, alpha)
  texture:SetColorTexture(color[1], color[2], color[3], alpha or 1)
end

-- At many UI scales one interface unit is less than one screen pixel, so an edge
-- one unit wide can vanish. Edges are sized in whole screen pixels instead, and
-- resized whenever the window opens or the scale changes.
local edgeUpdaters = {}

local function UpdateEdges(dialog)
  local _, screenHeight = GetPhysicalScreenSize()
  local pixel = 768 / screenHeight / dialog:GetEffectiveScale()
  -- The extra 2% keeps rounding from dropping a pixel.
  local thickness = (math.max(1, math.floor(1 / pixel + 0.5)) + 0.02) * pixel
  for _, update in ipairs(edgeUpdaters) do update(thickness) end
end

-- Stops the game from rounding each side of a thin texture on its own.
local function DisableSnapping(texture)
  texture:SetSnapToPixelGrid(false)
  texture:SetTexelSnappingBias(0)
end

-- Draws a filled box with a thin edge. Covers the frame; callers can
-- re-anchor the edge, and the fill follows. Returns both textures.
local function CreatePanel(frame, fillColor, edgeColor)
  local edge = frame:CreateTexture(nil, "BACKGROUND", nil, -2)
  edge:SetAllPoints()
  SetColor(edge, edgeColor)
  local fill = frame:CreateTexture(nil, "BACKGROUND", nil, -1)
  DisableSnapping(edge)
  DisableSnapping(fill)
  table.insert(edgeUpdaters, function(thickness)
    fill:SetPoint("TOPLEFT", edge, "TOPLEFT", thickness, -thickness)
    fill:SetPoint("BOTTOMRIGHT", edge, "BOTTOMRIGHT", -thickness, thickness)
  end)
  SetColor(fill, fillColor)
  return fill, edge
end

-- Uses the game's own font for the player's language at the given size.
local function CreateText(parent, size, color)
  local text = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  local font, _, flags = text:GetFont()
  text:SetFont(font, size, flags)
  text:SetTextColor(color[1], color[2], color[3])
  text:SetJustifyH("LEFT")
  text:SetWordWrap(false)
  return text
end

local function AddTooltip(frame, title, body)
  frame:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_NONE")
    GameTooltip:SetPoint("TOPLEFT", self, "TOPRIGHT", 28, 6)
    GameTooltip:SetText(title, 1, 0.96, 0.41)
    GameTooltip:AddLine(body, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

local function CreateButton(parent, width, height, label)
  local button = CreateFrame("Button", nil, parent)
  button:SetSize(width, height)
  local fill, edge = CreatePanel(button, COLORS.button, COLORS.edge)

  button.text = CreateText(button, 13, COLORS.white)
  button.text:SetPoint("LEFT", 6, 0)
  button.text:SetPoint("RIGHT", -6, 0)
  button.text:SetJustifyH("CENTER")
  button.text:SetText(label or "")

  local function RestingColor()
    return button.selected and COLORS.buttonSelected or COLORS.button
  end
  button:SetScript("OnEnter", function() SetColor(fill, COLORS.buttonHover) end)
  button:SetScript("OnLeave", function() SetColor(fill, RestingColor()) end)
  button:SetScript("OnMouseDown", function() SetColor(fill, COLORS.buttonDown) end)
  button:SetScript("OnMouseUp", function(self)
    SetColor(fill, self:IsMouseOver() and COLORS.buttonHover or RestingColor())
  end)

  function button:SetSelected(selected)
    self.selected = selected
    SetColor(edge, selected and COLORS.accent or COLORS.edge)
    if not self:IsMouseOver() then SetColor(fill, RestingColor()) end
  end

  return button
end

local function CreateHeading(dialog, y, label)
  local text = CreateText(dialog, 14, COLORS.accent)
  text:SetPoint("LEFT", dialog, "TOPLEFT", MARGIN, y - 8)
  text:SetText(label)
  local line = dialog:CreateTexture(nil, "ARTWORK")
  line:SetPoint("LEFT", text, "RIGHT", 12, 0)
  line:SetPoint("RIGHT", dialog, "TOPRIGHT", -MARGIN, y - 8)
  DisableSnapping(line)
  table.insert(edgeUpdaters, function(thickness) line:SetHeight(thickness) end)
  SetColor(line, COLORS.edge)
end

-- The whole row is the checkbox, so the label is clickable too.
local function CreateOption(dialog, y, label, tooltip, onClick)
  local row = CreateFrame("CheckButton", nil, dialog)
  row:SetPoint("TOPLEFT", MARGIN - 8, y)
  row:SetSize(CONTENT_WIDTH + 16, 30)

  local hover = row:CreateTexture(nil, "HIGHLIGHT")
  hover:SetAllPoints()
  hover:SetColorTexture(1, 1, 1, 0.05)

  local _, box = CreatePanel(row, COLORS.input, COLORS.inputEdge)
  box:ClearAllPoints()
  box:SetPoint("LEFT", 8, 0)
  box:SetSize(20, 20)

  row:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
  local check = row:GetCheckedTexture()
  check:ClearAllPoints()
  check:SetPoint("CENTER", box, "CENTER")
  check:SetSize(26, 26)

  local text = CreateText(row, 14, COLORS.white)
  text:SetPoint("LEFT", box, "RIGHT", 10, 0)
  text:SetPoint("RIGHT", -8, 0)
  text:SetText(label)

  row:SetScript("OnClick", function(self) onClick(self:GetChecked()) end)
  AddTooltip(row, label, tooltip)
  return row
end

local function CreateSettingsDialog()
  EnsureSavedVars()
  local dialog = CreateFrame("Frame", "DirtyTricksSettingsDialog", UIParent)
  dialog:SetSize(WIDTH, HEIGHT)
  dialog:SetPoint("CENTER")
  dialog:SetFrameStrata("DIALOG")
  dialog:Hide()
  local background = CreatePanel(dialog, { 0.07, 0.07, 0.09 }, COLORS.edge)

  -- Allow Escape key to close this dialog like native panels.
  table.insert(UISpecialFrames, "DirtyTricksSettingsDialog")

  -- Make movable
  dialog:SetMovable(true)
  dialog:EnableMouse(true)
  dialog:RegisterForDrag("LeftButton")
  dialog:SetScript("OnDragStart", dialog.StartMoving)
  dialog:SetScript("OnDragStop", dialog.StopMovingOrSizing)

  local Refresh -- defined below

  -- Full-width strip inside the window edge. A height of 1 is a thin line.
  local function CreateBand(top, height, color)
    local band = dialog:CreateTexture(nil, "BORDER")
    band:SetPoint("TOPLEFT", background, "TOPLEFT", 0, 1 - top)
    band:SetPoint("TOPRIGHT", background, "TOPRIGHT", 0, 1 - top)
    band:SetHeight(height)
    SetColor(band, color)
    if height == 1 then
      DisableSnapping(band)
      table.insert(edgeUpdaters, function(thickness) band:SetHeight(thickness) end)
    end
  end

  -- Title bar
  CreateBand(1, 41, COLORS.bar)
  CreateBand(42, 2, { 0.91, 0.87, 0.38 })
  local title = CreateText(dialog, 18, COLORS.accent)
  title:SetPoint("LEFT", dialog, "TOPLEFT", MARGIN, -21)
  title:SetText("Dirty Tricks")

  local closeButton = CreateButton(dialog, 28, 28)
  closeButton:SetPoint("TOPRIGHT", -8, -7)
  for _, corners in ipairs({ { "TOPLEFT", 8, -8, "BOTTOMRIGHT", -8, 8 }, { "TOPRIGHT", -8, -8, "BOTTOMLEFT", 8, 8 } }) do
    local line = closeButton:CreateLine(nil, "ARTWORK")
    line:SetThickness(2)
    line:SetStartPoint(corners[1], closeButton, corners[2], corners[3])
    line:SetEndPoint(corners[4], closeButton, corners[5], corners[6])
    SetColor(line, COLORS.accent)
  end
  closeButton:SetScript("OnClick", function() dialog:Hide() end)

  -- Current target
  CreateBand(44, 100, { 0.10, 0.10, 0.085 })
  CreateBand(144, 1, COLORS.edge)

  local iconFrame = CreateFrame("Frame", nil, dialog)
  iconFrame:SetPoint("TOPLEFT", MARGIN, -68)
  iconFrame:SetSize(52, 52)
  local iconBackground = CreatePanel(iconFrame, COLORS.input, COLORS.inputEdge)
  local spellIcon = iconFrame:CreateTexture(nil, "ARTWORK")
  spellIcon:SetAllPoints(iconBackground)
  spellIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

  local tag = CreateFrame("Frame", nil, dialog)
  tag:SetPoint("TOPRIGHT", -MARGIN, -60)
  tag:SetHeight(22)
  local _, tagEdge = CreatePanel(tag, { 0.10, 0.10, 0.085 }, COLORS.accent)
  local tagText = CreateText(tag, 12, COLORS.accent)
  tagText:SetPoint("CENTER")

  local spellText = CreateText(dialog, 13, COLORS.muted)
  spellText:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 14, 6)
  spellText:SetWidth(260)
  local targetText = CreateText(dialog, 23, COLORS.white)
  targetText:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 14, -12)
  targetText:SetWidth(CONTENT_WIDTH - 66)
  local detailText = CreateText(dialog, 13, COLORS.muted)
  detailText:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 14, -42)
  detailText:SetWidth(CONTENT_WIDTH - 66)

  -- Choose your target
  CreateHeading(dialog, -161, "Choose your target")

  local tankInput = CreateFrame("EditBox", "DirtyTricksTankInput", dialog)

  -- What the name box shows for the saved choice. "target" has its own button.
  local shownPreferredTank, shownText
  local function ShowPreferredTank()
    shownPreferredTank = DirtyTricksCharDB.preferredTankName
    shownText = shownPreferredTank ~= "target" and shownPreferredTank or ""
    tankInput:SetText(shownText)
  end

  -- nil goes back to auto-detection
  local function SetPreferredTank(name)
    DirtyTricksCharDB.preferredTankName = name
    ShowPreferredTank()
    if name == "focus" then
      NotifyPrint("[Dirty Tricks] Preferred tank set to: Focus")
    elseif name == "target" then
      NotifyPrint("[Dirty Tricks] Preferred tank set to: Your target")
    elseif name then
      NotifyPrint("[Dirty Tricks] Preferred tank set to: " .. name)
    else
      NotifyPrint("[Dirty Tricks] Preferred tank cleared")
    end
    if SARDB.enabled then
      ns.RequestUpdateMacros(true)
    end
    Refresh()
  end

  local function ApplyTypedName()
    local name = strtrim(tankInput:GetText())
    local lowered = name:lower()
    if lowered == "focus" or lowered == "target" then name = lowered end
    SetPreferredTank(name ~= "" and name or nil)
  end

  local autoButton = CreateButton(dialog, 100, 32, "Auto")
  autoButton:SetScript("OnClick", function() SetPreferredTank(nil) end)
  AddTooltip(autoButton, "Auto", "Uses the tank found in your group.")

  local tankButtons = {}
  for i = 1, MAX_TANK_BUTTONS do
    local button = CreateButton(dialog, 100, 32)
    button:SetScript("OnClick", function(self) SetPreferredTank(self.tankName) end)
    tankButtons[i] = button
  end

  local targetButton = CreateButton(dialog, 100, 32, "My target")
  targetButton:SetScript("OnClick", function() SetPreferredTank("target") end)
  AddTooltip(targetButton, "My target", "Follows whoever you have targeted when you press the macro.")

  local nameLabel = CreateText(dialog, 13, COLORS.muted)
  nameLabel:SetPoint("LEFT", dialog, "TOPLEFT", MARGIN, -239)
  nameLabel:SetText("Or type a name")

  local setButton = CreateButton(dialog, 64, 30, "Set")
  setButton:SetPoint("TOPRIGHT", -MARGIN, -224)
  setButton:SetScript("OnClick", function()
    ApplyTypedName()
    tankInput:ClearFocus()
  end)

  tankInput:SetPoint("LEFT", nameLabel, "RIGHT", 8, 0)
  tankInput:SetPoint("RIGHT", setButton, "LEFT", -8, 0)
  tankInput:SetHeight(30)
  tankInput:SetFontObject("GameFontHighlight")
  tankInput:SetTextInsets(8, 8, 0, 0)
  tankInput:SetAutoFocus(false)
  CreatePanel(tankInput, COLORS.input, COLORS.inputEdge)
  tankInput:SetScript("OnEscapePressed", tankInput.ClearFocus)
  tankInput:SetScript("OnEnterPressed", function(self)
    ApplyTypedName()
    self:ClearFocus()
  end)
  AddTooltip(tankInput, "Type a name", "Always uses this player. Type focus to use your focus target.")

  -- Options
  CreateHeading(dialog, -272, "Tank detection")
  local parityCheck = CreateOption(dialog, -294, "Prefer the tank on my side of the raid",
    "If you are in an odd raid group, tanks in odd groups come first. The same goes for even groups.",
    function(checked)
      SARDB.preferRaidParityTank = checked
      ns.RequestUpdateMacros(false)
      Refresh()
    end)
  local delveCheck = CreateOption(dialog, -328, "Delve support",
    "With no tank in a Delve, uses your companion, such as Brann or Valeera. A living hunter pet comes first.",
    function(checked)
      SARDB.disableDelve = not checked
      ns.RequestUpdateMacros(false)
      Refresh()
    end)

  CreateHeading(dialog, -376, "General")
  local enableCheck = CreateOption(dialog, -398, "Enable Dirty Tricks",
    "Keeps your macro up to date. When this is off, the macro stays as it is.",
    function(checked)
      SARDB.enabled = checked
      NotifyPrint("[Dirty Tricks] Addon " .. (checked and "Enabled" or "Disabled"))
      if checked then
        ns.RequestUpdateMacros(true)
      end
      Refresh()
    end)
  local minimapCheck = CreateOption(dialog, -432, "Show minimap icon",
    "Click the icon to open or close this window.",
    function(checked) DirtyTricks_SetMinimapIconVisible(checked) end)
  local announcementsCheck = CreateOption(dialog, -466, "Show chat messages",
    "Tells you in chat when your target or macro changes.",
    function(checked) SARDB.announcements = checked end)

  -- Footer
  CreateBand(HEIGHT - 50, 1, COLORS.edge)
  CreateBand(HEIGHT - 49, 48, COLORS.bar)
  local profileText = CreateText(dialog, 12, COLORS.muted)
  profileText:SetPoint("LEFT", dialog, "BOTTOMLEFT", MARGIN, 25)

  local doneButton = CreateButton(dialog, 90, 28, "Done")
  doneButton:SetPoint("BOTTOMRIGHT", -MARGIN, 11)
  doneButton:SetScript("OnClick", function()
    -- A name typed but not set yet still counts.
    if strtrim(tankInput:GetText()) ~= shownText then ApplyTypedName() end
    dialog:Hide()
  end)

  local versionText = CreateText(dialog, 12, COLORS.muted)
  versionText:SetPoint("RIGHT", doneButton, "LEFT", -14, 0)
  versionText:SetText("v" .. (ADDON_VERSION or "?"))

  local function RefreshCurrentTarget(info)
    local forcedName = DirtyTricksCharDB.preferredTankName
    local name, detail, tagLabel, tagColor = info.name, nil, "Auto", COLORS.accent
    local color = ns.GetClassColor(info.class)

    if info.source == "pet" or info.source == "companion" then
      if forcedName then
        detail = "Your own choice applies when a tank is in your group"
      else
        detail = (info.source == "pet" and "Your pet" or "Delve companion") .. ", as no tank is in your group"
      end
    elseif info.source == "forced" then
      if name == "target" or name == "focus" then
        name = "Your " .. name
        color = ns.GetClassColor(nil)
      end
      detail = "You chose this. Click Auto to go back."
      tagLabel, tagColor = "Forced", COLORS.forced
    elseif info.source == "tank" then
      local backup = info.tanks[2]
      detail = backup and ("Backup if they die: " .. backup.name) or "Tank found in your group"
    else
      name = "No tank found"
      color = { r = 0.79, g = 0.79, b = 0.82 }
      detail = "Updates when a tank joins your group"
    end

    if not SARDB.enabled then
      detail = "Your macro will not update while this is off"
      tagLabel, tagColor = "Off", COLORS.off
    end

    spellIcon:SetTexture(info.icon)
    spellText:SetText(info.spellName .. " goes to")
    targetText:SetText(name)
    targetText:SetTextColor(color.r, color.g, color.b)
    detailText:SetText(detail)
    tagText:SetText(tagLabel)
    tagText:SetTextColor(tagColor[1], tagColor[2], tagColor[3])
    SetColor(tagEdge, tagColor)
    tag:SetWidth(tagText:GetStringWidth() + 16)
  end

  local function RefreshChoices(tanks)
    local forcedName = DirtyTricksCharDB.preferredTankName
    autoButton:SetSelected(not forcedName)
    targetButton:SetSelected(forcedName == "target")

    local visible = { autoButton }
    for i, button in ipairs(tankButtons) do
      local tank = tanks[i]
      button:SetShown(tank ~= nil)
      if tank then
        local color = ns.GetClassColor(tank.class)
        button.tankName = tank.name
        button.text:SetText(tank.name)
        button.text:SetTextColor(color.r, color.g, color.b)
        button:SetSelected(forcedName == tank.name)
        table.insert(visible, button)
      end
    end
    table.insert(visible, targetButton)

    -- Share the row evenly between the visible buttons.
    local width = (CONTENT_WIDTH - BUTTON_GAP * (#visible - 1)) / #visible
    for i, button in ipairs(visible) do
      button:ClearAllPoints()
      button:SetPoint("TOPLEFT", MARGIN + (i - 1) * (width + BUTTON_GAP), -184)
      button:SetWidth(width)
    end
  end

  Refresh = function()
    EnsureSavedVars()
    local info = ns.GetRedirectInfo()
    RefreshCurrentTarget(info)
    RefreshChoices(info.tanks)
    profileText:SetText(UnitClass("player") .. " - " .. ns.GetProfileTypeString())
    parityCheck:SetChecked(SARDB.preferRaidParityTank)
    delveCheck:SetChecked(not SARDB.disableDelve)
    enableCheck:SetChecked(SARDB.enabled)
    minimapCheck:SetChecked(not SARDB.minimap.hide)
    announcementsCheck:SetChecked(SARDB.announcements)
  end

  dialog:RegisterEvent("UI_SCALE_CHANGED")
  dialog:RegisterEvent("DISPLAY_SIZE_CHANGED")
  dialog:SetScript("OnEvent", UpdateEdges)

  dialog:SetScript("OnShow", function(self)
    UpdateEdges(self)
    Refresh()
    ShowPreferredTank()
  end)

  -- Called by Core.lua whenever the group or a setting changes
  ns.RefreshSettings = function()
    if not dialog:IsShown() then return end
    Refresh()
    -- Only replace the typed name when the forced tank itself changed.
    if shownPreferredTank ~= DirtyTricksCharDB.preferredTankName and not tankInput:HasFocus() then
      ShowPreferredTank()
    end
  end

  return dialog
end

-- Create the dialog after a short delay to ensure Core.lua loads first
local delayedInit = CreateFrame("Frame")
delayedInit:SetScript("OnEvent", function(self, event, addonName)
  if addonName ~= ADDON_NAME then return end
  if not DirtyTricksSettingsDialog then
    DirtyTricksSettingsDialog = CreateSettingsDialog()
  end
  delayedInit:UnregisterEvent("ADDON_LOADED")
end)
delayedInit:RegisterEvent("ADDON_LOADED")
