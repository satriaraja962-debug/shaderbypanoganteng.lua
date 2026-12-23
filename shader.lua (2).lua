local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local MarketplaceService = game:GetService("MarketplaceService")
local resolvedIdCache = {}

local function resolveSkyImageId(rawId)
    if not rawId or rawId == "" then return "" end
    if resolvedIdCache[rawId] then return resolvedIdCache[rawId] end

    local numId = tonumber(tostring(rawId):match("%d+"))
    if not numId then return rawId end

    local finalUrl = "rbxassetid://" .. numId
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(numId)
    end)

    -- Jika ID berupa Decal (13), ekstrak Image Texture ID aslinya
    if ok and info and info.AssetTypeId == 13 then
        local successObj, objs = pcall(function()
            return game:GetObjects("rbxassetid://" .. numId)
        end)
        if successObj and objs and objs[1] and objs[1]:IsA("Decal") and objs[1].Texture ~= "" then
            finalUrl = objs[1].Texture
            objs[1]:Destroy()
        end
    end

    resolvedIdCache[rawId] = finalUrl
    return finalUrl
end

-- ==========================================
-- BACKUP LANGIT & LIGHTING ASLI BAWAAN GAME
-- ==========================================
local originalLightingBackup = nil
local originalLightingObjects = {}

local function backupOriginalLighting()
    if originalLightingBackup then return end
    originalLightingBackup = {
        ClockTime = Lighting.ClockTime,
        Brightness = Lighting.Brightness,
        GlobalShadows = Lighting.GlobalShadows,
        ShadowSoftness = Lighting.ShadowSoftness,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        ExposureCompensation = Lighting.ExposureCompensation,
        EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
        EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
        FogStart = Lighting.FogStart,
        FogEnd = Lighting.FogEnd,
        FogColor = Lighting.FogColor
    }
    for _, item in ipairs(Lighting:GetChildren()) do
        if item:IsA("PostEffect") or item:IsA("Atmosphere") or item:IsA("Clouds") or item:IsA("Sky") then
            table.insert(originalLightingObjects, item:Clone())
        end
    end
end

backupOriginalLighting()

local TargetFOV = 120
local originalFOV = (Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView) or 70
local originalTerrainClouds = nil
local cloudGuardConn = nil
local fovGuardConn = nil

local function removeMapClouds()
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        for _, obj in ipairs(terrain:GetChildren()) do
            if obj:IsA("Clouds") then
                if not originalTerrainClouds then
                    originalTerrainClouds = obj:Clone()
                end
                obj:Destroy()
            end
        end
        if not cloudGuardConn then
            cloudGuardConn = terrain.ChildAdded:Connect(function(child)
                if ShaderEnabled and child:IsA("Clouds") then
                    task.wait()
                    if child and child.Parent then child:Destroy() end
                end
            end)
        end
    end
end

local function setCameraPOV(enable)
    if fovGuardConn then
        fovGuardConn:Disconnect()
        fovGuardConn = nil
    end
    local cam = Workspace.CurrentCamera
    if enable then
        if cam then
            originalFOV = cam.FieldOfView
            cam.FieldOfView = TargetFOV
        end
        fovGuardConn = RunService.RenderStepped:Connect(function()
            if ShaderEnabled and Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView ~= TargetFOV then
                Workspace.CurrentCamera.FieldOfView = TargetFOV
            end
        end)
    else
        if cam then cam.FieldOfView = originalFOV end
    end
end

local Window = Rayfield:CreateWindow({
    Name = "Vanzx Custom Shader Ultra | V2 Final",
    LoadingTitle = "Memuat Vanzx Shader Ultra...",
    LoadingSubtitle = "360° Sky Dome • Cute Sun • 3D Aurora • Theme Cleaner",
    ConfigurationSaving = {
        Enabled = false
    }
})

-- ==========================================
-- 6 TEMA UTAMA + CUSTOM SKYBOX & SUN ID
-- ==========================================
local function getDefaultProfiles()
    return {
        ["1. Cyberpunk Neon Rain"] = {
            SkyImage = "",
            SunTexture = "",
            SunSize = 15,
            HideDefaultSun = true,
            CustomSkyFaces = {
                Bk = "rbxassetid://6444884337",
                Dn = "rbxassetid://6444884337",
                Ft = "rbxassetid://6444884337",
                Lf = "rbxassetid://6444884337",
                Rt = "rbxassetid://6444884337",
                Up = "rbxassetid://6444884337"
            },
            AtmColor = Color3.fromRGB(95, 45, 175),
            AtmDecay = Color3.fromRGB(35, 18, 85),
            AtmHaze = 1.35,
            AtmGlare = 0.25,
            ClockTime = 22.5,
            Brightness = 2.25,
            Contrast = 0.28,
            Saturation = 0.42,
            Exposure = 0.22,
            BloomIntensity = 0.78,
            BloomThreshold = 1.12,
            SunRaysIntensity = 0,
            GlassReflectance = 0.42,
            AmbientColor = Color3.fromRGB(95, 80, 155),               OutdoorAmbient = Color3.fromRGB(125, 105, 195),
            TintColor = Color3.fromRGB(232, 222, 255),
            FogEnabled = true,
            FogDistance = 850,
            FogColor = Color3.fromRGB(32, 24, 62),
            StarCount = 3500,
            -- Efek Dunia
            AuroraEnabled = true,
            AuroraFollowCam = true,
            AuroraColor1 = Color3.fromRGB(0, 245, 255),
            AuroraColor2 = Color3.fromRGB(255, 45, 200),
            AuroraSpeed = 1.0,
            GalaxyEnabled = true,
            RainbowEnabled = false,
            MeteorEnabled = true,
            MeteorThin = false,
            MeteorRate = 3.0,
            RainEnabled = true,
            RainRate = 210,
            SnowEnabled = false,
            SnowRate = 120,
            SakuraEnabled = false,
            LightningEnabled = false,
            LightningCount = 3,
            LightningDelay = 5
        },
        ["2. Golden Sunset Mirage"] = {
            SkyImage = "",
            SunTexture = "",
            SunSize = 20,
            HideDefaultSun = false,
            CustomSkyFaces = {
                Bk = "rbxassetid://600830446",
                Dn = "rbxassetid://600831635",
                Ft = "rbxassetid://600832720",
                Lf = "rbxassetid://600886090",
                Rt = "rbxassetid://600833862",
                Up = "rbxassetid://600835177"
            },
            AtmColor = Color3.fromRGB(255, 175, 105),
            AtmDecay = Color3.fromRGB(240, 115, 70),
            AtmHaze = 1.8,
            AtmGlare = 0.5,
            ClockTime = 17.6,
            Brightness = 2.85,
            Contrast = 0.25,
            Saturation = 0.38,
            Exposure = 0.22,
            BloomIntensity = 0.58,
            BloomThreshold = 1.30,
            SunRaysIntensity = 0.24,
            GlassReflectance = 0.38,
            AmbientColor = Color3.fromRGB(165, 115, 90),               OutdoorAmbient = Color3.fromRGB(215, 150, 110),
            TintColor = Color3.fromRGB(255, 234, 210),
            FogEnabled = true,
            FogDistance = 1400,
            FogColor = Color3.fromRGB(225, 145, 95),
            StarCount = 500,
            -- Efek Dunia
            AuroraEnabled = false,
            AuroraFollowCam = true,
            AuroraColor1 = Color3.fromRGB(255, 160, 60),
            AuroraColor2 = Color3.fromRGB(255, 80, 120),
            AuroraSpeed = 0.9,
            GalaxyEnabled = false,
            RainbowEnabled = false,
            MeteorEnabled = true,
            MeteorThin = false,
            MeteorRate = 2.5,
            RainEnabled = false,
            RainRate = 150,
            SnowEnabled = false,
            SnowRate = 120,
            SakuraEnabled = false,
            LightningEnabled = false,
            LightningCount = 2,
            LightningDelay = 6
        },
        ["3. Crystal Aurora & Cosmos"] = {
            SkyImage = "",
            SunTexture = "",
            SunSize = 15,
            HideDefaultSun = true,
            CustomSkyFaces = {
                Bk = "rbxassetid://6444884337",
                Dn = "rbxassetid://6444884337",
                Ft = "rbxassetid://6444884337",
                Lf = "rbxassetid://6444884337",
                Rt = "rbxassetid://6444884337",
                Up = "rbxassetid://6444884337"
            },
            AtmColor = Color3.fromRGB(18, 65, 95),
            AtmDecay = Color3.fromRGB(8, 16, 42),
            AtmHaze = 0.35,
            AtmGlare = 0,
            ClockTime = 21.8,
            Brightness = 2.40,
            Contrast = 0.22,
            Saturation = 0.30,
            Exposure = 0.24,
            BloomIntensity = 0.68,
            BloomThreshold = 1.20,
            SunRaysIntensity = 0,
            GlassReflectance = 0.40,
            AmbientColor = Color3.fromRGB(95, 118, 175),               OutdoorAmbient = Color3.fromRGB(130, 160, 225),
            TintColor = Color3.fromRGB(232, 245, 255),
            FogEnabled = true,
            FogDistance = 1450,
            FogColor = Color3.fromRGB(28, 36, 74),
            StarCount = 5000,
            -- Efek Dunia
            AuroraEnabled = true,
            AuroraFollowCam = true,
            AuroraColor1 = Color3.fromRGB(20, 255, 165),
            AuroraColor2 = Color3.fromRGB(165, 65, 255),
            AuroraSpeed = 0.85,
            GalaxyEnabled = true,
            RainbowEnabled = false,
            MeteorEnabled = true,
            MeteorThin = false,
            MeteorRate = 3.5,
            RainEnabled = false,
            RainRate = 150,
            SnowEnabled = false,
            SnowRate = 120,
            SakuraEnabled = false,
            LightningEnabled = false,
            LightningCount = 2,
            LightningDelay = 6
        },
        ["4. Sakura Pastel & Pelangi"] = {
            SkyImage = "",
            SunTexture = "",
            SunSize = 18,
            HideDefaultSun = false,
            CustomSkyFaces = {
                Bk = "rbxassetid://271042516",
                Dn = "rbxassetid://271077243",
                Ft = "rbxassetid://271042556",
                Lf = "rbxassetid://271042310",
                Rt = "rbxassetid://271042467",
                Up = "rbxassetid://271077958"
            },
            AtmColor = Color3.fromRGB(255, 200, 228),
            AtmDecay = Color3.fromRGB(220, 185, 245),
            AtmHaze = 0.85,
            AtmGlare = 0.15,
            ClockTime = 14.5,
            Brightness = 2.35,
            Contrast = 0.16,
            Saturation = 0.42,
            Exposure = 0.18,
            BloomIntensity = 0.50,
            BloomThreshold = 1.38,
            SunRaysIntensity = 0.15,
            GlassReflectance = 0.34,
            AmbientColor = Color3.fromRGB(170, 162, 188),              OutdoorAmbient = Color3.fromRGB(210, 202, 232),
            TintColor = Color3.fromRGB(255, 242, 248),
            FogEnabled = false,
            FogDistance = 1600,
            FogColor = Color3.fromRGB(225, 205, 235),
            StarCount = 1000,
            -- Efek Dunia
            AuroraEnabled = false,
            AuroraFollowCam = true,
            AuroraColor1 = Color3.fromRGB(255, 140, 200),
            AuroraColor2 = Color3.fromRGB(120, 215, 255),
            AuroraSpeed = 1.0,
            GalaxyEnabled = false,
            RainbowEnabled = true,
            MeteorEnabled = true,
            MeteorThin = false,
            MeteorRate = 2.5,
            RainEnabled = false,
            RainRate = 150,
            SnowEnabled = false,
            SnowRate = 120,
            SakuraEnabled = true,
            LightningEnabled = false,
            LightningCount = 2,
            LightningDelay = 6
        },
        ["5. Thunderstorm Abyss"] = {
            SkyImage = "",
            SunTexture = "",
            SunSize = 15,
            HideDefaultSun = true,
            CustomSkyFaces = {
                Bk = "rbxassetid://6444884337",
                Dn = "rbxassetid://6444884337",
                Ft = "rbxassetid://6444884337",
                Lf = "rbxassetid://6444884337",
                Rt = "rbxassetid://6444884337",
                Up = "rbxassetid://6444884337"
            },
            AtmColor = Color3.fromRGB(48, 60, 82),
            AtmDecay = Color3.fromRGB(25, 32, 48),
            AtmHaze = 2.2,
            AtmGlare = 0,
            ClockTime = 19.6,
            Brightness = 0.85,
            Contrast = 0.26,
            Saturation = -0.22,
            Exposure = -0.25,
            BloomIntensity = 0.58,
            BloomThreshold = 1.22,
            SunRaysIntensity = 0,
            GlassReflectance = 0.45,
            AmbientColor = Color3.fromRGB(28, 34, 48),                  OutdoorAmbient = Color3.fromRGB(40, 48, 66),
            TintColor = Color3.fromRGB(208, 224, 248),
            FogEnabled = true,
            FogDistance = 520,
            FogColor = Color3.fromRGB(48, 58, 76),
            StarCount = 0,
            -- Efek Dunia
            AuroraEnabled = false,
            AuroraFollowCam = true,
            AuroraColor1 = Color3.fromRGB(0, 255, 150),
            AuroraColor2 = Color3.fromRGB(0, 180, 255),
            AuroraSpeed = 1.0,
            GalaxyEnabled = false,
            RainbowEnabled = false,
            MeteorEnabled = false,
            MeteorThin = false,
            MeteorRate = 2.5,
            RainEnabled = true,
            RainRate = 250,
            SnowEnabled = false,
            SnowRate = 120,
            SakuraEnabled = false,
            LightningEnabled = true,
            LightningCount = 4,
            LightningDelay = 3
        },
        ["6. Sunny Pastel & Cute Sun"] = {
            SkyImage = "rbxassetid://101876436875549",
            SunTexture = "rbxassetid://111143177583165",
            SunSize = 26,
            HideDefaultSun = false,
            CustomSkyFaces = {
                Bk = "rbxassetid://271042516",
                Dn = "rbxassetid://271077243",
                Ft = "rbxassetid://271042556",
                Lf = "rbxassetid://271042310",
                Rt = "rbxassetid://271042467",
                Up = "rbxassetid://271077958"
            },
            AtmColor = Color3.fromRGB(255, 188, 178),
            AtmDecay = Color3.fromRGB(255, 148, 132),
            AtmHaze = 0.25,
            AtmGlare = 0.25,
            StarCount = 0,
            ClockTime = 16.4,
            Brightness = 2.45,
            AmbientColor = Color3.fromRGB(190, 152, 156),              OutdoorAmbient = Color3.fromRGB(235, 188, 185),
            TintColor = Color3.fromRGB(255, 236, 228),
            Exposure = 0.18,
            FogEnabled = false,
            FogDistance = 2500,
            FogColor = Color3.fromRGB(248, 192, 178),
            BloomIntensity = 0.45,
            BloomThreshold = 1.35,
            Contrast = 0.14,
            Saturation = 0.34,
            SunRaysIntensity = 0.18,
            GlassReflectance = 0.36,
            -- Efek Dunia
            AuroraEnabled = false,
            AuroraFollowCam = true,
            AuroraColor1 = Color3.fromRGB(255, 175, 120),
            AuroraColor2 = Color3.fromRGB(255, 120, 180),
            AuroraSpeed = 1.0,
            GalaxyEnabled = false,
            RainbowEnabled = false,
            MeteorEnabled = false,
            MeteorThin = false,
            MeteorRate = 2.0,
            RainEnabled = false,
            RainRate = 0,
            SnowEnabled = false,
            SnowRate = 0,
            SakuraEnabled = true,
            LightningEnabled = false,
            LightningCount = 2,
            LightningDelay = 5
        },
        ["7. Giant Blue Moon & Fireflies"] = {
            SkyImage = "",
            SunTexture = "",
            SunSize = 15,
            HideDefaultSun = false,
            ShowGiantMoon = true,
            MoonSize = 38,
            CustomSkyFaces = {
                Bk = "rbxassetid://6444884337",
                Dn = "rbxassetid://6444884337",
                Ft = "rbxassetid://6444884337",
                Lf = "rbxassetid://6444884337",
                Rt = "rbxassetid://6444884337",
                Up = "rbxassetid://6444884337"
            },
            AtmColor = Color3.fromRGB(45, 145, 205),
            AtmDecay = Color3.fromRGB(12, 38, 72),
            AtmHaze = 0.65,
            AtmGlare = 0.25,
            ClockTime = 0.5,
            Brightness = 2.35,
            Contrast = 0.22,
            Saturation = 0.35,
            Exposure = 0.22,
            BloomIntensity = 0.85,
            BloomThreshold = 1.05,
            SunRaysIntensity = 0.18,
            GlassReflectance = 0.48,
            AmbientColor = Color3.fromRGB(58, 125, 175),
            OutdoorAmbient = Color3.fromRGB(85, 165, 220),
            TintColor = Color3.fromRGB(215, 245, 255),
            FogEnabled = false,
            FogDistance = 1600,
            FogColor = Color3.fromRGB(22, 65, 105),
            StarCount = 4800,
            -- Efek Dunia
            AuroraEnabled = false,
            AuroraFollowCam = true,
            AuroraColor1 = Color3.fromRGB(0, 235, 255),
            AuroraColor2 = Color3.fromRGB(65, 135, 255),
            AuroraSpeed = 0.9,
            GalaxyEnabled = false,
            RainbowEnabled = false,
            MeteorEnabled = true,
            MeteorThin = true,
            MeteorRate = 1.5,
            RainEnabled = false,
            RainRate = 150,
            SnowEnabled = false,
            SnowRate = 120,
            SakuraEnabled = false,
            FireflyEnabled = true,
            LightningEnabled = false,
            LightningCount = 2,
            LightningDelay = 6
        }
    }
