local function handleNetOperation(messageName, findByIdFunc, callback)
    Networking.Receive(messageName, function (message)
    
        local id = message.ReadUInt16()
        local attempts = 0
        local maxAttempts = 5
        local initialDelay = 1000 -- in milliseconds

        local function attemptFunc()
            --print(string.format("attempting %s", messageName))
            local character = findByIdFunc(id)

            if character ~= nil then
                callback(YAMJ, character)
            else
                if attempts >= maxAttempts then
                    print(string.format("Failed to process %s for ID %d after %d attempts.", messageName, id, attempts))
                    return
                end
    
                attempts = attempts + 1

                Timer.Wait(attemptFunc, initialDelay * attempts)
            end
        end

        attemptFunc()
    end)
end

local function findCharacterInfoByID(id)
    for _, charInfo in pairs(Game.GameSession.CrewManager.GetCharacterInfos()) do
        if charInfo.ID == id then
            return { Info = charInfo }
        end
    end

    return nil
end

handleNetOperation("YAMJ_AddToCrew", Entity.FindEntityByID, YAMJ.AddToCrew )
handleNetOperation("YAMJ_RemoveFromCrew", findCharacterInfoByID, YAMJ.RemoveFromCrew )