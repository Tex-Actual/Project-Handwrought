local _, H = ...
local active, intent, windowOpen
local recent = {}
local function str(v) return tostring(v or "-") end
local function field(t,k,kind) return H.Field(t,k,kind) end
local function recipe(id)
    if not C_TradeSkillUI or not id then return nil end
    local r = H.Call(C_TradeSkillUI.GetRecipeInfo,id)
    if not field(r,"learned","boolean") then return nil end
    return r
end
local function snapshot(id, origin, castGUID)
    local r = recipe(id)
    if not r then H.Log("No learned recipe for "..str(id).." ("..origin..")"); return nil end
    local p = H.Call(C_TradeSkillUI.GetProfessionInfoByRecipeID,id)
    local s = H.Call(C_TradeSkillUI.GetRecipeSchematic,id,false)
    local output = field(s,"outputItemID","number")
    local kind = field(s,"recipeType","number")
    -- Item production only. Enchanting without a tangible output and gathering are diagnostic-only.
    if not output or output <= 0 or (kind and kind ~= 1) then
        H.Log("Non-item or unknown output recipe="..id.." type="..str(kind)); return nil
    end
    local maker = H.Character()
    if not maker then H.Log("Player GUID unavailable",true); return nil end
    local fullName,firstName=H.RememberPlayerName()
    local categoryID=field(r,"categoryID","number")
    local category=categoryID and categoryID>0 and H.Call(C_TradeSkillUI.GetCategoryInfo,categoryID)
    local categoryName=field(category,"name","string")
    if categoryName and not categoryName:match("%S") then categoryName=nil end
    local ctx = {recipeID=id, recipeName=field(r,"name","string"), categoryID=categoryID, categoryName=categoryName,
        difficulty=field(r,"relativeDifficulty","number"),
        skill=field(p,"skillLevel","number"), skillMax=field(p,"maxSkillLevel","number"),
        skillModifier=field(p,"skillModifier","number"), profession=field(p,"professionName","string"),
        professionID=field(p,"professionID","number"), itemID=output,
        quantityMin=field(s,"quantityMin","number"), quantityMax=field(s,"quantityMax","number"),
        stackMax=H.StackMax(output), makerGUID=maker, maker=firstName or fullName, makerFullName=fullName, realm=H.Plain(H.Call(GetRealmName),"string"),
        guild=H.Plain(H.Call(GetGuildInfo,"player"),"string"),
        zone=H.Plain(H.Call(GetRealZoneText),"string"), subzone=H.Plain(H.Call(GetSubZoneText),"string"),
        started=H.Now(), tick=H.Clock(), origin=origin, castGUID=castGUID, before=H.Bags(output)}
    ctx.parentProfessionID=field(p,"parentProfessionID","number")
    ctx.professionEnum=field(p,"profession","number")
    ctx.reagents,ctx.reagentStatus=H.ReagentSnapshot(s)
    H.Log("Snapshot "..origin.." recipe="..id.." output="..output.." difficulty="..str(ctx.difficulty).." skill="..str(ctx.skill).."/"..str(ctx.skillMax).." modifier="..str(ctx.skillModifier).." stackMax="..str(ctx.stackMax).." bagCount="..str(ctx.before and ctx.before.total).." category="..str(ctx.categoryID).."/"..str(ctx.categoryName))
    return ctx