end

local ThemeProfiles = getDefaultProfiles()
local CurrentTheme = "6. Sunny Pastel & Cute Sun"
local ShaderEnabled = false
local DeviceMode = "Mode HP (Ringan • Max 60 FPS)"
local UltraGlassSurface = true
local TargetFPS = 60
local isSyncingUI = false

-- Runtime references
local activeThreads = {}
local activeConnections = {}
local activeAuroraBeams = {}
local filterGuard = nil
local glossDescendantConn = nil
local savedPartProps = {}
local UIRefs = {}

local function getActiveCfg()
    return ThemeProfiles[CurrentTheme]
end

local function isMobileMode()
    return DeviceMode == "Mode HP (Ringan • Max 60 FPS)"
end

-- ==========================================
-- ENGINE PANTULAN KACA REALISTIS (KHUSUS MODE PC)
-- ==========================================
local smoothConvertibleMaterials = {
    [Enum.Material.Plastic] = true,
    [Enum.Material.SmoothPlastic] = true,
    [Enum.Material.Concrete] = true,
    [Enum.Material.Slate] = true,
    [Enum.Material.Brick] = true,
    [Enum.Material.Cobblestone] = true,
    [Enum.Material.Metal] = true,
    [Enum.Material.Marble] = true,
    [Enum.Material.Granite] = true,
    [Enum.Material.Ice] = true
}

local function isCharacterPart(obj)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and obj:IsDescendantOf(plr.Character) then
            return true
        end
    end
    return false
end

local function applyGlassToPart(obj)
    if not obj:IsA("BasePart") or obj:IsA("Terrain") then return end
    if obj.Transparency >= 0.85 then return end
    if obj.Material == Enum.Material.Neon or obj.Material == Enum.Material.ForceField then return end
    if isCharacterPart(obj) then return end

    if not savedPartProps[obj] then
        savedPartProps[obj] = {
            Reflectance = obj.Reflectance,
            Material = obj.Material
        }
    end

    local targetRef = getActiveCfg().GlassReflectance or 0.38
    obj.Reflectance = math.max(savedPartProps[obj].Reflectance, targetRef)

    if UltraGlassSurface and smoothConvertibleMaterials[savedPartProps[obj].Material] then
        obj.Material = Enum.Material.SmoothPlastic
    else
        obj.Material = savedPartProps[obj].Material
    end
end

local function updateWorldGlassReflection()
    if glossDescendantConn then
        glossDescendantConn:Disconnect()
        glossDescendantConn = nil
    end

    if ShaderEnabled and not isMobileMode() then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            applyGlassToPart(obj)
        end
        glossDescendantConn = Workspace.DescendantAdded:Connect(function(obj)
            if ShaderEnabled and not isMobileMode() then
                task.defer(function()
                    if obj and obj.Parent then
                        applyGlassToPart(obj)
                    end
                end)
            end
        end)
    else
        for part, props in pairs(savedPartProps) do
            if part and part.Parent then
                pcall(function()
                    part.Reflectance = props.Reflectance
                    part.Material = props.Material
                end)
            end
        end
        table.clear(savedPartProps)
    end
end

-- ==========================================
-- REAL FPS UNLOCKER & LIMITER HP (60 FPS)
-- ==========================================
local function applyRealFPS(fpsValue, showNotif)
    local finalFps = fpsValue

    if isMobileMode() and fpsValue > 60 then
        finalFps = 60
        isSyncingUI = true
        pcall(function()
            if UIRefs.FPSDropdown then
                UIRefs.FPSDropdown:Set({"60 FPS"})
            end
        end)
        isSyncingUI = false

        Rayfield:Notify({
            Title = "Peringatan Mode HP!",
            Content = "hp lu bakal lag kalo maksa lebih, bego banget si",
            Duration = 4
        })
    elseif showNotif then
        local labelTxt = (finalFps >= 999) and "Unlimited FPS" or (finalFps .. " FPS")
        Rayfield:Notify({
            Title = "FPS Diaktifkan (100% Real)",
            Content = "Target FPS sekarang: " .. labelTxt,
            Duration = 2
        })
    end

    TargetFPS = finalFps
    pcall(function()
        if setfpscap then setfpscap(finalFps) end
        if set_fps_cap then set_fps_cap(finalFps) end
    end)
end

