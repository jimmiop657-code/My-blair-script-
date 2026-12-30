local base = "https://raw.githubusercontent.com/jimmiop657-code/My-blair-script-/main/script.lua"
local url = base .. "?v=" .. tostring(os.time())

local ok, err = pcall(function()
    loadstring(game:HttpGet(url))()
end)

if not ok then
    warn("Tarot UI Load Error: " .. tostring(err))
    -- Fallback without cache buster
    pcall(function()
        loadstring(game:HttpGet(base))()
    end)
end
