-- Ejecutar una vez en el DataModel Edit de Studio.
local W = game:GetService("Workspace")
local old = W:FindFirstChild("MantenimientoMVP")
if old then old:Destroy() end
for _,name in ipairs({"Baseplate", "SpawnLocation"}) do
    local item = W:FindFirstChild(name)
    if item then item:Destroy() end
end
local world = Instance.new("Model")
world.Name = "MantenimientoMVP"
world.Parent = W

local C = {
    grass = Color3.fromRGB(88, 144, 116), road = Color3.fromRGB(47, 53, 62),
    concrete = Color3.fromRGB(199, 209, 210), wall = Color3.fromRGB(226, 232, 229),
    dark = Color3.fromRGB(30, 51, 64), glass = Color3.fromRGB(105, 190, 210),
    gold = Color3.fromRGB(239, 169, 69), red = Color3.fromRGB(214, 79, 72),
    green = Color3.fromRGB(73, 174, 127), steel = Color3.fromRGB(110, 132, 143),
    blue = Color3.fromRGB(54, 134, 193), white = Color3.fromRGB(247, 245, 232),
}
local function p(name, size, position, color, material, parent)
    local a = Instance.new("Part")
    a.Name = name
    a.Size = size
    a.Position = position
    a.Anchored = true
    a.Color = color
    a.Material = material or Enum.Material.SmoothPlastic
    a.TopSurface = Enum.SurfaceType.Smooth
    a.BottomSurface = Enum.SurfaceType.Smooth
    a.Parent = parent or world
    return a
end
local function sign(host, text, y, color)
    local gui = Instance.new("BillboardGui")
    gui.Name = "WorldSign"
    gui.Adornee = host
    gui.Size = UDim2.fromOffset(190, 37)
    gui.StudsOffsetWorldSpace = Vector3.new(0, y or 3, 0)
    gui.AlwaysOnTop = true
    gui.Parent = host
    local t = Instance.new("TextLabel")
    t.BackgroundColor3 = C.dark
    t.BackgroundTransparency = .08
    t.TextColor3 = color or C.white
    t.TextScaled = true
    t.Font = Enum.Font.GothamBold
    t.Text = text
    t.Size = UDim2.fromScale(1, 1)
    t.Parent = gui
end
local function interact(host, action, object, kind, attrs)
    host:SetAttribute("InteractKind", kind)
    for k,v in pairs(attrs or {}) do host:SetAttribute(k,v) end
    local q = Instance.new("ProximityPrompt")
    q.Name = "Interact"
    q.ActionText = action
    q.ObjectText = object
    q.HoldDuration = .5
    q.MaxActivationDistance = 11
    q.RequiresLineOfSight = false
    q.Parent = host
    return host
end
local function prop(name, size, pos, color, text, kind, attrs)
    local a = p(name, size, pos, color, Enum.Material.Metal)
    if text then sign(a, text, size.Y/2 + 1.2, C.gold) end
    if kind then interact(a, "Usar", text or name, kind, attrs) end
    return a
end

