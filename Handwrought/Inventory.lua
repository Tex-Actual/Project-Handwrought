local _, H = ...
-- Read-only, session-scoped diagnostic experiment. Never writes SavedVariables.
local enabled, bankOpen, baseline, previous, pending = false, false, nil, nil, false
local generation, dropped = 0, 0
local history, unavailable = {}, {}
local LIMIT = 180
local function add(s)
    history[#history+1] = date("!%H:%M:%S",H.Now()).." +"..string.format("%.2f",H.Clock()).." "..s
    if #history>LIMIT then table.remove(history,1); dropped=dropped+1 end
end
local function ids()
    local out, seen = {}, {}
    local function insert(id)
        id=H.Plain(id,"number")
        if id and id>=0 and not seen[id] then out[#out+1]=id; seen[id]=true end
    end
    local last=H.Plain(NUM_TOTAL_EQUIPPED_BAG_SLOTS,"number") or H.Plain(NUM_BAG_SLOTS,"number") or 4
    for i=0,math.min(last,5) do insert(i) end
    local e=Enum and Enum.BagIndex
    if e then insert(e.ReagentBag) end
    if bankOpen and e then
        for i=1,9 do insert(e["CharacterBankTab_"..i]) end
    end
    table.sort(out)
    return out
end
function H.InventorySnapshot()
    local s={at=H.Now(),tick=H.Clock(),bank=bankOpen,bags={}}
    local c=C_Container
    for _,id in ipairs(ids()) do
        local b={slots={}}; s.bags[id]=b
        local n=H.Plain(H.Call(c and c.GetContainerNumSlots,id),"number")
        if n and n>=0 and n<=1000 and n==math.floor(n) then
            b.size=n
            for slot=1,n do
                local ok,v=pcall(c.GetContainerItemInfo,id,slot)
                if ok and (not issecretvalue or not issecretvalue(v)) and v==nil then
                    b.slots[slot]=false -- known empty, distinct from unavailable
                elseif ok and H.Plain(v,"table") then
                    local item=H.Field(v,"itemID","number")
                    local count=H.Field(v,"stackCount","number")
                    if item and item>0 and count and count>0 then
                        local guid=H.GUIDAt(id,slot)
                        if guid and not guid:match("^Item%-") then guid=nil end
                        b.slots[slot]={id=item,count=count,guid=guid}
                    end
                end
            end
        end
    end
    return s
end
local function fmt(v)
    if v==nil then return "unavailable" end
    if v==false then return "empty" end
    return "item="..v.id.." x"..v.count.." GUID="..(v.guid or "unavailable")
end
local function sorted(a,b)
    local t,seen={},{}
    for _,m in ipairs({a,b or {}}) do
        for k in pairs(m) do if not seen[k] then seen[k]=true; t[#t+1]=k end end
    end
    table.sort(t); return t
end
function H.InventoryText(s)
    local lines={date("!%Y-%m-%d %H:%M:%S UTC",s.at).." tick="..string.format("%.2f",s.tick).." bankOpen="..tostring(s.bank)}
    for _,id in ipairs(sorted(s.bags)) do
        local b=s.bags[id]; local known,empty=0,0
        lines[#lines+1]="Bag "..id.." slots="..tostring(b.size or "unavailable")
        for i=1,b.size or 0 do
            local v=b.slots[i]
            if v~=nil then known=known+1 end
            if v==false then empty=empty+1 else lines[#lines+1]="  "..id..":"..i.." "..fmt(v) end
        end
        if b.size then lines[#lines+1]="  empty="..empty.." unreadable="..(b.size-known) end
    end
    return table.concat(lines,"\n")
end
local function same(a,b)
    if a==b then return true end
    return type(a)=="table" and type(b)=="table" and a.id==b.id and a.count==b.count and a.guid==b.guid
end
function H.InventoryDiff(a,b)
    local lines={}
    for _,id in ipairs(sorted(a.bags,b.bags)) do
        local x,y=a.bags[id],b.bags[id]
        if not x or not y or x.size==nil or y.size==nil or x.size~=y.size then
            lines[#lines+1]="Bag "..id.." visibility/size changed; not comparing slots ("..tostring(x and x.size or "unavailable").." -> "..tostring(y and y.size or "unavailable")..")"
        else
            for i=1,x.size do
                local old,new=x.slots[i],y.slots[i]
                if not same(old,new) then
                    lines[#lines+1]=id..":"..i.." "..fmt(old).." -> "..fmt(new)..((old==nil or new==nil) and " [visibility changed]" or "")
                end
            end
        end
    end
    return lines
end
local function sample(reason)
    local s=H.InventorySnapshot()
    if previous then
        local lines=H.InventoryDiff(previous,s)
        add(reason.." observed slot differences="..#lines)
        for i=1,math.min(#lines,30) do add("  "..lines[i]) end
        if #lines>30 then add("  additional differences omitted="..(#lines-30)) end
    else add(reason.." initial observation") end
    previous=s
end
local function schedule()
    if pending then return end
    pending=true
    local token=generation
    local function run()
        if token~=generation then return end
        pending=false
        if enabled then
            local ok,err=pcall(sample,"coalesced sample")
            if not ok then add("sample failed: "..tostring(err)) end
        end
    end
    if C_Timer and type(C_Timer.After)=="function" then C_Timer.After(.15,run) else run() end
end
function H.SetupInventory()
    local events={"BAG_UPDATE","BAG_UPDATE_DELAYED","BAG_CONTAINER_UPDATE","ITEM_LOCK_CHANGED",
        "BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED","PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED",
        "PLAYER_ENTERING_WORLD","MAIL_SHOW","MAIL_CLOSED","MAIL_INBOX_UPDATE","MAIL_SEND_INFO_UPDATE",
        "TRADE_SHOW","TRADE_CLOSED","MERCHANT_SHOW","MERCHANT_CLOSED",
        "TRADE_SKILL_CRAFT_BEGIN","TRADE_SKILL_ITEM_CRAFTED_RESULT","UNIT_SPELLCAST_SUCCEEDED","UNIT_SPELLCAST_INTERRUPTED"}
    local function observe(event,...)
        if event=="BANKFRAME_OPENED" then bankOpen=true elseif event=="BANKFRAME_CLOSED" then bankOpen=false end
        if not enabled then return end
        if event:match("^UNIT_") and H.Plain((...),"string")~="player" then return end
        local args={}
        for i=1,math.min(select("#",...),4) do
            local v=select(i,...)
            local n=H.Plain(v,"number")
            if n then args[#args+1]="arg"..i.."="..n end
        end
        if event=="TRADE_SKILL_ITEM_CRAFTED_RESULT" then
            local v=(...)
            local id=H.Field(v,"itemID","number"); local q=H.Field(v,"quantity","number"); local guid=H.Field(v,"itemGUID","string")
            args[#args+1]="item="..tostring(id or "?").." qty="..tostring(q or "?").." GUID="..(guid and guid:match("^Item%-") and guid or "unavailable")
        end
        add(event.." "..table.concat(args," "))
        schedule()
    end
    local function register(event)
        if not H.On(event,function(...) observe(event,...) end) then unavailable[#unavailable+1]=event end
    end
    for _,event in ipairs(events) do register(event) end
end
function H.InventoryCommand(cmd,arg,show)
    if cmd=="inventory" then
        show("Handwrought - Inventory",H.InventoryText(H.InventorySnapshot()))
    elseif arg=="debug" or arg=="debug on" or arg=="debug off" then
        local want=arg=="debug on" or (arg=="debug" and not enabled)
        if want~=enabled then
            generation=generation+1; pending=false; enabled=want
            if enabled then previous=nil; sample("debug enabled") else add("debug disabled") end
        end
        H.Print("Inventory diagnostics "..(enabled and "on" or "off").." (session only)")
    elseif arg=="snapshot" then
        baseline=H.InventorySnapshot(); add("manual baseline")
        H.Print("Inventory baseline captured. Use /hw lineage diff after one action.")
    elseif arg=="diff" then
        if not baseline then H.Print("Capture /hw lineage snapshot first."); return end
        local current=H.InventorySnapshot(); local lines=H.InventoryDiff(baseline,current)
        add("manual diff: "..#lines.." observed changes")
        show("Handwrought - Inventory diff","Baseline "..date("!%H:%M:%S UTC",baseline.at).." -> "..date("!%H:%M:%S UTC",current.at).."\n"..(#lines>0 and table.concat(lines,"\n") or "No observed slot differences").."\nObservations only; not evidence of consumption or contributors.")
    elseif arg=="report" then
        local v,b,_,interface=GetBuildInfo()
        local lines={"Handwrought "..H.version.." inventory diagnostics","Client "..tostring(v).." build "..tostring(b).." interface "..tostring(interface),
            "Debug="..tostring(enabled).." | dropped history lines="..dropped,
            "Unavailable event registrations: "..(#unavailable>0 and table.concat(unavailable,", ") or "none reported"),
            "Session only. Character bags and visible character-bank tabs; no account bank, mail contents, cursor or equipment scan. Raw item GUIDs: redact before public sharing.",
            "BASELINE",baseline and H.InventoryText(baseline) or "none",
            "CURRENT",H.InventoryText(H.InventorySnapshot()),"EVENTS (UTC time + session tick)"}
        for _,line in ipairs(history) do lines[#lines+1]=line end
        show("Handwrought - Lineage diagnostics",table.concat(lines,"\n"))
    elseif arg=="clear" then
        history={}; dropped=0; baseline=nil; previous=nil
        H.Print("Inventory diagnostic history and baseline cleared; crafting history untouched.")
    else
        H.Print("/hw inventory | /hw lineage debug [on/off] | snapshot | diff | report | clear (session only)")
    end
end
