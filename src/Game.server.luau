local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local DataStoreService=game:GetService("DataStoreService")
local B=require(ReplicatedStorage:WaitForChild("MaintenanceBalance"))
local world=workspace:WaitForChild("MantenimientoMVP")
local remote=ReplicatedStorage:FindFirstChild("MaintenanceState") or Instance.new("RemoteEvent")
remote.Name="MaintenanceState"; remote.Parent=ReplicatedStorage
local store=nil
if game.GameId~=0 then
    local ok,result=pcall(function() return DataStoreService:GetDataStore("MaintenanceProgressV1") end)
    if ok then store=result end
end
local sessions={}
local elevatorBroken={A=false,B=true,C=false}
local jobParts={}
for _,item in ipairs(world:GetDescendants()) do
    if item:IsA("BasePart") and item:GetAttribute("JobId") then
        jobParts[item:GetAttribute("JobId")]=item
    end
end

local function count(map)
    local n=0 for _,v in pairs(map) do if v then n+=1 end end return n
end
local function clockText(s)
    local minutes=math.floor(s.minute)
    return string.format("%02d:%02d",math.floor(minutes/60)%24,minutes%60)
end
local function send(player, notice)
    local s=sessions[player]; if not s then return end
    local list={}
    for id,job in pairs(s.jobs) do
        if job.status~="done" then
            local def=B.Jobs[id]
            table.insert(list,{id=id,title=def.title,location=def.location,tool=def.tool,
                stage=job.stage,age=job.age,emergency=job.emergency,
                estimate=B.payment(def.fee,job.age,s.toolsLevel,not s.onShift)})
        end
    end
    table.sort(list,function(a,b) if a.emergency~=b.emergency then return a.emergency end return a.id<b.id end)
    local carrying={}
    for id,v in pairs(s.carrying) do if v then table.insert(carrying,id) end end
    table.sort(carrying)
    remote:FireClient(player,{day=s.day,clock=clockText(s),onShift=s.onShift,cash=s.cash,
        monthlySalary=B.MonthlySalary,repairs=s.repairs,toolsLevel=s.toolsLevel,
        vanLevel=s.vanLevel,capacity=B.BaseCapacity+s.vanLevel-1,carrying=carrying,
        jobs=list,elevatorB=elevatorBroken.B,notice=notice})
end
local function refreshPrompts()
    local player=Players:GetPlayers()[1]
    local s=player and sessions[player]
    for id,item in pairs(jobParts) do
        local prompt=item:FindFirstChild("Interact")
        if prompt then
            prompt.Enabled=s~=nil and s.jobs[id]~=nil and s.jobs[id].status~="done" and s.jobs[id].stage~="reset"
            if s and s.jobs[id] then
                prompt.ActionText=if s.jobs[id].stage=="inspect" then "Inspeccionar" else "Reparar"
            end
        end
        if s and s.jobs[id] and s.jobs[id].status~="done" then
            item.Color=Color3.fromRGB(214,79,72)
        else item.Color=Color3.fromRGB(73,174,127) end
    end
