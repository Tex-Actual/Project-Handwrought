-- Offline deterministic smoke tests; no real client API execution.
local dir=arg[1] or "Handwrought"
local H={}; local now=0; local timers={}; local bag={}; local skill=101; local difficulty=2; local output=2847; local maxstack=1; local quantity=1
local printed={}; local realprint=print; print=function(s) printed[#printed+1]=s end
function CreateFrame() return {RegisterEvent=function() end,SetScript=function(self,k,v) self[k]=v end} end
function GetServerTime() return 1795881600+math.floor(now) end
function GetTime() return now end
function date(...) return os.date(...) end
function time() return os.time() end
local playerGUID="Player-1-0001"
function UnitGUID() return playerGUID end
local surname="Wolfebane"; local locale="enUS"; local military=nil
function UnitName() return "Tester",surname end
function GetUnitName() return "Tester "..surname end
function GetLocale() return locale end
function GetCVarBool() return military end
function GetRealmName() return "Test Realm" end
function GetGuildInfo() return "Guild" end
function GetRealZoneText() return "Ironforge" end
function GetSubZoneText() return "The Great Forge" end
function GetBuildInfo() return "1.60.1","test","test",16001 end
function hooksecurefunc(t,k,fn) local old=t[k]; t[k]=function(...) old(...); fn(...) end end
C_Timer={After=function(delay,fn) timers[#timers+1]={at=now+delay,fn=fn} end}
local function advance(t) now=now+t; local old=timers; timers={}; for _,v in ipairs(old) do if v.at<=now then v.fn() else timers[#timers+1]=v end end end
local categoryID=42; local professionID=164; local categoryName="Mail Bracers"
C_TradeSkillUI={GetRecipeInfo=function(id) if id==100 or id==101 then return {learned=true,name="Test recipe "..id,relativeDifficulty=difficulty,categoryID=categoryID} end end,
GetCategoryInfo=function(id) if id==categoryID then return {name=categoryName} end end,
GetProfessionInfoByRecipeID=function() return {skillLevel=skill,maxSkillLevel=150,skillModifier=0,professionName="Blacksmithing",professionID=professionID} end,
GetRecipeSchematic=function() return {outputItemID=output,recipeType=1,quantityMin=quantity,quantityMax=quantity} end,CraftRecipe=function() end}
C_Container={GetContainerNumSlots=function(b) return b==0 and 10 or 0 end,GetContainerItemInfo=function(b,s) return b==0 and bag[s] or nil end}
ItemLocation={CreateFromBagAndSlot=function(_,b,s) return {b=b,s=s} end}
C_Item={GetItemGUID=function(loc) return bag[loc.s] and bag[loc.s].guid end,GetItemMaxStackSizeByID=function() return maxstack end}
Enum={TooltipDataType={Item=0}}; local tooltipCallback,preCallback,lineCallback; ITEM_CREATED_BY="|cff00ff00<Made by %s>|r"; TooltipDataProcessor={AllTypes="ALL",AddTooltipPostCall=function(_,f) tooltipCallback=f end,AddTooltipPreCall=function(_,f) preCallback=f end,AddLinePostCall=function(_,f) lineCallback=f end}
GameTooltip={lines={},colors={},AddLine=function(self,s,r,g,b) self.lines[#self.lines+1]=s; self.colors[#self.lines]={r,g,b} end}; SlashCmdList={}
for _,f in ipairs({"Core","Craftsmanship","Identity","Crafting","Tooltip","UI"}) do assert(loadfile(dir.."/"..f..".lua"))("Handwrought",H) end
local function fire(e,...) H.events.OnEvent(H.events,e,...) end
fire("ADDON_LOADED","Handwrought"); fire("PLAYER_LOGIN"); fire("TRADE_SKILL_SHOW")
assert(H.db.schema==1 and tooltipCallback)
assert(H.Quality(0,101,50)=="Apprentice")
assert(H.Quality(1,225,50)=="Journeyman")
assert(H.Quality(3,50,0)=="Masterwork")
assert(H.Quality(0,300,0)=="Journeyman")
assert(H.Quality(0,300,4)=="Journeyman")
assert(H.Quality(0,300,5)=="Artisan")
assert(H.Quality(1,300,20)=="Masterwork")
assert(H.Quality(2,300,0)=="Artisan")
assert(H.Quality(nil,300,50)=="Unknown")
local function start(n) C_TradeSkillUI.CraftRecipe(100,1); fire("TRADE_SKILL_CRAFT_BEGIN",100); fire("UNIT_SPELLCAST_SENT","player","","Cast-"..n,100); fire("UNIT_SPELLCAST_START","player","Cast-"..n,100) end
local function result(guid,op) fire("TRADE_SKILL_ITEM_CRAFTED_RESULT",{itemID=output,quantity=quantity,itemGUID=guid,operationID=op}) end
local function succeeded(n) fire("UNIT_SPELLCAST_SUCCEEDED","player","Cast-"..n,100) end
start(1); skill=102; difficulty=3; result("Item-A",1); succeeded(1); result("Item-A",1); advance(1)
local a=H.db.artisans["Player-1-0001"]; assert(a.total==1)
local r=H.Lookup("Item-A",output); assert(r and r.skill==101 and r.quality=="Artisan" and r.recipeNumber==1)
assert(not H.Lookup("Item-A",999)); tooltipCallback(GameTooltip,{guid="Item-A",id=output}); assert(#GameTooltip.lines>0)
local count=#GameTooltip.lines; tooltipCallback(GameTooltip,{id=output}); assert(#GameTooltip.lines==count)
start(2); result("Item-B",2); succeeded(2); advance(1); assert(a.total==2 and H.Lookup("Item-B",output).quality=="Masterwork")
start(3); fire("UNIT_SPELLCAST_INTERRUPTED","player","Cast-3",100); advance(1); assert(a.total==2)
-- Success and matching bag evidence, no result: ledger only.
start(4); succeeded(4); bag[1]={itemID=output,stackCount=1,guid="Item-C"}; advance(1); assert(a.total==3 and not H.Lookup("Item-C",output))
-- No output, no record.
start(5); succeeded(5); advance(1); assert(a.total==3)
-- Stackables have ledger entries but never item certificates.
output=2840; maxstack=20; quantity=2; start(6); result("Item-Stack",6); succeeded(6); advance(1); assert(a.total==4 and not H.Lookup("Item-Stack",output))
-- Unmatched result is ignored.
fire("TRADE_SKILL_ITEM_CRAFTED_RESULT",{itemID=999,quantity=1,itemGUID="Item-Z",operationID=7}); assert(a.total==4)
-- Consecutive casts in a single bulk request.
output=2847; maxstack=1; quantity=1; start(7); result("Item-D",7); succeeded(7); advance(.1); fire("UNIT_SPELLCAST_START","player","Cast-8",100); result("Item-E",8); succeeded(8); advance(1); assert(a.total==6 and H.Lookup("Item-E",output))
-- Reused item GUID must not silently overwrite history.
start(9); result("Item-A",9); succeeded(9); advance(1); assert(a.total==7 and not H.Lookup("Item-A",output))
-- Live build 71139: SUCCEEDED -> next CRAFT_BEGIN -> previous RESULT -> next SENT/START.
output=3576; maxstack=20; quantity=1; bag={}; skill=151; difficulty=3
local baseline=a.total
start(10)
for i=10,17 do
    advance(3); succeeded(i)
    if i<17 then fire("TRADE_SKILL_CRAFT_BEGIN",100) end
    result("Item-TinStack",0)
    bag[1]={itemID=output,stackCount=i-9,guid="Item-TinStack"}
    assert(a.total==baseline+i-9)
    if i<17 then
        advance(.1); fire("UNIT_SPELLCAST_SENT","player","","Cast-"..(i+1),100)
        fire("UNIT_SPELLCAST_START","player","Cast-"..(i+1),100)
    end
end
advance(1); assert(a.total==baseline+8 and not H.Lookup("Item-TinStack",output))
-- Skill-up and difficulty change between success and next-craft announcement.
output=2847; maxstack=1; skill=101; difficulty=1; start(18); advance(3); succeeded(18)
skill=102; difficulty=2; fire("TRADE_SKILL_CRAFT_BEGIN",100); result("Item-F",0)
local first=assert(H.Lookup("Item-F",output)); assert(first.skill==101 and first.quality=="Journeyman")
fire("UNIT_SPELLCAST_SENT","player","","Cast-19",100)
advance(2); skill=103; difficulty=3; fire("UNIT_SPELLCAST_START","player","Cast-19",100)
advance(3); succeeded(19); result("Item-G",0)
local second=assert(H.Lookup("Item-G",output)); assert(second.skill==102 and second.quality=="Artisan")
advance(1); assert(a.total==baseline+10)
-- New records retain the creation-time full name, including after name changes.
assert(r.maker=="Tester" and r.makerFullName=="Tester Wolfebane")
assert(H.MakerText(r)=="Tester Wolfebane")
local legacy={makerGUID=r.makerGUID,maker="Tester"}
assert(H.MakerText(legacy)=="Tester Wolfebane" and legacy.makerFullName==nil)
assert(H.MakerText({makerGUID="Other-GUID",maker="Tester"})=="Tester")
assert(H.MakerText({makerGUID=r.makerGUID,maker="Different"})=="Different")
surname="Newname"; H.RememberPlayerName(); assert(H.MakerText(r)=="Tester Wolfebane")
assert(H.MakerText(legacy)=="Tester Newname")
local helper=GetUnitName; GetUnitName=nil; assert(H.PlayerName()=="Tester Newname"); GetUnitName=helper
-- Check minimal tooltip text and canonical rare color on an unambiguous item.
GameTooltip.lines={}; GameTooltip.colors={}; tooltipCallback(GameTooltip,{guid="Item-G",id=output})
assert(#GameTooltip.lines==6 and GameTooltip.lines[2]=="Artisan Craftsmanship")
assert(GameTooltip.lines[3]=="Crafted by Tester Wolfebane")
assert(GameTooltip.lines[6]=="Mail Bracers No. "..second.categoryNumber)
local color=GameTooltip.colors[2]; assert(color[1]==0 and color[2]==112/255 and color[3]==221/255)
-- Simulate Forever's line-by-line rendering; native price is added after maker.
local function render(guid,makerLine)
    GameTooltip.lines={}; GameTooltip.colors={}
    local data={guid=guid,id=output}
    GameTooltip.GetProcessingTooltipInfo=function() return {tooltipData=data} end
    preCallback(GameTooltip,data)
    GameTooltip:AddLine("Item name")
    if makerLine then
        GameTooltip:AddLine(makerLine)
        lineCallback(GameTooltip,{leftText=makerLine})
    end
    GameTooltip:AddLine("Sell Price")
    lineCallback(GameTooltip,{leftText="Sell Price"})
    tooltipCallback(GameTooltip,data)
    return GameTooltip.lines
end
local l=render("Item-G","<Made by Tester Wolfebane>")
assert(#l==7 and l[2]=="<Made by Tester Wolfebane>" and l[3]=="Artisan Craftsmanship" and l[6]=="Mail Bracers No. "..second.categoryNumber and l[7]=="Sell Price")
assert(#render("Item-G","<Made by Tester Wolfebane>")==7)
l=render("Item-G",nil); assert(#l==8 and l[2]=="Sell Price" and l[5]=="Crafted by Tester Wolfebane")
l=render("Item-G","<Made by Someone Else>"); assert(#l==9 and l[3]=="Sell Price" and l[6]=="Crafted by Tester Wolfebane")
l=render("Unknown","<Made by Tester Wolfebane>"); assert(#l==3)
ITEM_CREATED_BY="|cff00ff00<Hergestellt von %s>|r"
l=render("Item-G","|cff00ff00<Hergestellt von Tester Wolfebane>|r"); assert(#l==7 and l[3]=="Artisan Craftsmanship")
ITEM_CREATED_BY="|cff00ff00<Made by %s>|r"
assert(H.qualityColors.Apprentice[1]==1 and H.qualityColors.Journeyman[1]==30/255 and H.qualityColors.Masterwork[1]==163/255 and H.qualityColors.Legendary[2]==128/255)
-- Known UTC instant, run in America/Chicago and UTC separately to verify actual local conversion.
local stamp={created=1795904079} -- 2026-11-28 22:14:39 UTC
local localClock=os.date("*t",stamp.created)
local expectedHour=(localClock.hour+11)%12+1
assert(H.LocalDateText(stamp):match(string.format("%d:%02d %s$",expectedHour,localClock.min,localClock.hour<12 and "AM" or "PM")))
assert(H.DateText(stamp)==os.date("!%Y-%m-%d %H:%M:%S UTC",stamp.created))
military=true; assert(H.LocalDateText(stamp):match(string.format("%02d:%02d$",localClock.hour,localClock.min)))
H.db.timeStyle="12"; assert(H.LocalDateText(stamp):match("[AP]M$"))
H.db.timeStyle="24"; assert(not H.LocalDateText(stamp):match("[AP]M$"))
H.db.timeStyle="utc"; assert(H.LocalDateText(stamp)==os.date("!%Y-%m-%d %H:%M UTC",stamp.created))
H.db.timeStyle="auto"; military=nil; locale="enGB"; assert(H.LocalDateText(stamp):match("^%d+ %a+ %d%d%d%d"))
-- Midnight and noon, local date rollover and DST are delegated to the host date function.
locale="enUS"; H.db.timeStyle="12"
for _,hour in ipairs({0,12}) do
    local t=os.time({year=2026,month=11,day=28,hour=hour,min=1,sec=59})
    assert(H.LocalDateText({created=t}):match(hour==0 and "12:01 AM$" or "12:01 PM$"))
end
-- Category counting across different recipes, profession scopes, characters and reloads.
local function craftRecipe(id,n,guid)
    C_TradeSkillUI.CraftRecipe(id,1); fire("TRADE_SKILL_CRAFT_BEGIN",id)
    fire("UNIT_SPELLCAST_SENT","player","","Cast-"..n,id)
    fire("UNIT_SPELLCAST_START","player","Cast-"..n,id)
    fire("UNIT_SPELLCAST_SUCCEEDED","player","Cast-"..n,id)
    result(guid,n); advance(1)
    return assert(H.Lookup(guid,output))
end
local baselineGroup=a.categoryCounts["164:42"]
local oldRecipe=a.counts["100"]
local cross=craftRecipe(101,20,"Item-Cross")
assert(cross.recipeNumber==1 and cross.categoryNumber==baselineGroup+1 and a.counts["100"]==oldRecipe)
assert(cross.categoryID==42 and cross.categoryName=="Mail Bracers")
categoryID=43; categoryName="Mail Helmets"
local helm=craftRecipe(101,21,"Item-Helm"); assert(helm.categoryNumber==1 and helm.recipeNumber==2)
categoryID=42; categoryName="Mail Bracers"; professionID=165
assert(craftRecipe(101,22,"Item-OtherProfession").categoryNumber==1)
professionID=164; playerGUID="Player-1-0002"
assert(craftRecipe(101,23,"Item-OtherPlayer").categoryNumber==1)
playerGUID="Player-1-0001"; H.Init()
assert(craftRecipe(101,24,"Item-AfterReload").categoryNumber==baselineGroup+2)
-- Missing name/API should not break crafting or invent a tooltip label.
local categoryAPI=C_TradeSkillUI.GetCategoryInfo; C_TradeSkillUI.GetCategoryInfo=nil
local missing=craftRecipe(101,25,"Item-NoName"); assert(missing.categoryNumber==baselineGroup+3 and not missing.categoryName)
C_TradeSkillUI.GetCategoryInfo=categoryAPI; categoryID=nil
local noID=craftRecipe(101,26,"Item-NoID"); assert(not noID.categoryNumber)
-- Legacy records remain usable and omit the category and skill lines.
second.categoryID=nil; second.categoryName=nil; second.categoryNumber=nil
l=render("Item-G","<Made by Tester Wolfebane>"); assert(#l==6 and l[6]=="Sell Price")
for _,line in ipairs(l) do assert(not line:find("Blacksmithing") and not line:find("Recorded work") and not line:find("Mail Bracers")) end
assert(second.skill==102 and second.recipeNumber~=nil)
-- Cancellation does not advance category counts, and stackable/multi-output counts once.
categoryID=42; local prev=a.categoryCounts["164:42"]
start(27); fire("UNIT_SPELLCAST_INTERRUPTED","player","Cast-27",100); advance(1); assert(a.categoryCounts["164:42"]==prev)
maxstack=20; quantity=3; output=3576; start(28); succeeded(28); result("Item-Batch",28); advance(1); assert(a.categoryCounts["164:42"]==prev+1 and not H.Lookup("Item-Batch",output))
for _,line in ipairs(H.db.log) do assert(not line:find("ERROR"),line) end
realprint("PASS: quality boundaries, pre-craft skill, repeated crafts, result deduplication, cancellation, fallback, no-output rejection, stackable safety, exact lookup, GUID collision, tooltip smoke tests, live-order bulk regression, skill-up boundary and delayed START, full names, legacy name fallback, compact tooltip, rarity colors, local/UTC and clock formats, category counters, legacy records, missing category data, cross-recipe/profession/character scope, persistence, cancellation and multi-output counts")
