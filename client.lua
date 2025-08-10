--[[
Forked from script TruckJob - Created by Zhahna	
For support - Zhahna on Discord	
Do not edit below if you don't know what you are doing
]] --

local amount = 0
local playerCoords = nil
local jobStarted = false
local truck, trailer = nil, nil
local opti

-- draw blip on the map
CreateThread(function()
    local blip = AddBlipForCoord(Config.BlipLocation.x, Config.BlipLocation.y, Config.BlipLocation.z)
    SetBlipSprite(blip, 457)
    SetBlipDisplay(blip, 4)
    SetBlipColour(blip, 21)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Tow Truck Job")
    EndTextCommandSetBlipName(blip)
end)

CreateThread(function()
    while true do
        playerCoords = GetEntityCoords(PlayerPedId())
        Wait(500)
    end
end)

-- starting the job
CreateThread(function()
    AddTextEntry("press_start_towjob", "Press ~INPUT_CONTEXT~ to start towing cars.")
	--AddTextEntry("car_tip_1", "Take this car and follow the GPS. Be careful as the plates aren't registered!")
    while true do
        opti = 2
        -- get distance between blip and player and check if player is near it
        if not jobStarted then
            if #(playerCoords - vector3(Config.BlipLocation.x, Config.BlipLocation.y, Config.BlipLocation.z)) <= 5 then
                DisplayHelpTextThisFrame("press_start_towjob")
                if IsControlPressed(1, 51) then
                    if IsPedSittingInAnyVehicle(player) then
                        DisplayNotification("~r~You can't start the job while you're in a vehicle. Go park and walk back over here.")
                    else
                        local vehicle = SpawnVehicle(math.randomchoice(Config.VehicleModel), Config.DepotLocation)
						--Starts dialog
						Citizen.Wait(1000)
						showSubtitle("Lot of work scheduled for today.", 5000)
						Citizen.Wait(4000)
						showSubtitle("You'll get texts from time to time with GPS coordinates", 5000)
						Citizen.Wait(4000)
						showSubtitle("Take your time. We don't need accidents", 5000)
						Citizen.Wait(4000)
						showSubtitle("Don't forget to set the tow truck as your personal vehicle!", 5000)
						
                        -- tell server we are starting the job
                        TriggerServerEvent("Zhahna_jobs:started")
                        StartJob()
                    end
                end
            else
                opti = 2000
            end
        end
        Wait(opti)
    end
end)

-- drive to the trailer and pick it up
function StartJob()
    -- choose random location where the trailer is going to spawn
    local location = math.randomchoice(Config.VehicleLocations)
    -- choose random trailer model
    local model = math.randomchoice(Config.VehicleModels)
    -- add trailer blip to map
    local blip = AddBlipForCoord(location.x, location.y, location.z)
    SetBlipSprite(blip, 523)
    SetBlipColour(blip, 26)
    SetBlipRoute(blip, true)
    SetBlipRouteColour(blip, 26)
	SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Vehicle to Tow")
    EndTextCommandSetBlipName(blip)
    -- clear area first
    ClearArea(location.x, location.y, location.z, 50, false, false, false, false, false);
    -- delete previous trailer before spawning a new one
    if trailer then 
        DeleteVehicle(trailer)
    end
    trailer = SpawnTrailer(model, location)
    jobStarted = true
    while true do
        opti = 2
        -- gets distance between player and trailer location and check if player is in the vicinity of it
        if #(playerCoords - vector3(location.x, location.y, location.z)) <= 20 then
            -- and check if they have picked up the trailer 
            if IsPedInAnyVehicle(PlayerPedId(), false) then
                RemoveBlip(blip)
                DeliverTrailer()
                break
            end
        else
            opti = 2000
        end
        Wait(opti)
    end
end

-- drive to the location and deliver the trailer
function DeliverTrailer()
    --AddTextEntry("press_detach_trailer", "Long press ~INPUT_VEH_HEADLIGHT~ to detach the trailer")
    local location = Config.DropoffLocation
    local blip = AddBlipForCoord(location.x, location.y, location.z)
	
	showSubtitle("Get this car back to the garage.", 5000)
	
    SetBlipSprite(blip, 478)
    SetBlipColour(blip, 26)
    SetBlipRoute(blip, true)
    SetBlipRouteColour(blip, 26)
	SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Back to Garage")
    EndTextCommandSetBlipName(blip)
 	
    while true do
        opti = 2
        -- gets distance between player and task location and check f player is in the vicinity of it
        if #(playerCoords - vector3(location.x, location.y, location.z)) <= 20 then
            --DisplayHelpTextThisFrame("press_detach_trailer")
            -- and check if they don't have a trailer attached anymore
            if not IsVehicleAttachedToTrailer(vehicle) then
                RemoveBlip(blip)
                NewChoice(location)
                break
            end
        else
            opti = 2000
        end
        Wait(opti)
    end
end