-- ==========================================
-- CLEANUP LOOP & EFEK + HAPUS TEMA AKTIF
-- ==========================================
local function stopAllLoops()
    for _, th in ipairs(activeThreads) do
        pcall(function() task.cancel(th) end)
    end
    table.clear(activeThreads)

    for _, conn in ipairs(activeConnections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(activeConnections)

    table.clear(activeAuroraBeams)

    if filterGuard then
        filterGuard:Disconnect()
        filterGuard = nil
    end

    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj.Name == "VanzxThemeEffects" then
            obj:Destroy()
        end
    end
end

local function clearAllShader()
    stopAllLoops()
    updateWorldGlassReflection()
    for _, v in ipairs(Lighting:GetChildren()) do
        if v.Name:match("^Vanzx") then
            v:Destroy()
        end
    end
end

local function restoreOriginalLighting()
    clearAllShader()
    for _, item in ipairs(Lighting:GetChildren()) do
        if item:IsA("PostEffect") or item:IsA("Atmosphere") or item:IsA("Clouds") or item:IsA("Sky") then
            item:Destroy()
        end
    end
    if originalLightingBackup then
        for prop, val in pairs(originalLightingBackup) do
            pcall(function()
                Lighting[prop] = val
            end)
        end
    end
    for _, cloned in ipairs(originalLightingObjects) do
        pcall(function()
            cloned:Clone().Parent = Lighting
        end)
    end
    if cloudGuardConn then
        cloudGuardConn:Disconnect()
        cloudGuardConn = nil
    end
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain and originalTerrainClouds and not terrain:FindFirstChildOfClass("Clouds") then
        originalTerrainClouds:Clone().Parent = terrain
    end
    setCameraPOV(false)
end

local function removeCurrentTheme()
    ShaderEnabled = false
    isSyncingUI = true
    pcall(function()
        if UIRefs.MasterToggle then
            UIRefs.MasterToggle:Set(false)
        end
    end)
    isSyncingUI = false

    restoreOriginalLighting()
    Rayfield:Notify({
        Title = "Tema Dihapus",
        Content = "Tema aktif dimatikan & langit kembali ke bawaan map.",
        Duration = 3
    })
end

-- ==========================================
-- HELPER UPDATE WARNA AURORA SECARA REAL-TIME
-- ==========================================
local function updateAuroraColorsLive()
    local cfg = getActiveCfg()
    local c1 = cfg.AuroraColor1
    local c2 = cfg.AuroraColor2
    local mid = c1:Lerp(c2, 0.55)

    local seq = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, c1),
        ColorSequenceKeypoint.new(0.55, mid),
        ColorSequenceKeypoint.new(1.00, c2)
    })

    for _, item in ipairs(activeAuroraBeams) do
        if item.beam and item.beam.Parent then
            item.beam.Color = seq
        end
    end
end

