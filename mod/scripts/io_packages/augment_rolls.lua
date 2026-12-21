local FNV_OFFSET = 2166136261
local FNV_PRIME = 16777619
local LOW_32_BITS = 0xFFFFFFFF

local function hash_text(text)
    local hash = FNV_OFFSET
    for index = 1, #text do
        hash = hash ~ string.byte(text, index)
        hash = (hash * FNV_PRIME) & LOW_32_BITS
    end
    return hash
end

local function roll(wave_seed, text)
    return hash_text(tostring(wave_seed) .. ":" .. text)
end

return {
    roll = roll,
}
