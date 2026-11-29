local _, H = ...
local function supported(t)
    return t==GameTooltip or t==ItemRefTooltip or t==ShoppingTooltip1 or t==ShoppingTooltip2
end
local function record(data)
    local guid=H.Field(data,"guid","string")
    local id=H.Field(data,"id","number")
    return H.Lookup(guid,id),guid,id
end
local function clean(s)
    return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end
local function makerMatches(text,r)
    if not text then return false end
    local format=H.Plain(ITEM_CREATED_BY,"string")
    if not format or format=="" then return false end
    local name=H.MakerText(r)
    local ok,expected=pcall(string.format,format,name)
    return ok and expected~=format and clean(text)==clean(expected)
end
local function addDetails(tooltip,r,inline)
    local c=H.qualityColors[r.quality] or H.qualityColors.Unknown
    if not inline then tooltip:AddLine(" ") end
    tooltip:AddLine(r.quality.." Craftsmanship",c[1],c[2],c[3])
    if not inline then tooltip:AddLine("Crafted by "..H.MakerText(r),1,1,1,true) end
    if r.profession then tooltip:AddLine(r.profession.." "..tostring(r.skill or "?").."/"..tostring(r.skillMax or "?"),.75,.75,.75) end
    tooltip:AddLine(H.LocationText(r),.75,.75,.75,true)
    tooltip:AddLine(H.LocalDateText(r),.75,.75,.75)
    tooltip:AddLine("Recorded work No. "..r.recipeNumber,.75,.75,.75)
end
function H.SetupTooltip()
    local p=TooltipDataProcessor
    if not p or not Enum or not Enum.TooltipDataType then H.Log("Modern tooltip API unavailable",true); return end
    local itemType=Enum.TooltipDataType.Item
    local pending=setmetatable({}, {__mode="k"})
    local function guarded(fn)
        return function(...)
            local ok,err=pcall(fn,...)
            if not ok then H.Log("Tooltip error: "..tostring(err),true) end
        end
    end
    if type(p.AddTooltipPreCall)=="function" and type(p.AddLinePostCall)=="function" and p.AllTypes then
        p.AddTooltipPreCall(itemType,guarded(function(tooltip,data)
            pending[tooltip]=nil
            if not H.db or not supported(tooltip) then return end
            local r=record(data)
            if r then pending[tooltip]={record=r,data=data} end
        end))
        p.AddLinePostCall(p.AllTypes,guarded(function(tooltip,line)
            local ctx=pending[tooltip]
            if not ctx or ctx.added then return end
            -- Only act on the item currently being rendered, not nested tooltip data.
            if type(tooltip.GetProcessingTooltipInfo)=="function" then
                local info=tooltip:GetProcessingTooltipInfo()
                if not info or info.tooltipData~=ctx.data then return end
            end
            local text=H.Field(line,"leftText","string")
            if makerMatches(text,ctx.record) then
                ctx.added=true
                addDetails(tooltip,ctx.record,true)
            end
        end))
        H.Log("Inline maker-line tooltip hook registered",true)
    else
        H.Log("Line-level tooltip hook unavailable; using appended details",true)
    end
    p.AddTooltipPostCall(itemType,guarded(function(tooltip,data)
        local ctx=pending[tooltip]
        pending[tooltip]=nil
        if not H.db then return end
        local r,guid,id=record(data)
        if tooltip==GameTooltip then H.lastHovered={guid=guid,id=id} end
        if not r or not supported(tooltip) then return end
        if ctx and ctx.data==data and ctx.added then return end
        -- If the native attribution cannot be matched, retain explicit maker text.
        addDetails(tooltip,r,false)
    end))
    H.Log("Tooltip callback registered",true)
end