-- Una sola intersección y un edificio. El resto queda como paisaje simple.
-- El terreno se corta alrededor del subsuelo; una losa continua impediría
-- que el personaje atravesara la escalera entre SS y PB.
p("SueloOeste", Vector3.new(110,1,270), Vector3.new(-140,-2,25), C.grass, Enum.Material.Grass)
p("SueloEste", Vector3.new(110,1,270), Vector3.new(140,-2,25), C.grass, Enum.Material.Grass)
p("SueloPosterior", Vector3.new(170,1,72), Vector3.new(0,-2,-74), C.grass, Enum.Material.Grass)
p("SueloFrente", Vector3.new(155,1,132), Vector3.new(-7.5,-2,94), C.grass, Enum.Material.Grass)
p("SueloFrenteDerecha", Vector3.new(3,1,132), Vector3.new(83.5,-2,94), C.grass, Enum.Material.Grass)
p("SueloFrenteRampa", Vector3.new(12,1,108), Vector3.new(76,-2,106), C.grass, Enum.Material.Grass)
p("CalleEsteOeste", Vector3.new(390,.25,24), Vector3.new(0,-1.35,96), C.road, Enum.Material.Asphalt)
p("CalleNorteSur", Vector3.new(24,.25,270), Vector3.new(-130,-1.3,25), C.road, Enum.Material.Asphalt)
for x=-180,180,24 do p("LineaVial",Vector3.new(9,.05,.35),Vector3.new(x,-1.16,96),C.gold,Enum.Material.Neon) end
for z=-90,135,24 do p("LineaVial",Vector3.new(.35,.05,9),Vector3.new(-130,-1.14,z),C.gold,Enum.Material.Neon) end
-- Acera exterior en tramos: no debe tapar el hueco de las escaleras del subsuelo.
p("AceraFrenteOeste",Vector3.new(165,.4,54),Vector3.new(-12.5,-.8,48),C.concrete,Enum.Material.Concrete)
p("AceraFrenteEste",Vector3.new(13,.4,54),Vector3.new(88.5,-.8,48),C.concrete,Enum.Material.Concrete)
p("AceraPosterior",Vector3.new(190,.4,30),Vector3.new(0,-.8,-36),C.concrete,Enum.Material.Concrete)
p("AceraLateralOeste",Vector3.new(18,.4,42),Vector3.new(-86,-.8,0),C.concrete,Enum.Material.Concrete)
p("AceraLateralEste",Vector3.new(18,.4,42),Vector3.new(86,-.8,0),C.concrete,Enum.Material.Concrete)
p("CaminoEntrada",Vector3.new(12,.15,44),Vector3.new(0,-.5,54),C.white,Enum.Material.Concrete)

-- Subsuelo compartido.
p("PisoSubsuelo",Vector3.new(178,1,65),Vector3.new(0,-12.5,-4),C.concrete,Enum.Material.Concrete)
p("RampaParqueo",Vector3.new(12,1,38),Vector3.new(76,-7.3,35),C.concrete,Enum.Material.Concrete).CFrame=CFrame.new(76,-7.3,35)*CFrame.Angles(math.rad(-17.5),0,0)
for _,x in ipairs({70,82}) do
    p("BordeRampa",Vector3.new(.5,2,38),Vector3.new(x,-6.3,35),C.dark,Enum.Material.Metal).CFrame=CFrame.new(x,-6.3,35)*CFrame.Angles(math.rad(-17.5),0,0)
end
for _,entry in ipairs({{"Oeste",69.5},{"Este",82.5}}) do
    p("MuroContencionRampa"..entry[1],Vector3.new(1,11,25),Vector3.new(entry[2],-7,40.5),C.concrete,Enum.Material.Concrete)
end
for _,x in ipairs({-84,84}) do p("MuroSubsuelo",Vector3.new(1,11,65),Vector3.new(x,-6,-4),C.wall,Enum.Material.Concrete) end
p("MuroSubsueloPosterior",Vector3.new(168,11,1),Vector3.new(0,-6,-37),C.wall,Enum.Material.Concrete)
for _,x in ipairs({-69,-41,-13,15,43,71}) do
    p("PlazaParqueo",Vector3.new(.25,.05,14),Vector3.new(x,-11.92,5),C.white,Enum.Material.Neon)
end
local gym = prop("Gimnasio",Vector3.new(12,4,8),Vector3.new(-59,-9,-25),C.blue,"GIMNASIO")
for i=1,3 do p("EquipoGym",Vector3.new(1.8,2,3),Vector3.new(-72+i*6,-10.5,-20),C.steel,Enum.Material.Metal) end
for _,x in ipairs({22,35}) do
    local tank=p("Cisterna",Vector3.new(9,7,9),Vector3.new(x,-8,-25),C.blue,Enum.Material.Metal)
    sign(tank,"CISTERNA",5,C.white)
end
for i=1,2 do prop("MotorAgua",Vector3.new(4,3,4),Vector3.new(43+i*7,-10,-25),C.steel,"BOMBA DE AGUA") end
for _,x in ipairs({-73,-60,-47,-34,-21,-8,5,18,31,44,57,70}) do
    local a=p("RegistroElectrico",Vector3.new(2,3,.4),Vector3.new(x,-9.8,-36.2),C.dark,Enum.Material.Metal)
    sign(a,"REG. "..tostring(x),2.7,C.gold)
