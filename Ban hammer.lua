-- Ban hammer kick no fake
local hammer = nil
local hammerOnBack = false
local isEquipped = false

-- require автоматически
require("mysqloo") -- пример, замени на нужный

-- Создаём молот
local function createHammer()
    hammer = ents.Create("prop_physics")
    hammer:SetModel("models/props_c17/wooden_hammer.mdl") -- замени на свою модель
    hammer:SetPos(LocalPlayer():GetPos() + Vector(0, 0, 50))
    hammer:Spawn()
    hook.Add("Think", "HammerAnim", function()
        if hammer and hammer:IsValid() then
            hammer:SetPos(LocalPlayer():GetPos() + Vector(50, 0, 30))
            hammer:SetAngles(Angle(0, CurTime() * 100, 0))
        end
    end)
end

-- UI (имитация кнопок через surface или imgui)
hook.Add("HUDPaint", "HammerUI", function()
    -- Левый нижний угол - кнопка KICK
    draw.RoundedBox(8, 10, ScrH() - 70, 120, 50, Color(200, 0, 0))
    draw.SimpleText("KICK", "Trebuchet24", 70, ScrH() - 45, color_white, TEXT_ALIGN_CENTER)

    -- Правый нижний - PUT AWAY
    draw.RoundedBox(8, ScrW() - 130, ScrH() - 70, 120, 50, Color(0, 150, 0))
    draw.SimpleText("PUT AWAY", "Trebuchet24", ScrW() - 70, ScrH() - 45, color_white, TEXT_ALIGN_CENTER)

    -- Центр - GET IT
    draw.RoundedBox(8, ScrW()/2 - 60, ScrH()/2 - 25, 120, 50, Color(0, 100, 200))
    draw.SimpleText("GET IT", "Trebuchet24", ScrW()/2, ScrH()/2, color_white, TEXT_ALIGN_CENTER)
end)

-- Логика удара
local function hammerHit(ent)
    if not IsValid(ent) then return end
    if ent:IsNPC() then
        ent:TakeDamage(9999)
        timer.Simple(1, function() ent:Spawn() end)
    elseif ent:IsPlayer() and ent ~= LocalPlayer() then
        ent:Kick("You were kicked from the server with a fucking hammer")
    end
end)

-- Обработка кликов (заглушка для примера)
hook.Add("KeyPress", "HammerClick", function(ply, key)
    if key == KEY_1 then -- KICK
        if hammer and hammer:IsValid() then
            local tr = util.TraceLine({start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * 150})
            if tr.Hit then hammerHit(tr.Entity) end
        end
    elseif key == KEY_2 then -- PUT AWAY
        if hammer and hammer:IsValid() then
            hammerOnBack = true
            hammer:SetPos(LocalPlayer():GetPos() + Vector(0, 0, -10))
        end
    elseif key == KEY_3 then -- GET IT
        hammerOnBack = false
        if hammer and hammer:IsValid() then
            hammer:SetPos(LocalPlayer():GetPos() + Vector(50, 0, 30))
        else
            createHammer()
        end
    end
end)

-- Активация при старте
createHammer()
