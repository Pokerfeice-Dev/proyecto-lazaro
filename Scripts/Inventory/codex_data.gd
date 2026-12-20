class_name CodexData
extends RefCounted

const DATA = {
	"enemies": {
		"follower": {
			"name": "Perro Mecánico",
			"lore": "Unidad canina automatizada de Asphodel Laboratories. Rastrea cualquier señal de tejido vivo, corre hacia él y se lanza de un salto para morder, sin detenerse hasta destrozar a su presa. Si falla el salto queda un instante aturdida.",
			"stats": "Vida: 48 | Daño: 7 | Velocidad: Alta | Persecución directa con salto | Suelta: Cabeza de Perro, piezas caninas y, a veces, Pulmones o Nitrógeno",
			"icon": preload("res://Art/Enemy_Mutation/dog_codex_icon.png")
		},
		"shooter": {
			"name": "Carpenter",
			"lore": "Antigua unidad de mantenimiento reconvertida en centinela de Asphodel. Dispara clavos a presión con su pistola neumática y se repliega mientras el objetivo se acerca. Apunta un abanico de cinco clavos marcado con líneas rojas y, ya avanzado el distrito, lo repite con una segunda tanda: caminar de costado no alcanza, hay que usar el dash.",
			"stats": "Vida: 32 | Daño: 10 (5 por clavo) | Cadencia: 1,7 s | Abanico de 5 con aviso | Suelta: Sierra, piezas musculosas y, a veces, Licuadora o Aguijón",
			"icon": preload("res://Art/Enemy_Shooter/carpenter_codex_icon.png")
		},
		"tank": {
			"name": "Mecha",
			"lore": "Maquinaria pesada de demolición requisada y armada por Asphodel. Su mezcladora de cemento convertida en garra aplasta todo lo que entra en su radio de patrulla.",
			"stats": "Vida: 144 | Daño: 25 | Velocidad: Muy baja | Rango: Corto | Suelta: Moto, Batería, piezas musculosas y, a veces, Licuadora o Corazón",
			"icon": preload("res://Art/Enemy_tank/mecha_codex_icon.png")
		},
		"turret": {
			"name": "Delivery",
			"lore": "Motociclista repartidor sepultado y fusionado al asfalto por la biofabricación. Inmóvil, pero dispara ráfagas de tres balas con una cadencia implacable, apuntando adelantado a donde corres. Hay que cortar la ráfaga con el dash.",
			"stats": "Vida: 40 | Cadencia: 2,2 s | Ráfaga: 3 balas apuntadas | Alcance: Muy largo | Estático | Suelta: Gasolina, Nitrógeno, Batería y, a veces, Aguijón o Pulmones",
			"icon": preload("res://Art/Enemy_turret/deliverydriver_codex_icon.png")
		},
		"charger": {
			"name": "Robo-Abeja",
			"lore": "Dron de combate liberado por la Apicultora, aunque también aparece de forma natural en las salas. Se comprime antes de embestir en línea recta a máxima velocidad.",
			"stats": "Vida: 28 | Daño: 12 | Embestida: Velocidad muy alta",
			"icon": preload("res://Art/Enemy_Summoner/robobee_codex_icon.png")
		},
		"spawner": {
			"name": "Apicultora",
			"lore": "Guardiana enjambre que evita el combate directo. Mantiene la distancia con el objetivo mientras libera oleadas de Robo-Abejas para desgastarlo.",
			"stats": "Vida: 64 | Invoca Robo-Abejas cada ~5 s | Sin ataque directo | Suelta: Cerebro, Cabeza Humana, Pulmones, Colmena y, a veces, Licuadora",
			"icon": preload("res://Art/Enemy_Summoner/beekeeper_codex_icon.png")
		},
		"boss": {
			"name": "Centinela Génesis",
			"lore": "Guardián del Distrito Asphodel, empotrado en la pared de su sala hasta que algo lo despierta. Barre el lugar con un par de láseres giratorios y descarga anillos de proyectiles; al caer bajo el 50% de su vida activa el Protocolo Ómega: se repara, se vuelve más rápido y suma una lluvia de misiles.",
			"stats": "Vida: 1000 | Daño: 25 (misiles: 30) | 2 fases | Fase 2 al 50%: +20% de vida, ataques más rápidos",
			"icon": preload("res://Art/Enemy_Boss_1/Boss_sprite.png")
		},
		"crypt_ghoul": {
			"name": "Ghoul",
			"lore": "Cadáver reanimado por la biomasa que se filtró a las galerías. Conserva el instinto de un cazador: te sigue a distancia y, en cuanto le das la espalda, acelera para morderte. Mirarlo de frente lo frena.",
			"stats": "Vida: 65 | Daño: 12 | Velocidad: Muy alta | Acelera si le das la espalda | Suelta: Tendón, piezas gordas y, a veces, Mandíbula",
			"icon": preload("res://Art/Enemies/Crypt/Ghoul/ghoul_codex_icon.png")
		},
		"crypt_gargoyle": {
			"name": "Gárgola",
			"lore": "Estatua del viejo mausoleo del complejo, despertada por las esporas. Golpea en un abanico corto y, cuando recibe daño, se cubre de piedra: mientras está petrificada no le afectan los golpes ni el empuje. Ataca cuando abandone su defensa.",
			"stats": "Vida: 130 | Daño: 16 | Petrificación: 2 s | Anticipación: 0,55 s | Suelta: Corazón, piezas gordas y, a veces, Lápida",
			"icon": preload("res://Art/Enemies/Crypt/Gargoyle/gargoyle_codex_icon.png")
		},
		"crypt_centipede": {
			"name": "Ciempiés tóxico",
			"lore": "Insecto gigante criado en los tanques de cultivo y abandonado en la cripta. Recorre las galerías ondulando su cuerpo segmentado y, antes de atacar, apunta las mandíbulas: el gas que suelta envenena durante varios segundos. Sal del cono marcado antes de la descarga.",
			"stats": "Vida: 95 | Daño: 10 + veneno | Alcance: Medio | Anticipación: 0,8 s | Suelta: Glándula, Mandíbula y, a veces, Aguijón o Gasolina",
			"icon": preload("res://Art/Enemies/Crypt/Centipede/centipede_codex_icon.png")
		},
		"crypt_death_squad": {
			"name": "Trooper",
			"lore": "Soldado de la guardia de seguridad del complejo, con el cuerpo hinchado de músculo rojo por la biomasa y un par de cuernos que le brotaron en la frente. Sigue patrullando con su garrote de hueso en alto, apunta adelantándose a tu movimiento y dispara una ráfaga de tres balas en abanico. Muévete en cuanto veas la mira y usa el dash para cruzar la ráfaga.",
			"stats": "Vida: 100 | Daño: 13 por bala | Ráfaga: 3 disparos | Anticipación: 0,65 s | Suelta: Lápida, Brazo Gordo y, a veces, Sierra o Corazón",
			"icon": preload("res://Art/Enemies/Crypt/DeathSquad/death_squad_codex_icon.png")
		},
		"crypt_laser_eye": {
			"name": "Ojo torreta",
			"lore": "Órgano de un experimento fallido que aprendió a flotar sobre sus propios nervios. No se mueve: se encoge, carga y dispara un rayo que deja de seguirte poco antes de soltarlo. Muévete hacia un costado o busca cobertura; las paredes lo bloquean.",
			"stats": "Vida: 85 | Daño: 22 | Alcance: Muy largo | Inmóvil | Carga: 1,2 s | Suelta: Lente, Cerebro y, a veces, Batería",
			"icon": preload("res://Art/Enemies/Crypt/LaserEye/laser_eye_codex_icon.png")
		},
		"crypt_dead_beekeeper": {
			"name": "Apicultora muerta",
			"lore": "Lo que quedó de la Apicultora después de caer en la cripta. Tiene la piel verdosa y la ropa rota, pero sigue cuidando su colmena: invoca hasta tres abejas carnívoras. Si la derrotas, el enjambre muere con ella.",
			"stats": "Vida: 120 | Invoca hasta 3 abejas | Recarga: 4,5 s | Suelta: Panal, Colmena, Aguijón y Mandíbula",
			"icon": preload("res://Art/Enemies/Crypt/DeadBeekeeper/dead_beekeeper_codex_icon.png")
		},
		"crypt_flesh_bee": {
			"name": "Abeja carnívora",
			"lore": "Robo-Abeja cubierta de carne, con alas de hueso, criada en la colmena podrida de la Apicultora muerta. Se detiene, apunta adelantada a donde corres y escupe un proyectil.",
			"stats": "Vida: 22 | Daño: 6 | Velocidad: Muy alta | Ataque a distancia | Sin botín (las invoca la Apicultora muerta)",
			"icon": preload("res://Art/Enemies/Crypt/FleshBee/flesh_bee_codex_icon.png")
		},
		"crypt_bell_keeper": {
			"name": "Campanero de Réquiem",
			"lore": "Un viejo custodio de la cripta que todavía toca a muerto. Cada campanada marca el suelo donde estás y, un segundo después, el eco estalla: no regreses sobre tus pasos. Tras tres campanadas queda expuesto.",
			"stats": "Vida: 95 | Daño: 16 por eco | 3 campanadas | Eco: 1 s | Suelta: Badajo y, a veces, Pulmones, Cerebro o Cabeza Humana",
			"icon": preload("res://Art/Enemies/Crypt/BellKeeper/bell_keeper_codex_icon.png")
		},
		"kamikaze": {
			"name": "Kamikaze",
			"lore": "Perro de demolición al que le cosieron una carga de gasolina en el lomo. Corre en línea recta hacia ti y, al tocarte, se clava en el suelo y marca un círculo rojo: a los 1,2 segundos estalla. Si lo matas antes, o sales del círculo, no hace nada.",
			"stats": "Vida: 24 | Daño: 22 al estallar | Velocidad: Muy alta | Mecha: 1,2 s | Radio: 56 | Suelta: Gasolina, Nitrógeno, Piernas Ligeras y, a veces, Batería o Glándula",
			"icon": preload("res://Art/Codex/kamikaze_codex_icon.tres")
		},
		"kiter": {
			"name": "Tirador que huye",
			"lore": "Francotirador de la guardia de Asphodel que prefiere no estar nunca a tu alcance. Retrocede en cuanto te acercas y dispara una tanda de tres balas rápidas, cada una apuntada hacia donde vas a estar. Acorrálalo contra una pared o cruza la tanda con el dash.",
			"stats": "Vida: 24 | Daño: 10 | Tanda: 3 balas | Huye a menos de 150 | Suelta: Aguijón, piezas ligeras y, a veces, Cerebro o Tendón",
			"icon": preload("res://Art/Codex/kiter_codex_icon.tres")
		},
		"shielder": {
			"name": "Escudero",
			"lore": "Soldado blindado que avanza con un escudo enorme al frente. No ataca, pero bloquea tus golpes y balas mientras estés de ese lado. El escudo gira despacio: rodéalo y golpéalo por la espalda.",
			"stats": "Vida: 72 | Sin ataque directo | Escudo: 140° | Velocidad: Baja | Suelta: Torso Musculoso, Brazo y Piernas Musculosas y, a veces, Sierra o Brazo Gordo",
			"icon": preload("res://Art/Codex/shielder_codex_icon.tres")
		},
		"boss2": {
			"name": "El Primogénito",
			"lore": "El primer intento de Lázaro: un sujeto que no resistió la resurrección y fue arrojado a la cripta. Siguió vivo absorbiendo la biomasa hasta convertirse en una masa de carne cosida con grapas quirúrgicas, que todavía lleva su brazalete de paciente de Asphodel Laboratories. Persigue a los saltos, desaparece hacia el techo y cae sobre tu sombra soltando un anillo de huesos, escupe bilis corrosiva que deja charcos y, si lo acorralas, vomita ghouls y abejas carnívoras. Al bajar del 40% de vida el hambre lo despierta: se regenera, se vuelve más rápido y encadena sus saltos.",
			"stats": "Vida: 1400 | Daño: 22 | 2 fases (la 2 al 40%: +20% de vida) | Ataques: gran salto, anillo de huesos, bilis, invocación",
			"icon": preload("res://Art/Enemy_Boss_2/boss2_codex_icon.png")
		},
		"wandering_arm": {
			"name": "Brazo errante",
			"lore": "Un brazo arrancado de algún sujeto del Núcleo que sigue moviéndose solo. Repta rápido y salta hacia ti; si conecta, se aferra y te hace daño durante un segundo. Un dash lo sacude y lo deja aturdido: úsalo para quitártelo de encima.",
			"stats": "Vida: 28 | Daño: 3 cada 0,35 s aferrado | Aferrado: 1 s | Suelta: Brazo Gordo y brazos de todo tipo",
			"icon": preload("res://Art/Codex/wandering_arm_codex_icon.tres")
		},
		"hollow_torso": {
			"name": "Torso hueco",
			"lore": "Un tanque lento con el pecho abierto, de donde asoma un núcleo naranja que late. Mientras el núcleo está abierto recibe el doble de daño; cada tanto se cierra con una placa y casi no lo lastiman. Espera la ventana abierta para dispararle.",
			"stats": "Vida: 120 | Núcleo abierto: x2 daño (3 s) | Cerrado: x0,4 (2 s) | Velocidad: Muy baja | Suelta: Torso Gordo, torsos de todo tipo, Pulmones y Corazón",
			"icon": preload("res://Art/Codex/hollow_torso_codex_icon.tres")
		},
		"lazarus_echo": {
			"name": "Eco de Lázaro",
			"lore": "Una huella de ti mismo que quedó atrapada en el Núcleo. Sigue el rastro de donde estabas hace un segundo y dispara a esa posición vieja y, un instante después, otra bala adelantada a hacia dónde te mueves. Si te quedas quieto, te alcanza; si te mueves siempre igual, también.",
			"stats": "Vida: 28 | Retraso: 1 s | Dispara 2 balas por tanda | Suelta: Cabeza Humana, Cerebro, Badajo y, a veces, Piernas Gordas o Lente",
			"icon": preload("res://Art/Codex/lazarus_echo_codex_icon.tres")
		},
		"boss3": {
			"name": "Prometeo",
			"lore": "El reflejo oscuro de Lázaro y la última barrera del Núcleo. Pelea con todo lo que Lázaro aprendió en el camino: cambia de arma cada pocos ataques, esquiva con dash y castiga a quien gasta el suyo. Al verse herido se desdobla en un clon, y al final se prende con el fuego que robó.",
			"stats": "Vida: 2600 | Daño: 14 a distancia, 22 cuerpo a cuerpo | 3 fases (al 65% y al 30%) | Armas: todas las del jugador",
			"icon": preload("res://Art/Enemies/Prometeo/prometeo_codex_icon.png")
		}
	},
	"weapons": {
		"pistol": {
			"name": "Pistola",
			"lore": "Arma corta estándar y confiable del personal táctico. Versátil y ligera.",
			"stats": "Daño: 10 | APS: 1.0 | Precisión: Alta",
			"icon": preload("res://Art/Weapons/Distance/Pistol/weapon_revolver_sprite.png")
		},
		"shotgun": {
			"name": "Escopeta",
			"lore": "Arma principal pesada que proyecta ráfagas de perdigones a corta distancia.",
			"stats": "Daño: Alto | Dispersión: Amplia | Proyectiles: 4",
			"icon": preload("res://Art/Weapons/Distance/Shotgun/weapon_shotgun_sprite.png")
		},
		"uzi": {
			"name": "Uzi",
			"lore": "Arma compacta automática con gran cadencia de fuego para control a media distancia.",
			"stats": "Daño: Medio | APS: Alta | Dispersión: Media",
			"icon": preload("res://Art/Weapons/Distance/Uzi/weapon_uzi_sprite.png")
		},
		"daga": {
			"name": "Daga",
			"lore": "Un filo corto y mortífero tallado en cristal de sílice. Rápida pero con corto alcance.",
			"stats": "Daño: 15 | APS: 1.5 | Rango: Corto | Golpes: ráfaga de 3 puntadas, estocada y tajos",
			"icon": preload("res://Art/Weapons/Melee/Dagger/weapon_dagger_sprite.png")
		},
		"maze": {
			"name": "Maza Pesada",
			"lore": "Un mazo pesado diseñado para fracturar corazas enemigas con pura fuerza cinética.",
			"stats": "Daño: 35 | APS: 0.7 | Empuje: Alto | Golpes: mazazo, tajo de revés y giro",
			"icon": preload("res://Art/Weapons/Melee/Mace/weapon_mace_sprite.png")
		},
		"hacha": {
			"name": "Hacha de Mano",
			"lore": "Un hacha balanceada capaz de rebanar tejidos mutantes con eficacia.",
			"stats": "Daño: 25 | APS: 1.0 | Rango: Medio | Golpes: hachazo, tajo y giro completo",
			"icon": preload("res://Art/Weapons/Melee/Axe/weapon_axe_sprite.png")
		}
	},
	"items": {
		"badajo_requiem": {"name": "Badajo", "lore": "Badajo de la campana del Campanero de Réquiem. Todavía vibra con cada golpe.", "stats": "+5% prob. crítica, +40% daño crítico", "icon": preload("res://Art/Items/Crypt/badajo_requiem.png")},
		"corazon_petreo": {"name": "Corazón", "lore": "Núcleo de piedra que late dentro de cada Gárgola. Endurece los golpes de quien lo lleva.", "stats": "+20% daño, -8% vel. de ataque", "icon": preload("res://Art/Items/Crypt/corazon_petreo.png")},
		"tendon_necrotico": {"name": "Tendón", "lore": "Tendón del Ghoul, elástico aun después de muerto. Acelera los movimientos del arma.", "stats": "+22% vel. de ataque, -5% daño", "icon": preload("res://Art/Items/Crypt/tendon_necrotico.png")},
		"glandula_toxica": {"name": "Glándula", "lore": "Glándula de gas del Ciempiés tóxico. Su mezcla corrosiva prende fuego a los objetivos y expone sus puntos débiles.", "stats": "+12% prob. de quemar, +6% prob. crítica", "icon": preload("res://Art/Items/Crypt/glandula_toxica.png")},
		"placa_funeraria": {"name": "Lápida", "lore": "Placa de identificación de un Trooper de la guardia del complejo. Pesa más de lo que parece.", "stats": "+18% daño", "icon": preload("res://Art/Items/Crypt/placa_funeraria.png")},
		"lente_sepulcral": {"name": "Lente", "lore": "Cristalino del Ojo torreta. Enfoca los ataques sobre los puntos débiles del objetivo.", "stats": "+8% daño, +7% prob. crítica", "icon": preload("res://Art/Items/Crypt/lente_sepulcral.png")},
		"panal_cadaverico": {"name": "Panal", "lore": "Trozo de la colmena podrida de la Apicultora muerta. Sus celdas guían los disparos hacia los puntos débiles.", "stats": "+10% prob. crítica, +5% vel. de ataque", "icon": preload("res://Art/Items/Crypt/panal_cadaverico.png")},
		"mandibula_carnivora": {"name": "Mandíbula", "lore": "Mandíbula de una Abeja carnívora. Desgarra la carne en los impactos críticos.", "stats": "+2 daño, +4% prob. crítica", "icon": preload("res://Art/Items/Crypt/mandibula_carnivora.png")},

		"torso_blindado": {
			"name": "Torso Musculoso",
			"lore": "Un torso injertado con tejido muscular denso y placas subdérmicas acorazadas.",
			"stats": "+2 armadura, +20% vida máxima, -6% vel. de movimiento",
			"icon": preload("res://Art/Items/Player/Body/Item2_TorsoBlindado.png")
		},
		"torso_espinado": {
			"name": "Torso Canino",
			"lore": "Estructura espinada salvaje y placas cinéticas que canalizan instintos primordiales.",
			"stats": "+1 armadura, +12% vida máxima, +160 empuje al recibir daño",
			"icon": preload("res://Art/Items/Player/Body/Item3_TorsoEspinado.png")
		},
		"torso_ligero": {
			"name": "Torso Ligero",
			"lore": "Carcasa aerodinámica ultra delgada de fibra de carbono para máxima flexibilidad.",
			"stats": "-15% recarga de dash, +8% vel. de movimiento, -8% vida máxima",
			"icon": preload("res://Art/Items/Player/Body/Item4_TorsoLigero.png")
		},
		"piernas_rodantes": {
			"name": "Piernas Ligeras",
			"lore": "Prótesis cibernéticas dotadas de ruedas de alta aceleración para desplazamiento continuo.",
			"stats": "-12% recarga de dash, +8% vel. de dash, +10% vel. de movimiento",
			"icon": preload("res://Art/Items/Player/Legs/Item2_PiernasRodantes.png")
		},
		"piernas_caninas": {
			"name": "Piernas Caninas",
			"lore": "Extremidades híbridas canino-cibernéticas diseñadas para reflejos feroces.",
			"stats": "+10% vel. de ataque, +6% vel. de movimiento",
			"icon": preload("res://Art/Items/Player/Legs/Item3_PiernasCaninas.png")
		},
		"piernas_bionicas": {
			"name": "Piernas Musculosas",
			"lore": "Extremidades inferiores servo-asistidas con núcleos de potencia muscular.",
			"stats": "+1 armadura, +1 vida por carne recogida, +8% vida máxima, -6% vel. de movimiento",
			"icon": preload("res://Art/Items/Player/Legs/Item4_PiernasBionicas.png")
		},
		"brazo_reforzado": {
			"name": "Brazo Musculoso",
			"lore": "Implante de brazo potenciado con tendones sintéticos de alta presión y fibras densas.",
			"stats": "+1 armadura, +2 daño, -5% vel. de ataque",
			"icon": preload("res://Art/Items/Player/Arms/Item2_BrazoReforzado.png")
		},
		"brazo_ligero": {
			"name": "Brazo Ligero",
			"lore": "Brazo estilizado de fibra de carbono optimizado para movimientos veloces.",
			"stats": "+12% vel. de ataque, +4% vel. de movimiento",
			"icon": preload("res://Art/Items/Player/Arms/Item3_BrazoLigero.png")
		},
		"brazo_armado": {
			"name": "Brazo Canino",
			"lore": "Hojas retráctiles afiladas de titanio integradas que imitan garras salvajes.",
			"stats": "+6% prob. crítica, +12% alcance melee",
			"icon": preload("res://Art/Items/Player/Arms/Item4_BrazoArmado.png")
		},
		"torso_gordo": {
			"name": "Torso Gordo",
			"lore": "Un torso hinchado de grasa y tejido blando que amortigua cualquier golpe, a costa de moverse con dificultad.",
			"stats": "+30% vida máxima, -8% vel. de movimiento",
			"icon": preload("res://Art/Items/Player/Body/Item5_TorsoGordo.png")
		},
		"brazo_gordo": {
			"name": "Brazo Gordo",
			"lore": "Brazo grueso y blando, más útil para encajar golpes que para darlos.",
			"stats": "+1 armadura, +6% vida máxima, -4% vel. de ataque",
			"icon": preload("res://Art/Items/Player/Arms/Item5_BrazoGordo.png")
		},
		"piernas_gordas": {
			"name": "Piernas Gordas",
			"lore": "Piernas voluminosas que almacenan más de lo que gastan. Cada pedazo de carne recogido rinde el doble.",
			"stats": "+2 vida por carne recogida, +10% vida máxima, -8% vel. de movimiento",
			"icon": preload("res://Art/Items/Player/Legs/Item5_PiernasGordas.png")
		},
		"mezcladora": {
			"name": "Licuadora",
			"lore": "Dispositivo para procesar tejidos mutados y obtener fluidos estabilizados.",
			"stats": "+3 daño, -8% vel. de ataque",
			"icon": preload("res://Art/Items/Weapons/Item1_Mezcladora.png")
		},
		"aguijon_mecanico": {
			"name": "Aguijón",
			"lore": "Componente ofensivo que inyecta neurotoxinas desestabilizadoras.",
			"stats": "+10% daño, +4% prob. crítica",
			"icon": preload("res://Art/Items/Weapons/Item2_AguijonMecanico.png")
		},
		"cerebro": {
			"name": "Cerebro",
			"lore": "Lo que queda del cerebro de alguien que ya no lo necesita. Sigue procesando: asiste los algoritmos de disparo del arma.",
			"stats": "+8% prob. crítica, +8% vel. de ataque",
			"icon": preload("res://Art/Items/Weapons/Item3_Cerebro.png")
		},
		"cabeza_de_perro": {
			"name": "Cabeza de Perro",
			"lore": "Cabeza de uno de los perros de Asphodel, reconvertido como el resto. Infunde ferocidad defensiva.",
			"stats": "+15% vel. de ataque, +5% prob. crítica",
			"icon": preload("res://Art/Items/Weapons/Item4_CabezaDePerro.png")
		},
		"pulmones": {
			"name": "Pulmones",
			"lore": "Pulmones que respiraron antes de la reconversión. Optimizan el flujo de oxígeno bajo estrés de combate.",
			"stats": "+18% vel. de ataque",
			"icon": preload("res://Art/Items/Weapons/Item5_Pulmones.png")
		},
		"motocicleta": {
			"name": "Moto",
			"lore": "Micro-motor de combustión adaptado para forzar la potencia del armamento.",
			"stats": "+30% vel. de ataque, -12% daño",
			"icon": preload("res://Art/Items/Weapons/Item6_Motocicleta.png")
		},
		"colmena": {
			"name": "Colmena",
			"lore": "Un enjambre artificial encapsulado capaz de liberar micro-drones defensivos.",
			"stats": "+12% prob. crítica",
			"icon": preload("res://Art/Items/Weapons/Item7_Colmena.png")
		},
		"cabeza_humana": {
			"name": "Cabeza Humana",
			"lore": "Un cerebro intacto suspendido en solución de nutrientes. Todavía recuerda un oficio; optimiza la concentración táctica.",
			"stats": "+7% prob. crítica, +30% daño crítico",
			"icon": preload("res://Art/Items/Weapons/Item8_CabezaHumana.png")
		},
		"sierra_circular": {
			"name": "Sierra",
			"lore": "Un disco de acero dentado de alta velocidad para cortar metal y carne.",
			"stats": "+15% daño, -5% vel. de ataque",
			"icon": preload("res://Art/Items/Weapons/Item9_SierraCircular.png")
		},
		"bateria": {
			"name": "Batería",
			"lore": "Condensador químico altamente inestable. Sobrecarga las balas con descargas eléctricas capaces de paralizar sistemas nerviosos y circuitos por 1 segundo.",
			"stats": "+8% prob. de aturdir, +6% vel. de ataque",
			"icon": preload("res://Art/Items/Weapons/Item10_Bateria.png")
		},
		"gasolina": {
			"name": "Gasolina",
			"lore": "Combustible refinado altamente inflamable. Impregna los disparos para prender fuego a los objetivos durante 3 segundos.",
			"stats": "+15% prob. de quemar, +5% daño",
			"icon": preload("res://Art/Items/Weapons/Item11_Gasolina.png")
		},
		"nitrogeno": {
			"name": "Nitrógeno",
			"lore": "Cápsula criogénica a presión extrema. Congela parcialmente las articulaciones del enemigo al impacto, reduciendo su velocidad a la mitad durante 3 segundos.",
			"stats": "+22% prob. de ralentizar, +4% prob. crítica",
			"icon": preload("res://Art/Items/Weapons/Item12_Nitrogeno.png")
		}
	},
	"npcs": {
		"ygor": {
			"name": "Ygor",
			"lore": "Ex cirujano de Asphodel Laboratories que sobrevivió escondido en un taller clandestino. Vende prótesis y órganos porque es lo único que sabe hacer, y no discute de dónde salen. Dice conocer más de lo que cuenta.",
			"stats": "Rol: Mercader de prótesis y órganos",
			"icon": preload("res://Art/Codex/ygor_codex_icon.tres")
		},
		"victoria": {
			"name": "Victoria",
			"lore": "Científica de Asphodel Laboratories que desobedeció a la empresa y liberó a Lázaro para devolverle el bienestar a la humanidad. No puede enviar un ejército: despierta una unidad por vez y, cuando cae, recupera lo que puede de su núcleo. Desde el laboratorio opera O.M.N.I.A. y convierte lo que traes de cada run en mejoras permanentes. Sabe cómo se fabricó a Prometeo.",
			"stats": "Rol: Científica / O.M.N.I.A. / Entrenamiento",
			"icon": preload("res://Art/Codex/victoria_codex_icon.tres")
		}
	},
	"levels": {
		"distrito_1": {
			"name": "Zona 1: Distrito Asphodel",
			"lore": "La fachada de Asphodel Laboratories: una ciudad corporativa donde empezó la invasión. Los Reconvertidos siguen haciendo sus oficios, ahora al servicio de la doctrina.",
			"stats": "Rango de peligro: Bajo-Medio | Amenazas: Perros Mecánicos, Carpenters, Deliverys, Mechas, Robo-Abejas, Apicultora | Jefe: Centinela Génesis",
			"icon": preload("res://Art/Codex/zona1_codex_icon.png")
		},
		"distrito_2": {
			"name": "Zona 2: La Cripta",
			"lore": "Galerías bajo el complejo donde se produce a los Reconvertidos: aquí las personas se convierten en piezas. Pocos exploradores vuelven con el mismo aspecto con el que entraron.",
			"stats": "Rango de peligro: Alto | Amenazas: Ghouls, Gárgolas, Ciempiés tóxicos, Troopers, Ojos torreta, Campanero de Réquiem, Apicultora muerta, Abejas carnívoras, Kamikazes, Tiradores que huyen, Escuderos | Jefe: El Primogénito",
			"icon": preload("res://Art/Codex/zona2_codex_icon_cripta.png")
		},
		"distrito_3": {
			"name": "Zona 3: El Núcleo",
			"lore": "El corazón del complejo, invadido por raíces que laten como venas. Las criptas archivan los veredictos de Prometeo, y aquí es donde espera.",
			"stats": "Rango de peligro: Extremo | Amenazas: Kamikazes, Tiradores que huyen, Escuderos, Brazos errantes, Torsos huecos, Ecos de Lázaro | Jefe: Prometeo",
			"icon": preload("res://Art/Codex/zona3_codex_icon.png")
		}
	}
}

static func get_category_for_id(entry_id: String) -> String:
	for cat in DATA.keys():
		if DATA[cat].has(entry_id):
			return cat
	return ""
