local damageTable = {
    antidama1 = {
        Damage = 30,
    },
    antidama2 = {
        Damage = 20,
    },
    antibleeding1 = {
        Damage = 1.5,
    },
    antibleeding2 = {
        Damage = 5,
    },
    antibleeding3 = {
        Damage = 40,
    },
    pomegrenadeextract = {
        Damage = 0.32,
    },
    antibloodloss1 = {
        Damage = 2.5,
    },
    antibloodloss2 = {
        Damage = 8,
    },
    deusizine = {
        Damage = 3,
    },
    liquidoxygenite = {
        Damage = 2.5,
    },
    calyxanide = {
        Damage = 180,
    },
    antipsychosis = {
        Damage = 100,
    },
    antinarc = {
        Damage = 2,
    },
    morbusineantidote = {
        Damage = 10,
    },
    cyanideantidote = {
        Damage = 10,
    },
    sufforinantidote = {
        Damage = 20,
    },
    deliriumineantidote = {
        Damage = 20,
    },
    antirad = {
        Damage = 100,
    },
    antiparalysis = {
        Damage = 150,
    },
    elastin = {
        Damage = 0,
    },
    opium = {
        Damage = 0.8,
    },
    antibiotics = {
        Damage = 60,
    },
    stabilozine = {
        Damage = 0,
    },
    adrenaline = {
        Damage = 8,
    },
    tonicliquid = {
        Damage = 0.1,
    }
}

YAMJ.Species = {
    Mudraptor_player = {
        ApplyTreatmentModifier = damageTable,
        CharacterInfoValues = {
            AllowFace = true,
        }
    },
    Mudraptor_playerhusk = {
        ApplyTreatmentModifier = damageTable,
        CharacterInfoValues = {
            AllowFace = true,
        }
    }
}

YAMJ.Jobs = {
    PlayerMudraptorJob = {
        SpeciesName = "Mudraptor_player"
    }
}

function YAMJ:IsServer()
    return SERVER or not Game.IsMultiplayer
end

function YAMJ:GetCharacterClient(character)
    for k, v in pairs(Client.ClientList) do
        if v.Character == character then return v end
    end
end

function YAMJ:AddToCrew(character)
    if CLIENT then
        if Game.IsMultiplayer then
            local client = nil
            for _, c in pairs(Client.ClientList) do
                if c.IsOwner then
                    client = c
                    break
                end
            end

            if client and character.TeamID ~= client.TeamID then
                return
            end
        end

        Game.GameSession.CrewManager.AddCharacter(character)
    else
        local netMsg = Networking.Start("YAMJ_AddToCrew")
        netMsg.WriteUInt16(character.ID)
        Networking.Send(netMsg, nil, DeliveryMethod.Reliable)

        Game.GameSession.CrewManager.AddCharacter(character)
    end
end

function YAMJ:RemoveFromCrew(character)
    if not YAMJ:IsServer() then
        Game.GameSession.CrewManager.RemoveCharacterInfo(character.Info, true, true)
    elseif CLIENT then
        Game.GameSession.CrewManager.RemoveCharacter(character, true, true)
    else
        local netMsg = Networking.Start("YAMJ_RemoveFromCrew")
        netMsg.WriteUInt16(character.Info.ID)
        Networking.Send(netMsg, nil, DeliveryMethod.Reliable)
        Game.GameSession.CrewManager.RemoveCharacter(character, true, true)
    end
end

function YAMJ:IsMudraptor(character)
    return YAMJ.Species[character.SpeciesName.Value] ~= nil
end

--unnecessary item hooks
local itemHooks = {}

Hook.Add("item.drop", "mudraptor_itemUnequip", function(item, character)
    local hook = itemHooks[item.Prefab.Identifier]
    if hook and hook.drop then
        return hook.drop(item, character)
    end
end)
Hook.Add("item.equip", "mudraptor_itemEquip", function(item, character)
    local hook = itemHooks[item.Prefab.Identifier]
    if hook and hook.equip then
        return hook.equip(item, character)
    end
end)
Hook.Add("inventoryItemSwap", "mudraptor_inventoryItemSwap", function(inventory, item, characterUser, index, swapWholeStackBool)
    local hook = itemHooks[item.Prefab.Identifier]
    if hook and hook.inventoryItemSwap then
        return hook.inventoryItemSwap(inventory, item, characterUser, index, swapWholeStackBool)
    end
end)
Hook.Add("inventoryPutItem", "mudraptor_inventoryPutItem", function(inventory, item, characterUser, index, removeItemBool)
    local hook = itemHooks[item.Prefab.Identifier]
    if hook and hook.inventoryPutItem then
        return hook.inventoryPutItem(inventory, item, characterUser, index, removeItemBool)
    end
end)
--end unnecessary

Hook.Patch(
    "Barotrauma.Character",
    "get_IsHuman",
    { },
    function(instance, ptable)
        return ptable.OriginalReturnValue or instance.Params.UseHumanAI
    end,
    Hook.HookMethodType.After
)