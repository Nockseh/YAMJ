local function CopyCharacterInfoValues(speciesName, source)
    local target = CharacterInfo(speciesName, source.Name, source.OriginalName, source.Job)

    -- Copy simple value properties directly
    target.Salary = source.Salary
    target.SetExperience(source.ExperiencePoints)
    target.PermanentlyDead = source.PermanentlyDead
    target.RenamingEnabled = source.RenamingEnabled
    
    -- Copy structs like colors if exposed and modifiable
    target.Head = source.Head

    return target
end

local function TransferInventory(oldCharacter, newCharacter)
    local slots = { InvSlotType.Card, InvSlotType.Headset, InvSlotType.Head,  InvSlotType.LeftHand, InvSlotType.RightHand, InvSlotType.OuterClothes, InvSlotType.InnerClothes, InvSlotType.Bag }
    if oldCharacter.Inventory then
        for _, slot in pairs(slots) do
            local item = oldCharacter.Inventory.GetItemInLimbSlot(slot)
            if item ~= nil then
                item.Drop()
                local index = newCharacter.Inventory.FindLimbSlot(slot)
                newCharacter.Inventory.TryPutItem(item, index, true, false)
            end
        end
        for _, items in pairs(oldCharacter.Inventory.FindAllItems()) do
            items.Drop()
            newCharacter.TryPutItemInAnySlot(items)
        end
    end
end

local function TransferTalents(oldCharacter, newCharacter)
    for _, talent in pairs(oldCharacter.CharacterTalents) do
        newCharacter.GiveTalent(talent.Prefab, true)
    end
end

local function TransferSkills(oldCharacter, newCharacter)
    for skillIdentity, _ in pairs(StatTypes) do
        local skill = oldCharacter.GetSkillLevel(skillIdentity)
        if skill > 0 then
            newCharacter.Info.SetSkillLevel(skillIdentity, skill, false)
        end
    end
end

local function TransferAfflictionsToLimbs(oldCharacter, newCharacter)
    local node = XElement("root")
    oldCharacter.CharacterHealth.Save(node)
    newCharacter.CharacterHealth.Load(node)
end

function YAMJ:RespawnCharacter(oldCharacter, speciesName, characterSpawnedCallback)    
    Entity.Spawner.AddCharacterToSpawnQueue(speciesName, oldCharacter.WorldPosition, function(newCharacter)
        local client = YAMJ:GetCharacterClient(oldCharacter)
        local oldInfo = oldCharacter.Info

        newCharacter.TeamID = oldCharacter.TeamID
        newCharacter.Info = CopyCharacterInfoValues(speciesName, oldInfo)

        TransferInventory(oldCharacter, newCharacter)
        TransferTalents(oldCharacter, newCharacter)
        TransferSkills(oldCharacter, newCharacter)
        TransferAfflictionsToLimbs(oldCharacter, newCharacter)

        if client then client.SetClientCharacter(newCharacter) end

        --print("adding new character to crew")
        YAMJ:AddToCrew(newCharacter)
        --print("removing old character from crew")
        --YAMJ:RemoveFromCrew(oldCharacter)

        print("Respawned " .. oldCharacter.Name .. " as " .. speciesName)

        if CLIENT then
            --print("removing char for client")
            oldCharacter.Remove()
        else
            --print("removing char for non-client")
            Entity.Spawner.AddEntityToRemoveQueue(oldCharacter)
        end

        if characterSpawnedCallback then print("CALLBACKED"); characterSpawnedCallback(newCharacter) end
    end)
end