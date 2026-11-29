local _, H = ...
function H.SetupTooltip()
    if not TooltipDataProcessor or not Enum or not Enum.TooltipDataType then H.Log("Modern tooltip API unavailable",true); return end
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,function(tooltip,data)
        if not H.db then return end
        local ok,err=pcall(function()
            local guid=H.Field(data,"guid","string")
            local id=H.Field(data,"id","number")
            if tooltip==GameTooltip then H.lastHovered={guid=guid,id=id} end
            local r=H.Lookup(guid,id)
            if not r or tooltip~=GameTooltip and tooltip~=ItemRefTooltip and tooltip~=ShoppingTooltip1 and tooltip~=ShoppingTooltip2 then return end
            local c=H.qualityColors[r.quality] or H.qualityColors.Unknown
            tooltip:AddLine(" ")
            tooltip:AddLine("Handwrought",.88,.74,.47)
            tooltip:AddLine(r.quality.." Craftsmanship",c[1],c[2],c[3])
            tooltip:AddLine("Crafted by "..(r.maker or "Unknown")..(r.realm and r.realm~="" and " - "..r.realm or ""),.92,.89,.8,true)
            if r.profession then tooltip:AddLine(r.profession.." "..tostring(r.skill or "?").."/"..tostring(r.skillMax or "?"),.75,.73,.68) end
            tooltip:AddLine(H.LocationText(r),.75,.73,.68,true)
            tooltip:AddLine(H.DateText(r),.75,.73,.68)
            tooltip:AddLine("Recorded recipe work No. "..r.recipeNumber,.88,.74,.47)
            tooltip:AddLine("Local provenance • Every craft has a story.",.60,.60,.60,true)
        end)
        if not ok then H.Log("Tooltip error: "..tostring(err),true) end
    end)
    H.Log("Tooltip callback registered",true)
end
