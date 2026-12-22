# Mantenimiento de Edificio — versión 1.0

Prototipo jugable en Roblox Studio basado en [Checkpoint 1](Checkpoint%201.md). El checkpoint y su ZIP permanecen intactos.

## Jugar

El lugar `Place1` está abierto en Studio. Pulsa **Play**. El juego comienza en primera persona junto a la camioneta. Acércate a una herramienta y usa el aviso de interacción para cargarla. La capacidad inicial es de dos herramientas. Consulta la lista de tareas en pantalla, ve al lugar indicado, inspecciona la avería e interactúa otra vez para repararla. Algunas tareas tienen un paso especial: la falsa alarma se termina en la central de recepción; el ascensor B se repara en el subsuelo, al que se llega por la escalera.

El tablero de recepción permite cerrar la jornada y comenzar el día siguiente. Una tarea sin terminar se traslada al día siguiente con una reducción de pago. Al terminar la jornada aparece una emergencia que paga una prima fuera de horario. Las estaciones junto a la camioneta venden mejoras de herramientas y capacidad.

## Balance provisional

- Jornada: 08:00–16:00, 12 minutos reales para ocho horas de juego.
- Salario: $25.000 cada 30 días de juego, a partir del día 31.
- Prima fuera de horario: 50%.
- Penalización por demora: 10% por día, con mínimo de 50% de la tarifa base.
- Herramientas mejoradas: +5% de pago por calidad por nivel y menos tiempo de reparación.
- Camioneta: dos herramientas al inicio y una plaza adicional por mejora.

Todos estos valores y las tarifas de los diez tipos de tarea están en [Balance.luau](src/Balance.luau). Son parámetros de prueba, no decisiones definitivas del creador.

## Archivos

- [BuildWorld.luau](src/BuildWorld.luau): reconstruye el mapa en el DataModel Edit de Studio.
- [StairGenerator.luau](src/StairGenerator.luau): genera los escalones, descansos y barandas de las tres torres.
- [Balance.luau](src/Balance.luau): parámetros y cálculo de pagos.
- [Game.server.luau](src/Game.server.luau): tareas, reloj, desplazamiento, inventario, mejoras y economía.
- [HUD.client.luau](src/HUD.client.luau): interfaz y primera persona.

## Versión 1.0: escaleras físicas

Las tres torres tienen una escalera construida con escalones y descansos desde el subsuelo hasta el séptimo piso. Se sube y baja caminando, sin botones de transporte. Los pisos tienen huecos reales para el paso de la escalera. Los ascensores conservan sus puntos de interacción.

La versión del MVP anterior a este cambio está archivada en [versions/MVP-antes-de-1.0.zip](versions/MVP-antes-de-1.0.zip).

## Alcance actual

El edificio tiene tres torres, subsuelo compartido, planta baja y pisos 1 a 7. Hay cuatro apartamentos de muestra con tamaños distintos; el resto está señalizado para futura ampliación. Las escaleras son físicas; los ascensores se usan mediante puntos de interacción que trasladan al piso contiguo. La camioneta es una estación de herramientas y mejoras, no un vehículo conducible. Los inquilinos se representan por avisos de tareas, sin personajes con IA.

`Place1` sigue sin guardarse en un archivo ni publicarse. Mientras `GameId` sea 0, el progreso funciona en memoria durante la partida. El script contiene guardado por jugador preparado para un lugar publicado; allí habrá que habilitar el acceso a servicios de API para probar su persistencia.
