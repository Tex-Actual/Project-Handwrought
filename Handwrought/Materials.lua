local _, H = ...
-- Stable, language-independent material families. English display labels for alpha.
H.classificationRule=1
local metal,cloth,leather={},{},{}
local names={}
local function family(map,key,name,ids)
    names[key]=name
    for _,id in ipairs(ids) do map[id]=key end
end
family(metal,"copper","Copper",{2840})
family(metal,"tin","Tin",{3576})
family(metal,"bronze","Bronze",{2841})
family(metal,"iron","Iron",{3575})
family(metal,"steel","Steel",{3859})
family(metal,"mithril","Mithril",{3860})
family(metal,"truesilver","Truesilver",{6037})
family(metal,"silver","Silver",{2842})
family(metal,"gold","Gold",{3577})
family(metal,"thorium","Thorium",{12359})
family(metal,"dark_iron","Dark Iron",{11371})
family(metal,"arcanite","Arcanite",{12360})
family(metal,"enchanted_thorium","Enchanted Thorium",{12655})
family(metal,"elementium","Elementium",{17771})
-- Forever-specific materials, verified against build 71139 community data.
family(metal,"heavy_thorium","Heavy Thorium",{251291})
family(metal,"azerothium","Azerothium",{249726})
family(metal,"legionite","Legionite",{251290})
family(cloth,"linen","Linen",{2589,2996})
family(cloth,"wool","Wool",{2592,2997})
family(cloth,"silk","Silk",{4306,4305})
family(cloth,"mageweave","Mageweave",{4338,4339})
family(cloth,"runecloth","Runecloth",{14047,14048})
family(cloth,"mooncloth","Mooncloth",{14342})
family(cloth,"felcloth","Felcloth",{14256})
family(leather,"light_leather","Light Leather",{2318,783,4231})
family(leather,"medium_leather","Medium Leather",{2319,4232,4233})
family(leather,"heavy_leather","Heavy Leather",{4234,4235,4236})
family(leather,"thick_leather","Thick Leather",{4304,8169,8172})
family(leather,"rugged_leather","Rugged Leather",{8170,8171,15407})
family(leather,"dragonscale","Dragonscale",{8165,15412,15414,15415})
family(leather,"devilsaur","Devilsaur",{15417})
family(leather,"core_leather","Core Leather",{17012})
family(leather,"warbear","Warbear",{15419})
family(leather,"enchanted_leather","Enchanted Leather",{12810})
-- Explicit exceptions are keyed by BOTH recipe and output, never just a name.
local overrides={[21161]={output=17193,material="arcanite"}}
local skills={[164]="Blacksmithing",[165]="Leatherworking",[197]="Tailoring",[202]="Engineering",[186]="Mining",[129]="FirstAid"}
local function profession(r)
    local p=skills[r.parentProfessionID] or skills[r.professionID]
    if p then return p end
    -- Some clients expose a different skill-line ID; native enum is preferred.
    local e=Enum and Enum.Profession
    if e and r.professionEnum~=nil then
        for _,k in ipairs({"Blacksmithing","Leatherworking","Tailoring","Engineering","Mining","FirstAid"}) do
            if e[k]~=nil and e[k]==r.professionEnum then return k end
        end
    end
    local n=r.profession
    if n=="First Aid" then return "FirstAid" end
    if n=="Blacksmithing" or n=="Leatherworking" or n=="Tailoring" or n=="Engineering" or n=="Mining" then return n end
