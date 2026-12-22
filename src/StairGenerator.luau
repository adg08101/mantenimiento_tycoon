-- Generador de la escalera de ida y vuelta de una torre.
-- Se centra en el origen; BuildWorld coloca el modelo en cada torre.
local Generator = {}
Generator.Attributes = {
    Levels = 8, -- SS→PB y PB→1 ... 6→7
    FloorRise = 12,
    StepsPerFlight = 12,
}

local treadColor = Color3.fromRGB(210, 217, 214)
local edgeColor = Color3.fromRGB(237, 171, 74)
local railColor = Color3.fromRGB(43, 65, 76)

local function block(parent, name, size, position, color, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Color = color
    part.Material = material or Enum.Material.Concrete
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

function Generator.OnGenerate(params, targetContainer)
    local levels = math.clamp(math.floor(params.Attributes.Levels), 1, 12)
    local rise = params.Attributes.FloorRise
    local steps = math.clamp(math.floor(params.Attributes.StepsPerFlight), 6, 24)
    local stepRise = rise / (2 * steps)
    local run = 14 / steps
    local bottom = -levels * rise / 2

    for level = 0, levels - 1 do
        params:Pause()
        local base = bottom + level * rise
        -- Primer tramo: desde el pasillo delantero hacia el descanso central.
        for n = 1, steps do
            local z = 13 - (n - .5) * run
            local top = base + n * stepRise
            local step = block(targetContainer, "Tramo1_Escalon"..level.."_"..n,
                Vector3.new(4.6, stepRise, run + .06),
                Vector3.new(-3, top - stepRise/2, z), treadColor)
            block(targetContainer, "Borde1_"..level.."_"..n,
                Vector3.new(4.6, .07, .12),
                Vector3.new(-3, top + .035, z-run/2+.08), edgeColor, Enum.Material.Metal)
        end
        -- Descanso ancho para cambiar de dirección caminando.
        block(targetContainer, "DescansoCentral_"..level,
            Vector3.new(11.7, .6, 6), Vector3.new(0, base+rise/2-.3, 0), treadColor)
        -- Segundo tramo: regreso hacia el pasillo del piso superior.
        for n = 1, steps do
            local z = -1 + (n - .5) * run
            local top = base + rise/2 + n * stepRise
            block(targetContainer, "Tramo2_Escalon"..level.."_"..n,
                Vector3.new(4.6, stepRise, run + .06),
                Vector3.new(3, top - stepRise/2, z), treadColor)
            block(targetContainer, "Borde2_"..level.."_"..n,
                Vector3.new(4.6, .07, .12),
                Vector3.new(3, top + .035, z+run/2-.08), edgeColor, Enum.Material.Metal)
        end
        -- Laterales y separación; el descanso central queda abierto para girar.
        block(targetContainer, "BarandaExteriorA_"..level,
            Vector3.new(.25, 2.3, 14), Vector3.new(-5.65, base+3.6, 6), railColor, Enum.Material.Metal).CanCollide = false
        block(targetContainer, "BarandaExteriorB_"..level,
            Vector3.new(.25, 2.3, 14), Vector3.new(5.65, base+9.6, 6), railColor, Enum.Material.Metal).CanCollide = false
        block(targetContainer, "BarandaCentral_"..level,
            Vector3.new(.25, 2.3, 9.5), Vector3.new(0, base+6.6, 8.3), railColor, Enum.Material.Metal).CanCollide = false
    end
end

return Generator