-- ==========================================
-- ENGINE VISUAL: BOLA LANGIT BULAT 360°, MATAHARI CUSTOM, AURORA 3D, PELANGI, SAKURA, KOMET, PETIR
-- ==========================================
local function buildThemeWorldEffects()
    stopAllLoops()
    if not ShaderEnabled then return end

    local cfg = getActiveCfg()
    local mobile = isMobileMode()

    local fxFolder = Instance.new("Folder")
    fxFolder.Name = "VanzxThemeEffects"
    fxFolder.Parent = Workspace

    -- SkyAnchor: Mengikuti kamera untuk elemen langit jauh (pelangi & galaxy)
    local skyAnchor = Instance.new("Part")
    skyAnchor.Name = "SkyAnchor"
    skyAnchor.Size = Vector3.new(1, 1, 1)
    skyAnchor.Transparency = 1
    skyAnchor.Anchored = true
    skyAnchor.CanCollide = false
    skyAnchor.CanQuery = false
    skyAnchor.CanTouch = false
    skyAnchor.CastShadow = false
    skyAnchor.Orientation = Vector3.new(0, 0, 0)
    skyAnchor.Parent = fxFolder

    -- AuroraAnchor: Bisa mengikuti kamera atau diam di langit map agar bisa dikunjungi
    local auroraAnchor = Instance.new("Part")
    auroraAnchor.Name = "AuroraAnchor"
    auroraAnchor.Size = Vector3.new(1, 1, 1)
    auroraAnchor.Transparency = 1
    auroraAnchor.Anchored = true
    auroraAnchor.CanCollide = false
    auroraAnchor.CanQuery = false
    auroraAnchor.CanTouch = false
    auroraAnchor.CastShadow = false
    auroraAnchor.Orientation = Vector3.new(0, 0, 0)
    auroraAnchor.Parent = fxFolder

    local weatherAnchor = Instance.new("Part")
    weatherAnchor.Name = "WeatherAnchor"
    weatherAnchor.Size = Vector3.new(95, 1, 95)
    weatherAnchor.Transparency = 1
    weatherAnchor.Anchored = true
    weatherAnchor.CanCollide = false
    weatherAnchor.CanQuery = false
    weatherAnchor.CanTouch = false
    weatherAnchor.CastShadow = false
    weatherAnchor.Parent = fxFolder

    local cam = Workspace.CurrentCamera
    local initPos = (cam and cam.CFrame.Position) or Vector3.new(0, 30, 0)
    skyAnchor.Position = Vector3.new(initPos.X, 420, initPos.Z)
    auroraAnchor.Position = Vector3.new(initPos.X, 260, initPos.Z)
    weatherAnchor.Position = Vector3.new(initPos.X, initPos.Y + 38, initPos.Z)

    -- KONFIGURASI SKYBOX & MATAHARI
    local existingSky = Lighting:FindFirstChild("VanzxSky")
    if not existingSky then
        existingSky = Instance.new("Sky")
        existingSky.Name = "VanzxSky"
        existingSky.Parent = Lighting
    end

    local atm = Lighting:FindFirstChild("VanzxAtmosphere")
    if not atm then
        atm = Instance.new("Atmosphere")
        atm.Name = "VanzxAtmosphere"
        atm.Parent = Lighting
    end

    local faces = cfg.CustomSkyFaces or {
        Bk = "rbxassetid://6444884337",
        Dn = "rbxassetid://6444884337",
        Ft = "rbxassetid://6444884337",
        Lf = "rbxassetid://6444884337",
        Rt = "rbxassetid://6444884337",
        Up = "rbxassetid://6444884337"
    }

    existingSky.SkyboxBk = faces.Bk
    existingSky.SkyboxDn = faces.Dn
    existingSky.SkyboxFt = faces.Ft
    existingSky.SkyboxLf = faces.Lf
    existingSky.SkyboxRt = faces.Rt
    existingSky.SkyboxUp = faces.Up
    existingSky.StarCount = cfg.StarCount or 3000

    -- BOLA LANGIT BULAT 360° (1 GAMBAR KOTAK OTOMATIS JADI BULAT MELINGKAR)
    local skyDome = Instance.new("Part")
    skyDome.Name = "VanzxSkyDome"
    skyDome.Size = Vector3.new(1, 1, 1)
    skyDome.Anchored = true
    skyDome.CanCollide = false
    skyDome.CanQuery = false
    skyDome.CanTouch = false
    skyDome.CastShadow = false
    skyDome.Material = Enum.Material.SmoothPlastic
    skyDome.Position = initPos
    skyDome.Parent = fxFolder

    if type(cfg.SkyImage) == "string" and cfg.SkyImage ~= "" then
        skyDome.Transparency = 0
        local domeMesh = Instance.new("SpecialMesh", skyDome)
        domeMesh.MeshType = Enum.MeshType.Sphere
        domeMesh.Scale = Vector3.new(-2400, 1800, 2400)
        domeMesh.TextureId = resolveSkyImageId(cfg.SkyImage)
        domeMesh.VertexColor = Vector3.new(1.45, 1.45, 1.45)
    else
        skyDome.Transparency = 1
    end

    -- MATAHARI CUSTOM DI LANGIT (Tampil di depan bola langit agar tidak tertutup)
    local sunBoard = nil
    if not cfg.HideDefaultSun and type(cfg.SunTexture) == "string" and cfg.SunTexture ~= "" then
        existingSky.CelestialBodiesShown = false
        sunBoard = Instance.new("Part")
        sunBoard.Name = "VanzxCustomSun"
        local sunScale = (cfg.SunSize or 24) * 14
        sunBoard.Size = Vector3.new(sunScale, sunScale, 1)
        sunBoard.Transparency = 1
        sunBoard.Anchored = true
        sunBoard.CanCollide = false
        sunBoard.CanQuery = false
        sunBoard.CanTouch = false
        sunBoard.CastShadow = false
        sunBoard.Parent = fxFolder

        local sunGui = Instance.new("SurfaceGui", sunBoard)
        sunGui.Face = Enum.NormalId.Front
        sunGui.LightInfluence = 0
        sunGui.Brightness = 1.25
        sunGui.AlwaysOnTop = false

        local sunImg = Instance.new("ImageLabel", sunGui)
        sunImg.Size = UDim2.fromScale(1, 1)
        sunImg.BackgroundTransparency = 1
        sunImg.ScaleType = Enum.ScaleType.Fit
        sunImg.Image = resolveSkyImageId(cfg.SunTexture)
    elseif cfg.HideDefaultSun then
        existingSky.CelestialBodiesShown = false
    else
        existingSky.CelestialBodiesShown = not (cfg.ShowGiantMoon == true)
        existingSky.SunTextureId = "rbxasset://sky/sun.jpg"
        existingSky.SunAngularSize = cfg.SunSize or 15
    end

    -- BULAN PURNAMA BIRU RAKSASA BERSINAR (KHUSUS TEMA 7 / CUSTOM)
    if cfg.ShowGiantMoon then
        local mScale = (cfg.MoonSize or 38) * 11
        local moonPos = Vector3.new(0, 95, -1020)

        local moonCore = Instance.new("Part")
        moonCore.Name = "VanzxGiantMoon"
        moonCore.Shape = Enum.PartType.Ball
        moonCore.Size = Vector3.new(mScale, mScale, mScale)
        moonCore.Material = Enum.Material.Neon
        moonCore.Color = Color3.fromRGB(205, 248, 255)
        moonCore.Anchored = true
        moonCore.CanCollide = false
        moonCore.CanQuery = false
        moonCore.CanTouch = false
        moonCore.CastShadow = false
        moonCore.Position = skyAnchor.Position + moonPos
        moonCore.Parent = skyAnchor

        local moonHalo = Instance.new("Part")
        moonHalo.Name = "VanzxGiantMoonHalo"
        moonHalo.Shape = Enum.PartType.Ball
        moonHalo.Size = Vector3.new(mScale * 1.32, mScale * 1.32, mScale * 1.32)
        moonHalo.Material = Enum.Material.Neon
        moonHalo.Color = Color3.fromRGB(55, 195, 255)
        moonHalo.Transparency = 0.72
        moonHalo.Anchored = true
        moonHalo.CanCollide = false
        moonHalo.CanQuery = false
        moonHalo.CanTouch = false
        moonHalo.CastShadow = false
        moonHalo.Position = moonCore.Position
        moonHalo.Parent = moonCore

        local weldMoon = Instance.new("WeldConstraint", moonCore)
        weldMoon.Part0 = skyAnchor
        weldMoon.Part1 = moonCore
    end

    atm.Color = cfg.AtmColor or Color3.fromRGB(120, 140, 180)
    atm.Decay = cfg.AtmDecay or Color3.fromRGB(60, 75, 110)
    atm.Haze = cfg.AtmHaze or 0.5
    atm.Glare = cfg.AtmGlare or 0

    -- ==========================================
    -- 1. AURORA BOREALIS 3D VERTIKAL
    -- ==========================================
    if cfg.AuroraEnabled then
        local c1 = cfg.AuroraColor1
        local c2 = cfg.AuroraColor2
        local seq = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, c1),
            ColorSequenceKeypoint.new(0.50, c1:Lerp(c2, 0.5)),
            ColorSequenceKeypoint.new(1.00, c2)
        })

        local transSeq = NumberSequence.new({
            NumberSequenceKeypoint.new(0.00, 1.00),
            NumberSequenceKeypoint.new(0.12, 0.02),
            NumberSequenceKeypoint.new(0.50, 0.12),
            NumberSequenceKeypoint.new(0.85, 0.45),
            NumberSequenceKeypoint.new(1.00, 1.00)
        })

        local layers = mobile and 2 or 3
        local pillarsPerLayer = mobile and 16 or 24

        for layer = 1, layers do
            local zOffset = (layer - 1) * 110
            local yOffset = (layer - 1) * 35

            for i = 1, pillarsPerLayer do
                local progress = (i - 1) / math.max(pillarsPerLayer - 1, 1)
                local angle = (progress - 0.5) * math.pi * 1.35
                local waveCurve = math.sin(progress * math.pi * 2.5 + layer) * 140
                local radius = 620 + zOffset + waveCurve

                local xPos = math.sin(angle) * radius
                local zPos = -math.cos(angle) * radius
                local yBase = 80 + yOffset + math.cos(progress * math.pi * 2) * 30
                local pillarHeight = mobile and 460 or 600

                local a0 = Instance.new("Attachment", auroraAnchor)
                a0.Position = Vector3.new(xPos, yBase, zPos)

                local a1 = Instance.new("Attachment", auroraAnchor)
                a1.Position = Vector3.new(xPos * 0.85, yBase + pillarHeight, zPos * 0.85)

                local beam = Instance.new("Beam", auroraAnchor)
                beam.Attachment0 = a0
                beam.Attachment1 = a1
                beam.FaceCamera = true
                beam.Texture = "rbxassetid://446111271"
                beam.TextureMode = Enum.TextureMode.Wrap
                beam.TextureLength = 280
                beam.TextureSpeed = 0.16 * (cfg.AuroraSpeed or 1.0)
                beam.Width0 = mobile and 380 or 460
                beam.Width1 = mobile and 480 or 600
                beam.Segments = mobile and 24 or 36
                beam.CurveSize0 = (i % 2 == 0) and 85 or -85
                beam.CurveSize1 = (i % 2 == 0) and -85 or 85
                beam.LightEmission = 1
                beam.LightInfluence = 0
                beam.Brightness = 4.5
                beam.Color = seq
                beam.Transparency = transSeq

                table.insert(activeAuroraBeams, {
                    beam = beam,
                    baseCurve = beam.CurveSize0,
                    phase = i * 0.65 + layer,
                    speed = 0.75 + (i % 4) * 0.1
                })
            end
        end

        local auroraAnimConn = RunService.RenderStepped:Connect(function()
            if not ShaderEnabled or #activeAuroraBeams == 0 then return end
            local spd = getActiveCfg().AuroraSpeed or 1.0
            local t = tick() * spd
            for _, item in ipairs(activeAuroraBeams) do
                if item.beam and item.beam.Parent then
                    local sway = math.sin(t * item.speed + item.phase) * 65
                    item.beam.CurveSize0 = item.baseCurve + sway
                    item.beam.CurveSize1 = -item.baseCurve - (sway * 0.8)
                    item.beam.TextureSpeed = 0.16 * spd
                end
            end
        end)
        table.insert(activeConnections, auroraAnimConn)
    end

    -- ==========================================
    -- 2. GALAXY NEBULA LAYER
    -- ==========================================
    if cfg.GalaxyEnabled then
        local nebulaColors = {
            ColorSequence.new(Color3.fromRGB(130, 45, 255), Color3.fromRGB(30, 145, 255)),
            ColorSequence.new(Color3.fromRGB(240, 55, 195), Color3.fromRGB(105, 45, 240)),
            ColorSequence.new(Color3.fromRGB(45, 210, 255), Color3.fromRGB(170, 75, 255)),
            ColorSequence.new(Color3.fromRGB(255, 145, 90), Color3.fromRGB(185, 65, 235))
        }

        for i = 1, 4 do
            local a0 = Instance.new("Attachment", skyAnchor)
            a0.CFrame = CFrame.new(-1550, 380 + (i * 25), -650 + (i * 320)) * CFrame.Angles(0, math.rad(25), 0)
            local a1 = Instance.new("Attachment", skyAnchor)
            a1.CFrame = CFrame.new(1550, 410 + (i * 25), -650 - (i * 320)) * CFrame.Angles(0, math.rad(25), 0)

            local neb = Instance.new("Beam", skyAnchor)
            neb.Attachment0 = a0
            neb.Attachment1 = a1
            neb.Texture = "rbxassetid://446111271"
            neb.TextureMode = Enum.TextureMode.Stretch
            neb.Color = nebulaColors[i]
            neb.LightEmission = 1
            neb.LightInfluence = 0
            neb.Brightness = 2.0
            neb.FaceCamera = false
            neb.Segments = 36
            neb.Width0 = 580
            neb.Width1 = 640
            neb.CurveSize0 = (i % 2 == 0) and 320 or -320
            neb.CurveSize1 = (i % 2 == 0) and -320 or 320
            neb.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0.00, 1),
                NumberSequenceKeypoint.new(0.20, 0.34),
                NumberSequenceKeypoint.new(0.50, 0.18),
                NumberSequenceKeypoint.new(0.80, 0.34),
                NumberSequenceKeypoint.new(1.00, 1)
            })
        end
    end

    -- ==========================================
    -- 3. PELANGI BESAR NATURAL 7 WARNA
    -- ==========================================
    if cfg.RainbowEnabled then
        local rainbowColors = {
            Color3.fromRGB(255, 60, 75),
            Color3.fromRGB(255, 148, 45),
            Color3.fromRGB(255, 232, 65),
            Color3.fromRGB(70, 225, 125),
            Color3.fromRGB(60, 185, 255),
            Color3.fromRGB(95, 105, 245),
            Color3.fromRGB(175, 85, 245)
        }

        local baseSpan = 1750
        local bandStep = 26

        for idx, col in ipairs(rainbowColors) do
            local span = baseSpan - ((idx - 1) * bandStep)
            local archHeight = span * 1.3333

            local r0 = Instance.new("Attachment", skyAnchor)
            local r1 = Instance.new("Attachment", skyAnchor)
            r0.CFrame = CFrame.new(-span, -480, -1850) * CFrame.Angles(0, 0, math.rad(90))
            r1.CFrame = CFrame.new(span, -480, -1850) * CFrame.Angles(0, 0, math.rad(-90))

            local band = Instance.new("Beam", skyAnchor)
            band.Attachment0 = r0
            band.Attachment1 = r1
            band.FaceCamera = false
            band.Width0 = 40
            band.Width1 = 40
            band.Segments = mobile and 56 or 96
            band.CurveSize0 = archHeight
            band.CurveSize1 = archHeight
            band.LightEmission = 0.55
            band.LightInfluence = 0
            band.Brightness = 1.25
            band.Color = ColorSequence.new(col)
            band.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0.00, 1.00),
                NumberSequenceKeypoint.new(0.08, 0.72),
                NumberSequenceKeypoint.new(0.50, 0.48),
                NumberSequenceKeypoint.new(0.92, 0.72),
                NumberSequenceKeypoint.new(1.00, 1.00)
            })
        end
    end

    -- ==========================================
    -- 4. HUJAN, SALJU & KELOPAK SAKURA
    -- ==========================================
    if cfg.RainEnabled then
        local rain = Instance.new("ParticleEmitter", weatherAnchor)
        rain.Name = "VanzxRain"
        rain.Rate = mobile and math.min(cfg.RainRate, 180) or cfg.RainRate
        rain.Lifetime = NumberRange.new(1.1, 1.5)
        rain.Speed = NumberRange.new(60, 80)
        rain.EmissionDirection = Enum.NormalId.Bottom
        rain.SpreadAngle = Vector2.new(4, 4)
        rain.Color = ColorSequence.new(Color3.fromRGB(185, 215, 255))
        rain.Transparency = NumberSequence.new(0.30, 0.72)
        rain.Size = NumberSequence.new(0.18)
        rain.Squash = NumberSequence.new(-2.4)
        rain.Orientation = Enum.ParticleOrientation.VelocityParallel
        rain.LightEmission = 0.35
    end

    if cfg.SnowEnabled then
        local snow = Instance.new("ParticleEmitter", weatherAnchor)
        snow.Name = "VanzxSnow"
        snow.Rate = mobile and math.min(cfg.SnowRate, 145) or cfg.SnowRate
        snow.Lifetime = NumberRange.new(4.5, 6.8)
        snow.Speed = NumberRange.new(6, 13)
        snow.EmissionDirection = Enum.NormalId.Bottom
        snow.SpreadAngle = Vector2.new(28, 28)
        snow.Drag = 1.2
        snow.Acceleration = Vector3.new(2.5, -3, 1.5)
        snow.Color = ColorSequence.new(Color3.fromRGB(240, 250, 255))
        snow.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(0.8, 0.22),
            NumberSequenceKeypoint.new(1, 1)
        })
        snow.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.24),
            NumberSequenceKeypoint.new(1, 0.14)
        })
        snow.LightEmission = 0.55
    end

    local sakuraAnchor = nil
    if cfg.SakuraEnabled then
        sakuraAnchor = Instance.new("Part")
        sakuraAnchor.Name = "SakuraAnchor"
        sakuraAnchor.Size = Vector3.new(65, 4, 65)
        sakuraAnchor.Transparency = 1
        sakuraAnchor.Anchored = true
        sakuraAnchor.CanCollide = false
        sakuraAnchor.CanQuery = false
        sakuraAnchor.CanTouch = false
        sakuraAnchor.CastShadow = false
        sakuraAnchor.Position = Vector3.new(initPos.X, initPos.Y + 15, initPos.Z)
        sakuraAnchor.Parent = fxFolder

        local sakura = Instance.new("ParticleEmitter", sakuraAnchor)
        sakura.Name = "VanzxSakura"
        sakura.Texture = "rbxassetid://241594314"
        sakura.Rate = mobile and 65 or 120
        sakura.Lifetime = NumberRange.new(4.5, 7.0)
        sakura.Speed = NumberRange.new(6.5, 12.0)
        sakura.EmissionDirection = Enum.NormalId.Bottom
        sakura.SpreadAngle = Vector2.new(35, 35)
        sakura.Drag = 0.7
        sakura.Acceleration = Vector3.new(3.5, -4.5, 2.5)
        sakura.Rotation = NumberRange.new(0, 360)
        sakura.RotSpeed = NumberRange.new(-160, 160)
        sakura.Squash = NumberSequence.new(0.3)
        sakura.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 135, 195)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 185, 222)),
            ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 232, 245))
        })
        sakura.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.02),
            NumberSequenceKeypoint.new(0.85, 0.15),
            NumberSequenceKeypoint.new(1, 1)
        })
        sakura.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.65),
            NumberSequenceKeypoint.new(0.5, 0.52),
            NumberSequenceKeypoint.new(1, 0.35)
        })
        sakura.LightEmission = 0.65
    end

    local fireflyAnchor = nil
    if cfg.FireflyEnabled then
        fireflyAnchor = Instance.new("Part")
        fireflyAnchor.Name = "FireflyAnchor"
        fireflyAnchor.Size = Vector3.new(75, 14, 75)
        fireflyAnchor.Transparency = 1
        fireflyAnchor.Anchored = true
        fireflyAnchor.CanCollide = false
        fireflyAnchor.CanQuery = false
        fireflyAnchor.CanTouch = false
        fireflyAnchor.CastShadow = false
        fireflyAnchor.Position = Vector3.new(initPos.X, initPos.Y + 4, initPos.Z)
        fireflyAnchor.Parent = fxFolder

        local fireflies = Instance.new("ParticleEmitter", fireflyAnchor)
        fireflies.Name = "VanzxBlueFireflies"
        fireflies.Rate = mobile and 28 or 55
        fireflies.Lifetime = NumberRange.new(4.0, 7.0)
        fireflies.Speed = NumberRange.new(0.8, 2.5)
        fireflies.EmissionDirection = Enum.NormalId.Top
        fireflies.SpreadAngle = Vector2.new(180, 180)
        fireflies.Drag = 1.4
        fireflies.Acceleration = Vector3.new(0.6, 0.5, -0.6)
        fireflies.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.fromRGB(165, 245, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(45, 205, 255)),
            ColorSequenceKeypoint.new(1.0, Color3.fromRGB(25, 135, 255))
        })
        fireflies.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0.0, 1),
            NumberSequenceKeypoint.new(0.2, 0.05),
            NumberSequenceKeypoint.new(0.8, 0.15),
            NumberSequenceKeypoint.new(1.0, 1)
        })
        fireflies.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0.0, 0.18),
            NumberSequenceKeypoint.new(0.5, 0.34),
            NumberSequenceKeypoint.new(1.0, 0.08)
        })
        fireflies.LightEmission = 1
        fireflies.LightInfluence = 0
    end

    -- SYNC HORIZON, BOLA LANGIT & MATAHARI CUSTOM PER FRAME
    local horizonSyncConn = RunService.RenderStepped:Connect(function()
        if not ShaderEnabled or not skyAnchor.Parent then return end
        local activeCam = Workspace.CurrentCamera
        if activeCam then
            local p = activeCam.CFrame.Position
            skyAnchor.Position = Vector3.new(p.X, 420, p.Z)
            if skyDome and skyDome.Parent then
                skyDome.Position = p
            end
            if sunBoard and sunBoard.Parent then
                local sunPos = p + Vector3.new(-350, 620, -1350)
                sunBoard.CFrame = CFrame.lookAt(sunPos, p)
            end
            if getActiveCfg().AuroraFollowCam ~= false then
                auroraAnchor.Position = Vector3.new(p.X, 260, p.Z)
            end
        end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            weatherAnchor.Position = Vector3.new(hrp.Position.X, hrp.Position.Y + 38, hrp.Position.Z)
        elseif activeCam then
            local p = activeCam.CFrame.Position
            weatherAnchor.Position = Vector3.new(p.X, p.Y + 38, p.Z)
        end
        if sakuraAnchor and sakuraAnchor.Parent then
            sakuraAnchor.Position = Vector3.new(weatherAnchor.Position.X, weatherAnchor.Position.Y - 22, weatherAnchor.Position.Z)
        end
        if fireflyAnchor and fireflyAnchor.Parent then
            fireflyAnchor.Position = Vector3.new(weatherAnchor.Position.X, weatherAnchor.Position.Y - 32, weatherAnchor.Position.Z)
        end
    end)
    table.insert(activeConnections, horizonSyncConn)

    -- ==========================================
    -- LOOP 2: HUJAN METEOR & KOMET BERCAHAYA (BIRU, HIJAU, ORANYE, MERAH)
    -- ==========================================
    local cometPalettes = {
        { core = Color3.fromRGB(160, 235, 255), glow = Color3.fromRGB(0, 170, 255), trailStart = Color3.fromRGB(40, 210, 255), trailEnd = Color3.fromRGB(0, 90, 255) },
        { core = Color3.fromRGB(180, 255, 195), glow = Color3.fromRGB(25, 255, 120), trailStart = Color3.fromRGB(60, 255, 150), trailEnd = Color3.fromRGB(0, 185, 95) },
        { core = Color3.fromRGB(255, 225, 150), glow = Color3.fromRGB(255, 130, 15), trailStart = Color3.fromRGB(255, 175, 45), trailEnd = Color3.fromRGB(255, 75, 0) },
        { core = Color3.fromRGB(255, 170, 170), glow = Color3.fromRGB(255, 35, 55), trailStart = Color3.fromRGB(255, 70, 85), trailEnd = Color3.fromRGB(210, 15, 35) }
    }

    if cfg.MeteorEnabled then
        local meteorLoop = task.spawn(function()
            while ShaderEnabled and fxFolder.Parent do
                local rate = math.max(cfg.MeteorRate or 2.5, 0.3)
                local waitTime = math.clamp(1.65 / rate, 0.22, 3.5)
                task.wait(waitTime + math.random() * 0.35)
                if not ShaderEnabled or not fxFolder.Parent then break end

                local burstCount = (rate >= 4.5) and 2 or 1
                for _ = 1, burstCount do
                    local activeCam = Workspace.CurrentCamera
                    local camCF = activeCam and activeCam.CFrame or CFrame.new(0, 50, 0)
                    local center = camCF.Position
                    local lookFlat = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
                    lookFlat = (lookFlat.Magnitude < 0.01) and Vector3.new(0, 0, -1) or lookFlat.Unit
                    local rightFlat = Vector3.new(-lookFlat.Z, 0, lookFlat.X)

                    local startPos = center + (lookFlat * math.random(240, 520)) + (rightFlat * math.random(-520, 180)) + Vector3.new(0, math.random(190, 290), 0)
                    local endPos = startPos + (rightFlat * 480) + (lookFlat * 90) + Vector3.new(0, -195, 0)

                    local pal = cometPalettes[math.random(1, #cometPalettes)]
                    local thin = (getActiveCfg().MeteorThin == true)

                    local star = Instance.new("Part")
                    star.Name = "VanzxComet"
                    star.Size = thin and Vector3.new(0.45, 0.45, 0.45) or Vector3.new(2.8, 2.8, 2.8)
                    star.Shape = Enum.PartType.Ball
                    star.Material = Enum.Material.Neon
                    star.Color = pal.core
                    star.Anchored = true
                    star.CanCollide = false
                    star.CanQuery = false
                    star.CanTouch = false
                    star.CastShadow = false
                    star.CFrame = CFrame.lookAt(startPos, endPos)
                    star.Parent = fxFolder

                    local aura = Instance.new("Part")
                    aura.Size = thin and Vector3.new(0.9, 0.9, 0.9) or Vector3.new(6.0, 6.0, 6.0)
                    aura.Shape = Enum.PartType.Ball
                    aura.Material = Enum.Material.Neon
                    aura.Color = pal.glow
                    aura.Transparency = thin and 0.82 or 0.52
                    aura.Anchored = true
                    aura.CanCollide = false
                    aura.CanQuery = false
                    aura.CanTouch = false
                    aura.CastShadow = false
                    aura.Position = startPos
                    aura.Parent = star

                    local attA = Instance.new("Attachment", star)
                    attA.Position = Vector3.new(0, thin and 0.22 or 2.2, 0)
                    local attB = Instance.new("Attachment", star)
                    attB.Position = Vector3.new(0, thin and -0.22 or -2.2, 0)

                    local trail = Instance.new("Trail", star)
                    trail.Attachment0 = attA
                    trail.Attachment1 = attB
                    trail.Lifetime = thin and 0.95 or 1.45
                    trail.LightEmission = 1
                    trail.Brightness = 2.5
                    trail.WidthScale = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(0.4, 0.55),
                        NumberSequenceKeypoint.new(1, 0)
                    })
                    trail.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0.0, pal.core),
                        ColorSequenceKeypoint.new(0.35, pal.trailStart),
                        ColorSequenceKeypoint.new(1.0, pal.trailEnd)
                    })
                    trail.Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0.02),
                        NumberSequenceKeypoint.new(0.6, 0.35),
                        NumberSequenceKeypoint.new(1, 1)
                    })

                    local duration = thin and 1.35 or 1.75
                    local tween = TweenService:Create(star, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Position = endPos })
                    local tweenAura = TweenService:Create(aura, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Position = endPos })
                    tween:Play()
                    tweenAura:Play()
                    tween.Completed:Connect(function()
                        if star then star:Destroy() end
                    end)
                end
            end
        end)
        table.insert(activeThreads, meteorLoop)
    end

    -- ==========================================
    -- LOOP 3: KILAT & PETIR MULTI-SAMBARAN
    -- ==========================================
    if cfg.LightningEnabled then
        local lightningLoop = task.spawn(function()
            local function createBoltSegment(p1, p2, thickness, isBranch, container)
                local dist = (p2 - p1).Magnitude
                if dist < 0.5 then return end

                local core = Instance.new("Part")
                core.Size = Vector3.new(thickness, thickness, dist)
                core.CFrame = CFrame.lookAt(p1, p2) * CFrame.new(0, 0, -dist / 2)
                core.Material = Enum.Material.Neon
                core.Color = isBranch and Color3.fromRGB(185, 165, 255) or Color3.fromRGB(238, 244, 255)
                core.Anchored = true
                core.CanCollide = false
                core.CanQuery = false
                core.CanTouch = false
                core.CastShadow = false
                core.Parent = fxFolder
                table.insert(container, core)

                if not isBranch then
                    local glow = Instance.new("Part")
                    glow.Size = Vector3.new(thickness * 2.6, thickness * 2.6, dist)
                    glow.CFrame = core.CFrame
                    glow.Material = Enum.Material.Neon
                    glow.Color = Color3.fromRGB(125, 80, 255)
                    glow.Transparency = 0.55
                    glow.Anchored = true
                    glow.CanCollide = false
                    glow.CanQuery = false
                    glow.CanTouch = false
                    glow.CastShadow = false
                    glow.Parent = fxFolder
                    table.insert(container, glow)
                end
            end

            while ShaderEnabled and fxFolder.Parent do
                local baseDelay = getActiveCfg().LightningDelay or 4
                local delaySec = math.max(1.0, baseDelay + (math.random(-10, 15) / 10))
                task.wait(delaySec)
                if not ShaderEnabled or not fxFolder.Parent then break end

                local activeCam = Workspace.CurrentCamera
                local center = (activeCam and activeCam.CFrame.Position) or Vector3.new(0, 50, 0)
                local strikeCount = math.clamp(math.floor(getActiveCfg().LightningCount or 3), 1, 8)
                local allBolts = {}

                -- 1. Kilatan Awan & Langit Biru-Ungu di Atas
                for g = 1, 3 do
                    local cloudFlash = Instance.new("Part")
                    cloudFlash.Shape = Enum.PartType.Ball
                    cloudFlash.Size = Vector3.new(260, 90, 260)
                    cloudFlash.Position = Vector3.new(
                        center.X + math.random(-450, 450),
                        center.Y + math.random(260, 360),
                        center.Z + math.random(-450, 450)
                    )
                    cloudFlash.Material = Enum.Material.Neon
                    cloudFlash.Color = (g % 2 == 0) and Color3.fromRGB(130, 85, 255) or Color3.fromRGB(85, 165, 255)
                    cloudFlash.Transparency = 0.45
                    cloudFlash.Anchored = true
                    cloudFlash.CanCollide = false
                    cloudFlash.CanQuery = false
                    cloudFlash.CanTouch = false
                    cloudFlash.CastShadow = false
                    cloudFlash.Parent = fxFolder
                    table.insert(allBolts, cloudFlash)
                end

                -- 2. Petir Utama Bercabang (Forked Lightning)
                for s = 1, strikeCount do
                    task.spawn(function()
                        if s > 1 then task.wait(math.random(1, 12) / 100) end
                        if not ShaderEnabled or not fxFolder.Parent then return end

                        local curPos = Vector3.new(center.X + math.random(-520, 520), center.Y + 350, center.Z + math.random(-520, 520))
                        local segments = mobile and 8 or 11
                        for seg = 1, segments do
                            local nextPos = curPos + Vector3.new(math.random(-42, 42), -34, math.random(-42, 42))
                            createBoltSegment(curPos, nextPos, 1.35, false, allBolts)

                            -- Cabang petir tipis menyamping
                            if seg % 2 == 0 then
                                local branchPos = curPos
                                local branchDir = Vector3.new(math.random(-45, 45), -24, math.random(-45, 45))
                                for b = 1, 3 do
                                    local nextBranch = branchPos + branchDir + Vector3.new(math.random(-18, 18), -12, math.random(-18, 18))
                                    createBoltSegment(branchPos, nextBranch, 0.45, true, allBolts)
                                    branchPos = nextBranch
                                end
                            end
                            curPos = nextPos
                        end
                    end)
                end

                -- 3. Tambahan Petir Langit Kecil Tipis Banyak Sambaran (Spider/Sky Bolts)
                local skyArcs = mobile and 5 or 9
                for a = 1, skyArcs do
                    task.spawn(function()
                        task.wait(math.random(0, 14) / 100)
                        if not ShaderEnabled or not fxFolder.Parent then return end
                        local arcPos = Vector3.new(center.X + math.random(-560, 560), center.Y + math.random(240, 360), center.Z + math.random(-560, 560))
                        local stepDir = Vector3.new(math.random(-55, 55), math.random(-18, 12), math.random(-55, 55))
                        for seg = 1, 5 do
                            local nextArc = arcPos + stepDir + Vector3.new(math.random(-22, 22), math.random(-14, 14), math.random(-22, 22))
                            createBoltSegment(arcPos, nextArc, 0.42, true, allBolts)
                            arcPos = nextArc
                        end
                    end)
                end

                -- Kilatan Cahaya Lingkungan Biru-Ungu Cerah
                local curCfg = getActiveCfg()
                Lighting.Brightness = curCfg.Brightness + 3.1
                Lighting.OutdoorAmbient = Color3.fromRGB(150, 120, 255)
                Lighting.Ambient = Color3.fromRGB(115, 85, 240)
                task.wait(0.09)
                if ShaderEnabled then
                    Lighting.Brightness = curCfg.Brightness
                    Lighting.OutdoorAmbient = curCfg.OutdoorAmbient
                    Lighting.Ambient = curCfg.AmbientColor
                end
                task.wait(0.06)
                if ShaderEnabled then
                    Lighting.Brightness = curCfg.Brightness + 2.4
                    Lighting.OutdoorAmbient = Color3.fromRGB(125, 145, 255)
                    Lighting.Ambient = Color3.fromRGB(95, 115, 240)
                end
                task.wait(0.14)
                if ShaderEnabled then
                    local latest = getActiveCfg()
                    Lighting.Brightness = latest.Brightness
                    Lighting.OutdoorAmbient = latest.OutdoorAmbient
                    Lighting.Ambient = latest.AmbientColor
                end

                for _, bp in ipairs(allBolts) do
                    if bp and bp.Parent then bp:Destroy() end
                end
            end
        end)
        table.insert(activeThreads, lightningLoop)
    end
