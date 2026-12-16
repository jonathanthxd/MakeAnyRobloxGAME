-- My Walking House content catalog. Source: master specification 1.0.
-- This file is deterministic data only; server rules remain authoritative.
local Config = {}

Config.Version = 1
Config.Cycle = {
	length = 240,
	dockEnd = 12,
	exploreEnd = 132,
	recallEnd = 162,
	sealEnd = 170,
	walkEnd = 240,
	closeExitAt = 15,
	returnBonus = 4,
}
Config.StartingWallet = {T=0,R=0,V=0,B=0}
Config.StartingPlans = {"F01","F02","F03","F04","F05","F06"}
Config.MaxObjects = 190
Config.Levels = {
	[0]={id="L0",name="Casita postal",side=5,floors=1,cost={T=0,R=0,V=0},cards=0,limit=12,feature="Ventana redonda, chimenea y cuatro patas."},
	[1]={id="L1",name="Refugio",side=7,floors=1,cost={T=8,R=6,V=3},cards=0,limit=24,feature="Porche con dos faroles y visera de lona."},
	[2]={id="L2",name="Dúplex",side=7,floors=2,cost={T=22,R=14,V=8},cards=2,limit=44,feature="Segundo piso y ascensor de servicio."},
	[3]={id="L3",name="Casa jardín",side=9,floors=2,cost={T=40,R=28,V=16},cards=4,limit=64,feature="Jardín de azotea y dos jardineras exteriores."},
	[4]={id="L4",name="Mirador",side=9,floors=3,cost={T=60,R=42,V=24},cards=6,limit=90,feature="Galería de vidrio y puerta de habitación de visita."},
	[5]={id="L5",name="Villa de vapor",side=11,floors=3,cost={T=80,R=56,V=32},cards=9,limit=120,feature="Piscina panorámica y cubierta extendida."},
	[6]={id="L6",name="Gran residencia",side=11,floors=4,cost={T=110,R=77,V=44},cards=12,limit=155,feature="Segundo dormitorio asignable y reloj de fachada."},
	[7]={id="L7",name="Mansión caminante",side=11,floors=5,cost={T=140,R=98,V=56},cards=15,limit=190,feature="Tercer dormitorio, mirador superior y cinco ventanas protagonistas."}
}
Config.WorldOrder = {"W01","W02","W03","W04","W05","W06"}
Config.Worlds = {
	W01={name="Puerto Hundido",en="Sunken Harbor",sky="89C7CB",ground="42777C",accent="F4C86C",colossus="Dársena",landmarks={"quiosco","torre del reloj","galería de equipajes","andén de la cúpula","oficina circular"}},
	W02={name="Archipiélago del Viento",en="Windward Isles",sky="A8D9FC",ground="875F48",accent="FF7753",colossus="Vela",landmarks={"fuente-veleta","molino de una aguja","aviario de dos arcos","observatorio de cometas","aro de dirigibles"}},
	W03={name="Bosque de las Linternas",en="Lantern Woods",sky="263C54",ground="315D53",accent="B4EA89",colossus="Lumbre",landmarks={"tetera-fuente","tronco-escalera","túneles de raíces","cabaña abierta","rueda de savia"}},
	W04={name="Ciudad de los Calderos",en="Kettle City",sky="EABD9D",ground="955547",accent="81E2D8",colossus="Caldera",landmarks={"fuente de cerámica","torre de presión","mercado de arcos","rueda hidráulica","fábrica de vidrio"}},
	W05={name="Invierno al Revés",en="Upside-Down Winter",sky="B4C4E8",ground="53608D",accent="FFD88B",colossus="Boreal",landmarks={"pozo de nieve","campanario de cristal","teatro de dos arcos","patio de butacas","lente anular"}},
	W06={name="El Mar de los Sobres",en="The Sea of Envelopes",sky="343163",ground="635591",accent="FFA8AC",colossus="Atlas",landmarks={"fuente de tinta","torre de plumas","arcos perforados","mesa cartográfica","ranura postal"}},
}
Config.Routes = {
	[1]={"W01","W02","W03","W04","W05","W06"},
	[2]={"W02","W03","W04","W05","W06","W01"},
	[3]={"W03","W04","W05","W06","W01","W02"},
}
Config.Postcards = {
	{id="P01",sequence={2,1,3},world="W01",station="B",title="La hora azul",clue="Relojes de sol, ola, luna. El reflejo ordena 2–1–3.",story="«A las seis dejaron de llegar los trenes. El agua llegó puntual».",plan="F43"},
	{id="P02",sequence={1,3,2},world="W01",station="C",title="Equipaje perdido",clue="Tres asas forman el pájaro de un billete. Giros 1–3–2.",story="«Me llevé la llave. Olvidé llevarme la puerta».",plan="F44"},
	{id="P03",sequence={3,1,2},world="W01",station="E",title="Última llamada",clue="Sobres con ancla, pez y gorra. Buzones 3–1–2.",story="«Si pasas por el puerto, toca la campana. Todavía escucho».",plan="F45"},
	{id="P04",sequence={1,3,2},world="W02",station="B",title="Molino de bolsillo",clue="Aspas de nuez, espiga y pan. Harina sobre el suelo 1–3–2.",story="«El pan subió tanto que tuvimos que atar la panadería».",plan="F46"},
	{id="P05",sequence={3,0,1},world="W02",station="C",title="Alas prestadas",clue="Las ranuras forman dos alas y una cola. Giros 3–0–1.",story="«Hasta el viento necesita un descanso».",plan="F47"},
	{id="P06",sequence={2,3,1},world="W02",station="E",title="Equipaje de nube",clue="Sobres con cometa, pluma y bota. Buzones 2–3–1.",story="«Seguí tu chimenea desde tres islas de distancia».",plan="F48"},
	{id="P07",sequence={3,2,1},world="W03",station="B",title="Doce luces",clue="Semilla, brote y flor. El tronco guarda la historia al revés 3–2–1.",story="«El ciervo nos prestó una rama para alumbrar la mesa».",plan="F49"},
	{id="P08",sequence={2,1,3},world="W03",station="C",title="Raíces en casa",clue="Dibujar tres raíces que llevan al mismo umbral. Giros 2–1–3.",story="«Cuando la calle se partió, las raíces se tomaron de la mano».",plan="F50"},
	{id="P09",sequence={1,3,2},world="W03",station="E",title="Una luz despierta",clue="Sobres con luciérnaga, farol y estrella. Buzones 1–3–2.",story="«Deja una ventana encendida por si llegamos de noche».",plan="F51"},
	{id="P10",sequence={3,1,2},world="W04",station="B",title="Presión justa",clue="Agujas de gota, vapor y taza. Manchas de esmalte 3–1–2.",story="«Primero se rompió la taza. Después aprendí a reparar cosas».",plan="F52"},
	{id="P11",sequence={1,2,1},world="W04",station="C",title="Una mesa de cuatro",clue="Tres piezas de una mesa plegable. Giros 1–2–1.",story="«Puse cuatro platos, aunque aquel día viajaba sola».",plan="F53"},
	{id="P12",sequence={2,1,3},world="W04",station="E",title="Paquete caliente",clue="Sobres con guante, llave y tetera. Buzones 2–1–3.",story="«Caldera arregló la tetera y se quedó a tomar algo».",plan="F54"},
	{id="P13",sequence={2,3,1},world="W05",station="B",title="Arriba nieva",clue="Copo, nube, sol. El charco refleja 2–3–1.",story="«Aquí hasta las cosas que caen encuentran el camino de vuelta».",plan="F55"},
	{id="P14",sequence={0,3,2},world="W05",station="C",title="Fila de atrás",clue="Tres haces de proyector. Giros 0–3–2.",story="«En la pantalla apareció una casa. Reconocí el crujido de su suelo».",plan="F56"},
	{id="P15",sequence={3,2,1},world="W05",station="E",title="El mismo invierno",clue="Sobres con abrigo, patín y esfera. Buzones 3–2–1.",story="«Guardé un poco de nieve por si echabas de menos el frío».",plan="F57"},
	{id="P16",sequence={1,2,3},world="W06",station="B",title="Una letra tuya",clue="Pluma, tintero, sello. Marcas de tinta 1–2–3.",story="«El nombre del destinatario se borró. Las patas dejaron una pista».",plan="F58"},
	{id="P17",sequence={3,2,3},world="W06",station="C",title="Cuatro huellas",clue="Alinear los segmentos de una ventana redonda. Giros 3–2–3.",story="«Pipa dobló las esquinas de la carta y le salieron alas».",plan="F59"},
	{id="P18",sequence={1,2,3},world="W06",station="E",title="Sin dirección",clue="Sobres con techo, pata y corazón. Buzones 1–2–3.",story="«Para la casa que siguió caminando cuando se acabó el camino».",plan="F60"}
}
Config.Furniture = {
	{id="F01",es="Lámpara de regreso",en="Homecoming lamp",layer="S",w=1,d=1,h=5.4,source="Guía",behavior="Pie de cobre y cristal tibio. Encender y apagar. En el tutorial queda encendida."},
	{id="F02",es="Taburete de cartero",en="Post stool",layer="S",w=1,d=1,h=2.2,source="Inicio",behavior="Tres patas, cojín rayado. Un asiento."},
	{id="F03",es="Mesa plegable",en="Folding table",layer="S",w=2,d=1,h=2.7,source="Inicio",behavior="Bisagra central, esquinas redondas. Dos ranuras."},
	{id="F04",es="Alfombra de yute",en="Jute rug",layer="X",w=2,d=2,h=0.04,source="Inicio",behavior="Trenza en espiral, borde de dos tonos."},
	{id="F05",es="Cama de viaje",en="Travel bed",layer="S",w=1,d=2,h=2.4,source="Inicio",behavior="Una plaza, manta remendada. Acostarse y levantarse."},
	{id="F06",es="Mapa de caminos",en="Trail map",layer="W",w=1,d=1,h=3,source="Inicio",behavior="Dos varillas y rutas de tinta. Abre la bitácora."},
	{id="F07",es="Maceta de barro",en="Clay pot",layer="S",w=1,d=1,h=3.6,source="12 B",behavior="Una hoja tiembla al pasar cerca."},
	{id="F08",es="Silla de comedor",en="Dining chair",layer="S",w=1,d=1,h=3.8,source="12 B",behavior="Respaldo en arco. Un asiento."},
	{id="F09",es="Taza de lunares",en="Dotted mug",layer="O",w=1,d=1,h=0.9,source="12 B",behavior="Asa ancha y vapor breve al tocar."},
	{id="F10",es="Estante corto",en="Low shelf",layer="S",w=2,d=1,h=3.1,source="12 B",behavior="Libros de lomo ancho y dos ranuras arriba."},
	{id="F11",es="Cortina de sellos",en="Stamp curtain",layer="W",w=1,d=1,h=4,source="12 B",behavior="Tres bandas de tela. Se agitan durante la marcha."},
	{id="F12",es="Reloj de cocina",en="Kitchen clock",layer="W",w=1,d=1,h=2.8,source="12 B",behavior="La aguja señala el progreso del ciclo."},
	{id="F13",es="Sofá avellana",en="Hazelnut sofa",layer="S",w=2,d=1,h=3.6,source="20 B",behavior="Cojines ovalados y dos asientos independientes."},
	{id="F14",es="Mesa de centro",en="Coffee table",layer="S",w=2,d=1,h=1.8,source="20 B",behavior="Tablero de cuatro tablones y dos ranuras."},
	{id="F15",es="Espejo de bolsillo",en="Pocket mirror",layer="W",w=1,d=1,h=3.2,source="20 B",behavior="Marco de bisagra. Brillo estilizado, sin cámara adicional."},
	{id="F16",es="Alfombra de correo",en="Airmail rug",layer="X",w=3,d=2,h=0.04,source="20 B",behavior="Sobre abierto con esquinas en diagonal."},
	{id="F17",es="Florero alto",en="Tall vase",layer="S",w=1,d=1,h=4.5,source="20 B",behavior="Cuello fino y tres tallos de papel."},
	{id="F18",es="Caja de cartas",en="Letter box",layer="O",w=1,d=1,h=1.1,source="20 B",behavior="La tapa se abre y muestra tres cartas al tocar."},
	{id="F19",es="Mecedora",en="Rocking chair",layer="S",w=1,d=1,h=4.1,source="28 B",behavior="Un asiento. Patines oscilan visualmente, raíz fija."},
	{id="F20",es="Banco de dos",en="Bench for two",layer="S",w=2,d=1,h=2.9,source="28 B",behavior="Patas en X y dos asientos."},
	{id="F21",es="Escritorio de ruta",en="Route desk",layer="S",w=2,d=1,h=3.2,source="28 B",behavior="Dos cajones, una ranura y acceso a registros."},
	{id="F22",es="Cuadro de convoy",en="Convoy print",layer="W",w=2,d=1,h=3.2,source="28 B",behavior="Cuatro casas en relieve. Cambia entre alba y noche."},
	{id="F23",es="Cama de dosel",en="Canopy bed",layer="S",w=2,d=2,h=7.5,source="28 B",behavior="Cuatro postes y dos plazas de descanso."},
	{id="F24",es="Luz de lectura",en="Reading light",layer="W",w=1,d=1,h=1.6,source="28 B",behavior="Brazo de latón. Encender o apagar."},
	{id="F25",es="Bañera de cobre",en="Copper bath",layer="S",w=1,d=2,h=2.8,source="36 B",behavior="Burbujas al tocar, siempre con el avatar vestido."},
	{id="F26",es="Lavamanos de campaña",en="Camp basin",layer="S",w=1,d=1,h=3.4,source="36 B",behavior="Manivela y chorrito de un segundo."},
	{id="F27",es="Armario de viaje",en="Travel wardrobe",layer="S",w=2,d=1,h=7.4,source="36 B",behavior="Puertas plegables. Abre apariencias de la casa propia."},
	{id="F28",es="Biombo postal",en="Mail screen",layer="S",w=2,d=1,h=6.3,source="36 B",behavior="Paneles de ruta, sin texto libre."},
	{id="F29",es="Alfombra de estrella",en="Star rug",layer="X",w=3,d=3,h=0.04,source="36 B",behavior="Estrella de ocho puntas tejida."},
	{id="F30",es="Cafetera de émbolo",en="Plunger pot",layer="O",w=1,d=1,h=1.6,source="36 B",behavior="Sube y baja el émbolo, una nube."},
	{id="F31",es="Mesa de banquete",en="Feast table",layer="S",w=3,d=2,h=2.9,source="44 B",behavior="Mantel con flecos, cuatro ranuras."},
	{id="F32",es="Sofá de estación",en="Station sofa",layer="S",w=3,d=1,h=4,source="44 B",behavior="Tres asientos y placa de estación."},
	{id="F33",es="Globo de latón",en="Brass globe",layer="S",w=1,d=1,h=4.8,source="44 B",behavior="Gira una vuelta en 4 s al tocar."},
	{id="F34",es="Ventilador de viaje",en="Travel fan",layer="O",w=1,d=1,h=1.8,source="44 B",behavior="Gira a baja velocidad, se detiene al segundo toque."},
	{id="F35",es="Biblioteca alta",en="Tall bookcase",layer="S",w=2,d=1,h=8.2,source="44 B",behavior="Se abre un libro a la última postal leída."},
	{id="F36",es="Casita de Pipa",en="Pipa’s perch",layer="S",w=1,d=1,h=3.6,source="44 B",behavior="Pipa descansa en ella al permanecer cerca 5 s."},
	{id="F37",es="Telescopio",en="Telescope",layer="S",w=1,d=2,h=5.1,source="52 B",behavior="Ver un coloso descubierto en una lente ilustrada."},
	{id="F38",es="Invernadero de mesa",en="Table greenhouse",layer="O",w=1,d=1,h=1.7,source="52 B",behavior="Replica una flor desbloqueada o un brote inicial."},
	{id="F39",es="Fuente de porcelana",en="Porcelain fountain",layer="S",w=2,d=2,h=4.3,source="52 B",behavior="Dos niveles de agua. Activar o parar."},
	{id="F40",es="Columpio de salón",en="Indoor swing",layer="S",w=2,d=1,h=7.2,source="52 B",behavior="Estructura propia, un asiento, vaivén de 6°."},
	{id="F41",es="Mural de la ruta",en="Route mural",layer="W",w=3,d=1,h=3.4,source="52 B",behavior="Seis sellos que se rellenan según las láminas."},
	{id="F42",es="Cama de capitán",en="Captain’s bed",layer="S",w=2,d=3,h=5.8,source="52 B",behavior="Dos plazas, cabecero con ventana y dosel de lona."},
	{id="F43",es="Reloj del andén",en="Platform clock",layer="W",w=1,d=1,h=3.2,source="P01",behavior="Las manecillas se alinean a las seis al tocar."},
	{id="F44",es="Maleta navegante",en="Sailing suitcase",layer="S",w=1,d=1,h=2.3,source="P02",behavior="La tapa muestra un océano en miniatura."},
	{id="F45",es="Campana sumergida",en="Sunken bell",layer="S",w=1,d=1,h=4.6,source="P03",behavior="Campana de estación dentro de cristal. Tres peces giran y suena un golpe amortiguado."},
	{id="F46",es="Molino de harina",en="Flour mill",layer="O",w=1,d=1,h=1.7,source="P04",behavior="Las aspas lanzan un soplo diminuto de harina."},
	{id="F47",es="Veleta del viento",en="Wind vane",layer="S",w=1,d=1,h=4.9,source="P05",behavior="Apunta al acceso cuando llega una visita."},
	{id="F48",es="Cometa cautiva",en="Captured kite",layer="W",w=1,d=1,h=3.5,source="P06",behavior="La cola flota fuera del marco sin atravesar jugadores."},
	{id="F49",es="Rama de Lumbre",en="Ember branch",layer="W",w=2,d=1,h=2.7,source="P07",behavior="Tres faroles de savia que se encienden al tocar."},
	{id="F50",es="Nudo de raíces",en="Root knot",layer="S",w=1,d=1,h=3.6,source="P08",behavior="Las raíces abrazan una casita al acercarse."},
	{id="F51",es="Terrario nocturno",en="Night terrarium",layer="S",w=1,d=1,h=4.2,source="P09",behavior="Doce puntos se iluminan en cascada, sin doce luces reales."},
	{id="F52",es="Manómetro sonriente",en="Smiling gauge",layer="W",w=1,d=1,h=2.9,source="P10",behavior="La aguja forma una sonrisa y vuelve a cero."},
	{id="F53",es="Mesa reparada",en="Mended table",layer="S",w=2,d=2,h=2.8,source="P11",behavior="Vetas doradas y cuatro ranuras."},
	{id="F54",es="Tetera de Caldera",en="Caldera’s kettle",layer="O",w=1,d=1,h=1.3,source="P12",behavior="Una nube con forma de cangrejo sale del pico."},
	{id="F55",es="Copo ascendente",en="Rising snowflake",layer="W",w=1,d=1,h=3.1,source="P13",behavior="Un copo recorre el marco hacia arriba."},
	{id="F56",es="Proyector de hielo",en="Ice projector",layer="S",w=1,d=1,h=3.4,source="P14",behavior="Proyecta en su pantalla una casa caminando durante 5 s."},
	{id="F57",es="Invierno de bolsillo",en="Pocket winter",layer="O",w=1,d=1,h=1.7,source="P15",behavior="Bola de nieve inversa con ballena opalina."},
	{id="F58",es="Pluma de Atlas",en="Atlas quill",layer="O",w=1,d=1,h=1.7,source="P16",behavior="Deja en el aire un rizo de tinta que se disuelve."},
	{id="F59",es="Ventana de cuatro huellas",en="Four-track window",layer="W",w=1,d=1,h=3.5,source="P17",behavior="Al activarla muestra seis estrellas y una silueta."},
	{id="F60",es="Buzón de bolsillo",en="Pocket mailbox",layer="S",w=1,d=1,h=4,source="P18",behavior="Expulsa un sobre que le da una vuelta y regresa."}
}
Config.Passes = {
	G01={id=nil,channel="pipa",name="Pipa bordada"},
	G02={id=nil,channel="trail",name="Estela de papel"},
	G03={id=nil,channel="legs",name="Rodillas esmaltadas"},
	G04={id=nil,channel="furniture",name="Sala de avellana"},
	G05={id=nil,channel="furniture",name="Tetera de Caldera"},
	G06={id=nil,channel="facade",name="Frente de vagón"},
}
return table.freeze(Config)
