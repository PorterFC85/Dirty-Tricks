--[[
================================================================================
Dirty Tricks - Settings Module
================================================================================
Settings dialog popup for configuring addon preferences.
Provides UI for enabling/disabling the addon and setting preferred tank names.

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
local GetProfileType = ns.GetProfileTypeString
local GetDisplayTargets = ns.GetDisplayTargets

local ADDON_VERSION = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version")

local function ColorizeNameByClass(name, class)
  local color = ns.GetClassColor(class)
  return ns.ColorizeText(name, color.r, color.g, color.b)
end

local function CreateSettingsDialog()
  EnsureSavedVars()
  local dialog = CreateFrame("Frame", "DirtyTricksSettingsDialog", UIParent)
  dialog:SetSize(440, 450)
  dialog:SetPoint("CENTER")
  dialog:SetFrameStrata("DIALOG")
  dialog:Hide()

  -- Allow Escape key to close this dialog like native panels.
  table.insert(UISpecialFrames, "DirtyTricksSettingsDialog")

  -- Flat dark panel with a thin border
  local border = dialog:CreateTexture(nil, "BACKGROUND", nil, -2)
  border:SetPoint("TOPLEFT", dialog, "TOPLEFT", -1, 1)
  border:SetPoint("BOTTOMRIGHT", dialog, "BOTTOMRIGHT", 1, -1)
  border:SetColorTexture(0.30, 0.27, 0.12, 1)

  local bg = dialog:CreateTexture(nil, "BACKGROUND", nil, -1)
  bg:SetAllPoints()
  bg:SetColorTexture(0.07, 0.07, 0.09, 0.96)
  
  -- Make movable
  dialog:SetMovable(true)
  dialog:EnableMouse(true)
  dialog:RegisterForDrag("LeftButton")
  dialog:SetScript("OnDragStart", function(self) 
    if self:IsMovable() then self:StartMoving() end
  end)
  dialog:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
  
  -- Title Bar
  local titleBg = dialog:CreateTexture(nil, "BACKGROUND")
  titleBg:SetPoint("TOPLEFT", dialog, "TOPLEFT", 0, 0)
  titleBg:SetPoint("TOPRIGHT", dialog, "TOPRIGHT", 0, 0)
  titleBg:SetHeight(36)
  titleBg:SetColorTexture(0.11, 0.11, 0.14, 1)

  local titleAccent = dialog:CreateTexture(nil, "ARTWORK")
  titleAccent:SetPoint("TOPLEFT", titleBg, "BOTTOMLEFT", 0, 0)
  titleAccent:SetPoint("TOPRIGHT", titleBg, "BOTTOMRIGHT", 0, 0)
  titleAccent:SetHeight(2)
  titleAccent:SetColorTexture(1, 0.96, 0.41, 0.9)

  local titleText = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  titleText:SetPoint("TOPLEFT", dialog, "TOPLEFT", 20, -10)
  titleText:SetText("Dirty Tricks")
  titleText:SetTextColor(1, 0.96, 0.41)

  -- Version and Profile subtitle
  local subtitleText = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  subtitleText:SetPoint("BOTTOMRIGHT", dialog, "BOTTOMRIGHT", -20, 6)
  subtitleText:SetText("v" .. (ADDON_VERSION or "?"))
  subtitleText:SetTextColor(0.8, 0.8, 0.8)

  -- Top-right close button (X)
  local topCloseBtn = CreateFrame("Button", nil, dialog, "UIPanelCloseButton")
  topCloseBtn:SetPoint("TOPRIGHT", dialog, "TOPRIGHT", -4, -4)
  topCloseBtn:SetScript("OnClick", function()
    dialog:Hide()
  end)

  -- Flat button look replacing the Blizzard red button art
  local function StyleButton(btn)
    if btn.Left then btn.Left:Hide() end
    if btn.Middle then btn.Middle:Hide() end
    if btn.Right then btn.Right:Hide() end
    for _, getter in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture", "GetDisabledTexture" }) do
      local tex = btn[getter] and btn[getter](btn)
      if tex then tex:SetAlpha(0) end
    end
    local fill = btn:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints()
    fill:SetColorTexture(0.16, 0.16, 0.2, 1)
    local edge = btn:CreateTexture(nil, "BACKGROUND", nil, -1)
    edge:SetPoint("TOPLEFT", -1, 1)
    edge:SetPoint("BOTTOMRIGHT", 1, -1)
    edge:SetColorTexture(0.30, 0.27, 0.12, 1)
    btn:HookScript("OnEnter", function() fill:SetColorTexture(0.24, 0.23, 0.14, 1) end)
    btn:HookScript("OnLeave", function() fill:SetColorTexture(0.16, 0.16, 0.2, 1) end)
    btn:HookScript("OnMouseDown", function() fill:SetColorTexture(0.32, 0.30, 0.12, 1) end)
    btn:HookScript("OnMouseUp", function() fill:SetColorTexture(0.24, 0.23, 0.14, 1) end)
    local fs = btn:GetFontString()
    if fs then fs:SetTextColor(1, 1, 1) end
  end

  local function CreateDivider(yOffset)
    local line = dialog:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 0.96, 0.41, 0.12)
    line:SetPoint("TOPLEFT", 20, yOffset)
    line:SetPoint("TOPRIGHT", -20, yOffset)
    line:SetHeight(1)
  end
  
  -- Enable/Disable Checkbox
  local enableCheck = CreateFrame("CheckButton", nil, dialog, "UICheckButtonTemplate")
  enableCheck:SetPoint("TOPLEFT", 20, -50)
  enableCheck:SetChecked(SARDB.enabled)
  enableCheck:SetScript("OnClick", function(self)
    SARDB.enabled = self:GetChecked()
    NotifyPrint("[Dirty Tricks] Addon " .. (SARDB.enabled and "Enabled" or "Disabled"))
    if SARDB.enabled then
      ns.RequestUpdateMacros(true)
    end
  end)
  
  local enableLabel = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  enableLabel:SetPoint("LEFT", enableCheck, "RIGHT", 8, 0)
  enableLabel:SetText("Enable Addon")
  enableLabel:SetTextColor(1, 1, 1, 1)

  -- Minimap Icon Checkbox
  local minimapCheck = CreateFrame("CheckButton", nil, dialog, "UICheckButtonTemplate")
  minimapCheck:SetPoint("TOPLEFT", 20, -75)
  minimapCheck:SetChecked(not SARDB.minimap.hide)
  minimapCheck:SetScript("OnClick", function(self)
    DirtyTricks_SetMinimapIconVisible(self:GetChecked())
  end)

  local minimapLabel = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  minimapLabel:SetPoint("LEFT", minimapCheck, "RIGHT", 8, 0)
  minimapLabel:SetText("Show Minimap Icon")
  minimapLabel:SetTextColor(1, 1, 1, 1)

  -- Announcements Checkbox
  local announcementsCheck = CreateFrame("CheckButton", nil, dialog, "UICheckButtonTemplate")
  announcementsCheck:SetPoint("TOPLEFT", 20, -100)
  announcementsCheck:SetChecked(SARDB.announcements)
  announcementsCheck:SetScript("OnClick", function(self)
    SARDB.announcements = self:GetChecked()
  end)

  local announcementsLabel = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  announcementsLabel:SetPoint("LEFT", announcementsCheck, "RIGHT", 8, 0)
  announcementsLabel:SetText("Enable Chat Announcements")
  announcementsLabel:SetTextColor(1, 1, 1, 1)

  local UpdateTanksDisplay
  local UpdateQuickSelectButtons

  local parityCheck = CreateFrame("CheckButton", nil, dialog, "UICheckButtonTemplate")
  parityCheck:SetPoint("TOPLEFT", 20, -125)
  parityCheck:SetChecked(SARDB.preferRaidParityTank)
  parityCheck:SetScript("OnClick", function(self)
    SARDB.preferRaidParityTank = self:GetChecked()
    ns.RequestUpdateMacros(false)
    UpdateTanksDisplay()
    UpdateQuickSelectButtons()
  end)

  local parityLabel = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  parityLabel:SetPoint("LEFT", parityCheck, "RIGHT", 8, 0)
  parityLabel:SetText("Raid: Prefer same odd/even group tank")
  parityLabel:SetTextColor(1, 1, 1, 1)

  local disableDelveCheck = CreateFrame("CheckButton", nil, dialog, "UICheckButtonTemplate")
  disableDelveCheck:SetPoint("TOPLEFT", 20, -150)
  disableDelveCheck:SetChecked(SARDB.disableDelve)
  disableDelveCheck:SetScript("OnClick", function(self)
    SARDB.disableDelve = self:GetChecked()
    ns.RequestUpdateMacros(false)
    UpdateTanksDisplay()
    UpdateQuickSelectButtons()
  end)

  local disableDelveLabel = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  disableDelveLabel:SetPoint("LEFT", disableDelveCheck, "RIGHT", 8, 0)
  disableDelveLabel:SetText("Disable Delve Functionality")
  disableDelveLabel:SetTextColor(1, 1, 1, 1)

  CreateDivider(-184)
  
  -- Profile and Detected Tanks display
  local profileLabel = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  profileLabel:SetPoint("TOPLEFT", 20, -202)
  profileLabel:SetTextColor(1, 0.96, 0.41)
  
  local tanksLabel = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  tanksLabel:SetPoint("TOPLEFT", 20, -222)
  tanksLabel:SetText("Detected Tanks:")
  tanksLabel:SetTextColor(0.9, 0.9, 0.9)
    -- Update label based on profile type
  local function UpdateTanksLabel()
    local targets = GetDisplayTargets()
    local showsFallback = targets[1] and targets[1].displayOnly
    if showsFallback or GetProfileType() == "Solo with pet" then
      tanksLabel:SetText("Redirect Target:")
    else
      tanksLabel:SetText("Detected Tanks:")
    end
  end
  
  -- Detected Tanks display (with class colors)
  local tanksDisplay = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  tanksDisplay:SetPoint("TOPLEFT", 150, -222)
  tanksDisplay:SetMaxLines(2)
  
  -- Update tanks display function
  UpdateTanksDisplay = function()
    local tanks = GetDisplayTargets()
    if #tanks == 0 then
      tanksDisplay:SetText("None detected")
      tanksDisplay:SetTextColor(0.7, 0.7, 0.7)
    else
      local tankText = ""
      for i, tank in ipairs(tanks) do
        tankText = tankText .. (i > 1 and ", " or "") .. ColorizeNameByClass(tank.name, tank.class)
      end
      tanksDisplay:SetText(tankText)
      -- Text includes inline class color codes per tank.
      tanksDisplay:SetTextColor(1, 1, 1)
    end
  end
  
  -- Quick Select Label
  CreateDivider(-248)

  local quickLabel = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  quickLabel:SetPoint("TOPLEFT", 20, -262)
  quickLabel:SetText("Quick Select:")
  quickLabel:SetTextColor(0.9, 0.9, 0.9)

  -- Quick Select Buttons
  local quickBtn1 = CreateFrame("Button", nil, dialog, "GameMenuButtonTemplate")
  quickBtn1:SetPoint("TOPLEFT", 20, -284)
  quickBtn1:SetSize(120, 22)
  quickBtn1:Hide()

  local quickBtn2 = CreateFrame("Button", nil, dialog, "GameMenuButtonTemplate")
  quickBtn2:SetPoint("LEFT", quickBtn1, "RIGHT", 10, 0)
  quickBtn2:SetSize(120, 22)
  quickBtn2:Hide()

  local targetBtn = CreateFrame("Button", nil, dialog, "GameMenuButtonTemplate")
  targetBtn:SetPoint("LEFT", quickBtn2, "RIGHT", 10, 0)
  targetBtn:SetSize(80, 22)
  targetBtn:SetText("Target")

  -- Preferred Tank Label
  local tankLabel = dialog:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  tankLabel:SetPoint("TOPLEFT", quickBtn1, "BOTTOMLEFT", 0, -14)
  tankLabel:SetText("Force Specific Tank (optional):")
  tankLabel:SetTextColor(1, 1, 1, 1)

  -- Tank Name Input Box
  local tankInput = CreateFrame("EditBox", "DirtyTricksTankInput", dialog, "InputBoxTemplate")
  tankInput:SetPoint("TOPLEFT", tankLabel, "BOTTOMLEFT", 0, -8)
  tankInput:SetSize(200, 20)
  tankInput:SetText(DirtyTricksCharDB.preferredTankName or "")
  tankInput:SetAutoFocus(false)
  tankInput:SetTextColor(1, 1, 1, 1)

  local shownPreferredTank = DirtyTricksCharDB.preferredTankName
  local function ShowPreferredTank()
    shownPreferredTank = DirtyTricksCharDB.preferredTankName
    tankInput:SetText(shownPreferredTank or "")
  end

  local function SetPreferredTank(name)
    DirtyTricksCharDB.preferredTankName = name
    ShowPreferredTank()
    if name == "focus" then
      NotifyPrint("[Dirty Tricks] Preferred tank set to: Focus")
    elseif name == "target" then
      local targetName = UnitName("target") or "Target"
      NotifyPrint("[Dirty Tricks] Preferred tank set to: " .. targetName)
    elseif name and name ~= "" then
      NotifyPrint("[Dirty Tricks] Preferred tank set to: " .. name)
    else
      NotifyPrint("[Dirty Tricks] Preferred tank cleared")
    end
    if SARDB.enabled then
      ns.RequestUpdateMacros(true)
    end
  end

  UpdateQuickSelectButtons = function()
    local tanks = GetDisplayTargets()
    if tanks[1] and not tanks[1].displayOnly then
      quickBtn1:SetText(tanks[1].name)
      quickBtn1.tankName = tanks[1].name
      quickBtn1:Show()
    else
      quickBtn1:Hide()
    end

    if tanks[2] then
      quickBtn2:SetText(tanks[2].name)
      quickBtn2.tankName = tanks[2].name
      quickBtn2:Show()
    else
      quickBtn2:Hide()
    end
  end

  quickBtn1:SetScript("OnClick", function(self)
    if self.tankName then
      SetPreferredTank(self.tankName)
    end
  end)

  quickBtn2:SetScript("OnClick", function(self)
    if self.tankName then
      SetPreferredTank(self.tankName)
    end
  end)

  targetBtn:SetScript("OnClick", function()
    if UnitExists("target") and UnitIsFriend("player", "target") and not UnitIsDead("target") then
      SetPreferredTank("target")
    else
      NotifyPrint("[Dirty Tricks] Target is not a valid friendly unit.")
    end
  end)

  local function Refresh()
    EnsureSavedVars()
    profileLabel:SetText("Profile: " .. UnitClass("player") .. " - " .. GetProfileType())
    UpdateTanksLabel()
    UpdateTanksDisplay()
    UpdateQuickSelectButtons()
    enableCheck:SetChecked(SARDB.enabled)
    minimapCheck:SetChecked(not SARDB.minimap.hide)
    announcementsCheck:SetChecked(SARDB.announcements)
    parityCheck:SetChecked(SARDB.preferRaidParityTank)
    disableDelveCheck:SetChecked(SARDB.disableDelve)
  end

  dialog:SetScript("OnShow", function()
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
  
  -- OK Button
  local okBtn = CreateFrame("Button", nil, dialog, "GameMenuButtonTemplate")
  okBtn:SetPoint("TOPLEFT", tankInput, "BOTTOMLEFT", 0, -14)
  okBtn:SetSize(100, 24)
  okBtn:SetText("OK")
  okBtn:SetScript("OnClick", function()
    local name = strtrim(tankInput:GetText())
    if name ~= "" then
      SetPreferredTank(name)
    else
      SetPreferredTank(nil)
    end
    dialog:Hide()
  end)
  
  -- Clear Button
  local clearBtn = CreateFrame("Button", nil, dialog, "GameMenuButtonTemplate")
  clearBtn:SetPoint("LEFT", okBtn, "RIGHT", 12, 0)
  clearBtn:SetSize(100, 24)
  clearBtn:SetText("Clear")
  clearBtn:SetScript("OnClick", function()
    tankInput:SetText("")
    SetPreferredTank(nil)
  end)
  
  for _, btn in ipairs({ quickBtn1, quickBtn2, targetBtn, okBtn, clearBtn }) do
    StyleButton(btn)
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
