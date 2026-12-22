-- Valores provisionales de balance para el MVP. Ajustables en un solo lugar.
local B = {}
B.ShiftStartMinute = 8*60
B.ShiftLengthMinutes = 8*60
B.RealSecondsPerShift = 720
B.MonthlySalary = 25000
B.DaysPerMonth = 30
B.OvertimeMultiplier = 1.5
B.DelayPenaltyPerDay = .10
B.MinimumDelayMultiplier = .50
B.ToolsUpgradeBase = 1500
B.VanUpgradeBase = 1300
B.BaseCapacity = 2
B.WorkSeconds = 2.5
B.QualityBonusPerLevel = .05
B.Jobs = {
    electrical={title="Corte eléctrico",tool="Electricidad",fee=350,tower="B",floor=2,location="B-201"},
    tap={title="Llave con goteo",tool="Fontaneria",fee=220,tower="A",floor=1,location="A-101"},
    heater={title="Calefón averiado",tool="Calefon",fee=420,tower="C",floor=3,location="C-301"},
    leak={title="Filtración desde arriba",tool="Fontaneria",fee=480,tower="A",floor=4,location="A-401"},
    mold={title="Moho por humedad",tool="Limpieza",fee=280,tower="C",floor=5,location="C-501"},
    elevator={title="Ascensor detenido",tool="Mecanica",fee=620,tower="B",floor=-1,location="Subsuelo, torre B"},
    main_gate={title="Puerta principal",tool="Mecanica",fee=300,tower="B",floor=0,location="Entrada principal"},
    garage_gate={title="Puerta del parqueo",tool="Mecanica",fee=330,tower="C",floor=0,location="Acceso al parqueo"},
    alarm={title="Falsa alarma de humo",tool="Electricidad",fee=390,tower="B",floor=4,location="B-401 y recepción"},
    roof_clean={title="Limpiar parrilleros",tool="Limpieza",fee=260,tower="C",floor=7,location="Azotea, torre C"},
}
B.Rotation={"tap","electrical","elevator","alarm","roof_clean","heater","leak","mold","main_gate","garage_gate"}
function B.payment(fee, delayDays, toolLevel, afterHours)
    local delay=math.max(B.MinimumDelayMultiplier,1-math.max(0,delayDays)*B.DelayPenaltyPerDay)
    local quality=1+(toolLevel-1)*B.QualityBonusPerLevel
    local overtime=if afterHours then B.OvertimeMultiplier else 1
    return math.floor(fee*delay*quality*overtime+.5)
end
return B
