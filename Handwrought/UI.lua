local _, H = ...
local panel, edit, scroll
local function showText(title, text)
    if not panel then
        panel=CreateFrame("Frame","HandwroughtReportFrame",UIParent,"BackdropTemplate")
        panel:SetSize(680,490); panel:SetPoint("CENTER"); panel:SetFrameStrata("DIALOG")
        panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,insets={left=8,right=8,top=8,bottom=8}})
        panel:SetMovable(true); panel:EnableMouse(true); panel:RegisterForDrag("LeftButton")
        panel:SetScript("OnDragStart",panel.StartMoving); panel:SetScript("OnDragStop",panel.StopMovingOrSizing)
        local close=CreateFrame("Button",nil,panel,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT",-5,-5)
        panel.title=panel:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); panel.title:SetPoint("TOPLEFT",22,-22)
        local hint=panel:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); hint:SetPoint("BOTTOMLEFT",22,22); hint:SetText("Click text, Ctrl+A then Ctrl+C to copy. Esc closes.")
        scroll=CreateFrame("ScrollFrame",nil,panel,"UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT",22,-54); scroll:SetPoint("BOTTOMRIGHT",-42,46)
        edit=CreateFrame("EditBox",nil,scroll); edit:SetMultiLine(true); edit:SetAutoFocus(false); edit:SetFontObject(ChatFontNormal or GameFontHighlight)
        edit:SetWidth(600); edit:SetHeight(390); edit:SetTextInsets(3,3,3,3); scroll:SetScrollChild(edit)
        edit:SetScript("OnEscapePressed",function(self) self:ClearFocus(); panel:Hide() end)
        edit:SetScript("OnTextChanged",function(self)
            local lines=0
            for line in (self:GetText().."\n"):gmatch("([^\n]*)\n") do lines=lines+math.max(1,math.ceil(#line/75)) end
            self:SetHeight(math.max(390,lines*17+24))
        end)
        UISpecialFrames[#UISpecialFrames+1]="HandwroughtReportFrame"
    end
    panel.title:SetText(title); edit:SetText(text); edit:SetCursorPosition(0); edit:ClearFocus(); scroll:SetVerticalScroll(0); panel:Show()
end
local function row(r)
    return string.format("#%d | %s x%d | %s | %s %s/%s | %s | %s | %s | GUID %s",
        r.recipeNumber,r.recipeName or tostring(r.recipeID),r.quantity,r.quality,r.profession or "?",tostring(r.skill or "?"),tostring(r.skillMax or "?"),H.LocationText(r),H.LocalDateText(r),r.source,r.itemGUID or "none")
end
local function ledger()
    local a=H.db.artisans[H.Character() or ""]
    local list={}; for _,r in pairs(H.db.records) do if r.makerGUID==H.Character() then list[#list+1]=r end end
    table.sort(list,function(a,b) return a.workNumber>b.workNumber end)
    local lines={"Recorded crafting operations: "..tostring(a and a.total or 0),"Counts begin at installation; no historical reconstruction.",""}
    for i=1,math.min(#list,200) do lines[#lines+1]=row(list[i]) end
    if #list>200 then lines[#lines+1]="Showing latest 200 records; all are retained in SavedVariables." end
    showText("Handwrought • Artisan's Ledger",table.concat(lines,"\n"))
end
local function status()
    local v,b,_,interface=GetBuildInfo()
    local count=0; for _ in pairs(H.db.records) do count=count+1 end
    local realm=GetRealmName(); if not realm or realm=="" then realm="(not exposed)" end
    return {"Handwrought v"..H.version,"Client: "..v.." build "..b.." interface "..interface,
        "Character: "..(H.PlayerName() or "?").." / "..realm,"Records (account): "..count,"Debug: "..tostring(H.db.debug),
        "Locale: "..tostring(H.Call(GetLocale) or "unknown"),"Time style: "..tostring(H.db.timeStyle or "auto"),
        "Clock sample: "..H.LocalDateText({created=H.Now()}).." / "..H.DateText({created=H.Now()}),
        "C_TradeSkillUI: "..type(C_TradeSkillUI),"C_Item.GetItemGUID: "..type(C_Item and C_Item.GetItemGUID),"TooltipDataProcessor: "..type(TooltipDataProcessor)}
end
local function report()
    local lines=status(); lines[#lines+1]="\nRecent events (UTC):"
    for _,s in ipairs(H.db.log) do lines[#lines+1]=s end
    showText("Handwrought • Diagnostic Report",table.concat(lines,"\n"))
end
local function inspect(arg)
    local bag,slot=arg:match("^(%d+)%s+(%d+)$")
    local equip=arg:match("^equip%s+(%d+)$")
    local guid,id
    if bag and slot then
        bag,slot=tonumber(bag),tonumber(slot); guid=H.GUIDAt(bag,slot)
        id=H.Field(H.Call(C_Container and C_Container.GetContainerItemInfo,bag,slot),"itemID","number")
    elseif equip then
        equip=tonumber(equip); guid=H.GUIDAt(nil,equip,true); id=H.Plain(H.Call(GetInventoryItemID,"player",equip),"number")
    elseif H.lastHovered then guid=H.lastHovered.guid; id=H.lastHovered.id end
    local r=H.Lookup(guid,id)
    local text="Item ID="..tostring(id or "unavailable").." GUID="..tostring(guid or "unavailable").." record="..(r and r.serial or "none")
    H.Print(text); H.Log("INSPECT "..text..(r and (" created="..H.DateText(r).." maker="..H.MakerText(r).." nameSource="..(r.makerFullName and "creation snapshot" or "legacy lookup")) or ""),true)
end
SLASH_HANDWROUGHT1="/hw"; SLASH_HANDWROUGHT2="/handwrought"
SlashCmdList.HANDWROUGHT=function(msg)
    if not H.db then H.Print("Database unavailable."); return end
    local cmd,arg=msg:match("^%s*(%S*)%s*(.-)%s*$"); cmd=cmd:lower()
    if cmd=="" or cmd=="ledger" then ledger()
    elseif cmd=="report" then report()
    elseif cmd=="inspect" then inspect(arg)
    elseif cmd=="status" then for _,s in ipairs(status()) do H.Print(s) end
    elseif cmd=="time" then
        if arg=="auto" or arg=="12" or arg=="24" or arg=="utc" then
            H.db.timeStyle=arg; H.Print("Time display: "..arg.." — "..H.LocalDateText({created=H.Now()}))
        else H.Print("/hw time auto | 12 | 24 | utc (current: "..(H.db.timeStyle or "auto")..")") end
    elseif cmd=="debug" then H.db.debug=not H.db.debug; H.Print("Debug "..(H.db.debug and "on" or "off"))
    elseif cmd=="clearlog" then H.db.log={}; H.Print("Diagnostic log cleared; crafting history unchanged.")
    else H.Print("/hw ledger | report | status | inspect [bag slot / equip slot] | time [auto/12/24/utc] | debug | clearlog") end
end
