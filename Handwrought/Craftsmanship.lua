local _, H = ...
H.difficultyNames = {[0]="Orange", [1]="Yellow", [2]="Green", [3]="Grey"}
H.qualityNames = {[0]="Apprentice", [1]="Journeyman", [2]="Artisan", [3]="Masterwork"}
H.qualityColors = {Apprentice={1,.55,.25}, Journeyman={1,.82,.25}, Artisan={.35,.85,.35}, Masterwork={1,.82,.50}, Unknown={.65,.65,.65}}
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