-- choose to deliver another trailer or return do depot
function NewChoice(location)
    amount = amount + Config.PayPerDelivery
    -- tell server we delivered something and where
    TriggerServerEvent("Zhahna_jobs:delivered", location)
    DisplayNotification("Press ~b~E~w~ to accept another job.\nPress ~r~X~w~ to end your shift.")
    while true do
        Wait(0)
        if IsControlPressed(1, 51) then
            --local vehicle = SpawnVehicle(math.randomchoice(Config.VehicleModel), Config.DepotLocation)
			Citizen.Wait(math.random(5000, 30000))
			TextMessage("CHAR_JOE", "Dispatcher", "Tow Job", "Got another pickup for ya. Sent ya the GPS.", true)
			local playerped = PlayerPedId()
			local coordA = GetEntityCoords(playerped, 1)
			local coordB = GetOffsetFromEntityInWorldCoords(playerped, 0.0, -5.0, 0.0)
			local targetVehicle = getVehicleInDirection(coordA, coordB)
			
			
			DeleteVehicle(target, false)
			StartJob()
            break         
        elseif IsControlPressed(1, 73) then
			DeleteVehicle(GetVehiclePedIsIn(PlayerPedId(), false))
            EndJob()
            break
        end
    end
end

-- drive back to the truck depot and get paid
function EndJob()
    local blip = AddBlipForCoord(Config.EndJobLocation.x, Config.EndJobLocation.y, Config.EndJobLocation.z)
    AddTextEntry("press_end_job", "Press ~INPUT_CONTEXT~ to end your shift")
    SetBlipSprite(blip, 457)
    SetBlipColour(blip, 26)
    SetBlipRoute(blip, true)
    SetBlipRouteColour(blip, 26)
	SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Garage")
    EndTextCommandSetBlipName(blip)
    if Config.UseND then 
		showSubtitle("Head around back to get your money!", 5000)
        --DisplayNotification("~b~New task: ~w~return the truck to the depot to get paid.")
    else 
		showSubtitle("Come back when you need more work.", 5000)
        --DisplayNotification("~b~New task: ~w~return the truck to the depot.")
    end
    jobStarted = false
    while true do
        opti = 2
        -- gets distance between player and depot location and check if player is in the vicinity of it
        if #(playerCoords - vector3(Config.EndJobLocation.x, Config.EndJobLocation.y, Config.EndJobLocation.z)) <= 2 then
            DisplayHelpTextThisFrame("press_end_job")
            if IsControlPressed(1, 51) then
                RemoveBlip(blip)
                if Config.UseND then
                    -- tell server ve've finished the job and need to pay us
                    TriggerServerEvent("Zhahna_jobs:finished")
                    DisplayNotification("You've received ~g~$" .. amount .. " ~w~for completing the job.")
                    amount = 0
                    break
                else
                    DisplayNotification("~g~You've successfully completed the job.")
                    break
                end
            end
        else
            opti = 1000
        end
        Wait(opti)
    end
end

-- function to spawn vehicle at desired location
function SpawnVehicle(model, location)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(500)
    end
    vehicle = CreateVehicle(model, location.x, location.y, location.z, location.h, true, false)
    SetVehicleOnGroundProperly(vehicle)
    SetEntityAsMissionEntity(vehicle, true, true)
    SetModelAsNoLongerNeeded(model)
end

-- function to trailer vehicle at desired location
function SpawnTrailer(model, location)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(500)
    end
    trailer = CreateVehicle(model, location.x, location.y, location.z, location.h, true, false)
    SetVehicleOnGroundProperly(trailer)
    SetEntityAsMissionEntity(trailer, true, true)
    SetModelAsNoLongerNeeded(model)
end

-- function to get random items from a table
function math.randomchoice(table)
    local keys = {}
    for key, value in pairs(table) do
        keys[#keys + 1] = key
    end
    index = keys[math.random(1, #keys)]
    return table[index]
end

-- function to display the notification above minimap
function DisplayNotification(text)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(text)
    DrawNotification(false, false)
end

--ShowTitle Function
function showSubtitle(message, duration)
	BeginTextCommandPrint('STRING')
	AddTextComponentString(message)
	EndTextCommandPrint(duration, true)
end

function getVehicleInDirection(coordFrom, coordTo)
	local rayHandle = CastRayPointToPoint(coordFrom.x, coordFrom.y, coordFrom.z, coordTo.x, coordTo.y, coordTo.z, 10, PlayerPedId(), 0)
	local a, b, c, d, vehicle = GetRaycastResult(rayHandle)
	return vehicle
end

function TextMessage(NotiPic, SenderName, Subject, MessageText, PlaySound)  -- Text messaging code used from https://forum.cfx.re/t/release-ai-tow-truck-remastered/750598
	RequestStreamedTextureDict(NotiPic,1)
	while not HasStreamedTextureDictLoaded(NotiPic)  do
		Wait(1)
	end

   	Citizen.InvokeNative(0x202709F4C58A0424,"STRING")
   	AddTextComponentString(MessageText)
   	Citizen.InvokeNative(0x92F0DA1E27DB96DC,140)
    Citizen.InvokeNative(0x1CCD9A37359072CF,NotiPic, NotiPic, true, 4, SenderName, Subject, MessageText)
   	Citizen.InvokeNative(0xAA295B6F28BD587D,false, true)
	if PlaySound then
		PlaySoundFrontend(GetSoundId(), "Text_Arrive_Tone", "Phone_SoundSet_Default", true)
	end

	if SendChatMessages then
		TriggerEvent('chatMessage', '', { 255, 255, 255 }, MessageText)
	end
end