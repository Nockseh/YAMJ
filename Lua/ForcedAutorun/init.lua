YAMJ = {
    Name = "Yet Another Mudraptor Job",
    Version = "0.11",
    Path = table.pack(...)[1]
}

dofile(YAMJ.Path .. "/Lua/Scripts/shared.lua")

if SERVER or not Game.IsMultiplayer then
    print("init: is server")
    dofile(YAMJ.Path .. "/Lua/Scripts/init.lua")
end

if CLIENT then
    print("init: is client")
    dofile(YAMJ.Path .. "/Lua/Scripts/cl_init.lua")
end