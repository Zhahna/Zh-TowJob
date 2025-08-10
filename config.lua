Config = {}

-- Leave this to true if you use ND_Framework (https://forum.cfx.re/t/updated-nd-framework-addons/4792200)
-- Set this to false if you want it to be standalone
Config.UseND = true

--Radius for spawned vehicles to tow. --Not currently used, but planning to add multiple starting locations around the map. This would prevent pickups in the city when the AOP is in the county.
Config.Radius = 150

-- Set the amount of money the player will be paid for each vehicle theft completed
-- For example, if it is equal to 500, delivering 3 cars will get you $1500
-- Only works if you set UseND to true, otherwise leave this as it is
Config.PayPerDelivery = 150

-- Set the vehicle model names used for the job. These are chosen at random
Config.VehicleModel = {
	'flatbed'
}

-- Set the location of the blip on the map where the player can start the job
Config.BlipLocation = { x = 1696.615, y = 3770.329,  z = 34.694 }

-- Set the location where you want the loaned vehicle to spawn at the start of the mission
-- I suggest having this near your BlipLocation
-- h is the heading (what direction the vehicle will face when spawned)
Config.DepotLocation = { x = 2373.99, y = 3118.4,  z = 48.04,  h = 145.54 }   

--Where to drop off the vehicles
Config.DropoffLocation = { x = 1755.15, y = 3318.64,  z = 41.34}

--Where to collect your final payment. I added this config as we were getting conflicts with the controller keybinds starting the job when trying to end it and get paid.
Config.EndJobLocation = { x = 1752.881, y = 3323.329,  z = 41.193 }  
 
-- Set the possible locations for the vehicles to spawn
-- h is the heading (what direction the trailer will face when spawned)
-- Make sure they have a large place to spawn
Config.VehicleLocations = {
    { x = -1159.73, y = 2673.9, z = 17.62, h = 221.05 }, -- Ammunation (403)
    { x = 367.07, y = 2632.13, z = 44.02, h = 27.32 }, -- Easter Motel (241)
    { x = 558.78, y = 2734.15,  z = 41.58,  h = 184.37 }, -- Dollar Pills (244)
    { x = 1098.06, y = 2662.87, z = 37.5, h = 359.79 }, -- Motor Motel (260)
    { x = 2800.34, y = 3497.09, z = 54.43, h = 70.59 }, -- YouTool (313)
    { x = 2465.21, y = 4063.73, z = 37.32, h = 155.64 }, -- Liquor Market (317)
    { x = 1690.88, y = 4778.37, z = 41.43, h = 90.72 } -- Wonderama Arcade (114)
}

-- Set the possible vehicle model names that will be stolen
Config.VehicleModels = {
    'coquette3',
    'dominator',
    'dominator3',
    'ellie',
    'vigero',
    'casco',
    'cheetah2',
    'carbonizzare'
}