end

-- ==========================================
-- SINKRONISASI PENCAHAYAAN & MATAHARI
-- ==========================================
local function applyThemeLighting()
    if not ShaderEnabled then return end
    local cfg = getActiveCfg()
    local mobile = isMobileMode()

    pcall(function()
        sethiddenproperty(Lighting, "Technology", mobile and Enum.Technology.ShadowMap or Enum.Technology.Future)
    end)

    Lighting.ClockTime = cfg.ClockTime
    Lighting.Brightness = cfg.Brightness
    Lighting.GlobalShadows = true
    Lighting.ShadowSoftness = mobile and 0.15 or 0.35
    Lighting.Ambient = cfg.AmbientColor
    Lighting.OutdoorAmbient = cfg.OutdoorAmbient
    Lighting.ExposureCompensation = cfg.Exposure

    Lighting.EnvironmentDiffuseScale = mobile and 0.45 or 1.0
    Lighting.EnvironmentSpecularScale = mobile and 0 or 1.0

    local atm = Lighting:FindFirstChild("VanzxAtmosphere")
    if cfg.FogEnabled then
        if atm then atm:Destroy() end
        Lighting.FogStart = 0
        Lighting.FogEnd = cfg.FogDistance
        Lighting.FogColor = cfg.FogColor
    else
        if not atm then
            atm = Instance.new("Atmosphere")
            atm.Name = "VanzxAtmosphere"
            atm.Parent = Lighting
        end
        atm.Color = cfg.AtmColor or Color3.fromRGB(120, 140, 180)
        atm.Decay = cfg.AtmDecay or Color3.fromRGB(60, 75, 110)
        atm.Haze = cfg.AtmHaze or 0.5
        atm.Glare = cfg.AtmGlare or 0
        Lighting.FogStart = 99999
        Lighting.FogEnd = 100000
    end

    local sky = Lighting:FindFirstChild("VanzxSky")
    if sky then
        sky.StarCount = cfg.StarCount
        local hasCustomSun = (type(cfg.SunTexture) == "string" and cfg.SunTexture ~= "")
        sky.CelestialBodiesShown = not (cfg.HideDefaultSun == true) and not hasCustomSun and not (cfg.ShowGiantMoon == true)
        sky.SunAngularSize = cfg.SunSize or 15
    end

    local bloom = Lighting:FindFirstChild("VanzxBloom")
    if bloom then
        bloom.Intensity = cfg.BloomIntensity
        bloom.Threshold = cfg.BloomThreshold
    end

    local cc = Lighting:FindFirstChild("VanzxCC")
    if cc then
        cc.Contrast = cfg.Contrast
        cc.Saturation = cfg.Saturation
        cc.TintColor = cfg.TintColor
    end

    local sunRays = Lighting:FindFirstChild("VanzxSunRays")
    if sunRays then
        sunRays.Intensity = cfg.HideDefaultSun and 0 or (cfg.SunRaysIntensity or 0)
        sunRays.Spread = 0.70
    end
