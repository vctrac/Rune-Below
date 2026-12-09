local items = {"Install Stable (main)", "Install Experimental", "Restore previous version", "Exit"}
local commands = {"main", "experimental", "restore"}
local selected, message, pending = 1, "Choose an option", nil
local dir = os.getenv("RUNE_UPDATE_DIR")
local function quote(s) return "'" .. s:gsub("'", "'\\''") .. "'" end
local function choose()
    if pending then return end
    if selected == 4 then love.event.quit(); return end
    if not dir then message = "Missing installation directory"; return end
    pending = commands[selected]
    message = "Working... please wait"
end
function love.load()
    love.graphics.setBackgroundColor(0.025, 0.06, 0.04)
    love.graphics.setFont(love.graphics.newFont(20))
end
local drawn = false
function love.update()
    if pending and drawn then
        local command = "bash " .. quote(dir .. "/updater/update.sh") .. " " .. pending
        local ok = os.execute(command)
        message = (ok == true or ok == 0) and "Success! Exit and launch Rune Below." or "Failed. See updater-log.txt."
        pending, drawn = nil, false
    end
end
function love.draw()
    local w,h = love.graphics.getDimensions()
    local scale = math.min(w/640,h/480)
    love.graphics.push()
    love.graphics.translate((w-640*scale)/2,(h-480*scale)/2)
    love.graphics.scale(scale)
    love.graphics.setColor(0.6,1,0.65)
    love.graphics.printf("RUNE BELOW UPDATER",0,45,640,"center")
    for i,item in ipairs(items) do
        love.graphics.setColor(i==selected and 0.6 or 0.8, i==selected and 1 or 0.8,0.7)
        love.graphics.printf((i==selected and "> " or "")..item,0,105+i*43,640,"center")
    end
    love.graphics.setColor(1,1,1)
    local version = "Unknown"
    local f = dir and io.open(dir.."/version.txt","r")
    if f then version=f:read("*l") or version; f:close() end
    if version == "main" then version = "Stable (main)"
    elseif version == "experimental" then version = "Experimental" end
    love.graphics.printf("Installed channel: "..version,0,335,640,"center")
    love.graphics.printf(message,20,375,600,"center")
    love.graphics.printf("D-PAD / A SELECT / B EXIT",0,440,640,"center")
    love.graphics.pop()
    if pending then drawn = true end
end
local function input(k)
    if pending then return end
    if k=="up" then selected=(selected-2)%#items+1
    elseif k=="down" then selected=selected%#items+1
    elseif k=="a" then choose()
    elseif k=="b" then love.event.quit() end
end
function love.gamepadpressed(_,b)
    input(({dpup="up",dpdown="down",a="a",b="b"})[b])
end
function love.keypressed(k)
    input(({up="up",down="down",["return"]="a",escape="b"})[k])
end