end
local function commit(ctx, quantity, guid, link, source)
    if ctx.done or ctx.cancelled or not quantity or quantity < 1 then return end
    local r = {}
    for _, k in ipairs({"recipeID","recipeName","categoryID","categoryName","difficulty","skill","skillMax","skillModifier","profession","professionID","parentProfessionID","professionEnum","reagents","reagentStatus","itemID","makerGUID","maker","makerFullName","realm","guild"}) do r[k]=ctx[k] end
    r.zone=H.Plain(H.Call(GetRealZoneText),"string") or ctx.zone
    r.subzone=H.Plain(H.Call(GetSubZoneText),"string") or ctx.subzone
    r.created=H.Now(); r.started=ctx.started; r.quantity=quantity; r.itemGUID=guid; r.link=link
    r.stackMax=ctx.stackMax or H.StackMax(ctx.itemID); r.source=source; r.snapshotSource=ctx.origin
    local saved=H.Commit(r)
    if not saved then return end
    ctx.done=true; ctx.finished=H.Clock()
    recent[#recent+1]=ctx
    while #recent>20 do table.remove(recent,1) end
    H.Print((r.recipeName or ("Recipe "..r.recipeID)).." — "..r.quality.." (work #"..r.recipeNumber..", x"..quantity..")"..((guid and r.stackMax==1 and quantity==1) and "" or " [ledger only]"))
    return saved
end
local function begin(id, origin, castGUID)
    -- A cast GUID remains authoritative even if SENT and START are far apart.
    if active and active.recipeID==id and castGUID and active.castGUID==castGUID then return end
    -- Forever build 71139 can announce the next bulk craft between SUCCEEDED
    -- and the previous ITEM_CRAFTED_RESULT. Keep the successful snapshot intact.
    -- The next distinct SENT/START will create the next context.
    if active and not active.done and not active.cancelled and active.success and not castGUID then
        H.Log("Deferred "..origin.." while awaiting result recipe="..active.recipeID)
        return
    end
    if active and not active.cancelled and active.recipeID==id and H.Clock()-active.tick<1.5 then
        -- Begin/SENT/START may describe the same cast. A distinct cast GUID takes precedence.
        if not active.done and not active.success and (not castGUID or not active.castGUID or active.castGUID==castGUID) then
            active.castGUID=castGUID or active.castGUID
            return
        end
        if active.done and castGUID and active.castGUID==castGUID then return end
    end
    if active and not active.done and not active.cancelled then
        H.Log("Replacing unrecorded context recipe="..active.recipeID.." success="..str(active.success),true)
    end
    active=snapshot(id,origin,castGUID)
end
local function intentFor(id)
    return intent and intent.id==id and H.Clock()-intent.tick<120
end
local function successFallback(ctx)
    if active~=ctx or ctx.done or ctx.cancelled or not ctx.success then return end
    local after=H.Bags(ctx.itemID)
    if not ctx.before or not after or not ctx.before.complete or not after.complete then
        H.Log("Fallback skipped: incomplete bag evidence",true); return
    end
    local delta=after.total-ctx.before.total
    if not ctx.quantityMin or not ctx.quantityMax or delta<1 or delta<ctx.quantityMin or delta>ctx.quantityMax then
        H.Log("Fallback skipped: output delta="..delta.." expected="..str(ctx.quantityMin)..".."..str(ctx.quantityMax),true); return
    end
    -- Inferred result: ledger only. Do not assign an instance certificate from a bag delta.
    H.Log("Fallback new GUID candidate="..str(H.NewGUID(ctx.before,after)))
    commit(ctx,delta,nil,nil,"cast+bag (inferred)")
end
local function handleResult(data)
    local id=field(data,"itemID","number")
    local quantity=field(data,"quantity","number")
    local guid=field(data,"itemGUID","string")
    local link=field(data,"hyperlink","string")
    local operation=field(data,"operationID","number")
    H.Log("RESULT id="..str(id).." qty="..str(quantity).." guid="..str(guid).." op="..str(operation).." enchant="..str(field(data,"isEnchant","boolean")))
    if not id or not quantity or quantity<1 or field(data,"isEnchant","boolean") or field(data,"bonusCraft","boolean") or field(data,"firstCraftReward","boolean") then return end
    -- Repeated results with a nonzero matching operation and same item are ignored in a short window.
    for i=#recent,1,-1 do
        local old=recent[i]
        if H.Clock()-old.finished>3 then break end
        if operation and operation~=0 and old.operation==operation and old.itemID==id and old.resultGUID==guid then
            H.Log("Duplicate result ignored"); return
        end
    end
    if not active or active.cancelled or active.done or active.itemID~=id or H.Clock()-active.tick>120 then
        H.Log("Unmatched result; no record created",true); return
    end
    active.operation=operation; active.resultGUID=guid
    if guid and not guid:match("^Item%-") then H.Log("Non-item result GUID; identity suppressed",true); guid=nil end
    commit(active,quantity,guid,link,"craft result")
end
function H.SetupCrafting()
    H.On("TRADE_SKILL_SHOW",function() windowOpen=true; H.Log("TRADE_SKILL_SHOW") end)
    H.On("TRADE_SKILL_CLOSE",function() windowOpen=false; H.Log("TRADE_SKILL_CLOSE") end)
    H.On("TRADE_SKILL_CRAFT_BEGIN",function(id)
        id=H.Plain(id,"number"); if not id then return end
        H.Log("CRAFT_BEGIN recipe="..id)
        intent={id=id,tick=H.Clock()}; begin(id,"craft begin")
    end)
    H.On("TRADE_SKILL_ITEM_CRAFTED_RESULT",handleResult)
    local function cast(event,unit,castGUID,id)
        if H.Plain(unit,"string")~="player" then return end
        id=H.Plain(id,"number"); castGUID=H.Plain(castGUID,"string")
        if not id then return end
        -- Restrict diagnostics to known crafting contexts; unrelated spells never become records.
        if not (intentFor(id) or (active and active.recipeID==id) or (windowOpen and recipe(id))) then return end
        H.Log(event.." spell="..id.." cast="..str(castGUID))
        if event=="START" or event=="SENT" then
            begin(id,event,castGUID)
        elseif event=="SUCCEEDED" then
            if active and active.recipeID==id and not active.cancelled and (not active.castGUID or not castGUID or active.castGUID==castGUID) then
                active.success=true
                if not active.done then
                    local ctx=active
                    C_Timer.After(.8,function()
                        local ok,err=pcall(successFallback,ctx)
                        if not ok then H.Log("Fallback error: "..tostring(err),true) end
                    end)
                end
            else H.Log("Success without matching pre-craft snapshot",true) end
        elseif active and active.recipeID==id and not active.done and not active.success and (not active.castGUID or not castGUID or active.castGUID==castGUID) then
            active.cancelled=true
        end
    end
    H.On("UNIT_SPELLCAST_SENT",function(unit,_,guid,id) cast("SENT",unit,guid,id) end)
    H.On("UNIT_SPELLCAST_START",function(...) cast("START",...) end)
    H.On("UNIT_SPELLCAST_SUCCEEDED",function(...) cast("SUCCEEDED",...) end)
    H.On("UNIT_SPELLCAST_FAILED",function(...) cast("FAILED",...) end)
    H.On("UNIT_SPELLCAST_INTERRUPTED",function(...) cast("INTERRUPTED",...) end)
    if C_TradeSkillUI and type(C_TradeSkillUI.CraftRecipe)=="function" and hooksecurefunc then
        local ok=pcall(hooksecurefunc,C_TradeSkillUI,"CraftRecipe",function(id,num)
            id=H.Plain(id,"number"); num=H.Plain(num,"number")
            if not id then return end
            H.Log("CraftRecipe hook recipe="..id.." casts="..str(num))
            intent={id=id,tick=H.Clock()}
            if not active or active.recipeID~=id or active.cancelled or active.done or H.Clock()-active.tick>2 then begin(id,"craft hook") end
        end)
        H.Log("CraftRecipe hook installed="..tostring(ok),true)
    end
end