end

local function activateFullShader()
    clearAllShader()

    for _, item in ipairs(Lighting:GetChildren()) do
        if item:IsA("PostEffect") or item:IsA("Atmosphere") or item:IsA("Clouds") or item:IsA("Sky") then
            item:Destroy()
        end
    end

    local sky = Instance.new("Sky", Lighting)
    sky.Name = "VanzxSky"
    sky.CelestialBodiesShown = true
    sky.SunAngularSize = 15
    sky.MoonAngularSize = 16

    local atm = Instance.new("Atmosphere", Lighting)
    atm.Name = "VanzxAtmosphere"

    local bloom = Instance.new("BloomEffect", Lighting)
    bloom.Name = "VanzxBloom"
    bloom.Size = 22

    local cc = Instance.new("ColorCorrectionEffect", Lighting)
    cc.Name = "VanzxCC"
    cc.Brightness = 0.07

    local sunRays = Instance.new("SunRaysEffect", Lighting)
    sunRays.Name = "VanzxSunRays"

    removeMapClouds()
    setCameraPOV(true)
    applyThemeLighting()
    updateWorldGlassReflection()
    buildThemeWorldEffects()
    

    filterGuard = Lighting.ChildAdded:Connect(function(child)
        if not ShaderEnabled then return end
        if child.Name ~= "VanzxSky" and child.Name ~= "VanzxAtmosphere" and (child:IsA("Sky") or child:IsA("Clouds") or child:IsA("Atmosphere") or child:IsA("BlurEffect") or child:IsA("DepthOfFieldEffect")) then
            task.wait()
            if child and child.Parent then
                child:Destroy()
            end
        end
    end)
end

local function syncUIToCurrentTheme()
    local cfg = getActiveCfg()
    isSyncingUI = true
    pcall(function()
        if UIRefs.ClockTime then UIRefs.ClockTime:Set(cfg.ClockTime) end
        if UIRefs.SunSize then UIRefs.SunSize:Set(cfg.SunSize or 15) end
        if UIRefs.HideSunToggle then UIRefs.HideSunToggle:Set(cfg.HideDefaultSun == true) end
        if UIRefs.GiantMoonToggle then UIRefs.GiantMoonToggle:Set(cfg.ShowGiantMoon == true) end
        if UIRefs.MoonSize then UIRefs.MoonSize:Set(cfg.MoonSize or 38) end
        if UIRefs.Brightness then UIRefs.Brightness:Set(cfg.Brightness) end
        if UIRefs.Exposure then UIRefs.Exposure:Set(cfg.Exposure) end
        if UIRefs.GlassRef then UIRefs.GlassRef:Set(cfg.GlassReflectance) end
        if UIRefs.BloomInt then UIRefs.BloomInt:Set(cfg.BloomIntensity) end
        if UIRefs.SunRays then UIRefs.SunRays:Set(cfg.SunRaysIntensity) end
        if UIRefs.Contrast then UIRefs.Contrast:Set(cfg.Contrast) end
        if UIRefs.Saturation then UIRefs.Saturation:Set(cfg.Saturation) end
        if UIRefs.AmbientColor then UIRefs.AmbientColor:Set(cfg.OutdoorAmbient) end
        if UIRefs.TintColor then UIRefs.TintColor:Set(cfg.TintColor) end
        if UIRefs.FogToggle then UIRefs.FogToggle:Set(cfg.FogEnabled) end
        if UIRefs.FogDist then UIRefs.FogDist:Set(cfg.FogDistance) end
        if UIRefs.FogColor then UIRefs.FogColor:Set(cfg.FogColor) end

        if UIRefs.AuroraToggle then UIRefs.AuroraToggle:Set(cfg.AuroraEnabled) end
        if UIRefs.AuroraFollowCam then UIRefs.AuroraFollowCam:Set(cfg.AuroraFollowCam ~= false) end
        if UIRefs.AuroraC1 then UIRefs.AuroraC1:Set(cfg.AuroraColor1) end
        if UIRefs.AuroraC2 then UIRefs.AuroraC2:Set(cfg.AuroraColor2) end
        if UIRefs.AuroraSpeed then UIRefs.AuroraSpeed:Set(cfg.AuroraSpeed) end
        if UIRefs.GalaxyToggle then UIRefs.GalaxyToggle:Set(cfg.GalaxyEnabled) end
        if UIRefs.RainbowToggle then UIRefs.RainbowToggle:Set(cfg.RainbowEnabled) end
        if UIRefs.SakuraToggle then UIRefs.SakuraToggle:Set(cfg.SakuraEnabled) end
        if UIRefs.FireflyToggle then UIRefs.FireflyToggle:Set(cfg.FireflyEnabled == true) end
        if UIRefs.MeteorToggle then UIRefs.MeteorToggle:Set(cfg.MeteorEnabled) end
        if UIRefs.MeteorThin then UIRefs.MeteorThin:Set(cfg.MeteorThin) end
        if UIRefs.MeteorRate then UIRefs.MeteorRate:Set(cfg.MeteorRate) end
        if UIRefs.RainToggle then UIRefs.RainToggle:Set(cfg.RainEnabled) end
        if UIRefs.SnowToggle then UIRefs.SnowToggle:Set(cfg.SnowEnabled) end
        if UIRefs.LightningToggle then UIRefs.LightningToggle:Set(cfg.LightningEnabled) end
        if UIRefs.LightningCount then UIRefs.LightningCount:Set(cfg.LightningCount or 3) end
        if UIRefs.LightningDelay then UIRefs.LightningDelay:Set(cfg.LightningDelay or 5) end
    end)
    isSyncingUI = false
