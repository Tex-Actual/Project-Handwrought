local _, H = ...
H.difficultyNames = {[0]="Orange", [1]="Yellow", [2]="Green", [3]="Grey"}
H.qualityNames = {[0]="Apprentice", [1]="Journeyman", [2]="Artisan", [3]="Masterwork", [4]="Legendary"}
H.qualityColors = {Apprentice={1,1,1}, Journeyman={30/255,1,0}, Artisan={0,112/255,221/255}, Masterwork={163/255,53/255,238/255}, Legendary={1,128/255,0}, Unknown={.62,.62,.62}}
H.qualityRule=2
-- Curated registry. Both IDs must match. Not an item-rarity override.
H.legendaryRecipes={[21161]=17193}
function H.Quality(difficulty, skill, previous, materialPrevious, recipeID, itemID, skillMax)
    if recipeID and H.legendaryRecipes[recipeID]==itemID and itemID then return "Legendary" end
    if H.qualityNames[difficulty] == nil or difficulty==4 then return "Unknown" end
    local rank = difficulty
    if type(skill)=="number" and skill >= 300 and (skillMax==nil or skillMax>=300) then
        local n,m=previous or 0,materialPrevious or 0
        local experience=(n>=20 or (n>=10 and m>=100)) and 3 or (n>=5 or (n>=3 and m>=25)) and 2 or 1
        rank=math.max(rank,experience)
    end
    return H.qualityNames[rank]
end
