local _, H = ...
function H.GUIDAt(bag, slot, equip)
    if not ItemLocation or not C_Item then return nil end
    local loc
    if equip then loc = H.Call(ItemLocation.CreateFromEquipmentSlot, ItemLocation, slot)
    else loc = H.Call(ItemLocation.CreateFromBagAndSlot, ItemLocation, bag, slot) end
    if not loc then return nil end
    return H.Plain(H.Call(C_Item.GetItemGUID, loc), "string")
end
function H.StackMax(id)
    if not C_Item then return nil end
    return H.Plain(H.Call(C_Item.GetItemMaxStackSizeByID, id), "number")
end
-- Snapshot only a known output type. Never guess an identity from an item link.
function H.Bags(id)
    if not C_Container or not id then return nil end
    local out = {total=0, guids={}, complete=true}
    local last = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4
    for bag=0,last do
        local n = H.Plain(H.Call(C_Container.GetContainerNumSlots, bag), "number")
        if not n then out.complete=false end
        for slot=1,n or 0 do
            local x = H.Call(C_Container.GetContainerItemInfo, bag, slot)
            if H.Field(x,"itemID","number") == id then
                local count = H.Field(x,"stackCount","number")
                if not count then out.complete=false else out.total=out.total+count end
                local guid = H.GUIDAt(bag,slot)
                if guid then out.guids[guid] = count or 0 else out.complete=false end
            end
        end
    end
    return out
end
function H.NewGUID(before, after)
    if not before or not after or not before.complete or not after.complete then return nil end
    local found
    for guid, count in pairs(after.guids) do
        if not before.guids[guid] then
            if found or count ~= 1 then return nil end
            found = guid
        end
    end
    if found and after.total-before.total == 1 then return found end
end
function H.Lookup(guid,id)
    if not H.db or not guid or not id then return nil end
    local serial = H.db.byGUID[guid]
    local r = serial and H.db.records[serial]
    if r and r.itemID == id then return r end
end
