local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remote=ReplicatedStorage:WaitForChild("MaintenanceState")
player.CameraMode=Enum.CameraMode.LockFirstPerson

local gui=Instance.new("ScreenGui")
gui.Name="MaintenanceHUD"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=false
gui.Parent=player:WaitForChild("PlayerGui")

local function panel(name,size,pos,color)
    local frame=Instance.new("Frame")
    frame.Name=name; frame.Size=size; frame.Position=pos
    frame.BackgroundColor3=color; frame.BackgroundTransparency=.08
    frame.Parent=gui
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(0,12); corner.Parent=frame
    return frame
end
local function text(parent,name,size,pos,value,fontSize,color)
    local t=Instance.new("TextLabel")
    t.Name=name; t.Size=size; t.Position=pos
    t.BackgroundTransparency=1
    t.TextColor3=color or Color3.new(1,1,1)
    t.TextXAlignment=Enum.TextXAlignment.Left
    t.TextYAlignment=Enum.TextYAlignment.Center
    t.TextWrapped=true
    t.Font=Enum.Font.GothamBold
    t.TextSize=fontSize
    t.Text=value
    t.Parent=parent
    return t
end
local header=panel("Status",UDim2.fromOffset(370,130),UDim2.fromOffset(16,16),Color3.fromRGB(28,48,60))
text(header,"Title",UDim2.new(1,-24,0,28),UDim2.fromOffset(12,7),"ENCARGADO DE MANTENIMIENTO",18,Color3.fromRGB(246,184,81))
local day=text(header,"Day",UDim2.new(1,-24,0,25),UDim2.fromOffset(12,38),"Día 1 · 08:00",17)
local cash=text(header,"Cash",UDim2.new(1,-24,0,25),UDim2.fromOffset(12,65),"$0",19,Color3.fromRGB(115,222,153))
local info=text(header,"Info",UDim2.new(1,-24,0,25),UDim2.fromOffset(12,94),"Herramientas 1 · Camioneta 1",15)

local tasks=panel("Tasks",UDim2.fromOffset(350,370),UDim2.new(1,-366,0,16),Color3.fromRGB(28,48,60))
text(tasks,"Title",UDim2.new(1,-20,0,32),UDim2.fromOffset(10,5),"TAREAS PENDIENTES",19,Color3.fromRGB(246,184,81))
local taskList=Instance.new("ScrollingFrame")
taskList.Name="List"; taskList.Size=UDim2.new(1,-20,1,-47); taskList.Position=UDim2.fromOffset(10,41)
taskList.BackgroundTransparency=1; taskList.BorderSizePixel=0
taskList.ScrollBarThickness=5
taskList.AutomaticCanvasSize=Enum.AutomaticSize.Y
taskList.CanvasSize=UDim2.new()
taskList.Parent=tasks
local layout=Instance.new("UIListLayout")
layout.Padding=UDim.new(0,5); layout.Parent=taskList

local bottom=panel("Inventory",UDim2.new(0,550,0,72),UDim2.new(.5,-275,1,-88),Color3.fromRGB(28,48,60))
local inventory=text(bottom,"Carried",UDim2.new(1,-24,0,28),UDim2.fromOffset(12,7),"Herramientas: ninguna",16)
local hint=text(bottom,"Hint",UDim2.new(1,-24,0,28),UDim2.fromOffset(12,37),"Interactúa con las estaciones para trabajar",14,Color3.fromRGB(198,218,225))

local notice=panel("Notice",UDim2.fromOffset(500,58),UDim2.new(.5,-250,0,18),Color3.fromRGB(194,120,45))
local noticeText=text(notice,"Message",UDim2.new(1,-20,1,-8),UDim2.fromOffset(10,4),"",17)
notice.Visible=false
local noticeIndex=0
local function showNotice(message)
    if not message or message=="" then return end
    noticeIndex+=1
    local id=noticeIndex
    noticeText.Text=message
    notice.Visible=true
    task.delay(4,function() if noticeIndex==id then notice.Visible=false end end)
end

local function render(state)
    day.Text="Día "..state.day.." · "..state.clock..(if state.onShift then " · jornada" else " · fuera de horario")
    cash.Text="$"..state.cash.." · "..state.repairs.." trabajos"
    info.Text="Herramientas "..state.toolsLevel.." · Camioneta "..state.vanLevel.." · Salario $"..state.monthlySalary.."/mes"
    inventory.Text="Cargadas ("..#state.carrying.."/"..state.capacity.."): "..(if #state.carrying>0 then table.concat(state.carrying,", ") else "ninguna")
    hint.Text=if state.elevatorB then "Ascensor B averiado: baja al subsuelo por la escalera" else "Ascensores operativos · usa el tablero para pasar de día"
    for _,child in ipairs(taskList:GetChildren()) do if child:IsA("TextLabel") then child:Destroy() end end
    if #state.jobs==0 then
        text(taskList,"Empty",UDim2.new(1,-8,0,42),UDim2.new(),"Sin tareas pendientes",15)
    end
    for _,job in ipairs(state.jobs) do
        local row=text(taskList,job.id,UDim2.new(1,-8,0,65),UDim2.new(),"",14)
        row.BackgroundColor3=if job.emergency then Color3.fromRGB(117,57,47) else Color3.fromRGB(48,77,89)
        row.BackgroundTransparency=.08
        row.TextXAlignment=Enum.TextXAlignment.Left
        row.Text="  "..(if job.emergency then "¡URGENTE! " else "")..job.title.."\n  "..job.location.." · "..job.tool.." · $"..job.estimate..(if job.age>0 then " · retraso "..job.age.."d" else "")
        local corner=Instance.new("UICorner")
        corner.CornerRadius=UDim.new(0,7); corner.Parent=row
    end
    showNotice(state.notice)
end
remote.OnClientEvent:Connect(render)