end
local function addJobs(s)
    local start=((s.day-1)*5)%#B.Rotation+1
    for i=0,4 do
        local id=B.Rotation[(start+i-1)%#B.Rotation+1]
        if not s.jobs[id] or s.jobs[id].status=="done" then
            s.jobs[id]={status="active",stage="inspect",age=0,emergency=false}
        end
    end
end
local function emergency(player)
    local s=sessions[player]; if not s or s.emergencyIssued then return end
    s.emergencyIssued=true
    local id=if s.jobs.heater and s.jobs.heater.status~="done" then "garage_gate" else "heater"
    if not s.jobs[id] or s.jobs[id].status=="done" then
        s.jobs[id]={status="active",stage="inspect",age=0,emergency=true}
    else s.jobs[id].emergency=true end
    refreshPrompts()
    send(player,"Emergencia fuera de horario: "..B.Jobs[id].title)
end
local function newDay(player)
    local s=sessions[player]; if not s then return end
    for _,job in pairs(s.jobs) do
        if job.status~="done" then job.age+=1; job.emergency=false end
    end
    s.day+=1
    if (s.day-1)%B.DaysPerMonth==0 then
        s.cash+=B.MonthlySalary
        s.lastSalaryDay=s.day
    end
    s.minute=B.ShiftStartMinute
    s.onShift=true
    s.emergencyIssued=false
    addJobs(s)
    refreshPrompts()
    send(player,"Día "..s.day..": revisa las tareas pendientes")
end
local function near(player,item)
    local character=player.Character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    return root and (root.Position-item.Position).Magnitude<=14
end
local function finishJob(player,id,item)
    local s=sessions[player]; if not s then return end
    local job=s.jobs[id]; if not job or job.status~="working" then return end
    if not near(player,item) then
        job.status="active"
        send(player,"Trabajo interrumpido: vuelve al lugar de la avería")
        return
    end
    job.status="done"
    local def=B.Jobs[id]
    local pay=B.payment(def.fee,job.age,s.toolsLevel,not s.onShift)
    s.cash+=pay
    s.repairs+=1
    if id=="elevator" then elevatorBroken.B=false end
    refreshPrompts()
    send(player,"Trabajo completado: +$"..pay)
end
local function interact(player,item)
    local s=sessions[player]; if not s or not near(player,item) then return end
    local kind=item:GetAttribute("InteractKind")
    if kind=="Transport" then
        if item:GetAttribute("Mode")~="Elevator" then return end
        local tower=item:GetAttribute("Tower")
        local target=item:GetAttribute("TargetFloor")
        if item:GetAttribute("Mode")=="Elevator" and elevatorBroken[tower] then
            send(player,"Ascensor averiado: usa la escalera y baja al subsuelo")
            return
        end
        if typeof(target)~="number" or target < -1 or target > 7 then return end
        local x=({A=-41,B=0,C=41})[tower]
        if not x then return end
        local character=player.Character
        if character then character:PivotTo(CFrame.new(x,target*12+3,0)) end
        send(player,"Torre "..tower.." · "..(if target==-1 then "Subsuelo" else "Piso "..target))
    elseif kind=="Tool" then
        local id=item:GetAttribute("ToolId")
        if not id then return end
        if s.carrying[id] then
            s.carrying[id]=nil
            send(player,"Dejaste "..id.." en la camioneta")
        elseif count(s.carrying)<B.BaseCapacity+s.vanLevel-1 then
            s.carrying[id]=true
            send(player,"Cargaste "..id)
        else send(player,"Camioneta llena: deja una herramienta o amplía su capacidad") end
    elseif kind=="UpgradeTools" then
        local cost=B.ToolsUpgradeBase*s.toolsLevel
        if s.cash<cost then send(player,"Mejora de herramientas: necesitas $"..cost); return end
        s.cash-=cost; s.toolsLevel+=1
        send(player,"Herramientas nivel "..s.toolsLevel..": reparaciones más rápidas y de mejor calidad")
    elseif kind=="UpgradeVan" then
        local cost=B.VanUpgradeBase*s.vanLevel
        if s.cash<cost then send(player,"Ampliación de camioneta: necesitas $"..cost); return end
        s.cash-=cost; s.vanLevel+=1
        send(player,"Camioneta nivel "..s.vanLevel..": una herramienta adicional")
    elseif kind=="Shift" then
        if s.onShift then
            s.onShift=false
            s.minute=B.ShiftStartMinute+B.ShiftLengthMinutes
            emergency(player)
            send(player,"Terminó la jornada. Atiende emergencias o inicia el día siguiente aquí")
        else newDay(player) end
    elseif kind=="AlarmReset" then
        local job=s.jobs.alarm
        if job and job.status=="active" and job.stage=="reset" then
            job.status="working"
            task.delay(math.max(1,B.WorkSeconds-.4*(s.toolsLevel-1)),function() finishJob(player,"alarm",item) end)
            send(player,"Desactivando falsa alarma...")
        else send(player,"Primero comprueba el detector en el apartamento") end
    elseif kind=="Job" then
        local id=item:GetAttribute("JobId")
        local job=id and s.jobs[id]
        if not job or job.status~="active" then return end
        local def=B.Jobs[id]
        if job.stage=="inspect" then
            job.stage="repair"
            refreshPrompts()
            send(player,"Diagnóstico: necesitas "..def.tool..". Vuelve a interactuar para reparar")
            return
        end
        if not s.carrying[def.tool] then
            send(player,"Necesitas "..def.tool.." de la camioneta")
            return
        end
        if id=="alarm" then
            job.stage="reset"
            refreshPrompts()
            send(player,"Falsa alarma confirmada. Baja a la central en planta baja")
            return
        end
        job.status="working"
        send(player,"Reparando "..def.title.."...")
        task.delay(math.max(1,B.WorkSeconds-.4*(s.toolsLevel-1)),function() finishJob(player,id,item) end)
    end
end

for _,item in ipairs(world:GetDescendants()) do
    if item:IsA("BasePart") and item:GetAttribute("InteractKind") then
        local prompt=item:FindFirstChild("Interact")
        if prompt and prompt:IsA("ProximityPrompt") then
            prompt.Triggered:Connect(function(player) interact(player,item) end)
        end
    end
end

local function onPlayer(player)
    local s={day=1,minute=B.ShiftStartMinute,onShift=true,cash=0,repairs=0,
        toolsLevel=1,vanLevel=1,carrying={},jobs={},emergencyIssued=false}
    if store then
        local ok,saved=pcall(function() return store:GetAsync(tostring(player.UserId)) end)
        if ok and type(saved)=="table" then
            s.day=math.max(1,tonumber(saved.day) or 1)
            s.cash=math.max(0,tonumber(saved.cash) or 0)
            s.repairs=math.max(0,tonumber(saved.repairs) or 0)
            s.toolsLevel=math.max(1,tonumber(saved.toolsLevel) or 1)
            s.vanLevel=math.max(1,tonumber(saved.vanLevel) or 1)
            if type(saved.jobs)=="table" then
                for id,job in pairs(saved.jobs) do
                    if B.Jobs[id] and type(job)=="table" then
                        s.jobs[id]={status=if job.status=="done" then "done" else "active",
                            stage=if job.stage=="repair" or job.stage=="reset" then job.stage else "inspect",
                            age=math.max(0,tonumber(job.age) or 0),emergency=job.emergency==true}
                    end
                end
            end
        end
    end
    sessions[player]=s
    if next(s.jobs)==nil then addJobs(s) end
    if s.jobs.elevator and s.jobs.elevator.status=="done" then elevatorBroken.B=false end
    refreshPrompts()
    player.CharacterAdded:Connect(function() task.wait(1); send(player,"Revisa el tablero en recepción y carga herramientas en la camioneta") end)
    task.spawn(function()
        while sessions[player]==s do
            task.wait(1)
            if s.onShift then
                s.minute+=B.ShiftLengthMinutes/B.RealSecondsPerShift
                if s.minute>=B.ShiftStartMinute+B.ShiftLengthMinutes then
                    s.minute=B.ShiftStartMinute+B.ShiftLengthMinutes
                    s.onShift=false
                    emergency(player)
                end
            end
            send(player)
        end
    end)
end
local function savePlayer(player)
    local s=sessions[player]
    if not s or not store then return end
    local data={day=s.day,cash=s.cash,repairs=s.repairs,toolsLevel=s.toolsLevel,
        vanLevel=s.vanLevel,jobs=s.jobs}
    local ok,err=pcall(function() store:SetAsync(tostring(player.UserId),data) end)
    if not ok then warn("No se pudo guardar progreso: ",err) end
end
Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(player) savePlayer(player); sessions[player]=nil; refreshPrompts() end)
game:BindToClose(function()
    for _,player in ipairs(Players:GetPlayers()) do savePlayer(player) end
end)
for _,player in ipairs(Players:GetPlayers()) do onPlayer(player) end