end
for _,x in ipairs({-40,40}) do
    p("CaneriaPrincipal",Vector3.new(3,.7,47),Vector3.new(x,-5,-6),C.blue,Enum.Material.Metal)
end

-- Tres torres; PB, pisos 1-6 y piso 7 común. El hueco de escalera ocupa
-- x [-19,-7] y z [-2,13] dentro de cada planta.
local towers={{"A",-41},{"B",0},{"C",41}}
for _,entry in ipairs(towers) do
    local letter,x=entry[1],entry[2]
    local tower=Instance.new("Model")
    tower.Name="Torre"..letter
    tower.Parent=world
    for floor=0,7 do
        local y=floor*12
        p("Piso"..floor.."_Oeste",Vector3.new(2,.8,42),Vector3.new(x-20,y-.4,0),C.concrete,Enum.Material.Concrete,tower)
        p("Piso"..floor.."_Este",Vector3.new(28,.8,42),Vector3.new(x+7,y-.4,0),C.concrete,Enum.Material.Concrete,tower)
        p("Piso"..floor.."_Fondo",Vector3.new(12,.8,19),Vector3.new(x-13,y-.4,-11.5),C.concrete,Enum.Material.Concrete,tower)
        p("Piso"..floor.."_AccesoEscalera",Vector3.new(12,.8,8),Vector3.new(x-13,y-.4,17),C.concrete,Enum.Material.Concrete,tower)
        p("BarandaHuecoLateral",Vector3.new(.35,3,14),Vector3.new(x-7,y+1.5,5.5),C.dark,Enum.Material.Metal,tower)
        p("BarandaHuecoFondo",Vector3.new(12,3,.35),Vector3.new(x-13,y+1.5,-2),C.dark,Enum.Material.Metal,tower)
        for _,dx in ipairs({-20,20}) do
            for _,dz in ipairs({-20,20}) do
                p("Columna",Vector3.new(1,11,1),Vector3.new(x+dx,y+5.5,dz),C.dark,Enum.Material.Concrete,tower)
            end
        end
        p("MuroPosterior",Vector3.new(42,10,1),Vector3.new(x,y+5,-20),C.wall,Enum.Material.Concrete,tower)
        for _,dx in ipairs({-20,20}) do
            p("MuroLateral",Vector3.new(1,10,39),Vector3.new(x+dx,y+5,0),C.wall,Enum.Material.Concrete,tower)
        end
        if floor<7 then
            for _,dx in ipairs({-13,13}) do
                p("Fachada",Vector3.new(14,10,.7),Vector3.new(x+dx,y+5,20),C.wall,Enum.Material.Concrete,tower)
            end
        else
            for _,dx in ipairs({-20,20}) do p("Baranda",Vector3.new(.5,3,40),Vector3.new(x+dx,y+1.5,0),C.dark,Enum.Material.Metal,tower) end
            p("Baranda",Vector3.new(40,3,.5),Vector3.new(x,y+1.5,20),C.dark,Enum.Material.Metal,tower)
        end
        local stairSign=p("SeñalEscalera",Vector3.new(.5,3,.5),Vector3.new(x-19,y+1.5,17),C.gold,Enum.Material.Metal,tower)
        sign(stairSign,"ESCALERA "..letter.." · PISO "..floor,2.7,C.white)
        local lift=p("Ascensor",Vector3.new(6,7,3),Vector3.new(x+16,y+3.5,13),C.steel,Enum.Material.Metal,tower)
        sign(lift,"ASCENSOR "..letter,5,C.white)
        if floor<7 then
            local up=p("AscensorSubir",Vector3.new(2,1.3,.5),Vector3.new(x+13.7,y+2,10.8),C.blue,Enum.Material.Neon,tower)
            interact(up,"Subir", "Ascensor", "Transport", {Tower=letter,Floor=floor,TargetFloor=floor+1,Mode="Elevator"})
        end
        if floor>0 then
            local dn=p("AscensorBajar",Vector3.new(2,1.3,.5),Vector3.new(x+18.3,y+2,10.8),C.blue,Enum.Material.Neon,tower)
            interact(dn,"Bajar", "Ascensor", "Transport", {Tower=letter,Floor=floor,TargetFloor=floor-1,Mode="Elevator"})
        end
        if floor>=1 and floor<=6 then
            local apt=p("PuertaApartamento",Vector3.new(5,7,.5),Vector3.new(x-5,y+3.5,-8),C.dark,Enum.Material.Wood,tower)
            sign(apt,letter.."-"..floor.."01",5,C.white)
            if (letter=="A" and floor==1) or (letter=="B" and floor==2) or (letter=="C" and floor==3) or (letter=="A" and floor==4) then
                local types={A={ [1]="MONOAMBIENTE",[4]="3 DORMITORIOS"},B={ [2]="1 DORMITORIO"},C={ [3]="2 DORMITORIOS"}}
                local bedroomCount=({A={ [1]=0,[4]=3},B={ [2]=1},C={ [3]=2}})[letter][floor]
                sign(p("TipoApartamento",Vector3.new(7,.4,.4),Vector3.new(x+5,y+7,-8),C.blue,Enum.Material.Metal,tower),types[letter][floor],1.5,C.white)
                p("Cocina",Vector3.new(6,3,3),Vector3.new(x+9,y+1.5,3),C.white,Enum.Material.Metal,tower)
                p("Baño",Vector3.new(4,2,4),Vector3.new(x+11,y+1,-3),C.glass,Enum.Material.SmoothPlastic,tower)
                p("Mesa",Vector3.new(5,1,4),Vector3.new(x+2,y+2,2),C.gold,Enum.Material.Wood,tower)
                if bedroomCount==0 then
                    p("SofaCama",Vector3.new(6,1.2,8),Vector3.new(x-8,y+.6,-14),C.blue,Enum.Material.Fabric,tower)
                else
                    for n=1,bedroomCount do
                        local bx=x-13+(n-1)*12
                        p("CamaDormitorio"..n,Vector3.new(5,1.2,7),Vector3.new(bx,y+.6,-15),C.blue,Enum.Material.Fabric,tower)
                        if n<bedroomCount then
                            p("TabiqueDormitorio",Vector3.new(.5,6,7),Vector3.new(bx+6,y+3,-16),C.wall,Enum.Material.Concrete,tower)
                        end
                    end
                end
            end
        end
        if floor==7 then
            local grill=p("Parrillero",Vector3.new(6,4,4),Vector3.new(x-8,y+2,-12),C.dark,Enum.Material.Brick,tower)
            sign(grill,"PARRILLERO",4,C.gold)
            local tank=p("TanqueAzotea",Vector3.new(8,7,8),Vector3.new(x+9,y+3.5,-12),C.blue,Enum.Material.Metal,tower)
            sign(tank,"TANQUE DE AGUA",5,C.white)
            p("MesaBarbacoa",Vector3.new(7,1,4),Vector3.new(x+2,y+2,3),C.gold,Enum.Material.Wood,tower)
        end
    end
    local basementSign=p("SeñalEscaleraSubsuelo",Vector3.new(.5,3,.5),Vector3.new(x-19,-10.5,17),C.gold,Enum.Material.Metal,tower)
    sign(basementSign,"ESCALERA "..letter.." · SS",2.7,C.white)
    local stairs=Instance.new("ProceduralModel")
    stairs.Name="EscaleraFisica"
    stairs.Generator=game.ReplicatedStorage:WaitForChild("MaintenanceStairGenerator")
    stairs.Size=Vector3.new(12,96,20)
    stairs.Parent=tower
    stairs:PivotTo(CFrame.new(x-13,36,0))
    stairs:WaitForGenerationAsync()
    task.wait()