end
-- Copy requirements, not consumed inventory. Preserve options, currencies and
-- variable quantities, so alternatives are never falsely counted as all consumed.
function H.ReagentSnapshot(s)
    local slots=H.Field(s,"reagentSlotSchematics","table")
    if not slots then return nil,"unavailable" end
    local out,complete={},true
    for _,slot in ipairs(slots) do
        local v={quantity=H.Field(slot,"quantityRequired","number"),required=H.Field(slot,"required","boolean"),
            slotIndex=H.Field(slot,"slotIndex","number"),dataSlotIndex=H.Field(slot,"dataSlotIndex","number"),
            reagentType=H.Field(slot,"reagentType","number"),hidden=H.Field(slot,"hiddenInCraftingForm","boolean"),options={},variableQuantities={}}
        local opts=H.Field(slot,"reagents","table")
        for _,opt in ipairs(opts or {}) do
            local id=H.Field(opt,"itemID","number"); local currency=H.Field(opt,"currencyID","number")
            if id and id>0 then v.options[#v.options+1]={itemID=id}
            elseif currency and currency>0 then v.options[#v.options+1]={currencyID=currency}
            else complete=false end
        end
        local vars=H.Field(slot,"variableQuantities","table")
        for _,var in ipairs(vars or {}) do
            local opt=H.Field(var,"reagent","table")
            local id=H.Field(opt,"itemID","number"); local currency=H.Field(opt,"currencyID","number")
            local q=H.Field(var,"quantity","number")
            if q and (id or currency) then v.variableQuantities[#v.variableQuantities+1]={itemID=id,currencyID=currency,quantity=q} else complete=false end
        end
        if v.required==nil or not v.quantity or #v.options==0 then complete=false end
        out[#out+1]=v
    end
    return out,complete and "schematic" or "partial"
end
function H.Classify(r)
    local p=profession(r)
    local o=overrides[r.recipeID]
    if o and o.output==r.itemID and p=="Blacksmithing" then return o.material,names[o.material],"recipe override" end
    if p=="Mining" and metal[r.itemID] then local k=metal[r.itemID]; return k,names[k],"smelting output" end
    -- For other professions, use required structural reagents.
    local map=(p=="Blacksmithing" or p=="Engineering") and metal or (p=="Tailoring" or p=="FirstAid") and cloth or p=="Leatherworking" and leather
    if not map then return nil,nil,"native category" end
    if r.reagentStatus~="schematic" then return nil,nil,"requirements unavailable or partial" end
    local totals={}
    for _,slot in ipairs(r.reagents or {}) do
        if slot.required and slot.quantity>0 then
            local k,ambiguous=nil,false
            for _,option in ipairs(slot.options) do
                local f=map[option.itemID]
                if not f or (k and k~=f) then ambiguous=true end
                k=k or f
            end
            if k and (#slot.variableQuantities>0 or ambiguous) then return nil,nil,"ambiguous reagent alternatives" end
            if k then totals[k]=(totals[k] or 0)+slot.quantity end
        end
    end
    -- Gold/silver are generally accents when another structural metal is present.
    -- Keep them as families for recipes whose only known metal is gold/silver.
    if map==metal then
        for k in pairs(totals) do
            if k~="gold" and k~="silver" then totals.gold=nil; totals.silver=nil; break end
        end
    end
    local best,n,tie=nil,0,false
    for k,q in pairs(totals) do
        if q>n then best,n,tie=k,q,false elseif q==n then tie=true end
    end
    if tie then return nil,nil,"mixed materials (tie)" end
    if best then return best,names[best],"predominant known structural reagent" end
    return nil,nil,"no recognized structural material"
end
function H.GroupText(r)
    if r.materialName and r.materialNumber and r.categoryName then
        return r.materialName.." "..r.categoryName.." · No. "..r.materialNumber
    end
    if r.categoryName and r.categoryNumber then return r.categoryName.." No. "..r.categoryNumber end
end
function H.ReagentText(r)
    if not r.reagents then return "Requirements unavailable" end
    local lines={}
    for _,slot in ipairs(r.reagents) do
        local opts={}
        for _,v in ipairs(slot.options) do
            local name=v.itemID and H.Call(C_Item and C_Item.GetItemNameByID,v.itemID)
            opts[#opts+1]=H.Plain(name,"string") or (v.itemID and ("item:"..v.itemID) or ("currency:"..v.currencyID))
        end
        lines[#lines+1]=(slot.required and "Required " or "Optional/unknown ").."x"..tostring(slot.quantity or "?").." "..table.concat(opts," OR ")..(#slot.variableQuantities>0 and " (variable quantities)" or "")
    end
    return #lines>0 and table.concat(lines,"; ") or "No reagent slots reported"
end
