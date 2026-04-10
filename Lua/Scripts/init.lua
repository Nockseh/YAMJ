dofile(YAMJ.Path .. "/Lua/Scripts/utility.lua")

Hook.Add("character.created", "mudraptor_convertJobs", function(character)
    Timer.Wait(function()
        if
            character == nil or
            character.Info == nil or
            character.Info.Job == nil or
            character.isDead
        then
            return
        end

        local job = YAMJ.Jobs[character.Info.Job.Prefab.Identifier.Value]
        if job == nil then return end

        if character.SpeciesName == "Human" then
            print("Respawning " .. character.Name .. " as " .. job.SpeciesName)
            YAMJ:RespawnCharacter(character, job.SpeciesName)
            return
        elseif (character.SpeciesName == "Mudraptor_player" or character.SpeciesName == "Mudraptor_playerhusk")
        then
            --print("species mudraptor_player or mudraptor_playerhusk, setting teamID to 1")
            character.TeamID = 1
        end
        --print("adding to crew again...")
        YAMJ:AddToCrew(character)
    end, 1000)
end)

Hook.Patch(
    "Barotrauma.AIObjectiveRescueAll",
    "IsValidTarget",
    {
        "Barotrauma.Character",
        "Barotrauma.Character",
        "out System.Boolean"
    },
    function (_, ptable)
        if YAMJ:IsMudraptor(ptable["target"]) then
            return false
        end
        return ptable.OriginalReturnValue
    end,
    Hook.HookMethodType.After
)