end

-- ==========================================
-- MENU RAYFIELD UI (4 TAB LENGKAP)
-- ==========================================
local TabThemes = Window:CreateTab("1. Pilih Tema (7)", 4483362458)
local TabLight = Window:CreateTab("2. Cahaya & Matahari", 4483362458)
local TabWeather = Window:CreateTab("3. Efek & Cuaca", 4483362458)
local TabPerf = Window:CreateTab("4. Performa & FPS", 4483362458)

-- TAB 1: PILIH TEMA UTAMA
TabThemes:CreateSection("Kontrol Tema Aktif")

UIRefs.MasterToggle = TabThemes:CreateToggle({
    Name = "AKTIFKAN SHADER",
    CurrentValue = false,
    Flag = "MasterToggle",
    Callback = function(Value)
        if isSyncingUI then return end
        ShaderEnabled = Value
        if Value then
            activateFullShader()
            Rayfield:Notify({
                Title = "Shader Aktif",
                Content = "Tema aktif: " .. CurrentTheme,
                Duration = 3
            })
        else
            restoreOriginalLighting()
        end
    end
})

TabThemes:CreateDropdown({
    Name = "Pilih Tema Shader (Langit & Setting Tersimpan Per Tema)",
        Options = {
        "1. Cyberpunk Neon Rain",
        "2. Golden Sunset Mirage",
        "3. Crystal Aurora & Cosmos",
        "4. Sakura Pastel & Pelangi",
        "5. Thunderstorm Abyss",
        "6. Sunny Pastel & Cute Sun",
        "7. Giant Blue Moon & Fireflies"
    },
    CurrentOption = {"6. Sunny Pastel & Cute Sun"},
    MultipleOptions = false,
    Flag = "ThemeDropdown",
    Callback = function(Options)
        CurrentTheme = type(Options) == "table" and Options[1] or Options
        syncUIToCurrentTheme()
        if not ShaderEnabled then
            ShaderEnabled = true
            isSyncingUI = true
            pcall(function()
                if UIRefs.MasterToggle then UIRefs.MasterToggle:Set(true) end
            end)
            isSyncingUI = false
            activateFullShader()
        else
            applyThemeLighting()
            updateWorldGlassReflection()
            buildThemeWorldEffects()
        end
        Rayfield:Notify({
            Title = "Tema Terpasang",
            Content = CurrentTheme .. " aktif!",
            Duration = 2
        })
    end
})

TabThemes:CreateButton({
    Name = "Hapus Tema yang Sedang Digunakan (Kembali ke Map Asli)",
    Callback = function()
        removeCurrentTheme()
    end
})

TabThemes:CreateSection("Custom Langit & Matahari")

TabThemes:CreateInput({
    Name = "Ganti Custom ID Gambar Langit Bulat 360°",
    PlaceholderText = "Tempel angka ID langit...",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local cleanId = Text:match("%d+")
        if cleanId then
            getActiveCfg().SkyImage = "rbxassetid://" .. cleanId
            if ShaderEnabled then
                applyThemeLighting()
                buildThemeWorldEffects()
            end
            Rayfield:Notify({
                Title = "Langit Diperbarui",
                Content = "ID langit tema " .. CurrentTheme .. " diganti!",
                Duration = 2
            })
        end
    end
})

TabThemes:CreateInput({
    Name = "Ganti Custom ID Gambar Matahari",
    PlaceholderText = "Tempel angka ID matahari...",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local cleanId = Text:match("%d+")
        if cleanId then
            getActiveCfg().SunTexture = "rbxassetid://" .. cleanId
            getActiveCfg().HideDefaultSun = false
            isSyncingUI = true
            pcall(function()
                if UIRefs.HideSunToggle then UIRefs.HideSunToggle:Set(false) end
            end)
            isSyncingUI = false
            if ShaderEnabled then
                applyThemeLighting()
                buildThemeWorldEffects()
            end
            Rayfield:Notify({
                Title = "Matahari Diperbarui",
                Content = "Gambar matahari baru diterapkan!",
                Duration = 2
            })
        end
    end
})

TabThemes:CreateButton({
    Name = "Reset Settingan Tema Ini ke Bawaan",
    Callback = function()
        local defaults = getDefaultProfiles()
        ThemeProfiles[CurrentTheme] = defaults[CurrentTheme]
        syncUIToCurrentTheme()
        if ShaderEnabled then
            applyThemeLighting()
            updateWorldGlassReflection()
            buildThemeWorldEffects()
        end
        Rayfield:Notify({
            Title = "Reset Berhasil",
            Content = "Pengaturan " .. CurrentTheme .. " dikembalikan ke awal.",
            Duration = 2
        })
    end
})

-- TAB 2: CAHAYA, MATAHARI & PANTULAN KACA
local initCfg = getActiveCfg()

TabLight:CreateSection("Pengaturan Matahari & Waktu")

UIRefs.HideSunToggle = TabLight:CreateToggle({
    Name = "Hapus Matahari & Bulan Bawaan Game",
    CurrentValue = initCfg.HideDefaultSun == true,
    Flag = "ToggleHideSun",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().HideDefaultSun = Value
        if ShaderEnabled then
            applyThemeLighting()
            buildThemeWorldEffects()
        else
            local sky = Lighting:FindFirstChildOfClass("Sky")
            if sky then
                sky.CelestialBodiesShown = not Value
            end
        end
    end
})

UIRefs.SunSize = TabLight:CreateSlider({
    Name = "Ukuran Matahari",
    Range = {8, 45},
    Increment = 1,
    Suffix = " Size",
    CurrentValue = initCfg.SunSize or 15,
    Flag = "SliderSunSize",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().SunSize = Value
        if ShaderEnabled then
            applyThemeLighting()
            buildThemeWorldEffects()
        end
    end
})

UIRefs.GiantMoonToggle = TabLight:CreateToggle({
    Name = "Aktifkan Bulan Purnama Biru Raksasa",
    CurrentValue = initCfg.ShowGiantMoon == true,
    Flag = "ToggleGiantMoon",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().ShowGiantMoon = Value
        if ShaderEnabled then
            applyThemeLighting()
            buildThemeWorldEffects()
        end
    end
})

UIRefs.MoonSize = TabLight:CreateSlider({
    Name = "Ukuran Bulan Purnama Raksasa",
    Range = {15, 65},
    Increment = 1,
    Suffix = " Size",
    CurrentValue = initCfg.MoonSize or 38,
    Flag = "SliderMoonSize",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().MoonSize = Value
        if ShaderEnabled and getActiveCfg().ShowGiantMoon then
            buildThemeWorldEffects()
        end
    end
})

UIRefs.ClockTime = TabLight:CreateSlider({
    Name = "Jam / Waktu Langit (ClockTime)",
    Range = {0, 24},
    Increment = 0.2,
    Suffix = " Jam",
    CurrentValue = initCfg.ClockTime,
    Flag = "SliderClockTime",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().ClockTime = Value
        applyThemeLighting()
    end
})

TabLight:CreateSlider({
    Name = "POV / Field of View Kamera",
    Range = {70, 120},
    Increment = 1,
    Suffix = " FOV",
    CurrentValue = 120,
    Flag = "SliderPOV",
    Callback = function(Value)
        TargetFOV = Value
        if ShaderEnabled and Workspace.CurrentCamera then
            Workspace.CurrentCamera.FieldOfView = Value
        end
    end
})

TabLight:CreateSection("Pantulan Kaca & Pencerahan")

UIRefs.GlassRef = TabLight:CreateSlider({
    Name = "Tingkat Kinclong Kaca (Khusus Mode PC)",
    Range = {0.05, 0.75},
    Increment = 0.03,
    Suffix = " Gloss",
    CurrentValue = initCfg.GlassReflectance,
    Flag = "SliderGlassRef",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().GlassReflectance = Value
        if ShaderEnabled and not isMobileMode() then
            updateWorldGlassReflection()
        end
    end
})

UIRefs.Brightness = TabLight:CreateSlider({
    Name = "Pencerahan (Brightness)",
    Range = {0, 5},
    Increment = 0.05,
    Suffix = "",
    CurrentValue = initCfg.Brightness,
    Flag = "SliderBrightness",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().Brightness = Value
        applyThemeLighting()
    end
})

UIRefs.Exposure = TabLight:CreateSlider({
    Name = "Exposure (Terang Gelap Kamera)",
    Range = {-1.5, 1.5},
    Increment = 0.05,
    Suffix = "",
    CurrentValue = initCfg.Exposure,
    Flag = "SliderExposure",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().Exposure = Value
        applyThemeLighting()
    end
})

UIRefs.BloomInt = TabLight:CreateSlider({
    Name = "Kilau Cahaya / Bloom",
    Range = {0, 2},
    Increment = 0.05,
    Suffix = "",
    CurrentValue = initCfg.BloomIntensity,
    Flag = "SliderBloom",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().BloomIntensity = Value
        applyThemeLighting()
    end
})

UIRefs.SunRays = TabLight:CreateSlider({
    Name = "Sinar Matahari (SunRays)",
    Range = {0, 0.5},
    Increment = 0.02,
    Suffix = "",
    CurrentValue = initCfg.SunRaysIntensity,
    Flag = "SliderSunRays",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().SunRaysIntensity = Value
        applyThemeLighting()
    end
})

TabLight:CreateSection("Warna & Kontras")

UIRefs.Contrast = TabLight:CreateSlider({
    Name = "Kontras (Contrast)",
    Range = {-0.5, 1},
    Increment = 0.02,
    Suffix = "",
    CurrentValue = initCfg.Contrast,
    Flag = "SliderContrast",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().Contrast = Value
        applyThemeLighting()
    end
})

UIRefs.Saturation = TabLight:CreateSlider({
    Name = "Ketajaman Warna (Saturation)",
    Range = {-1, 1.5},
    Increment = 0.05,
    Suffix = "",
    CurrentValue = initCfg.Saturation,
    Flag = "SliderSaturation",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().Saturation = Value
        applyThemeLighting()
    end
})

UIRefs.AmbientColor = TabLight:CreateColorPicker({
    Name = "Warna Cahaya Pantulan Lingkungan",
    Color = initCfg.OutdoorAmbient,
    Flag = "PickerAmbient",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().OutdoorAmbient = Value
        getActiveCfg().AmbientColor = Value:Lerp(Color3.new(0, 0, 0), 0.25)
        applyThemeLighting()
    end
})

UIRefs.TintColor = TabLight:CreateColorPicker({
    Name = "Filter Warna Layar (TintColor)",
    Color = initCfg.TintColor,
    Flag = "PickerTint",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().TintColor = Value
        applyThemeLighting()
    end
})