end

-- Recepción y controles en PB.
local reception=prop("Recepcion",Vector3.new(13,4,5),Vector3.new(0,2,29),C.dark,"RECEPCIÓN")
local board=prop("TableroJornada",Vector3.new(5,6,1),Vector3.new(-12,3,29),C.blue,"LISTA DE TAREAS","Shift")
local alarmReset=prop("CentralAlarma",Vector3.new(3,4,1),Vector3.new(11,2,28),C.red,"CENTRAL DE ALARMA","AlarmReset")
local mainGate=prop("PuertaPrincipal",Vector3.new(7,7,1),Vector3.new(0,3.5,21),C.steel,"ENTRADA PRINCIPAL","Job",{JobId="main_gate"})
local sideGate=prop("EntradaSecundaria",Vector3.new(6,6,1),Vector3.new(-65,3,22),C.steel,"ENTRADA SECUNDARIA")
local garageGate=prop("ControlAccesoParqueo",Vector3.new(2,3,1),Vector3.new(84,0,51),C.blue,"PARQUEO","Job",{JobId="garage_gate"})
garageGate.CanCollide=true
mainGate.CanCollide=false
sideGate.CanCollide=false

-- Camioneta, herramientas y mejoras.
local van=Instance.new("Model"); van.Name="Camioneta"; van.Parent=world
p("Carroceria",Vector3.new(13,4,8),Vector3.new(0,2,64),C.blue,Enum.Material.Metal,van)
p("Cabina",Vector3.new(5,5,8),Vector3.new(6,3,64),C.blue,Enum.Material.Metal,van)
for _,x in ipairs({-4,5}) do for _,z in ipairs({60,68}) do
    local wheel=p("Rueda",Vector3.new(2.5,2.5,1),Vector3.new(x,.5,z),C.dark,Enum.Material.Rubber,van)
    wheel.Shape=Enum.PartType.Cylinder
