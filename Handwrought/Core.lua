local _, H = ...
H.version = "0.0.7-alpha.1"
H.handlers = {}
H.events = CreateFrame("Frame")
H.events:SetScript("OnEvent", function(_, event, ...)
    for _, fn in ipairs(H.handlers[event] or {}) do
        local ok, err = pcall(fn, ...)
        if not ok then H.Log("ERROR "..event..": "..tostring(err), true) end
    end
end)

-- Never persist restricted/secret values. All API data is copied as primitives.
function H.Plain(v, kind)
    if issecretvalue and issecretvalue(v) then return nil end
    if type(v) == kind then return v end
end
function H.Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if ok then return a, b, c, d end
end
function H.Field(t, key, kind)
    if not H.Plain(t, "table") then return nil end
    return H.Plain(t[key], kind)
end
function H.Now() return H.Call(GetServerTime) or time() end
function H.Clock() return GetTime() end
function H.Print(s) print("|cffe0bc78Handwrought|r: "..s) end
function H.Log(s, important)
    if not H.db or (not H.db.debug and not important) then return end
    local log = H.db.log
    log[#log+1] = date("!%Y-%m-%d %H:%M:%S", H.Now()).." "..s
    while #log > 300 do table.remove(log, 1) end
end
function H.On(event, fn)
    if not H.handlers[event] then
        local ok = pcall(H.events.RegisterEvent, H.events, event)
        if not ok then H.Log("Unavailable event: "..event, true); return false end
        H.handlers[event] = {}
    end
    table.insert(H.handlers[event], fn)
    return true
end
function H.Character()
    return H.Plain(UnitGUID("player"), "string")
end
-- Forever uses first name + surname, not first name + realm.
local function nonempty(v)
    v=H.Plain(v,"string")
    if v and v:match("%S") then return v end
end
function H.PlayerName()
    local first, surname=H.Call(UnitName,"player")
    first=nonempty(first); surname=nonempty(surname)
    local full=nonempty(H.Call(GetUnitName,"player",true))
    if first and surname and not first:find(" ",1,true) then
        local expected=first.." "..surname
        -- Prefer the two native components if the helper returns an incomplete name.
        if not full or full~=expected then full=expected end
    end
    return full or first, first
end
function H.Init()
    if type(HandwroughtDB) ~= "table" then HandwroughtDB = {} end
    local db = HandwroughtDB
    if db.schema and db.schema ~= 1 then
        H.Print("Unsupported saved-data schema; tracking disabled to protect your data.")
        return false
    end
    db.schema = 1
    db.records = db.records or {}
    db.byGUID = db.byGUID or {}
    db.artisans = db.artisans or {}
    db.log = db.log or {}
    db.debug = db.debug ~= false
    db.serial = db.serial or 0
    H.db = db
    return true
end
function H.Artisan(guid)
    local a = H.db.artisans[guid]
    if not a then a = {counts = {}, total = 0}; H.db.artisans[guid] = a end
    a.categoryCounts = a.categoryCounts or {}
    a.materialCounts = a.materialCounts or {}
    return a
end
-- Keep current identity separate from immutable creation-time name snapshots.
function H.RememberPlayerName()
    if not H.db then return end
    local guid=H.Character()
    local full,first=H.PlayerName()
    if guid and full and first and full~=first then
        local a=H.Artisan(guid)
        a.observedName=full; a.observedFirstName=first; a.nameObserved=H.Now()
    end
    return full,first
end
function H.MakerText(r)
    if nonempty(r.makerFullName) then return r.makerFullName end
    local a=H.db and H.db.artisans[r.makerGUID]
    if a and a.observedFirstName==r.maker and nonempty(a.observedName) then
        return a.observedName -- legacy display fallback, not creation-time evidence
    end
    return nonempty(r.maker) or "Unknown"
end
function H.Commit(r)
    if not H.db or not r.makerGUID or not r.recipeID then return nil end
    local a = H.Artisan(r.makerGUID)
    local key = tostring(r.recipeID)
    local previous = a.counts[key] or 0
    r.previous = previous
    r.recipeNumber = previous + 1
    r.certificateSchema=2 -- per-record version, DB envelope stays schema 1
    r.classificationRule=H.classificationRule
    r.qualityRule=H.qualityRule
    r.materialLineage={schema=1,status="not tracked"} -- future immutable ancestry references
    r.materialID,r.materialName,r.classificationSource=H.Classify(r)
    local materialPrevious=0
    -- Category counters start with v0.0.5; never infer a historical category.
    if type(r.professionID)=="number" and r.professionID>0 and type(r.categoryID)=="number" and r.categoryID>0 then
        local categoryKey=tostring(r.professionID)..":"..tostring(r.categoryID)
        r.categoryNumber=(a.categoryCounts[categoryKey] or 0)+1
        a.categoryCounts[categoryKey]=r.categoryNumber
        if r.materialID then
            local key=categoryKey..":"..r.materialID
            materialPrevious=a.materialCounts[key] or 0
            r.materialPrevious=materialPrevious
            r.materialNumber=materialPrevious+1
            a.materialCounts[key]=r.materialNumber
        end
    end
    r.quality = H.Quality(r.difficulty,r.skill,previous,materialPrevious,r.recipeID,r.itemID,r.skillMax)
    a.counts[key] = r.recipeNumber
    a.total = a.total + 1
    H.db.serial = H.db.serial + 1
    r.serial = r.makerGUID..":"..H.db.serial
    r.workNumber = a.total
    r.certificateID = r.serial
    H.db.records[r.serial] = r
    if r.itemGUID and r.itemGUID:match("^Item%-") and r.stackMax == 1 and r.quantity == 1 then
        local existing = H.db.byGUID[r.itemGUID]
        if not existing then
            H.db.byGUID[r.itemGUID] = r.serial
        else
            -- A GUID collision invalidates lookup, never silently replaces a certificate.
            H.db.byGUID[r.itemGUID] = false
            H.Log("GUID collision; identity suppressed: "..r.itemGUID, true)
        end
    end
    H.Log("Recorded "..r.serial.." recipe="..r.recipeID.." quality="..r.quality.." via "..r.source.." category="..tostring(r.categoryID or "-").."/"..tostring(r.categoryName or "-").." groupNo="..tostring(r.categoryNumber or "-").." material="..tostring(r.materialID or "-").." materialNo="..tostring(r.materialNumber or "-").." classification="..r.classificationSource.." reagents="..tostring(r.reagentStatus or "unavailable"), true)
    return r
end
function H.LocationText(r)
    if r.subzone and r.subzone ~= "" and r.subzone ~= r.zone then
        return r.subzone..(r.zone and r.zone ~= "" and (", "..r.zone) or "")
    end
    return (r.zone and r.zone ~= "" and r.zone) or "Location unknown"
end
function H.DateText(r) return date("!%Y-%m-%d %H:%M:%S UTC", r.created) end
-- UTC epoch is retained; local wall time is derived at render time, not from locale.
-- Use the viewer's clock preference if available, otherwise the game locale.
local months={"Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"}
function H.LocalDateText(r)
    local t=H.Plain(H.Call(date,"*t",r.created),"table")
    if not t then return date("!%Y-%m-%d %H:%M UTC",r.created) end
    local locale=H.Plain(H.Call(GetLocale),"string") or "enUS"
    local style=H.db and H.db.timeStyle or "auto"
    local military=H.Plain(H.Call(C_CVar and C_CVar.GetCVarBool or GetCVarBool,"timeMgrUseMilitaryTime"),"boolean")
    if military==nil then military=(locale~="enUS") end
    if style=="12" then military=false elseif style=="24" then military=true end
    if style=="utc" then return date("!%Y-%m-%d %H:%M UTC",r.created) end
    local day
    if locale=="enUS" then day=string.format("%s %d, %d",months[t.month],t.day,t.year)
    elseif locale=="enGB" then day=string.format("%d %s %d",t.day,months[t.month],t.year)
    elseif locale=="koKR" or locale=="zhCN" or locale=="zhTW" or locale=="jaJP" then day=string.format("%04d-%02d-%02d",t.year,t.month,t.day)
    else day=string.format("%02d/%02d/%04d",t.day,t.month,t.year) end
    local clock
    if military then clock=string.format("%02d:%02d",t.hour,t.min)
    else clock=string.format("%d:%02d %s",(t.hour+11)%12+1,t.min,t.hour<12 and "AM" or "PM") end
    return day.." · "..clock
end
H.On("PLAYER_LOGIN",function() H.RememberPlayerName() end)
H.On("ADDON_LOADED", function(name)
    if name ~= "Handwrought" or not H.Init() then return end
    if H.SetupCrafting then H.SetupCrafting() end
    if H.SetupTooltip then H.SetupTooltip() end
    if H.SetupInventory then H.SetupInventory() end
    H.Print("v"..H.version.." loaded. /hw ledger | /hw report | /hw inspect")
    H.Log("Loaded version "..H.version, true)
end)
