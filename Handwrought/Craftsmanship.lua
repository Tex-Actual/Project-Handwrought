local _, H = ...
H.difficultyNames = {[0]="Orange", [1]="Yellow", [2]="Green", [3]="Grey"}
H.qualityNames = {[0]="Apprentice", [1]="Journeyman", [2]="Artisan", [3]="Masterwork"}
-- Canonical WoW rarity colors; Legendary is reserved, not awarded by rule 1.
H.qualityColors = {Apprentice={1,1,1}, Journeyman={30/255,1,0}, Artisan={0,112/255,221/255}, Masterwork={163/255,53/255,238/255}, Legendary={1,128/255,0}, Unknown={.62,.62,.62}}
function H.Quality(difficulty, skill, previous)
    if H.qualityNames[difficulty] == nil then return "Unknown" end
    local rank = difficulty
    -- Only the 300 base-skill ceiling qualifies, not 75/150/225 training caps.
    if type(skill)=="number" and skill >= 300 then
        local n = previous or 0
        rank = math.max(rank, n >= 20 and 3 or n >= 5 and 2 or 1)
    end
    return H.qualityNames[rank]
end