end end
local tools={{"Electricidad",-12},{"Fontaneria",-6},{"Calefon",0},{"Limpieza",6},{"Mecanica",12}}
for _,item in ipairs(tools) do
    local rack=prop("Herramienta"..item[1],Vector3.new(2,2,2),Vector3.new(item[2],2,75),C.gold,item[1]:upper(),"Tool",{ToolId=item[1]})
end
prop("MejoraHerramientas",Vector3.new(3,4,2),Vector3.new(-21,2,75),C.green,"MEJORAR HERRAMIENTAS","UpgradeTools")
prop("MejoraCamioneta",Vector3.new(3,4,2),Vector3.new(21,2,75),C.green,"AMPLIAR CAMIONETA","UpgradeVan")
local spawn=Instance.new("SpawnLocation")
spawn.Name="InicioJugador"; spawn.Size=Vector3.new(7,1,7); spawn.Position=Vector3.new(0,.5,84)
spawn.Anchored=true; spawn.Neutral=true; spawn.Color=C.gold; spawn.Material=Enum.Material.Neon; spawn.Parent=world
sign(spawn,"INICIO • ENCARGADO",3,C.white)

-- Incidentes: cada puesto es físico y está identificado.
local jobs={
    {"electrical","Corte eléctrico","Electricidad",350,"B",2,10,-10},
    {"tap","Llave con goteo","Fontaneria",220,"A",1,-9,-9},
    {"heater","Calefón averiado","Calefon",420,"C",3,9,-10},
    {"leak","Filtración desde piso superior","Fontaneria",480,"A",4,9,-9},
    {"mold","Moho por humedad","Limpieza",280,"C",5,-9,-9},
    {"elevator","Ascensor detenido","Mecanica",620,"B",-1,14,-14},
    {"main_gate","Puerta principal","Mecanica",300,"B",0,0,0},
    {"garage_gate","Puerta del parqueo","Mecanica",330,"C",0,0,0},
    {"alarm","Falsa alarma de humo","Electricidad",390,"B",4,9,-9},
    {"roof_clean","Limpiar parrilleros","Limpieza",260,"C",7,-8,-10},
}
for _,j in ipairs(jobs) do
    if j[1]~="main_gate" and j[1]~="garage_gate" then
        local y=j[6]*12+2
        local a=prop("Trabajo_"..j[1],Vector3.new(2.8,2.8,2),Vector3.new(({A=-41,B=0,C=41})[j[5]]+j[7],y,j[8]),C.red,j[2],"Job",{JobId=j[1]})
    end
end
local stain=p("FiltracionInferior",Vector3.new(5,.1,5),Vector3.new(-32,36.06,-9),C.blue,Enum.Material.Glass)
sign(stain,"FILTRACIÓN: BUSCA ARRIBA",2,C.gold)
return "MVP world: "..#world:GetDescendants().." instancias"