TabLight:CreateSection("Pengaturan Kabut (Fog)")

UIRefs.FogToggle = TabLight:CreateToggle({
    Name = "Aktifkan Kabut",
    CurrentValue = initCfg.FogEnabled,
    Flag = "ToggleFog",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().FogEnabled = Value
        applyThemeLighting()
    end
})

UIRefs.FogDist = TabLight:CreateSlider({
    Name = "Jarak Pandang Kabut",
    Range = {100, 2500},
    Increment = 50,
    Suffix = " Studs",
    CurrentValue = initCfg.FogDistance,
    Flag = "SliderFogDist",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().FogDistance = Value
        applyThemeLighting()
    end
})

UIRefs.FogColor = TabLight:CreateColorPicker({
    Name = "Warna Kabut",
    Color = initCfg.FogColor,
    Flag = "PickerFogColor",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().FogColor = Value
        applyThemeLighting()
    end
})

-- TAB 3: CUSTOM EFEK LANGIT & CUACA
TabWeather:CreateSection("Aurora 3D, Galaxy & Pelangi")

UIRefs.AuroraToggle = TabWeather:CreateToggle({
    Name = "Aktifkan Aurora Borealis 3D",
    CurrentValue = initCfg.AuroraEnabled,
    Flag = "ToggleAurora",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().AuroraEnabled = Value
        if not Value then
            table.clear(activeAuroraBeams)
            local fx = Workspace:FindFirstChild("VanzxThemeEffects")
            local anc = fx and fx:FindFirstChild("AuroraAnchor")
            if anc then anc:Destroy() end
        elseif ShaderEnabled then
            buildThemeWorldEffects()
        end
    end
})

UIRefs.AuroraFollowCam = TabWeather:CreateToggle({
    Name = "Aurora Mengikuti Posisi (OFF = Diam & Bisa Dikunjungi)",
    CurrentValue = initCfg.AuroraFollowCam ~= false,
    Flag = "ToggleAuroraFollow",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().AuroraFollowCam = Value
        if not Value then
            local fx = Workspace:FindFirstChild("VanzxThemeEffects")
            local anc = fx and fx:FindFirstChild("AuroraAnchor")
            local cam = Workspace.CurrentCamera
            if anc and cam then
                anc.Position = Vector3.new(cam.CFrame.Position.X, 120, cam.CFrame.Position.Z)
            end
        end
    end
})

UIRefs.AuroraC1 = TabWeather:CreateColorPicker({
    Name = "Warna Aurora Bawah (Inti Terang)",
    Color = initCfg.AuroraColor1,
    Flag = "PickerAurora1",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().AuroraColor1 = Value
        updateAuroraColorsLive()
    end
})

UIRefs.AuroraC2 = TabWeather:CreateColorPicker({
    Name = "Warna Aurora Atas (Puncak Memudar)",
    Color = initCfg.AuroraColor2,
    Flag = "PickerAurora2",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().AuroraColor2 = Value
        updateAuroraColorsLive()
    end
})

UIRefs.AuroraSpeed = TabWeather:CreateSlider({
    Name = "Kecepatan Gelombang Aurora",
    Range = {0.2, 3.0},
    Increment = 0.1,
    Suffix = "x",
    CurrentValue = initCfg.AuroraSpeed,
    Flag = "SliderAuroraSpeed",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().AuroraSpeed = Value
    end
})

UIRefs.GalaxyToggle = TabWeather:CreateToggle({
    Name = "Aktifkan Nebula Galaxy",
    CurrentValue = initCfg.GalaxyEnabled,
    Flag = "ToggleGalaxy",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().GalaxyEnabled = Value
        buildThemeWorldEffects()
    end
})

UIRefs.RainbowToggle = TabWeather:CreateToggle({
    Name = "Aktifkan Pelangi Besar Natural 7 Warna",
    CurrentValue = initCfg.RainbowEnabled,
    Flag = "ToggleRainbow",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().RainbowEnabled = Value
        buildThemeWorldEffects()
    end
})

TabWeather:CreateSection("Meteor Komet & Partikel Alam")

UIRefs.MeteorToggle = TabWeather:CreateToggle({
    Name = "Aktifkan Hujan Meteor Komet (Biru/Hijau/Oranye/Merah)",
    CurrentValue = initCfg.MeteorEnabled,
    Flag = "ToggleMeteor",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().MeteorEnabled = Value
        buildThemeWorldEffects()
    end
})

UIRefs.MeteorThin = TabWeather:CreateToggle({
    Name = "Mode Komet Ramping (Tipis)",
    CurrentValue = initCfg.MeteorThin,
    Flag = "ToggleMeteorThin",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().MeteorThin = Value
    end
})

UIRefs.MeteorRate = TabWeather:CreateSlider({
    Name = "Intensitas Muncul Meteor Komet",
    Range = {0.5, 8.0},
    Increment = 0.5,
    Suffix = "x",
    CurrentValue = initCfg.MeteorRate,
    Flag = "SliderMeteorRate",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().MeteorRate = Value
    end
})

UIRefs.SakuraToggle = TabWeather:CreateToggle({
    Name = "Aktifkan Kelopak Sakura",
    CurrentValue = initCfg.SakuraEnabled,
    Flag = "ToggleSakura",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().SakuraEnabled = Value
        buildThemeWorldEffects()
    end
})

UIRefs.FireflyToggle = TabWeather:CreateToggle({
    Name = "Aktifkan Kunang-Kunang Biru (Blue Fireflies)",
    CurrentValue = initCfg.FireflyEnabled == true,
    Flag = "ToggleFireflies",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().FireflyEnabled = Value
        if ShaderEnabled then
            buildThemeWorldEffects()
        end
    end
})

UIRefs.RainToggle = TabWeather:CreateToggle({
    Name = "Aktifkan Hujan",
    CurrentValue = initCfg.RainEnabled,
    Flag = "ToggleRain",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().RainEnabled = Value
        buildThemeWorldEffects()
    end
})

UIRefs.SnowToggle = TabWeather:CreateToggle({
    Name = "Aktifkan Salju",
    CurrentValue = initCfg.SnowEnabled,
    Flag = "ToggleSnow",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().SnowEnabled = Value
        buildThemeWorldEffects()
    end
})

TabWeather:CreateSection("Pengaturan Petir & Kilat")

UIRefs.LightningToggle = TabWeather:CreateToggle({
    Name = "Aktifkan Petir & Kilat",
    CurrentValue = initCfg.LightningEnabled,
    Flag = "ToggleLightning",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().LightningEnabled = Value
        buildThemeWorldEffects()
    end
})

UIRefs.LightningCount = TabWeather:CreateSlider({
    Name = "Jumlah Sambaran Petir (Per Muncul)",
    Range = {1, 8},
    Increment = 1,
    Suffix = " Petir",
    CurrentValue = initCfg.LightningCount or 3,
    Flag = "SliderLightningCount",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().LightningCount = Value
    end
})

UIRefs.LightningDelay = TabWeather:CreateSlider({
    Name = "Jeda Muncul Petir (Makin Kecil = Makin Sering)",
    Range = {1, 15},
    Increment = 1,
    Suffix = " Detik",
    CurrentValue = initCfg.LightningDelay or 5,
    Flag = "SliderLightningDelay",
    Callback = function(Value)
        if isSyncingUI then return end
        getActiveCfg().LightningDelay = Value
    end
})

-- TAB 4: PERFORMA & FPS
TabPerf:CreateSection("Mode Perangkat (HP vs PC)")

local FPSLiveLabel = TabPerf:CreateLabel("FPS Real-Time: Menghitung... | Target: 60 FPS")

TabPerf:CreateDropdown({
    Name = "Mode Perangkat",
    Options = {
        "Mode HP (Ringan • Max 60 FPS)",
        "Mode PC (Future + Kinclong Kaca + Semua FPS)"
    },
    CurrentOption = {"Mode HP (Ringan • Max 60 FPS)"},
    MultipleOptions = false,
    Flag = "DeviceModeDropdown",
    Callback = function(Options)
        DeviceMode = type(Options) == "table" and Options[1] or Options

        if isMobileMode() and TargetFPS > 60 then
            applyRealFPS(60, false)
            isSyncingUI = true
            pcall(function()
                if UIRefs.FPSDropdown then UIRefs.FPSDropdown:Set({"60 FPS"}) end
            end)
            isSyncingUI = false
        end

        if ShaderEnabled then
            applyThemeLighting()
            updateWorldGlassReflection()
            buildThemeWorldEffects()
        end

        Rayfield:Notify({
            Title = "Mode Perangkat Diubah",
            Content = isMobileMode()
                and "Mode HP: Tembok normal & batas max 60 FPS."
                or "Mode PC: Pantulan kaca aktif & semua FPS terbuka!",
            Duration = 3
        })
    end
})

TabPerf:CreateToggle({
    Name = "Haluskan Permukaan Jadi Kaca Penuh (PC Only)",
    CurrentValue = true,
    Flag = "UltraGlassToggle",
    Callback = function(Value)
        UltraGlassSurface = Value
        if ShaderEnabled and not isMobileMode() then
            updateWorldGlassReflection()
        end
    end
})

UIRefs.FPSDropdown = TabPerf:CreateDropdown({
    Name = "Target Max FPS (HP Max 60 • PC Bebas)",
    Options = {"60 FPS", "90 FPS", "120 FPS", "240 FPS", "Unlimited FPS"},
    CurrentOption = {"60 FPS"},
    MultipleOptions = false,
    Flag = "FPSDropdown",
    Callback = function(Options)
        if isSyncingUI then return end
        local choice = type(Options) == "table" and Options[1] or Options
        local reqFps = (choice == "Unlimited FPS") and 999 or (tonumber(choice:match("%d+")) or 60)
        applyRealFPS(reqFps, true)
    end
})

local savedShadowStates = {}

TabPerf:CreateToggle({
    Name = "Anti-Lag Booster (Matikan Bayangan Berat)",
    CurrentValue = false,
    Flag = "AntiLagToggle",
    Callback = function(Value)
        if Value then
            table.clear(savedShadowStates)
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") then
                    savedShadowStates[obj] = obj.CastShadow
                    obj.CastShadow = false
                end
            end
            Rayfield:Notify({
                Title = "Anti-Lag Aktif",
                Content = "Bayangan objek map dimatikan agar FPS makin ngebut.",
                Duration = 2
            })
        else
            for obj, origShadow in pairs(savedShadowStates) do
                if obj and obj.Parent then
                    pcall(function()
                        obj.CastShadow = origShadow
                    end)
                end
            end
            table.clear(savedShadowStates)
            Rayfield:Notify({
                Title = "Anti-Lag Dimatikan",
                Content = "Bayangan asli map dikembalikan.",
                Duration = 2
            })
        end
    end
})

-- Penghitung FPS Real-Time
task.spawn(function()
    local frameCount = 0
    local lastTick = tick()
    RunService.RenderStepped:Connect(function()
        frameCount += 1
        local now = tick()
        if now - lastTick >= 0.5 then
            local realFps = math.floor((frameCount / (now - lastTick)) + 0.5)
            local targetTxt = (TargetFPS >= 999) and "Unlimited" or tostring(TargetFPS)
            pcall(function()
                FPSLiveLabel:Set("FPS Real-Time: " .. realFps .. " FPS | Target: " .. targetTxt .. " FPS")
            end)
            frameCount = 0
            lastTick = now
        end
    end)
end)
