## 2026-12-19 (Narrativa y zona 3)
- Colisiones de la zona 3 revisadas en las 16 salas con una prueba de física real (la cápsula del jugador recorriendo cada sala): (1) había casillas de piso con colisión cuadrada completa e invisible (una banda a lo largo de la pared sur de cada sala y bloques sueltos junto a las paredes): ahora son piso caminable; (2) las esquinas internas bloqueaban la casilla entera aunque el dibujo solo marca un cuarto: ahora la colisión es solo ese cuarto y todas las esquinas colisionan; (3) en 11 de las 16 salas no se podía llegar a la puerta porque la franja del borde quedaba delante: se abrió una garganta frente a cada puerta y se cerró el bolsillo de detrás para no salir al vacío; (4) en la sala 6 un pilar dejaba dos pasillos de media altura que no se podían cruzar y dejaba una cámara sellada con un punto de aparición adentro: el pilar es más chico y la cámara se comunica; (5) bloques de pared invisibles sobre piso visible en la sala 1 y la sala del jefe de prueba. Resultado: todas las puertas alcanzables, sin fugas y sin zonas selladas.
- Narrativa diegética (propuesta aprobada): Ygor tiene un submenú de preguntas (Asphodel, de dónde sale su mercancía, Prometeo) y, tras preguntarlas, revela que conoció a la unidad 000. Victoria ahora conversa con opciones (quién es, por qué sigues despertando, protocolos, Prometeo, consejos). Qué es Prometeo queda abierto a propósito.
- Cada muerte cuenta una unidad caída (se guarda en la partida): la pantalla de muerte dice "UNIDAD 00N CAÍDA · VICTORIA PREPARA LA UNIDAD 00N+1".
- Códice reescrito con el canon: Ygor, Victoria, las tres zonas y las piezas que eran restos de personas (Cerebro, Cabeza de Perro, Pulmones, Cabeza Humana).
- Música de Prometeo (nueva, ya en el juego): fase 1 "Doctrine of Cold Fire" (Re frigio dominante, 98 BPM) y fase 2 "Requiem for Prometheus" (La menor, 148 BPM, un compás en 3/4) reemplazan a Prometeo_Fase1/2.mp3. Fase 2 con riff nuevo, trompetas, cornos, trombones y más voces; en ambas se enfrentan el motivo de Lázaro y su espejo (el de Prometeo). Los MIDI para Sonar y las versiones sin recorte están en Audio/Music/Prometeo_borrador.
- Galería › Bocetos: ya tiene los primeros artes del Turco (boceto de Lázaro, Lázaro tras los barrotes, boceto y arte promocional de la Franken-Gun), con permiso suyo. Se desbloquean con misiones: derrotar N enemigos, caer N veces o derrotar N de un enemigo en particular (el contador de bajas por enemigo se guarda en gallery.json). Mientras están bloqueados muestran la misión y el avance ("Derrota a 50 enemigos · 10 / 50") y al cumplirla sale un cartel "BOCETO DESBLOQUEADO". Para sumar uno basta poner la imagen en Art/Galeria y una línea en GalleryData.SKETCHES (p. ej. "mision:kills:follower:50" = 50 Perros Mecánicos).
- Galería › Bocetos, segunda tanda: 20 láminas nuevas de concept art (Carpenter, Mecha, Delivery, Robo-Abeja, Apicultora, Kamikaze, Centinela Génesis, Apicultora muerta, Ojo torreta, Trooper y su rediseño, cofres, hacha, sinergias Roadkill y Mente Colmena, stickers, arte promocional y un chiste final). Misiones nuevas: bajas por enemigo, abrir 10 cofres (normal, de pago y de evento), 100 bajas con el hacha, activar una sinergia o bajas totales (100 a 1000). El hacha se cuenta marcando qué arma cuerpo a cuerpo dio el último golpe (hasta 2 s antes de la muerte).
- El Escuadrón de la muerte pasa a llamarse Trooper y estrena los sprites nuevos del Turco (reposo, caminata de 8 cuadros y pose de ataque en las tres direcciones). No tiene animación de muerte propia todavía: al caer se desvanece. Su texto del Códice ya describe el diseño nuevo.
- Códice de enemigos revisado contra los valores reales: la zona 1 tenía las vidas de antes de bajarlas (Perro Mecánico 48, Carpenter 32, Mecha 144, Delivery 40, Robo-Abeja 28, Apicultora 64), el daño del Perro (7), la cadencia del Carpenter (1,7 s) y la invocación de la Apicultora (cada ~5 s). La Cripta, el Núcleo y los jefes ya coincidían.
- Galería › Bocetos suma The Bride (se desbloquea al activar la sinergia).
- Las puertas de las salas de la zona 3 (Salas 2–14 y la sala del jefe) estaban sobre el piso; ahora quedan pegadas al borde del piso en la pared que indica su orientación (0° izquierda, 90° arriba, 180° derecha, −90° abajo). Las salas 1 y 15 (Ygor) ya estaban bien y no se tocaron.

## 2026-12-17 (Feedback del grupo, 1ª tanda)

- **Error de retroceso:** `main_weapon.gd` ya no llama a `get_meta("recoil_tween", null)` (daba error en consola); ahora se consulta con `has_meta`.
- **Flecha guía:** ya no se dibuja encima del inventario ni de los menús (se oculta con el juego en pausa).
- **Aviso del inventario:** el cartel de la primera partida ahora dice "Toca I o TAB para abrir el inventario…" (lee las teclas reales; con mando dice Y).
- **Globito del inventario:** se quitaron las estadísticas del globito; queda solo la leyenda, porque los stats ya están en el panel.
- **O.M.N.I.A., pestaña Sinergias:** el detalle ahora tiene scroll y no se corta abajo. Las sinergias descubiertas son clicables y abren una ficha con la descripción completa, el arma base y los componentes (`synergy_detail_popup.gd`).
- **Guardar desde la pausa:** el menú de opciones aclara que se guarda el progreso permanente (chatarra, mejoras, códice) y que la run en curso no se retoma, por eso "Continuar" vuelve al laboratorio.
- **Nomenclatura:** "Lázaro Corp." se reemplazó por "Asphodel Laboratories" en los textos del códice.
- **Tienda de Ygor:** hay ofertas (un holograma al azar con 20, 30 o 40 % de descuento, con el precio anterior tachado en la etiqueta) y Ygor ahora tiene diálogo con opciones: "Ver otros productos" (reroll de la mercadería, cuesta 8 de carne y sube 8 por cada uso en la sala), "¿Cómo funcionan las máquinas?" y "Despedirme".
- **Máquinas de Ygor (nerf):** la de vida cuesta 12 + 6 por uso (antes 8 + 4) y cura 20 % que baja 2 puntos por uso hasta un mínimo de 10 % (antes 30 % fijo); la de azar cuesta 8 + 3 (antes 6 + 2), cura 10 % (antes 15 %) y es más probable que no pase nada.
- **Sistema de diálogo con opciones:** nuevo `dialogue_runner.gd` (árbol de nodos con líneas, opciones con nota/costo, callbacks, selección con mouse, W/S, números y E, pausa el juego mientras dura). Base para Ygor, Victoria y las salas narrativas.
- **Protocolos nuevos (O.M.N.I.A.):** **Arma Auxiliar** (800 de chatarra: un cañón flotante que dispara solo al enemigo más cercano con el 40 % del daño de tu arma principal; es la versión viable de un tercer arma, sin slot nuevo), **Impulso Cinético** (650: tras un dash, +50 % de daño durante 2 s) y **Cosecha Macabra** (600: cada 8 bajas dan 3 de carne). Tienen ficha animada en O.M.N.I.A., estado en el HUD y resumen en la pantalla de fin de run. De paso se arregló el texto de estado de Sobrecarga, que mostraba mal el formato por el "%".
- **Historia:** propuesta de narrativa y worldbuilding para votar en el grupo (documento en Claude Docs: "FRANKEN-GUN — Propuesta de historia y narrativa diegética").
- **Experimentos (nueva pestaña en Opciones):** sección de funciones en fase de prueba, apagadas por defecto y activables desde el menú principal o desde la pausa (como "Experimentos" de Minecraft). Primer experimento: **Compañeros**, tres bichos hechos solo con formas geométricas (escarabajo, polilla y araña, `companion_bug.gd` + `companion_manager.gd`) que orbitan a Lázaro en las salas de combate y se lanzan a morder (3 de daño cada 0,7 s) a los enemigos a menos de 170 px. Se agregó la sección `experimentos` en `game_settings.gd`; la barra de pestañas se achicó para que entren siete.
- **Heladera de Ygor (tienda con 3 niveles):** propuesta de Marcos. En cada tienda, junto a Ygor, hay una heladera (`ygor_fridge.gd`, dibujada con formas; Ygor la crea sola) a la que le das carne de a una con E (mantén E para darle más rápido). A las 12 carnes en total la tienda pasa a nivel 2 y a las 30 a nivel 3, y el nivel dura toda la partida (se guarda con los usos de las máquinas). Nivel 2: +2 pedestales con objetos de calidad media o mejor y siempre una oferta del 30-40 %. Nivel 3: otros +2 pedestales (uno es un regalo gratis de Ygor, un objeto de calidad media o fuerte que no tengas) y dos ofertas del 40-50 %. Los pedestales nuevos aparecen al instante; los que ya estaban mejoran al entrar a la siguiente tienda. Los lugares se buscan solos en el piso libre (sin tocar las escenas). Ygor comenta cada subida y tiene una opción de diálogo para explicarla. Todavía no se agranda la sala: usa el espacio libre del piso.
- **Querubín (zona 3):** enemigo volador nuevo, un ojo con alas y halo dibujado con formas (`enemy_cherub.gd`, `cherub_art.gd`, `Scenes/Enemies/Crypt/CryptCherub.tscn`). Vuela por encima de los vacíos (solo lo frenan las paredes), orbita a Lázaro a ~230 px y, tras abrir las alas 0,6 s con tres líneas de aviso, dispara un abanico de tres balas. 46 de vida, 12 de daño por bala. Aparece desde la sala 3 de la cripta (peso 1,3, máximo 2 a la vez). Todavía no tiene entrada en el bestiario.

## 2026-12-13 (Huecos del Núcleo)

- **Huecos en L de la zona 3:** los agujeros de 2x2 celdas se dibujaban corridos medio tile hacia arriba y a la izquierda (Godot centra los tiles de 2x2 en la celda de origen), así que quedaban dos tiras negras en forma de L sin el borde de piso. Se corrigió en el tileset (`Tile_set_Area3_Onirico.tres`, tile del agujero (6,0)): se compensó el origen de la textura en (-8, -8) y la colisión se movió igual, así que el agujero queda cubriendo sus 4 celdas con el borde puesto y bloquea exactamente donde se ve. Vale para las 29 salas con agujeros (Level3_Room1 a 14, la sala del jefe y la 3).

## 2026-12-13 (Usabilidad)

- **Avisos de NUEVO:** lo que se descubre jugando queda marcado con un cartel dorado NUEVO en su ficha del Códice (bestiario, armamento, ítems, NPCs y zonas); se apaga al mirarlo un momento o abrir su ficha. Las categorías y la pestaña del Códice muestran cuántas hay sin ver, por ejemplo `CÓDICE (+3)`. El Códice abre en la categoría con lo último descubierto (si no, en la última que miraste) y el aviso de descubrimiento dice dónde buscarlo. Se guarda en la partida (`codex_new`); las partidas viejas arrancan sin nada marcado. `game_data.gd`, `codex_kit.gd`, páginas `codex_*.gd`, `inventory_ui.gd`, `codex_toast.gd`.
- **Rocola:** las canciones nuevas se marcan (`¡NUEVA!`, `GALERÍA (+N)` en OMNIA) y la rocola abre en una de ellas; el cartel «Ahora suena» dice `PISTA NUEVA` la primera vez. `gallery_data.gd` (guarda `nuevas` en gallery.json), `gallery_jukebox.gd`, `now_playing_popup.gd`, `omnia_menu.gd`.
- **Por qué no se puede comprar:** en OMNIA el botón sin chatarra se puede apretar: suena el rechazo, el botón da un golpecito y el aviso «Te faltan N de chatarra» parpadea en rojo. Las máquinas de Ygor muestran «Te faltan N carne» o «Mochila vacía» sobre la máquina. `omnia_menu.gd`, `ygor_machine.gd`.
- **Accesibilidad:** nueva opción **Reducir destellos** (baja al 25 % los destellos de pantalla completa y deja fijas las luces parpadeantes), **Contraste de proyectiles enemigos** (aro claro con borde oscuro, `projectile_contrast.gd`) y deslizador **Intensidad de la sacudida** en Efectos (0–100 %). `game_settings.gd`, `options_screen.gd`, `player.gd`, `main_menu.gd`, `boss_phase_banner.gd`, `enemy_shooter_projectile.gd`, `crypt_projectile.gd`.
- **Controles:** pestaña **Controles** en Opciones para cambiar las teclas de movimiento, dash e inventario (clic en la tecla y presionar la nueva; Esc cancela; si la tecla ya la usa otra acción se intercambian; Restablecer vuelve a las de siempre). E (interactuar) y Esc (pausa) no se pueden cambiar. Se guarda en `user://controles.cfg` y los carteles del juego (tutorial, HUD, teclas dibujadas) muestran la tecla elegida. `key_bindings.gd` (nuevo), `input_mode.gd`, `options_screen.gd`, `tutorial_input_icon.gd`, `ui_style.gd`.
- **Resumen de la run:** la pantalla de muerte/victoria suma las armas con las que jugaste y cuántas sinergias activaste (con sus nombres). `run_end_screen.gd`, `game_data.gd` (`run_synergies`), `synergy_manager.gd`.

## 2026-12-12 (Arreglos tras una run completa)

- **Escudero:** ya no dibuja el semicírculo azul. El sprite gira con el escudo (mira hacia donde apunta, no hacia donde camina), así el propio escudo del arte avisa qué lado está cubierto; al bloquear un golpe el sprite destella. Sigue siendo vulnerable solo por la espalda y tarda en darse vuelta (`shield_turn_rate`). `enemy_shielder.gd`.
- **Bestiario del Códice:** la vitrina de datos acompaña el scroll de la lista (antes se quedaba arriba y no se podían leer los enemigos de abajo). `codex_bestiary.gd`.
- **Zonas del Códice:** la zona 3 muestra una imagen del Núcleo con el tileset actual (`Art/Codex/zona3_codex_icon.png`) y sus enemigos (Kamikaze, Tirador que huye, Escudero, Brazo errante, Torso hueco y Eco de Lázaro, más Prometeo); la Cripta suma Kamikaze, Tirador y Escudero. Las caras de amenazas pasan a una segunda fila cuando son más de 7. `codex_zones.gd`.
- **Máquinas de Ygor:** el precio que sube se guarda toda la partida (`GameData.ygor_machine_uses`, se reinicia al empezar una run), así que al entrar a otra tienda la máquina de vida sigue cara; la de la suerte ahora también sube +2 por tirada (6, 8, 10…) y, si ya dio sus 2 premios, sigue agotada en las tiendas siguientes. La recicladora paga la mitad y según la pieza: tier 1/2/3 = 3/5/8 carne (cuerpo) o 4/7/10 (arma); la Mandíbula carnívora da solo 2. `ygor_machine.gd`, `game_data.gd`.
- **Sinergias unidas en una sola pestaña:** la pestaña SINERGIAS de afuera del Códice ahora tiene dos subpestañas, INVESTIGAR (siluetas y pistas, como antes) y DESCUBIERTAS (las tarjetas del Códice de las sinergias ya armadas). Se quitó SINERGIAS de adentro del Códice. Lo ya descubierto deja de aparecer en INVESTIGAR. `synergy_hub.gd` (nuevo), `inventory_ui.gd/.tscn`, `codex_browser.gd`.
- **Armamento del Códice:** clic en un arma desbloqueada abre su ficha completa (arma en grande, descripción, stats y las tarjetas de todas sus sinergias; las no descubiertas siguen ocultas). Ventana reutilizable `CodexDetail` (`codex_detail.gd`): cierra con Esc / B, el botón o clic afuera. `codex_armory.gd`.
- **Items del Códice:** clic en una pieza abre su ficha con las sinergias donde se usa, solo las que ya compraste o descubriste (de las demás solo dice cuántas faltan). `codex_items.gd`.
- **NPCs del Códice:** ahora son dos divisiones, PERSONAJES (Lázaro, con animación y estadísticas base de PlayerStats) y NPCS (Ygor, Victoria). Cada uno es solo el sprite grande con el nombre; la info sale en una ventana al hacer clic. Los NPCs sin conocer quedan en silueta. El texto de Lázaro es provisorio. `codex_npcs.gd`, `codex_anim.gd`.
- **O.M.N.I.A. más explicativo y llamativo (ESTRUCTURA, RECURSOS y PROTOCOLOS):** el detalle de cada mejora o protocolo ahora muestra un escenario animado donde Lázaro demuestra qué hace (vida máxima que sube con "+2 HP", correr con estelas, escudo que reduce el golpe, balas más fuertes o más rápidas, mira con predicción y crítico, chatarra y carne que vuelan hacia él, anillo de imanes, radar de élites, y una animación propia por cada protocolo). Cada mejora tiene su color. En la lista, los íconos pasan a miniaturas con Lázaro, un brillo del color de la mejora y el ícono como insignia (protocolos: insignia grande con el color). `omnia_showcase.gd` (nuevo), `omnia_menu.gd`.
- **Fix de scroll del bestiario:** la vitrina leía una posición vieja al hacer scroll y no acompañaba; ahora suma posiciones locales. `codex_bestiary.gd`.
- **Fix:** variable local `roll` renombrada a `pick` en `EnemyDrops._pick_weighted` (chocaba con la función `roll`).

## 2026-12-11 (Galería con rocola y cartel "Ahora suena")

- **Nueva pestaña GALERÍA en OMNIA con diseño de rocola** (`Scripts/UI/gallery_jukebox.gd`, `omnia_menu.gd`): sub-pestañas MÚSICA y BOCETOS, discos con portada que se pasan con izquierda/derecha (o la rueda y el clic), disco de vinilo que sale y gira al reproducir, fondo desenfocado con la portada, selector rápido por zona (Menú y Lab, Zona 1, 2 y 3), barra de tiempo y botones anterior / reproducir / siguiente. Al terminar una pista pasa sola a la siguiente desbloqueada. Las pistas bloqueadas se ven como disco con candado, sin revelar nombre ni descripción.
- **15 pistas con los nombres reales** (`GalleryData.TRACKS`): Main Menu Theme, Laboratorio Asphodel, Scrap and Ash, Fields of Asphodel, Shadow Barter (Ygor Theme), Genesis Sentinel (jefe 1 fase 1), Fury (jefe 1 fase 2, `BossFight2.ogg`), Requiem for Lazaro, Hollow Bells, What Crawl Belows (jefe 2 fase 1), The Crypt Awakens (jefe 2 fase 2), The Core Still Beats, "El Núcleo B" (nombre provisorio) y Prometeo fases 1 y 2.
- **Portadas por zona** en `Art/Galeria/`: `cover_menu.png` usa el arte del Turco (Lázaro con la X roja y el cierre) para el menú y el laboratorio; `cover_zona1/2/3.png` están armadas con capturas del juego, el logo, el nombre de la zona y un borde del color de cada zona.
- **Cartel "Ahora suena"** (`Scripts/UI/now_playing_popup.gd`), al estilo de Minecraft: aparece abajo a la izquierda con la portada, el título y la zona. Se activa en Opciones > Audio > "Cartel de canción": Desactivado, Aparece y se va (5 s, por defecto) o Fijo mientras suena. Avisa al cambiar de zona, al empezar una música de jefe y al reproducir desde la galería (`SceneTransition.track_started` / `track_stopped`).
- **Arreglo en OMNIA:** la animación de entrada movía `position.y` antes del primer layout y dejaba la ventana más alta que la pantalla (el pie quedaba fuera de vista). Ahora se desplazan los dos bordes a la vez (`_set_window_shift`).
- **Desbloqueo al escucharlas en una partida:** `SceneTransition` revisa cada 1 s qué músicas están sonando (los 5 reproductores del juego y cualquier `AudioStreamPlayer` de la sala actual, incluidas las músicas de jefe) y las registra con `GalleryData.hear()`. Guardado **global** en `user://gallery.json`, separado de los slots (no se pierde al borrar una partida). La build de evento (`event_demo_active`) no lo guarda.
- **Reproductor integrado:** doble clic o botón REPRODUCIR / DETENER. Pausa la música del juego mientras suena la pista, sigue sonando al cambiar de pestaña y se corta al cerrar OMNIA (`play_gallery_track`, `stop_gallery_track`).
- **Bocetos y concept art:** la sección existe pero está vacía. Para sumar uno: copiar la imagen a `res://Art/Galeria/` y agregar una línea en `GalleryData.SKETCHES` (`id`, `name`, `desc`, `path`, `unlock`: `"siempre"`, `"zona:N"` o `"codex:categoría:id"`). Las fichas desbloqueadas muestran la imagen grande en el detalle.
- Nuevo ícono `Art/Ui/svg/icon_music.svg`. Las partidas existentes tienen que volver a escuchar cada pista para desbloquearla.

## 2026-12-11 (Rebalanceo de drops de enemigos)

- **Antes:** cada enemigo soltaba como máximo 1 pieza con una chance fija (el Carpenter 90 %, el Perro Mecánico 5 %) sacada de una lista corta, por eso en el Área 1 casi solo caían Sierra y piezas musculosas. La Mandíbula no se podía conseguir (solo la soltaba la abeja carnívora, que al ser invocada no dropea).
- **Ahora `Scripts/Enemies/enemy_drops.gd` define para cada enemigo una tabla de afinidad** (firma x3, fuerte x2, relacionada x1, comodín x0,5) alineada con su diseño: el Perro Mecánico suelta Cabeza de Perro y piezas caninas, la Apicultora Colmena y Cerebro, el Ciempiés Glándula y Mandíbula, etc. Todos los ítems tienen al menos una fuente en cada zona donde corresponde.
- **Tiradas independientes por ítem** (hasta 2 por muerte, 3 en élites). Cada enemigo tiene un "presupuesto" de ítems esperados por muerte (Perro Mecánico 0,30; Carpenter 0,45; Mecha 0,80; Apicultora muerta 0,70…) que se reparte entre su tabla según la utilidad del ítem en la zona: **tier** del ítem (básico / medio / fuerte) contra la zona y la sala (los básicos pesan más al inicio y los fuertes hacia las salas 8–10), con tope de 12 % por ítem. Zona 1: x1,0 · Cripta: x0,62 · Núcleo: x0,8. Los élites rinden x1,8 y la mejora "Recuperación de restos" sube las chances.
- **Jefes:** 1 ítem garantizado de la zona (con peso extra a los ítems de la zona nueva) + chance de un 2º (35 % / 50 % / 60 % según la zona), en vez de 1 ítem cualquiera de los 25.
- **Piezas por sala (valor esperado):** Zona 1 ≈ 1,2 en la sala 1 hasta ≈ 9,5 en la 10 (antes ≈ 0,2 a 9); Cripta ≈ 2,5–6,9 (antes ≈ 1,8–4,7); Núcleo ≈ 4,7–10. El reparto por ítem en cada zona es parejo (ningún ítem pasa de ≈ 10 % del total).
- `item_drop_chance` de las escenas ya no define la chance: solo funciona como interruptor (0 = el enemigo no suelta ítems, como las abejas invocadas). `enemy_base.gd`: `_attempt_drops()` usa `_roll_items()` / `_roll_boss_items()` y reparte varios ítems en abanico.
- Códice: las líneas "Suelta:" de cada enemigo se actualizaron con las tablas nuevas (la abeja carnívora figura sin botín).

## 2026-12-10 (Núcleo B, segundo tema de la zona 3)

- **`Audio/Music/Nucleo_B.mp3` (MP3 a 320 kbps, 80 BPM, Sol menor dórico, 48 compases, 143,3 s, -14,0 LUFS, pico -1,3 dBFS):** variación más lenta y oscura de Núcleo A con el mismo motivo de Lázaro (una cuarta arriba) y su espejo en el cello. Un latido de corazón (bombo grave + tom) abre el tema y crece en la intro, hay una sección tensa con La b frigio, un compas de 3/4 en el 32 ("el corazón se salta un latido"), un clímax con piano arpegiado y cello en octava, y un respiro final. Instrumentos del Núcleo (Cinematic Vast, Cello, Female Ooh, Shadow Soft, Brute Bass, Dark Grand); stems por pista desde Sonar (proyecto `Nucleo B.cwp`) y mezcla/mastering afuera. El redoble del compás 8 se repite al final para que el loop entre al compás 9 con empuje.
- **Zona 3 con dos temas al azar:** `scene_transition.gd` ahora tiene `_zone3_tracks` (Nucleo_A y Nucleo_B); al entrar al Núcleo suena uno al azar con el mismo trim de volumen. Cada tema loopea con su propio `loop_offset` (A: 20,0 s; B: 24,0 s, más 1105 muestras de retardo del codificador).
- Boceto MIDI en `Audio/Music/Bocetos_MIDI/Nucleo_B_boceto.mid`.

## 2026-12-10 (Música del jefe Prometeo, fases 1 y 2)

- **`Audio/Music/Prometeo_Fase1.mp3` (100 BPM, Re menor con aire frigio dominante en La, 4/4, 134,4 s, -14,0 LUFS):** riff pesado con pedal en Re (Re m–Si b–Fa–Do) y remates cromáticos en Mi b, sección frigia dominante A–Bb–A–Gm con el cello al frente, el motivo de Lázaro con su "reflejo oscuro" (Si b) y un breakdown. Inspirado en Doctrina Egoísta (Dragon Ball Super). El loop vuelve al compás 5 (`loop_offset` 9,625 s, ya en el `.import`).
- **`Audio/Music/Prometeo_Fase2.mp3` (118 BPM, La menor, cadencia Am–F–Dm–E, 126,1 s, -14,0 LUFS):** bajo en corcheas rápidas sobre pedal en La, el motivo transpuesto en cada vuelta, breakdown frigio dominante en Mi, doble bombo en el clímax y dos pasajes breves en 3/4. Inspirado en God of the Dead (Hades). Loop al compás 3 (`loop_offset` 4,093 s).
- Instrumentos del Núcleo (Cello, Female Ooh, Shadow Soft, Brute Bass saturado afuera para el aire metalero, Dark Grand y Cinematic Vast); stems por pista desde Sonar, mezcla y mastering afuera. Bocetos MIDI nuevos en `Audio/Music/Bocetos_MIDI/Prometeo_Fase{1,2}_v2_boceto.mid` (los de 144/192 BPM quedan como referencia).
- **Cableado:** `Level3_Room4BossFight` y `Level3_BossPrometeo_Prueba` reproducen la fase 1 en `Boss_Fight_Music` (antes Boss2_Fase2.ogg) y el boss tiene `phase_two_music` = fase 2; `phase_three_music` queda vacío, así que en la tercera fase de combate sigue sonando el tema 2.

## 2026-12-10 (Hollow Bells, segundo tema de la Cripta)

- **`Audio/Music/Cripta_B_HollowBells.mp3` (MP3 a 320 kbps, 84 BPM, 48 compases, 142,9 s):** armado en Cakewalk Sonar con campanas tubulares, cello, coro, pad suave y percusión a partir del boceto MIDI; el motivo de las campanas arranca solo, el cello entra en el compás 9 y el coro en el 25. La mezcla se hizo fuera de Sonar (el export de mezcla completa salía mudo) sumando los stems por pista con reverb suave y fundido final de 5 s; la percusión (bombo grave y clave, canal 10 del MIDI) se sintetizó desde el mismo MIDI porque la pista de Sonar salió casi muda. Masterizado a -13,9 LUFS integrados, pico real -1,9 dBTP.
- **Zona 2 con dos temas al azar:** `scene_transition.gd` tiene `_zone2_tracks` (Cripta_A y Hollow Bells); al entrar a la Cripta suena uno al azar con el mismo ajuste de volumen/filtro de combate (`_music_trim_db` -0,9). El tema vuelve al compás 1 al terminar el fundido.

## 2026-12-09 (Tileset onírico en el Área 3)

- **Las 16 salas `Level3_*` (1–4, jefe, Prometeo de prueba, tienda y las generadas 5–14) usan el tileset nuevo de Lucas** (`Art/Tileset/Tile_set_Area3_Onirico.tres`, atlas en `Art/Tileset/Area 3/Onirico/`). Mismas celdas y mismas proporciones que antes; solo cambia el tileset. Piso = cara de 2x2 según la paridad de la celda; agujero = tile circular de 32x32 con colisión solo para cuerpos (las balas pasan); vacío = celda sin arte con colisión completa (reemplaza las paredes); obstáculos = esfera.
- **Bordes goteados con colisión en las 4 direcciones y esquinas** (15 combinaciones x 4 paridades, fila 4 en adelante del atlas, derivados del goteo de la isla de Lucas): reemplazan a los bordes del piso viejo y frenan a jugador y enemigos sin frenar balas. Todo borde expuesto lleva colisión en su mitad exterior (antes, junto a paredes sin colisión se podía caminar hasta el vacío), y hay 16 piezas de **esquina interior** (4 esquinas x 4 paridades, filas 10-12 del atlas) que cierran la banda oscura donde el borde cambia de dirección; sin ellas esos puntos se veían planos.
- **Caminos que no conectaban las islas (salas 5, 6, 7, 9, 11, 13 y 14):** en el tileset viejo los pasillos seguían por celdas de pared sin colisión (se caminaba por ahí aunque no hubiera piso). Al quitar esas paredes quedaban pasillos que terminaban en el vacío. El conversor ahora vuelve piso esas celdas (el camino más corto, del ancho del pasillo) para unir las islas: +4 u +8 celdas por sala.
- **Obstáculos con lógica:** cada obstáculo viejo pasó a una o dos esferas separadas (más espacio libre), no una por celda. Las salas generadas 5–14 ahora tienen 1–2 agujeros 2x2 cada una, lejos de spawns, puerta y obstáculos. Los agujeros chicos de las salas hechas a mano se agrandaron a 2x2 y se quitaron islitas de piso de menos de 6 celdas.
- **Conversión repetible:** `Tools/level3_tileset_convert.gd` (`load("res://Tools/level3_tileset_convert.gd").run()`) parte de las escenas originales de git y solo reescribe el tileset y los datos de las 3 capas. `Tools/room_gen` sigue generando con el tileset viejo: si se regeneran las salas 5–15 hay que volver a pasar el conversor.

## 2026-11-17 (Puntos sueltos en el fondo negro del Área 3)

- **Tema de la zona 3, "The Core Still Beats" (`Audio/Music/Nucleo_A.mp3`, MP3 a 320 kbps porque en .ogg se oía peor):** armado en Cakewalk Sonar con 7 pistas de instrumento (percusión Cinematic Vast, Cello Section, coro Female Ooh, susurro Virtual Vox, pad Shadow Soft, bajo Brute Bass y piano Dark Grand) a 96 BPM, a partir del boceto MIDI. Masterizado a -14,0 LUFS integrados, pico real -1,8 dBTP, 64 compases (160 s). El export de Sonar llegaba cortado 0,35 s antes del final, así que el final queda con un fundido corto; si se quiere un loop perfecto hay que exportar hasta el compás 66. `scene_transition.gd` tiene un `level3_music` nuevo: suena en las salas `Level3_Room*` con el mismo ajuste de volumen/filtro de combate que la Cripta (`_music_trim_db` -0,9), vuelve al compás 9 (`NUCLEO_LOOP_OFFSET` = 20,0 s + 1105 muestras de retardo del codificador MP3, que Godot no descuenta) y se corta al salir de la zona. Si el archivo no está, la zona queda en silencio como antes. El 7/8 del compás 44 suena como compases de 4/4 en el audio, no está en el mapa de compases de Sonar.
- **Bocetos MIDI de la música de las zonas 2 y 3 (`Audio/Music/Bocetos_MIDI/`):** `Nucleo_A_boceto.mid` (The Core Still Beats, 96 BPM, 64 compases, con las tres rarezas: 7/8 en el 44, corte de medio compás en el 32 y tritono arriba en 47-48), `Cripta_B_HollowBells_boceto.mid` (84 BPM, 48 compases, más suave que Cripta_A), `Prometeo_Fase1_boceto.mid` (144 BPM), `Prometeo_Fase2_boceto.mid` (192 BPM, con la intro de 2 compases + 2 negras y el motivo subiendo un tono por vuelta) y `Motivo_Lazaro_y_espejo.mid` (el motivo del menú, su espejo y los dos juntos). Son solo bocetos para Cakewalk: el juego no reproduce MIDI, los temas finales siguen siendo `.ogg` en `Audio/Music/`.
- **Proyectiles de Prometeo (`prometeo_projectile.gd`):** el padre (`enemy_shooter_projectile.gd`) ahora trae `homing_turn_rate` y persecución propia, lo que daba un error de parseo (variable repetida) y el script no cargaba. Se quitó la variable repetida y la llamada doble a `_steer_towards_target`; la persecución de las abejas de la colmena se comporta igual que antes.
- **Luces del Área 3 más fuertes:** los `Glow_decor` iluminaban poco. En `glow_decor.gd` sube la energía de cada `kind` (vaina 0,9 a 1,6; coral 0,72 a 1,35; coral chico 0,55 a 1,1; luces solas 0,55–0,75 a 1,1–1,4) y el radio un 20 % aprox. (vaina 2,2 a 2,7). Como el valor sale del `kind`, vale para todas las salas sin tocarlas; el ambiente del `CanvasModulate` no cambió.
- **Cuadrícula de puntos rojos en el vacío de las salas `Level3_*`:** el tile `Walls (1,1)` del atlas de Cursed Land (`CursedLand_Atlas.png`) se usa unas 2.600 veces como relleno con colisión del vacío, pero tenía 2 píxeles sueltos (`#4e0f12`) en la esquina inferior derecha, que se repetían cada 32 px y formaban una rejilla de puntos sobre el fondo negro. El tile gemelo `(19,12)` tenía los mismos 2 píxeles. Se borraron los 4 píxeles del atlas, así que ambos tiles quedan vacíos y conservan su colisión. No se tocó ninguna sala ni el fondo animado.

## 2026-11-17 (Iluminación del Área 3 y arreglo de pedestales por zona)

- **Iluminación del Área 3 (Tierra Maldita):** como en las zonas 1 y 2, cada sala `Level3_*` (menos la de prueba de Prometeo, que ya tenía la suya) trae un `CanvasModulate` oscuro violáceo (0,24 / 0,17 / 0,25) y un nodo `Iluminacion` con luces sin colisión. Las luces son naranja ámbar (vainas amarillas) y rosa salmón (corales), que resaltan sobre el ambiente frío y los tonos rojizos del tileset.
- **Nodo `Glow_decor` (`Scenes/World/Glow_decor.tscn`, `Scripts/World/glow_decor.gd`):** sprite del atlas de Cursed Land + `PointLight2D` con la máscara de las velas, sin cuerpo ni colisión, y un brillo que "respira" un 7 % (respeta el interruptor global de `FlickeringLight`). `kind` elige: `pod` (vaina amarilla), `coral`, `coral_chico`, o solo luz sin sprite (`luz_ambar`, `luz_rosa`, `luz_espora`). Es `@tool`, así se ve en el editor y se cambia desde el Inspector. Al estar dentro de `Iluminacion`, `QualityManager` lo cuenta como luz de ambiente (Media deja las 3 más cercanas, Baja las apaga y aclara la sala).
- **Generador (`Tools/level3_lighting.gd`, `Level3Lighting.run()`):** edita los `.tscn` como texto: pone luz sobre las vainas y corales que ya estén pintados en `Tile_Objects` y reparte vainas/corales nuevos a unas 2 celdas de las paredes, con separación mínima de 224 px, lejos de puertas, spawns y barriles (3 a 8 por sala; 8 a 16 en las salas grandes). Se puede volver a correr: borra lo que generó antes. `Level3Lighting.run("Level3_Room1.tscn")` hace una sola sala.
- **Pedestales por zona (corrección):** `HologramSkin.zone_of` leía la zona desde el `owner` del sprite, que es la escena del pedestal y no la sala, así que siempre salía zona 1 y las tiendas de las zonas 2 y 3 mostraban la base cian. Ahora sube por los padres hasta la escena de la sala (`LevelN_`).

## 2026-11-17 (Máquinas de Ygor como nodos y pedestales de hologramas por zona)

- **Máquinas de Ygor como escena (`Scenes/Ygor/ygor_machine.tscn`):** dejan de dibujarse por código. La escena base trae `AnimatedSprite2D` ("Sprite"), `StaticBody2D` ("Body"), `Area2D` de interacción ("InteractArea"), `PointLight2D` ("Glow"), `Label` del cartel y `AudioStreamPlayer2D` ("Sfx"). `ygor_machine.gd` usa `@export_enum kind` y toma sus nodos con `@onready`; la mecánica (costos, usos, comentarios de Ygor) no cambió. Hay una escena heredada por máquina (`ygor_machine_vida.tscn`, `ygor_machine_azar.tscn`, `ygor_machine_reciclaje.tscn`) que solo fija `kind`, y las 4 salas de Ygor (`Level1_Room12(Ygor1)`, `Level2_Room13(Ygor1)`, `Level2_Room13(Ygor2)`, `Level3_Room15(Ygor1)`) las traen puestas como `Machine_Vida`, `Machine_Azar` y `Machine_Reciclaje`, así se mueven en el editor. `ygor.gd` sigue creándolas con `YgorMachine.create()` solo si una sala no las trae.
- **Sprites nuevos de las máquinas (`Art/Ygor/Machines/`, 32x48, 4 cuadros):** gabinete de chatarra con el mismo acero lavanda y contorno oscuro que el pedestal de Ygor, mugre, óxido y un cable colgando. Vida: corazón que late con electro y tubo de suero; suerte: tres rodillos con símbolos, marquesina y palanca; recicladora: dos engranajes que giran, dientes en la tolva y flecha de reciclaje. La de la suerte agotada usa `Ygor_machine_azar_off.png` (pantalla apagada con X, chispas) y los rodillos giran más rápido mientras tiras.
- **Pedestal de hologramas único por zona (`Scripts/NPC/hologram_skin.gd`, `HologramSkin`):** la zona sale del nombre de la sala (`LevelN_`) o de `GameData.current_level`. Zona 1: la base tecnológica cian de siempre; zona 2: tumba de piedra con velas, cruz dorada, calaveras y almas flotando (`Ygor_hologram_tumba.png`); zona 3: vaina carnosa con venas, raíces y esporas luminosas, hecha con la paleta del tileset de la Tierra Maldita (`Ygor_hologram_vaina.png`). Se aplica en los pedestales de la tienda (`hologram_ygor_store.gd`, con luz teñida) y en los de recompensa de sala (`treasure_hologram.gd`). `Tools/level3_room_builder.gd` también pone las máquinas al regenerar la tienda.

## 2026-11-17 (Aturdimiento por agarre, animaciones de agarre, drops del Núcleo y 10 salas rediseñadas)

- **Aturdimiento del jugador (`player.gd`):** nueva API `apply_stun(duration, source_id)`, `release_stun(source_id)` e `is_stunned()`. Mientras estás aturdido no puedes moverte ni hacer dash, pero sí apuntar y disparar. Varias fuentes se acumulan por `source_id` (queda el tiempo mayor).
- **Brazo errante (`enemy_wandering_arm.gd`):** al alcanzarte te agarra y te aturde 1,3 s; en ese tiempo hace 3 de daño cada 0,35 s. Se quitaron el freno (`cling_slow`) y el sacudón con dash: no hay forma de soltarse, hay que aguantar o matarlo.
- **Torso hueco (`enemy_hollow_torso.gd`):** nuevo grupo "Agarre" en el Inspector. Si estás a menos de `grab_radius` (30 px) con el núcleo abierto, te atrapa 1,3 s (`grip_time`): te aturde, te arrastra hacia el núcleo a 200 px/s y hace 4 de daño cada 0,4 s. Tiene 3 s de recarga (`cooldown`) antes de poder agarrar otra vez.
- **Animaciones de agarre (`Scripts/Effects/grip_overlay.gd`, `GripOverlay`):** se dibujan sobre el jugador mientras te agarran: el brazo se enrolla en la cintura y el pecho y te aprieta; el torso cierra una caja de costillas con un tentáculo y la luz del núcleo se cuela entre los huesos. Hojas `Art/Enemies/Redesign/wandering_arm_grip.png` y `hollow_torso_grip.png` (celdas de 48x48; fila 0 entrada de 4 cuadros, fila 1 apretando en bucle de 6).
- **Drops del Núcleo:** kamikaze, escudero y brazo errante 12 % de pieza; tirador que huye y eco 18 % (con carne siempre, como en la cripta); torso hueco 22 % de pieza y 90 % de carne.
- **10 salas rediseñadas (`Level3_Room5` a `Level3_Room14`):** ya no son rectángulos de boceto. Cada sala combina plataformas de distinto tamaño unidas por puentes angostos, acantilados de raíces, fosos, pisos de tres tipos (arena, malva y arena con marcas), obstáculos y props del atlas, con el mismo marco que `Level3_Room3`. Las paredes están en la capa `Walls` (frenan cuerpos y balas) y hay un anillo de colisión casi invisible alrededor de todo el mapa; los bordes del piso frenan cuerpos pero no balas. Se verificó con una búsqueda de caminos que el jugador alcanza todos los spawns, barriles y la puerta en las 10 salas.
- **Salas del Núcleo más grandes y esquinas corregidas:** las plataformas ganan 1 o 2 tiles de ancho y alto (`Room.plateau` en `gen.py`). El festón del borde superior se repite cada 8 tiles y en anchos que no encajaban quedaba cortado contra la esquina; ahora cada tramo empieza y termina en la fase correcta (con tiles bajos de relleno) como en `Level3_Room3`. El borde derecho de las plataformas de piso sólido usa los mismos tiles que la sala 3 y los fosos ya no dejan piso en el medio (el vacío es vacío de verdad). El generador revisa que ningún prop corte el camino.
- **Tienda de Ygor de la zona 3 (`Level3_Room15(Ygor1)`):** sala despejada con alfombra malva y camino de marcas; Ygor arriba al centro, sus 4 hologramas a los mismos desfases que la tienda de la cripta, las 3 máquinas debajo (las pone `ygor.gd`), entras por arriba y la puerta está abajo. Sin enemigos ni disparador de inicio, con la música `Ygor_Shop`. Se registra en `GameData.YGOR_ROOMS[3]` (aparece como en las otras zonas: salas múltiplo de 3, 50 %) y hay un TP en el menú de debug. Se genera desde el mismo JSON (`"kind": "shop"`).
- **Teleport del menú de debug (Ctrl+X):** ahora sincroniza la zona (`_sync_run_progress` en `debug_menu.gd`). Antes cambiaba de escena sin tocar `GameData.current_level`, así que al teletransportarte a la zona 2 o a un jefe y cruzar la puerta volvías a la zona 1. Ahora fija `current_level`, la sala de la run y las salas antes del jefe según el nombre de la escena (en salas de jefe, la run queda lista para la siguiente zona). Nuevos TP: Nivel 3 - Inicio (Room 1), Nivel 3 - Sala rediseñada (Room 5) y Jefe 3 (Prometeo) - Sala real (`Level3_Room4BossFight`).
- **Generador de salas (`Tools/room_gen/`, `Tools/level3_rooms.json`):** `gen.py` (plataformas, puentes, fosos, props), `build.py` (definición de las 10 salas) y `props.py` (catálogo de objetos del atlas). Se corre `python Tools/room_gen/build.py --preview tmp/salas` (deja una imagen por sala) y después `Tools/level3_room_builder.gd` (`build_all(true)`) regenera las escenas desde el editor. El constructor ahora lee el JSON, deja la capa `Walls` en la misma grilla que el piso (la plantilla la traía corrida 48 px) y guarda cada sala como escena independiente.

## 2026-11-13 (Cara sin pintar, colores por set, drops con sentido, proyectiles con dash y animaciones de armas)

- **Brazo errante con mecánica propia (`enemy_wandering_arm.gd`, ahora `extends EnemyFollower`):** zigzaguea hacia ti y, si el salto está en recarga, te rodea a unos 110 px (cambia de sentido como mucho cada 0,8 s). Salta desde cualquier distancia (0–170 px): se encoge 0,3 s con una línea y un círculo rojos que marcan hasta dónde llega, y se lanza a 420 px/s. Si te alcanza (por distancia o por solape, y no si estás en dash) hace 9 de daño y se te agarra 1,3 s: 3 de daño cada 0,35 s y te frena a 60 % (`arm_cling_<id>`). Un dash lo sacude: te suelta, el freno desaparece y el brazo queda aturdido 0,8 s. Si falla el salto, queda aturdido y vuelve a rodear. Anima: ataque (de cuadro 0), `cling` e idle; la muerte usa `EnemyDeathAnim`. Todo se ajusta desde el Inspector (`leap_damage`, `cling_time`, `cling_slow`, `shake_stun`, `orbit_distance`...).
- **Torso hueco con mecánica propia (`enemy_hollow_torso.gd`; ya no es una reeskin del meca):** su ataque del meca está apagado y ahora funciona por ciclos de núcleo: CERRADO 2,4 s (camina hasta 110 px de ti y recibe solo 40 % del daño), ABRIÉNDOSE 0,6 s (la placa vibra y la luz se cuela por las rendijas: aviso), ABIERTO 3 s (recibe el doble de daño y **aspira**: te arrastra hacia el núcleo a hasta 95 px/s dentro de 190 px y te frena a 80 %; el dash lo ignora y, si te alejas rápido, sales del radio en menos de 1 s) y DESCARGA (animación de ataque). Las descargas impares (1.ª, 3.ª...) lanzan una ráfaga de 10 balas en anillo (8 de daño, velocidad 150); las pares (2.ª, 4.ª...) paren un brazo errante (máximo 2 vivos a la vez; cuelga del mismo padre para que la sala los cuente). Si el torso muere, sus brazos mueren con él. Se dibuja el núcleo bajo el sprite (se ve por el hueco del pecho) y los anillos de succión.
- **Probado en partida (escena temporal con un jugador falso):** el salto, el agarre, el freno y el sacudón con dash del brazo; los ciclos del torso, la succión (arrastra ~90 px a un jugador quieto y casi no afecta a uno que huye a 120 px/s desde el primer momento), el anillo de 10 balas, el máximo de brazos y la muerte en cadena.
- **Sprites rediseñados de los 6 enemigos nuevos** (`Art/Enemies/Redesign/`): kamikaze, tirador que huye, escudero, brazo errante y torso hueco con arte propio adaptado al estilo del juego (paleta cerrada, contorno propio, animaciones completas por dirección, muerte), y el eco de Lázaro con las hojas de Lázaro recoloreadas en una paleta espectral y un leve salto de líneas (`lazaro_echo_walk/idle.png`; el tinte ahora solo lo vuelve translúcido). Los íconos del códice se recortaron de los nuevos sprites.
- **Volumen y sombras proyectadas (Opciones > Efectos):** dos interruptores nuevos, "Sombras proyectadas" y "Volumen en personajes". El volumen es un shader (`Art/Effects/character_volume.gdshader`) que sombrea los personajes según su luz sin cambiar el sprite; la sombra proyectada (`Scripts/Effects/cast_shadow.gd`) se estira desde los pies. `Scripts/Effects/character_look.gd` (`CharacterLook.apply`) los pone en Lázaro, enemigos (`EnemyBase._apply_character_look`, salvo el Centinela y el ataque aéreo), Ygor, Victoria y el chatarrero. Las sombras proyectadas no se ven con la calidad gráfica en Baja. Ambos se apagan para ganar rendimiento.
- **10 salas de boceto para el Núcleo (`Level3_Room5` a `Level3_Room14`):** salas pequeñas, del tamaño de las del nivel 1, creadas duplicando las del nivel 3 con la herramienta `Tools/level3_room_builder.gd` (se corre desde el editor y las regenera). (Reemplazadas el 2026-11-17 por las salas rediseñadas; ver arriba.)

- **Cara de Lázaro:** la cabeza ahora incluye todo el rostro y el casco (antes solo algunos tonos), así que ya no se pinta al cambiar de torso. Las capas se volvieron a exportar.
- **Colores por set:** cada set usa una rampa de 5 tonos (musculoso verde, ligero azul, canino rojo, gordo rosa como los íconos) en vez de conservar el brillo original, así se distinguen bien entre sí.
- **Rendimiento:** `body_layers.gd` ya no toca las 6 capas cada cuadro si no cambió la animación, el cuadro, el volteo ni el desplazamiento. Se agregó una sonda temporal (`Scripts/Debug/perf_probe.gd`, la agrega `player.gd`) que escribe `perf_probe.log` en la raíz del proyecto; se borra cuando termine la optimización.
- **Drops con sentido:** nuevo `Scripts/Enemies/enemy_drops.gd`. El perro suelta cabeza de perro y piezas del set canino, el carpintero la sierra y piezas musculosas, el mecha la moto y la batería, las torretas gasolina/nitrógeno/batería, el cirujano cerebro/pulmones/cabeza humana; cada enemigo de la cripta suelta la pieza que dice su descripción del códice (badajo, corazón, tendón, glándula, lápida, lente, panal, mandíbula) y las piezas gordas salen de gárgola, ghoul y escuadrón de la muerte. Los enemigos nuevos también tienen la suya (brazo errante: brazos de cualquier set, con más probabilidad el gordo; torso hueco: torsos). Los jefes e invocados siguen con el pozo general.
- **Proyectiles que obligan al dash:** `EnemyBase.lead_direction()` apunta adelantado a donde vas. Carpintero: abanico de 5 con líneas rojas de aviso (0,4 s), balas a 540 y una segunda tanda desfasada que tapa los huecos (desde la sala 4 de la zona 1; siempre en las demás zonas). Torreta: ráfaga de 3 apuntadas con adelanto; el láser barre más rápido y llega más lejos. Tirador que huye: 3 balas rápidas con adelanto. Eco: bala al lugar viejo y otra adelantada. Escuadrón de la muerte y abeja carnívora: cada bala se reapunta con adelanto y la ráfaga se abre unos grados. Los jefes no se tocaron.
- **Animaciones de armas:** las armas cuerpo a cuerpo (`melee_weapon.gd`) ahora ciclan estilos de golpe: tajo, tajo de revés, estocada, ráfaga de 3 puntadas (recta, desde arriba y desde abajo), hachazo con levantada y giro completo. La daga usa puntadas y estocadas; el hacha y la maza, hachazos y giros. Cada estilo ajusta el daño por impacto para no cambiar el promedio. Se pueden elegir desde el Inspector (`attack_styles`). Las armas a distancia (`main_weapon.gd`) tienen retroceso: pistola con golpe seco que alterna subir y torcerse, uzi que vibra, escopeta que patea y bombea. El Marcapasos y el Speed Demon siguen con su ataque propio.
- **Efectos animados de armas (referencia Hades):** nuevo `Scripts/Weapon/weapon_fx.gd` y 7 tiras de sprites en `Art/Effects/WeaponFX/` con la paleta del juego (blanco, crema, naranja): estela de corte que persigue la hoja (6 cuadros), estela de estocada, anillo del giro, chispa de impacto (más grande en críticos), polvo del hachazo, y fogonazos de pistola/uzi y escopeta. Las armas cuerpo a cuerpo dejan además imágenes residuales del arma mientras golpean, y las de fuego sueltan casquillos. Para cambiar o agregar un efecto basta editar el PNG y su fila en `STRIPS`.
- **Corrección de la estocada:** el arma ahora gira 90° para apuntar de verdad al frente (antes quedaba torcida) y la caja de golpe se coloca delante durante las puntadas.
- **Códice y popups de desbloqueo:** el bestiario suma los 6 enemigos nuevos (kamikaze, tirador que huye, escudero, brazo errante, torso hueco y eco de Lázaro) con nombre, descripción, estadísticas e ícono (`Art/Codex/*_codex_icon.tres`, provisionales) y su animación en `CodexAnim.SOURCES` (si la animación pedida no existe, usa la primera que empiece con `idle`). `EnemyBase._unlock_bestiary_entry()` los desbloquea al matarlos y lanza el popup (`CodexToast`). Los enemigos existentes muestran "Suelta:" con sus drops, y se actualizaron los textos del carpintero, repartidor, escuadrón de la muerte y abeja carnívora, las amenazas de los distritos 2 y 3, y los "Golpes:" de daga, hacha y maza. Los textos de lore de los enemigos nuevos son una primera versión, editables en `codex_data.gd`.
- **Dash por capas en las 8 direcciones:** el dash también se dibuja por capas (torso, brazos, piernas y cabeza), así que mantiene el set de cada pieza en vez de volver al sprite original. Nuevas carpetas `Art/Player_art/layers/dash/` y `dash_invert/` (se segmentaron a partir de `lazaro_dash_spritesheet*.png`; el recorte es aproximado, y los sets no cambian la contextura en el dash) y sus entradas en `BodyLayers.SHEET_FOLDERS`. Godot genera los `.import` al abrir el editor. Si algún cuadro se ve cortado, se corrige en el PNG de la capa.
- **Barra de vida en el inventario:** nueva `Scripts/UI/inventory_health_bar.gd` (`InventoryHealthBar`), debajo del retrato de Lázaro, que se actualiza en tiempo real (`stats.health_changed`). Con una pieza en la mano sobre un casillero (arrastrando con el mouse, o elegida con A en el joystick) muestra en verde la vida que ganarías (la curación de instalar una pieza de cuerpo nueva y la vida máxima extra, con el mismo cálculo del jugador, incluidas sinergias como el Set Musculoso), en ámbar lo que perderías al quitar o reemplazar una pieza, y un texto con el cambio ("+3 vida · +25 máx.").
- **Enemigos nuevos solo en las zonas 2 y 3 (`GameData.get_room_config`):** salieron de la zona 1. En la cripta solo quedan kamikaze (desde la sala 2), tirador que huye (desde la 3) y escudero (desde la 4); brazo errante, torso hueco y eco son solo del Núcleo. En la zona 3 pesan casi tanto como todos los demás juntos (kamikaze 2,5, tirador 2, escudero 1,6, brazo 3, torso hueco 1,2, eco 1,5).
- **Retrato del inventario tras cambiar de sala:** el retrato se vuelve a sincronizar con el equipo al abrir el inventario (y un cuadro después de crearse), porque al cargar una sala el inventario se crea antes de que `Equipment` tome los slots guardados y las piezas se veían sin set hasta cambiar algo.
- **Retrato del inventario por capas:** el retrato usa `BodyLayers` (nuevos `external_sprite`, `external_equipment`, `set_preview()` y `detach()`; la caché de hojas ahora se comparte), así que al equipar, quitar o intercambiar piezas se ve el cambio de torso, brazos y piernas en tiempo real, y mientras llevas una pieza sobre un casillero se ve cómo quedaría el cuerpo antes de soltarla.

## 2026-11-13 (Rediseño de enemigos, enemigos del área 3, cuerpo por capas y set gordo)

- **Perro (`enemy_follower.gd`):** nueva embestida. Se frena 0,4 s avisando en rojo, se lanza en línea recta (400 de velocidad, 0,3 s) y, si falla, queda aturdido 0,8 s. Ajustable desde el Inspector (categoría "Embestida"); `lunge_enabled` la apaga.
- **Meca (`enemy_tank.gd`):** carga a 2,4 veces su velocidad hacia el jugador (categoría "Carga"). Si el jugador la atraviesa con el dash o se choca con algo, queda aturdido 1 s.
- **Carpintero (`enemy_shooter.gd`):** dispara un abanico de 3 balas (70% del daño cada una) y la del extremo rebota una vez en las paredes. Las balas ahora admiten rebote y seguimiento (`bounces_left`, `homing_turn_rate`, `homing_time_left` en `enemy_shooter_projectile.gd`); con los valores por defecto no cambian.
- **Torreta (`enemy_turret.gd`):** `fire_mode` nuevo con tres variantes: bala normal, bala teledirigida lenta o láser que barre (se corta con las paredes).
- **Cripta (`crypt_enemy.gd`):**
	- Ciempiés: avanza en tramos rectos, rebota en las paredes y deja charcos de veneno que duran 3 s (`Scripts/Effects/crypt_poison_puddle.gd`).
	- Esqueleto: las 3 balas salen en línea con 0,15 s de separación.
	- Campanero: cada zona explota a los 0,9 s de marcarse.
	- Abejas invocadas: mueren de un golpe y persiguen 2,5 s.
- **Enemigos nuevos** (sprites provisionales hechos a partir del sprite de Lázaro, con idle, caminar/correr por direcciones, ataque y muerte; escenas en `Scenes/Enemies/`; ya entran en las salas, ver `combat_room.gd` y `GameData.get_room_config`):
		- `EnemyKamikaze` (zonas 1, 2 y 3 desde la sala 3): corre, se frena al tocarte y explota a los 1,2 s con un círculo marcado; animación `fuse` al encenderse.
		- `EnemyKiter` (desde la sala 4): mantiene la distancia, retrocede y dispara 2 balas lentas.
		- `EnemyShielder` (desde la sala 5 en la zona 1, sala 6 en la cripta): escudo frontal que gira despacio, no ataca.
		- Zona 3: `EnemyWanderingArm` (salta y se aferra 1 s, animación `cling`; el dash lo sacude), `EnemyHollowTorso` (núcleo expuesto con doble daño que se cierra cada tanto; máximo 1 a la vez) y `EnemyLazarusEcho` (dispara a donde estabas hace 1 s; máximo 1 a la vez).
		- La animación de muerte la reproduce `Scripts/Enemies/enemy_death_anim.gd` y después se disuelve en píxeles como los demás. El Eco no tiene muerte propia (solo la disolución).
		- Los enemigos de la cripta siguen soltando solo sus piezas propias; los nuevos sueltan las del pozo general.
		- También están en el menú de trucos (`debug_menu.gd`) y en la escena de debug.
	- **Cuerpo de Lázaro por capas:** nuevo `Scripts/Player/body_layers.gd` (lo agrega `player.gd`). El sprite se divide en cabeza, torso, brazo izquierdo/derecho y pierna izquierda/derecha, cada uno con sus animaciones (idle, caminar, y sus versiones invertidas) en `Art/Player_art/layers/`. Cada capa se pinta con el set de la pieza que está puesta en su slot (musculoso verde, ligero azul, canino rojo, gordo rosa), así que los brazos y las piernas cambian por separado. La cabeza nunca se pinta. Además cada set modifica un poco la forma de la parte (más ancho, más fino, panza) para que cambie la contextura. El dash usa el sprite completo, sin set. Los íconos de las piezas NO se tocaron.
	- **Set gordo:** `Item5_TorsoGordo`, `Item5_BrazoGordo` y `Item5_PiernasGordas` con sus íconos, ya en los cofres, la tienda de Ygor, el holograma del tesoro, los drops de enemigos, el menú de trucos y el códice. Las capas del cuerpo gordo son provisionales hasta tener las hojas de sprites reales (se reemplazan los `*_gordo.png` de cada carpeta de capas).
	- Pendiente de probar en partida: todo lo anterior se verificó por compilación, al instanciar las escenas y mirando las capas por separado.
	
## 2026-11-03 (Arranque arcade en el menú y mouse que se trababa)
	
	- **Mouse que se quedaba "pegado" al apuntar:** si había un joystick conectado (o un analógico que se movía solo), el juego pasaba a modo joystick y la mira se iba al enemigo más cercano. Para volver al mouse hacía falta un movimiento brusco o un clic, porque se miraba el recorrido de cada evento por separado y los mouse de muchos Hz mandan 1 o 2 píxeles por evento. Ahora se suma el recorrido de los últimos 0,25 s, así que cualquier movimiento normal del mouse devuelve el control al instante. Además, el analógico tiene que pasar de 0,6 (antes 0,45) para robarle el apuntado al mouse (`input_mode.gd`).
	- **Cartel "PRESIONA CUALQUIER BOTÓN" más grande y centrado:** va centrado abajo, sobre el logo, con letra más grande y una placa de vidrio esmerilado (desenfoca y oscurece un poco lo de atrás), así el título se sigue viendo. Se arregló el barrido de luz y el chispazo del cartel, que no se dibujaban y llenaban el registro de errores.
	- **Arranque tipo arcade al tocar un botón:** suena un efecto nuevo (moneda + descarga eléctrica + golpe, `Audio/Sfx/IA/menu_inicio_arcade.mp3`), la pantalla da un fogonazo, todo el menú hace un zoom de golpe que vuelve con un rebote y tiembla. Los barrotes se sacuden más que Lázaro para dar profundidad, y Lázaro, los barrotes y el logo se "encienden" un instante. Recién después aparecen los botones. Con "Fondo animado del menú" apagado, el golpe es más suave.
	
	## 2026-10-30 (Muestra: rendimiento, UX y HUD más grande)
	
	- **Tutorial roto por un merge:** `Scripts/World/tutorial_dodge_cinematic.gd` había quedado con marcadores de conflicto (`<<<<<<<`) y bloques repetidos, así que no compilaba y la sala del tutorial se quedaba sin lógica. Se resolvió conservando lo de las dos versiones (indicador sobre la cabeza y SHIFT/Espacio, más los sonidos de la cámara lenta). Ahora el proyecto no tiene ningún otro marcador de conflicto.
	- **Tutorial, inventario con joystick:** el cartel de equipar decía LT; ahora muestra X (el icono se redibuja si cambias entre mouse y joystick con el inventario abierto).
	- **Popups congelan el juego también en el tutorial:** la sala del tutorial corría de fondo con los popups abiertos. Sus hijos (jugador, enemigos, proyectiles) ahora se pausan y la sala sigue detectando el inventario (`training_room.gd`). Probado: con la pausa activa nada se mueve y no hay errores.
	- **Calidad gráfica** (Opciones > Video, nuevo `Scripts/System/quality_manager.gd`): Automática, Alta, Media y Baja. En Automática las placas integradas (Intel, AMD Radeon Graphics, etc.) usan Baja y las dedicadas usan Alta. Media deja solo las 3 luces decorativas más cercanas y saca la niebla; Baja saca la niebla y todas las luces de ambiente y aclara un poco la sala para que se siga viendo bien. En la prueba, Baja fue unas 2,2 veces más rápida en 4K que Alta con la misma placa. Las luces del HUD y de los disparos no se tocan.
	- **Cartel de INVASIÓN:** el icono (calavera con mira) va ahora pegado al marco de la puerta y girado igual que ella, como el cerebro de O.M.N.I.A. (`door.gd`: las puertas de pared lateral sin girar). El cartel con el nombre queda centrado sobre la puerta. ENTRENAMIENTO no cambia.
	- **Menú principal, "PRESIONA CUALQUIER BOTÓN":** nueva placa animada (`Scripts/UI/title_prompt.gd`) con borde dorado, rombos, barrido de luz y un zumbido eléctrico que cada tanto se vuelve glitch con chispazo. Entra como una pantalla que se prende y al tocar un botón se apaga con un destello y aparecen los botones. Se ajusta para no cortarse en pantallas angostas.
	- **QR al morir y tras Prometeo:** nuevo interruptor `frankengun/qr_final` (prendido en esta muestra). Con el juego completo aparece el QR de opinión (con `kidgunz.itch.io`) al terminar la pantalla de "Has muerto" y al vencer a Prometeo; no al vencer al primer jefe. El video de "Esto es solo el comienzo" queda solo para la demo del evento (`event_outro.gd`).
	- **HUD del juego 25% más grande:** barra de vida, enfriamiento del dash, protocolo activo, armas (abajo a la derecha) y contadores de carne y chatarra; los puntos de luz de los ojos de la calavera se escalaron con la barra.
	- **Textos más legibles en notebooks:** `UIStyle.readable()` sube un punto más cada rango (los textos de 14 pasan a 19, los de 20 a 24 y los de 28 a 31) y el nombre de los carteles de las puertas pasó de 30 a 38.
	- Se actualizó la prueba `normal_run_mode_smoke.gd` para apagar el QR final antes de comprobar el juego normal.
	
	## 2026-10-30 (Sprites de fuego y hielo)

- **Estados de fuego y hielo con el arte de turco** (`Art/Effects/StatusEffects/`): las llamas (17x28, 4 cuadros) van en loop sobre el enemigo mientras dura la quemadura, y la costra de hielo (23x14, 4 cuadros) crece en sus pies y se queda en el último cuadro mientras está congelado. Los dos se sacan solos al terminar el efecto o al morir el enemigo.
- Lo maneja `Scripts/Effects/status_fx.gd` (`StatusFx.show_fire/hide_fire/show_freeze/hide_freeze`), que lo engancha `IgniteEffect` (quemadura) y `EnemyBase.freeze_enemy` (congelado). Si un enemigo arde y se congela a la vez, las llamas se pausan junto con él y siguen cuando se descongela.
- Probado con tres enemigos: solo fuego, solo hielo y los dos juntos; sin errores.

## 2026-10-30 (Todo desbloqueado para la muestra)

- **Interruptor nuevo `frankengun/desbloquear_todo`** (prendido): las seis armas se pueden elegir desde el principio y las 15 sinergias están habilitadas pero sin descubrir, igual que en el build del evento, pero con el juego completo: las tres zonas, sin cortar en el primer jefe, sin QR ni video al final y sin volver al menú por inactividad. También se aplica a las partidas guardadas al cargarlas. Para volver al juego normal, apagarlo en Proyecto > Configuración del proyecto (`GameData.unlock_all_enabled()`).

## 2026-10-30 (Sin contorno en la zona 2 y soltar objetos con joystick)

- **Zona 2:** se sacó el contorno celeste de los obstáculos (no gustó). Se borró `Scripts/World/obstacle_outline.gd`. Lo de la zona 3 (las balas pasan por los bordes que dan al vacío) sigue igual.
- **Soltar objetos con joystick:** ya se podía con la flecha de arriba de la cruceta, pero en la barra de abajo del inventario "Soltar" aparecía con la X del joystick encima (se copiaba el cartel de "Equipar" después de convertirlo). Ahora muestra una cruceta con la flecha de arriba marcada (`PadGlyph` "DPAD_UP") y con teclado sigue la Q. Probado: con joystick, la flecha arriba suelta el objeto elegido y cae al piso.

## 2026-10-29 (Mapas 2 y 3 más legibles, Uzi y tope de Nemesis)

- **Zona 2, obstáculos con contorno:** con la niebla de la Cripta no se veía con qué cosa chocabas. Ahora los tiles con colisión de `Tile_Objects` tienen un borde celeste claro y un relleno muy suave (`Scripts/World/obstacle_outline.gd`, lo agrega `combat_room.gd` en las salas `Level2_*`).
- **Zona 3, las balas pasan por los vacíos:** los bordes del piso que dan al abismo (tiles de `Floor` con colisión) siguen frenando al jugador y a los enemigos, pero las balas (las tuyas y las enemigas) pasan por encima. En las salas `Level3_*`, la capa `Floor` usa una copia del tileset con su propia capa de colisión (la 5, valor 16), que solo miran el jugador y los enemigos. Las paredes de verdad (`Walls`) y los objetos siguen frenando balas.
- **Uzi:** 6 de daño (antes 4), como propuso Uri. Era el arma más débil.
- **Nemesis, tope provisorio hasta el rework:** con 10% de vida llegaba a unos 800 de DPS. Ahora el bonus por vida baja es más chico: ronda los 100 de DPS con 10% de vida y 50 con la mitad.

## 2026-10-29 (Arreglos de la lista del 27/10 y del feedback de Forlazio)

- **Jefe 2 (El Primogénito) sin atacar:** si el jugador se alejaba, el jefe pasaba casi todo el tiempo dando saltitos para perseguirlo y su ataque tocaba siempre en medio de un saltito, así que se salteaba. Ahora el ataque queda pendiente y sale apenas termina el saltito (`boss2.gd`, `_pattern_due`).
- **Puerta en la sala de Prometeo:** estaba abierta desde el principio y al cruzarla se volvía a cargar la sala del jefe (se reiniciaba la pelea). Ahora empieza cerrada y, cuando se abre al ganar, lleva al laboratorio, igual que el portal (`Level3_Room4BossFight.tscn`).
- **Se pierde todo al terminar la run:** al morir, abandonar o volver al laboratorio se vacían la mochila y lo equipado en el cuerpo y en las armas. El jugador sigue vivo entre salas y antes no se enteraba: se quedaba con la sinergia, el arma transformada y las estadísticas. Ahora se le avisa (`GameData._refresh_player_gear()`) y el laboratorio limpia todo al entrar.
- **Armas base más rápidas:** Pistola, Uzi, Escopeta, Hacha y Maza atacan un 20% más seguido (1.2, 2.4, 0.6, 1.2 y 0.6 ataques por segundo). La Daga va con la propuesta de Uri: 9 de daño (antes 8) y 1.5 de velocidad (antes 1). Las sinergias no cambian.
- **Nemesis:** con poca vida, la hoja se oscurecía casi a negro y crecía un 60%, y se veía como una mancha. Ahora el tinte rojo es más suave y crece hasta un 25%.
- **Cámara lenta del tutorial con sonido:** entrada (el tiempo se frena), zumbido mientras dura, la bala que pasa lenta y salida al esquivar (`Audio/Sfx/IA/slowmo_*`).
- **Cámara lenta del tutorial con joystick:** el cartel muestra el botón del dash (A con joystick, ESPACIO con teclado) y acepta cualquier botón de dash (Espacio, Shift o A). Antes, con teclado, solo funcionaba Shift.

## 2026-10-25 (Mochila de 12, sonidos de sinergias y opciones)

- **Mochila limitada a 12 lugares** (prueba): cada objeto ocupa un casillero (los repetidos ya no se apilan). El inventario muestra 12 casilleros más grandes, en 4 x 3, y el contador se pone rojo cuando está llena.
  - Con la mochila llena no se puede agarrar un objeto del piso ni comprarle uno a Ygor, y aparece "Mochila llena" sobre Lázaro. Las recompensas de cofres, hologramas y la máquina de la suerte caen al piso al lado del jugador.
  - **Soltar objetos:** en el inventario, **Q** (o la **flecha arriba** de la cruceta del joystick) tira al piso el objeto elegido. Está en la barra de abajo del inventario.
  - Si una partida guardada tenía más de 12, lo que sobra queda en el piso.
  - `Inventory.CAPACITY`, `add_item()` devuelve si entró, `add_or_drop()` y `drop_item()`.
- **Sonidos:**
  - Disparo nuevo de la Uzi (`disparo_uzi_2.wav`). El de abrir recompensas vuelve a ser el de antes (`Interact_reward.mp3`).
  - Sonido propio para cada arma de sinergia: Mente Colmena, Roadkill (y su rebote en las paredes), Heavy Metal, The Bride, Avalanche, Wolfsbane, Nemesis, Arrogancia, Holy Fire y Oil of the Sick. La lengua de Holy Fire tiene su propio escupitajo. Todos en `Audio/Sfx/IA/`. Cerberus sigue con el sonido del fuego y Speed Demon con el suyo.
- **Música de Ygor:** ya no se corta al abrir el inventario en su tienda.
- **Ygor comenta sus máquinas:** tres diálogos nuevos y frases cortas sobre su cabeza cuando usas la máquina de vida, la de la suerte o la recicladora, o cuando tienes la mochila llena.
- **Opciones > Juego:** "Marca debajo de Lázaro" y "Botones de las armas en el HUD" se pueden apagar.
- **Pantalla de título:** al tocar un botón, el brillo de los botones del menú quedaba cortado (se armaba mientras estaban ocultos). Ahora se arma recién cuando aparecen, después de que el menú acomoda los botones, y se vuelve a ajustar si cambian de tamaño ("Jugar" quedaba corrido, más grande y con el brillo a medias).

## 2026-10-25 (Cambios del feedback del evento, para el viernes)

- **Controles:** el dash también sale con **Shift** (además de Espacio) y el inventario con **Tab** (además de I), para no levantar la mano del mouse. Se agregan desde código en `InputMode`, así `project.godot` no cambia.
- **Tutorial** (`Scripts/World/training_room.gd`, ahora 12 pasos):
  - **Esquivar con dash:** después del paso del dash, el maniquí dispara balas lentas y hay que atravesar 2 con el dash.
  - **Apuntar:** paso nuevo que pide mover la mira (stick derecho o mouse), porque con joystick mucha gente no sabía que podía apuntar.
  - **Cuerpo a cuerpo:** paso nuevo que pide pegarle 2 veces al maniquí con el arma cuerpo a cuerpo.
  - **Controles según el dispositivo:** los textos y los íconos cambian solos entre teclado y joystick. Con joystick, el paso de equipar dice "presiona X" con el ícono de la X (antes decía clic derecho con el ícono del RT).
  - El aviso del inventario que aparecía en las runs se sacó: ya se enseña en el tutorial.
- **HUD:** encima de cada arma aparece el botón que la usa (clic izquierdo y derecho, o RT y LT).
- **Letra más grande** en HUD, tutorial, inventario, carteles y códice (`UIStyle.readable()` y `UIStyle.enlarge_texts()`).
- **Lázaro más visible:** un anillo turquesa que late debajo de sus pies (`Scripts/Effects/player_marker.gd`).
- **Delivery fijo:** la torreta ya no se mueve cuando la empujan otros enemigos.
- **Ayuda para apuntar con joystick:** si no se mueve el stick derecho, la mira va sola al enemigo más cercano.
- **O.M.N.I.A.:** las sinergias sin descubrir muestran la silueta del arma con un candado chico, el arma base y los tres componentes con "?".
- **Pantalla de título:** el menú arranca con "PRESIONA CUALQUIER BOTÓN". "Salir del juego" se sacó del menú de pausa y queda solo en el menú principal. En el modo stand, cuando vuelve al menú por inactividad, vuelve a aparecer el título.
- **Tienda de Ygor:**
  - Tres máquinas de uso múltiple (`Scripts/NPC/ygor_machine.gd`), dibujadas por código hasta que haya arte: **vida** (cura 30%, cada uso cuesta 4 más; arranca en 8), **suerte** (6 de carne: objeto, algo de vida, carne de vuelta o nada; se agota después de dar 2 objetos) y **recicladora** (se come el último objeto de la mochila y devuelve 10 de carne, o 14 si es de arma). Aparecen en las tres salas de Ygor.
  - La vida ya no se vende en un holograma: ese holograma ahora vende un objeto de arma, y la tienda no repite objetos.
  - En la sala de Ygor no se puede disparar ni pegar (alguien le disparaba).
- **Más curación:** las recompensas de vida (cofres y hologramas) curan el 35% de la vida máxima en vez del 25% de lo que faltaba, y muestran el número verde.
- **Sonidos nuevos** (`Audio/Sfx/IA/`, hechos con IA): disparo de pistola, uzi y escopeta (antes las tres usaban el mismo), golpe al pegarle a un enemigo, golpe al recibir daño (debajo de la voz), juntar carne y juntar chatarra. Los golpes salen desde `Scripts/System/sfx.gd`.
- **Tamaños de sprites:** el Perro, el Mecha y el conductor de Delivery quedan a la misma escala que Lázaro (1.3); antes estaban en 1.0, 1.2 y 1.0. Solo cambió el sprite: las colisiones son las mismas.
- **Registro de runs:** columnas nuevas `tutorial_completado`, `cambio_armas` (si dejó Pistola + Daga o qué cambió), `primer_dash` (minuto), `pantallas_finales` (cuáles vio y cuánto tiempo en cada una: resultado, QR de opinión, video e itch.io) y `seg_pantallas_finales`. Con muerte o victoria, la fila se escribe cuando se cierra la última pantalla final.
- **Nombres de objetos más cortos:** Licuadora, Batería, Gasolina, Nitrógeno, Aguijón, Cerebro, Cabeza de Perro, Pulmones, Motocicleta, Colmena, Cabeza Humana y Sierra; en la Cripta, Badajo, Corazón de Piedra, Mandíbula, Panal Podrido, Lápida y Tendón. Cambia solo el nombre que se ve (`item_name` y el códice): los ids siguen iguales, así no se rompen partidas guardadas ni recetas. Las hojas de recetas de `docs/evento/` se regeneraron con los nombres nuevos.

## 2026-10-21 (Versión para itch.io)

- **Modo evento apagado** (`frankengun/modo_evento = false`): vuelve el juego completo. Runs normales, sin sandbox, sin QR ni video al final, sin registro de runs y sin vuelta al menú por inactividad. Las armas y las sinergias ya no vienen habilitadas desde el principio. Todo sigue en el código: el preset "Buenos Aires Game Dev" sigue armando el build del evento.
- **Primer jefe:** la demo terminaba al vencer al Centinela Génesis (volvía al laboratorio con "Demo completada") en cualquier build. Ahora eso pasa solo en el build del evento; en el juego completo se sigue a la zona 2.
- **Laboratorio como antes:** la puerta a la sala de entrenamiento vuelve a verse y se sacaron las plantas que tapaban el paso a O.M.N.I.A. y a esa puerta.
- **Cheats apagados:** nuevo interruptor `frankengun/cheats` (apagado). Controla el menú U / T, las teclas F1-F12, la "ç" para limpiar la sala y el cambio de armas con 1-6. Se prende desde Proyecto > Configuración del proyecto para probar. En el build del evento siguen prendidos. Ver `docs/event-demo.md`.

## 2026-10-20 (Recetas impresas, video del stand, foco con joystick y registro en el juego)

- **Build del evento con todo habilitado:** las seis armas (Pistola, Uzi, Escopeta, Daga, Hacha y Maza) se pueden elegir desde el principio y las 15 sinergias están habilitadas pero sin descubrir: su nombre y su sprite se revelan recién al armarlas (`GameData._apply_event_unlocks()`, solo con el modo evento). Además, las armas que se eligen en el laboratorio ya no vuelven a Pistola y Daga al empezar la run del evento.
- **Registro de runs dentro del juego:** el menú de cheats (U / T) tiene una pestaña nueva, "Registro", que lee `registro_runs.csv` y muestra un resumen: cantidad de runs, duración promedio, resultados, hasta qué sala llegaron, qué los mató, armas elegidas, sinergias armadas y control usado, más las últimas 25 runs. Funciona en el .exe exportado, sin abrir Godot.
  - Arriba de la pestaña está el botón "REGISTRO: ACTIVADO / DESACTIVADO". Solo se anotan las runs que empiezan con el registro prendido, así nuestras pruebas no se mezclan con las de los jugadores. Viene apagado y queda guardado aunque se cierre el juego (`user://registro_runs.cfg`).
  - "Archivar runs anteriores" guarda el CSV actual con la fecha en el nombre y empieza uno vacío (no borra nada). El botón "Abrir carpeta del registro" abre la carpeta del CSV para pasarlo a Excel.
  - **Más datos por run:** número de jugador (estimado: cambia cuando el modo stand vuelve al menú por inactividad) y cuántas runs lleva, salas completadas y tiempo en cada sala, golpes y daño recibidos (y de qué enemigo), curación, vida al final, vida que le quedaba al jefe, dashes, objetos agarrados (piso, cofres, tienda y hologramas), cuántas veces abrió el inventario, primera sinergia y en qué minuto, y FPS promedio (para ver si la PC del stand aguanta). La pestaña Registro suma promedios por run, cuántos abrieron el inventario y qué objetos se agarran más.
  - Si el CSV es de una versión con otras columnas, se guarda aparte como `registro_runs_viejo_<fecha>.csv` y se empieza uno nuevo.
- **Foco con joystick:** se sacó el marco dorado que rodeaba al botón seleccionado. Ahora el botón se marca igual que al pasarle el mouse (el celeste de cada botón). Si un control no tiene ningún estilo de hover ni reacciona al foco, se dibuja un marco celeste fino de respaldo (`Scripts/UI/pad_focus.gd`).
- **Video del final del evento:** se volvió a grabar el clip de El Núcleo. El jugador automático aparecía en el medio de la sala con forma de aro, sobre el pozo, y se veía flotando. Ahora busca el piso libre más cercano y los enemigos también aparecen sobre el piso.
- **Hojas de recetas para imprimir** (`docs/evento/`): dos A4, una para las armas a distancia y otra para las cuerpo a cuerpo. Cada receta muestra el arma base y las tres piezas, y el resultado aparece como silueta con "? ? ?", así la gente puede intentar armarlas sin que se revele la sinergia.

## 2026-10-20 (Build del evento: opinión, video de contenido, registro de runs y modo stand)

- **Final de la run en el evento** (`Scripts/UI/event_outro.gd`): después del resumen de muerte o victoria aparecen dos ventanas, con el estilo de la UI y manejables con joystick (A sigue).
  1. "¿Qué te pareció?": QR al formulario de opinión. Se aclara que es anónimo, para que la gente responda sin tenernos al lado.
  2. "Esto es solo el comienzo": un video en loop de 50 segundos (`Art/Ui/Event/reel_contenido.ogv`) y el QR a kidgunz.itch.io. El video muestra la Cripta, la sinergia Avalanche activándose, El Primogénito, El Núcleo con Holy Fire, Prometeo y O.M.N.I.A.
  - El video se grabó con el propio juego (Movie Maker de Godot, con un jugador automático) y tiene carteles con el nombre de cada parte.
  - Solo aparece en el build "Buenos Aires Game Dev" (o mientras corre una run del evento).
  - También aparece al vencer al primer jefe, después de la pantalla "Demo completada" (con "Seguir" o "Volver al menú"), y esa run se registra como victoria.
- **Registro de runs** (`Scripts/System/run_log.gd`): cada run deja una fila en `registro_runs.csv`. El archivo se abre directo en Excel, con acentos.
  - Datos: fecha, hora, duración, resultado (muerte, victoria, abandonada, inactividad o cerrado), zona, sala, causa de muerte, enemigos, chatarra, armas elegidas, sinergias activadas, piezas equipadas al final y si jugó con joystick o teclado.
  - Se guarda en `%APPDATA%/Godot/app_userdata/Franken-Gun/` y, en el ejecutable, también al lado del .exe.
- **Modo stand** (`Scripts/System/event_kiosk.gd`, solo en el build del evento): si nadie toca nada durante 75 segundos (150 en las pantallas de los QR), aparece arriba un aviso con cuenta regresiva de 5. El aviso no frena el juego y cualquier botón lo cancela. Al terminar la cuenta, vuelve al menú principal y cierra lo que haya abierto.
- **Modo evento en el editor:** nuevo interruptor `frankengun/modo_evento` en Proyecto > Configuración del proyecto (con Configuración avanzada). Prendido (como queda ahora), el editor y cualquier exportación se comportan como el build del evento: run de 6 salas + jefe, QR y video al final, registro de runs y vuelta al menú por inactividad. Se apaga después del evento (ver `docs/event-demo.md`).
- **Cartel de sinergia del tutorial:** al armar Mente Colmena el tutorial cierra el inventario, y eso despausaba el juego con el cartel abierto. Se podía seguir jugando por detrás y, al cerrar el cartel, el juego volvía a la pausa y quedaba trabado (pasaba en el laboratorio). Ahora el cartel mantiene la pausa mientras está abierto, y al cerrarse solo la deja si queda otra ventana abierta.
- **Menú de pausa:** volver al menú principal en medio de una run del evento ahora cierra el modo evento (antes quedaba activo) y registra la run como abandonada.

## 2026-10-20 (Retoques antes del evento)

- **Oil of the Sick** (antes "Alto Octanaje"):
  - Nombre y sprite nuevos de turco (`Art/Weapons/Melee/Axe/OilOfTheSick/synergy_oilofthesick_sprite.png`). El id interno sigue siendo `alto_octanaje`, así no se pierden partidas guardadas.
  - **No funcionaba:** al activarse, la escena propia de la sinergia (`AltoOctanajeAxe.tscn`) cambiaba el id del arma y la sinergia se apagaba sola. Ahora las sinergias cuerpo a cuerpo se calculan con el arma base (`second_weapon_container.get_base_weapon_id()`), como ya hacía el arma principal. Esto arreglaba también Wolfsbane, Nemesis, Holy Fire, Speed Demon y Arrogancia.
  - Al cambiar de arma o de sala, el arma de la sinergia aparece de una vez (antes se veía el arma base hasta el próximo cambio de equipo). La incubadora del entrenamiento también la muestra bien.
- **Piezas de cuerpo:**
  - **Bug:** quitarse un torso, brazo o pierna la devolvía a la mochila; ponérsela de nuevo curaba, así que se podía repetir hasta tener la vida llena. Ahora quitarla la destruye.
  - Antes de quitar una pieza o de poner otra encima aparece un cartel (`Scripts/UI/body_part_warning.gd`) con la pieza que se pierde y la que entra. Funciona con mouse, teclado (E / ESC) y joystick (A / B).
- **Apicultora muerta:** como máximo 2 abejas a la vez, como máximo 2 apicultoras vivas en la sala (también cuenta las que están por aparecer) y 15 segundos sin invocar cuando muere una de sus abejas.
- **Códice como antes:** volvieron las páginas distintas de cada categoría (bestiario con vitrina, armamento en estantes, objetos, NPCs, zonas en lista con sus enemigos) y las fichas grandes de sinergias.
  - Las fichas de sinergias suman el halo de luz que gira (`Scripts/UI/synergy_halo.gd`) y el nombre cifrado que cambia solo. Al pararse encima, el nombre intenta decodificarse.
  - La imagen de la zona 2 es nueva, sacada del tileset nuevo de la cripta (`Art/Codex/zona2_codex_icon_cripta.png`).
  - Con joystick, todas las fichas se recorren con la cruceta y la lista acompaña la selección.
- **Pestaña SINERGIAS:** la que se llamaba SÍNTESIS (fuera del códice). También tiene el halo y el nombre cifrado en las sinergias sin descubrir.
- **Píxeles parejos** (`Scripts/UI/pixel_icon.gd`): los íconos ya no se estiran cada uno a su marco.
  - Cada ícono usa un solo cuadro (las hojas de Speed Demon y Holy Fire se veían repetidas o vacías) y se recorta al dibujo.
  - Los íconos que venían agrandados se llevan a su tamaño real.
  - Después se agrandan por un número entero fijo según el lugar: todos los objetos de la mochila iguales, todas las armas del HUD iguales, etc.
  - Se aplica en el inventario, el HUD, el códice, la pestaña SINERGIAS, O.M.N.I.A., la armería, el cartel de sinergia activada y los avisos de objeto nuevo.
  - En la vitrina del bestiario el sprite va lo más grande que entra a escala entera (El Primogénito ya no queda mínimo).
- **Armas en la mano:** todas usan la misma escala que Lázaro (1,3). Antes había armas a 1, 1,2, 1,4 y 1,7, y se veían con otra resolución. Se corrigió la posición para que la empuñadura quede en el mismo lugar y las balas salgan de la boca del arma.
- **Objetos de la zona 2 dibujados en pixel art** (16x16, como el resto): Badajo de Réquiem, Corazón pétreo, Glándula tóxica, Lente sepulcral, Mandíbula carnívora, Panal cadavérico, Placa funeraria y Tendón necrótico. Son genéricos, para reemplazar cuando haya arte final. Los SVG viejos siguen en la carpeta.
- **Nombres unificados:**
  - La sinergia de la uzi se llama Heavy Metal en todos lados, como su sprite (era "Minigun").
  - El panel de atributos usa el nombre del códice ("Pistola", no "Pistol") o el de la sinergia activa.
  - El menú de depuración toma nombres y recetas de los datos reales.
- **Otros:**
  - Tutorial: los objetos del piso vuelven a marcarse solo con la manito y el círculo (se sacaron la línea vertical y la flecha que se superponían).
  - "Selecciona un objeto…" en español neutro.
  - El ícono de chatarra se cargaba con otra mayúscula (`scrap_icon.png` en vez de `Scrap_icon.png`). Eso daba avisos y se habría roto al exportar a Linux.

## 2026-10-18 (Sinergia nueva del hacha: Alto Octanaje)

- **Alto Octanaje** (hacha + Bidón de Gasolina, Núcleo de Motocicleta y Glándula tóxica):
  - Cada hachazo deja al enemigo manchado de gasolina durante 8 segundos (`Scripts/Effects/fuel_soak.gd`): gotea y tiene debajo un charco con reflejos de combustible.
  - Si una bala tuya le pega mientras está manchado, explota (`Scripts/Effects/fuel_explosion.gd`): radio chico, daño moderado (1,5 veces el hachazo, entre 15 y 40), empuje y una quemadura corta.
  - La explosión hace estallar en cadena a los otros manchados que alcance.
  - También te lastima si estás dentro del radio (40% del daño, entre 6 y 18). El dash te salva.
  - Funciona con todas las balas del jugador, incluidas las de las otras sinergias (Roadkill, Lanzallamas, Relámpago, Avalanche, abejas).
  - Tiene pista de investigación, ficha en O.M.N.I.A. (300 de chatarra), carta en el menú de depuración y entrada en la incubadora del entrenamiento.
  - El sprite del hacha es provisorio (un motor con cara de demonio que gotea aceite, `Art/Weapons/Melee/Axe/synergy_altooctanaje_sprite.png`): se reemplaza cuando esté el dibujo final.
- **Muertes con chiste:** si te mata tu propia explosión, la pantalla de muerte dice "Tu propia gasolina" y suma una frase al azar ("Lázaro jugó con fuego. Literalmente.", etc.). Las frases están en `RunEndScreen.KILLER_JOKES`, así se pueden sumar otras muertes.
- **Pantalla de muerte:** la tecla E ya no se estira al alto del botón.

## 2026-10-18 (Listas que acompañan al foco del joystick)

- **Las listas siguen la selección:** al bajar con la cruceta o el analógico por el códice, la síntesis, O.M.N.I.A. u otras listas, la lista se desplaza para mostrar entera la ficha elegida (antes quedaba cortada abajo).
- **Analógico derecho:**
  - Ahora mueve hacia arriba o abajo la lista donde está la selección (antes no hacía nada visible en el códice).
  - Si la ficha elegida sale de la vista, la selección pasa a la que quedó en pantalla.
  - Se respeta el paso de las barras de desplazamiento (36 px en el códice), que antes redondeaba el movimiento a cero.

## 2026-10-17 (Joystick: arreglos de menús, equipar en un casillero elegido y pantalla de muerte nueva)

- **Ventanas que se quedaban trabadas con joystick:** al comprar en O.M.N.I.A. (y en otras ventanas encima de menús), el foco quedaba en lo de atrás. A apretaba la ficha del fondo en vez de cerrar el cartel, y la cruceta movía el menú de atrás.
  - Ahora cada ventana encima de otra es "modal" (`PadFocus.push_modal`): el foco no puede salir de ella, A aprieta su botón y, al cerrarla, el foco vuelve a donde estaba.
  - Se aplica a los carteles de O.M.N.I.A. (pista e investigación), O.M.N.I.A., el inventario, la pausa, las opciones, la armería, las ventanas genéricas, los popups de tutorial y de sinergia y el cartel de partida nueva.
- **Pistas de síntesis con joystick:** los botones para comprar una pista (el ojo con el precio) ahora se eligen con la cruceta y se compran con A.
- **Gatillos LT / RT en el códice:** cambian una sola categoría por pulsación (antes saltaban varias según cuánto se apretara).
- **Objetos del piso:** el cartel muestra el botón X con joystick (antes seguía la E).
- **Inventario, equipar donde quieras con joystick:**
  - A sobre un objeto de la mochila lo elige y marca en verde los casilleros donde entra (en rojo los demás), como al arrastrarlo con el mouse.
  - Moverte hasta un casillero marcado y apretar X lo equipa ahí.
  - X sobre el objeto (sin elegir casillero) lo sigue equipando en el primer lugar libre. B suelta el objeto elegido; otra B cierra el inventario.
- **Opción nueva:** Opciones > Juego > "Asistencia de apuntado (joystick)", para apagar la ayuda que lleva la mira hacia el enemigo.
- **Pantallas de muerte y de victoria nuevas** (`Scripts/UI/run_end_screen.gd`):
  - Usan el estilo de la UI del juego: título grande, pestaña "RESUMEN DE LA RUN", filas con íconos, números que cuentan hacia arriba y el botón dorado.
  - El botón arranca enfocado con joystick (se aprieta con A). También responde a Enter, E y el mouse.
  - La mira del joystick se esconde detrás de estas pantallas y de los menús.
  - Salieron de `player.gd` (que solo las llama).
- **Español neutro:**
  - Pantallas de fin de run: "VUÉLVETE MÁS FUERTE E INTÉNTALO DE NUEVO" y "VUELVE AL LABORATORIO A SEGUIR MEJORANDO".
  - Opción de VSync: "Si sientes los controles lentos, prueba desactivarlo".

## 2026-10-17 (Soporte de joystick, sinergia Holy Fire y retrato de Ygor)

- **Joystick (Xbox) en todo el juego** (`Scripts/System/input_mode.gd`, clase `InputMode`, sin autoload nuevo):
  - Se detecta solo: apenas tocas un botón o mueves un analógico, la interfaz y los controles pasan al joystick. Con teclado o mouse vuelven solos.
  - **Jugando:**
	- Analógico izquierdo: moverse. Analógico derecho: apuntar.
	- RT: disparar. LT: melee.
	- A: dash. X: interactuar (puertas, cofres, carteles, NPC, objetos).
	- Y o Select (View): inventario. Start (Menu): pausa.
  - **Apuntado con el analógico derecho:**
	- Tiene una ayuda suave hacia el enemigo que esté casi en la línea de tiro.
	- Las armas, la cámara y los enemigos que miran al jugador usan `player.get_aim_position()` en vez del mouse.
	- Con joystick se esconde el cursor y aparece una mira donde apuntas (`pad_crosshair.gd`).
  - **En los menús:**
	- Analógico o cruceta para moverse, A aceptar, B volver.
	- LB / RB cambian de pestaña (inventario/códice/síntesis, O.M.N.I.A. y opciones). LT / RT cambian la categoría del códice.
	- X equipa o quita objetos en el inventario y el clic del analógico derecho compara. El analógico derecho desplaza las listas y la ficha del códice.
  - **Foco con joystick:**
	- Un marco dorado que late marca el botón enfocado (`pad_focus.gd`).
	- Si un menú se abre sin nada enfocado, la cruceta enfoca su primer botón.
	- Los botones que con mouse no toman foco sí lo toman con joystick (`pad_focusable.gd`), así Espacio y Enter siguen sin apretarlos sin querer.
  - **La interfaz muestra los botones del joystick en vez de las teclas:**
	- Los botones se dibujan por código (`pad_glyph.gd`) y se cambian solos al pasar de un modo al otro (`keycap_switch.gd`).
	- Afecta a los carteles del mundo, el diálogo de Ygor y Victoria, el tutorial (W A S D pasa a ser un solo analógico), los popups de tutorial, el inventario, la pausa, las opciones, O.M.N.I.A., la armería, las ventanas y la intro.
  - **Inventario con joystick:** al abrir, el foco va al primer casillero. Moverse muestra el cartel del objeto, A lo selecciona y X lo equipa o lo quita.
  - **Armería:** A elige el arma enfocada y Start confirma.
  - **Pausa:** los volúmenes se pueden mover con la cruceta.
  - El cambio de arma no tiene botón (está deshabilitado en el juego). Las teclas F del menú de depuración siguen siendo solo de teclado.
- **Sinergia nueva: Holy Fire (maza):**
  - Se arma con el Bidón de Gasolina, los Pulmones y la Cabeza Humana.
  - Cada golpe quema al enemigo y le deja una lengua de fuego sobre la cabeza (`Scripts/Effects/holy_fire_tongue.gd`).
  - La lengua escupe fuego en 8 direcciones cada poco; los escupitajos caen en arco y queman a los enemigos de alrededor (`holy_fire_spit.gd`).
  - Si golpeas a otro enemigo, la lengua salta hacia él. Si su enemigo muere, busca al más cercano; si no hay ninguno, se apaga.
  - Tiene sprite propio de la maza, efecto de la lengua y proyectil, ficha en O.M.N.I.A., pista de investigación, carta en el menú de depuración y entrada en la incubadora del entrenamiento.
- **Ygor:** el códice y el aviso de "nuevo registro" usan su sprite del juego (`Art/Codex/ygor_codex_icon.tres`).
- **HUD:** las armas con sinergia animada (Holy Fire, Speed Demon) muestran solo el primer cuadro en el ícono del arma, no la tira entera.
- **Español neutro:**
  - Descripciones de sinergias ("Acumulas", "mantienes", "tienes", "eliminas", "atacas", "a ti").
  - Códice ("Selecciona", "Explora", "encuentra", "Visita").
  - Intro ("Haz clic o presiona una tecla para saltar").
  - Popup de tutorial ("haz clic").

## 2026-10-15 (Apariciones de jefes, carteles de fase y ajustes del lab y el entrenamiento)

- **El tutorial no se repite:** al completarlo queda guardado en la partida (`has_completed_tutorial`). Al volver a la sala de entrenamiento están la armería, la incubadora, Victoria y el maniquí, pero sin los pasos, la tarjeta ni las manitos.
- **Puertas del laboratorio:**
  - El cartel con el nombre (INVASIÓN, O.M.N.I.A., ENTRENAMIENTO) aparece solo cuando te acercas a la puerta, con un saltito, y se va al alejarte.
  - INVASIÓN y ENTRENAMIENTO tienen ahora un ícono fijo sobre la puerta, como el cerebro de O.M.N.I.A.: una calavera con mira y un maniquí con diana (`Art/Props/Doors/`).
  - Lo mismo vale para la puerta de salida del entrenamiento.
- **Aparición propia de cada jefe** (ganchos `_intro_prepare` / `_intro_appear` de `BossIntro`):
  - **Centinela Génesis:** se abre una grieta roja en la pared y el cuerpo sale de ella hacia abajo entre polvo y temblor (shader `Art/Effects/emerge_clip.gdshader`). Al final titilan y se le prenden los ojos.
  - **El Primogénito:** primero crece su sombra en el piso, después cae desde arriba, aplasta el suelo con onda, polvo y temblor, y da dos rebotes cada vez más chicos.
  - Recién después rugen y entra el título que se convierte en la barra.
- **Cartel de cambio de fase nuevo** (`Scripts/UI/boss_phase_banner.gd`), igual en los tres jefes: destello del color del jefe, una franja que cruza la pantalla como un tajo, el número romano que cae grande y hace temblar todo, "FASE II" y el nombre de la fase que se decodifica. La barra de vida se sacude y destella en el mismo momento.
  - Centinela Génesis, fase II: "PROTOCOLO ÓMEGA" (antes "MODO FURIA").
  - El Primogénito, fase II: "EL HAMBRE DESPIERTA" (antes "DESPERTAR").
  - Prometeo, fase II: "EL REFLEJO SE DIVIDE"; fase III: "LA LLAMA ROBADA" (antes solo "FASE 2" y "FASE 3").
  - Se borraron los textos y títulos viejos de fase de los tres jefes.
- **Códice revisado:**
  - Los nombres de las armas coinciden con los del juego: Escopeta, Uzi, Daga, Maza Pesada y Hacha de Mano.
  - Centinela Génesis: el daño real es 25 (los misiles hacen 30), se aclaran las fases y Modo Furia pasó a Protocolo Ómega.
  - Se agregaron los porcentajes de las fases de El Primogénito y Prometeo.
  - Ygor figura con su rol de mercader de prótesis y órganos. Victoria menciona la sala de entrenamiento.
  - Zona 1 suma a las Robo-Abejas. Zona 2 suma a la Apicultora muerta y las Abejas carnívoras (también en la ficha de amenazas).
  - Se verificó que todo lo que el juego desbloquea en el códice (enemigos, armas, objetos, NPC y zonas) tenga su entrada.
- El daño del Centinela figuraba como "Mutante Génesis (Boss)"; ahora dice "Centinela Génesis".
- Pantalla de partida nueva en español neutro: "¿Quieres hacer el tutorial?", "clic fuera" y el botón "NO, SOY UN EXPERTO".

## 2026-10-15 (Barras de jefe nuevas, sala de entrenamiento renovada y carteles de puertas)

- **Barra de vida de los jefes, nueva** (`Scripts/UI/boss_health_bar.gd` y `boss_bar_gauge.gd`):
  - El nombre usa una fuente nueva, Cinzel Decorative Bold (OFL, licencia en `Art/Fonts/CinzelDecorative-OFL.txt`).
  - La barra está dibujada por código: marco dorado con puntas biseladas, relleno carmesí con degradé y brillo, marcas cada 10% y muescas en los umbrales de fase (se ponen rojas al pasarlas).
  - Al recibir daño queda un tramo claro ("chip") que baja un momento después. Destella con cada golpe y late cuando al jefe le queda poca vida. Al curarse brilla turquesa.
  - Debajo de la barra aparece la zona ("ZONA 2 · LA CRIPTA") y arriba hay una sombra para que se lea sobre cualquier piso.
- **Entrada de los jefes con título que se convierte en la barra.** Cuando el jefe ruge se abre una franja como la de las salas: la zona, el nombre del jefe que se decodifica en grande, una línea dorada y "JEFE DE ZONA". Después todo sube: el nombre se achica sobre la barra, la línea se engrosa hasta ser la barra y se llena de izquierda a derecha. En las salas de jefe ya no aparece el cartel común.
  - Centinela Génesis y El Primogénito estrenan cinemática de entrada (`Scripts/Enemies/boss_intro.gd`), igual en estructura a la de Prometeo: el jefe espera, se congela al jugador, la cámara va hasta el jefe, ruge, aparece el título y la cámara vuelve.
  - Prometeo usa la barra nueva. Su cinemática ahora hace el zoom relativo al de la pelea (antes era fijo en 1.35).
  - Cuando el Centinela vuelve en la fase 2, en otra sala, la barra baja directo, sin título.
  - `BossBarHelper.create(...)` devuelve la barra nueva. Los jefes la siguen actualizando igual (`bar.value`).
- **Sala de entrenamiento:**
  - Se sacaron los NPC genéricos. Ahora hay una **armería** (estante con armas que se ilumina al acercarte) y una **incubadora de sinergias** (tubo con líquido animado), dibujadas para el juego (`Art/Props/Training/`). Cada una tiene su cartel ("ARMERÍA", "SINERGIAS").
  - La incubadora abre una ventana con el estilo del juego en vez del menú violeta.
  - **Victoria** está en la sala: da consejos y charla con el mismo cuadro de diálogo que Ygor, ahora con su retrato (`Scripts/UI/npc_dialogue_box.gd`, compartido con Ygor).
  - **Puerta "SALIR DEL ENTRENAMIENTO"** con cartel. Al volver, apareces junto a la puerta de entrenamiento del laboratorio.
  - Se sacó el cartel "Manny" del maniquí.
- **Tutorial con indicador del próximo paso** (`tutorial_hud.gd`, `tutorial_input_icon.gd`, `tutorial_pointer.gd`):
  - Abajo se muestra una tarjeta con "ENTRENAMIENTO · PASO X/8", las teclas o el mouse dibujados (se presionan solos para mostrar qué tocar), el texto corto, un contador (0/3) y puntos de progreso.
  - En los pasos de control, las mismas teclas aparecen sobre la cabeza de Lázaro.
  - Cuando hay que ir a algún lado (el maniquí, el enemigo, las piezas del suelo), aparecen un círculo que late en el piso y una manito que rebota encima. Si el objetivo queda fuera de pantalla, una flecha con la manito lo señala desde el borde.
  - El paso de sinergia se divide en dos: recoger las 3 piezas (E) y equiparlas en el inventario (I). Las piezas ahora caen en piso libre, no sobre la jardinera.
  - **Tutorial completado:** ventana nueva con el sello, "Sinergia aprendida: Mente Colmena" y la lista de lo aprendido. Ya no te saca sola de la sala: puedes seguir practicando (ESC) o volver al laboratorio (E).
- **Laboratorio:**
  - **Cartel de O.M.N.I.A.** con el estilo del juego: pestaña con ícono, título, subtítulo y cada párrafo como punto (`Scripts/UI/ui_window.gd`, ventana reutilizable).
  - **Puertas con cartel e ícono propios** (`Scripts/World/door_sign.gd`): INVASIÓN en rojo, O.M.N.I.A. en dorado y ENTRENAMIENTO en turquesa. Las luces de cada puerta toman su color. El aviso "[E]" aparece encima del cartel, sin taparlo.
- **Gárgola con sprite nuevo:** el ángel de GothicVania (CC0) en lugar del sprite hecho con IA, con animaciones de reposo, caminata, carga, ataque, petrificación y muerte. Actualizado en el códice y en `Art/Enemies/Crypt/CREDITOS.md`.
- **Arreglos:**
  - El ícono de chatarra se pedía como `scrap_icon.png` y el archivo es `Scrap_icon.png`. En Windows andaba, pero al exportar a otras plataformas no iba a cargar. Se corrigió en el HUD, las opciones, la sala de combate, O.M.N.I.A. y los avisos.
  - "Empezá desde cero, con tutorial si querés." pasó a "Empieza desde cero, con tutorial si quieres.".

## 2026-10-15 (La Cripta con arte, El Primogénito y arreglo de la cinemática de los jefes)

- **Los enemigos de La Cripta ya tienen sprites** (todos CC0, créditos en `Art/Enemies/Crypt/CREDITOS.md`):
  - **Ghoul:** zombi de Stealthix, con caminata, mordida, golpe recibido y muerte.
  - **Ciempiés tóxico:** Chain Insect. La cabeza gira hacia donde va y el cuerpo se arma por segmentos que la siguen como una cadena, con las patas moviéndose (`crypt_centipede_body.gd`). El tubo dorsal es verde tóxico.
  - **Escuadrón de la muerte:** esqueleto de Skeletons Rework con un fusil dibujado encima, en 4 direcciones; apunta, retrocede al disparar y al morir se desarma en una pila de huesos.
  - **Ojo torreta:** Flying Eye de LuizMelo. Flota, se encoge para cargar, se abre al disparar el rayo, reacciona a los golpes y cae al morir.
  - **Campanero de Réquiem:** nigromante de Cheb Gonaz con una campana en lugar del cráneo del bastón y brillo cian al tocarla.
- **Misma limpieza que en el área 1:** se sacaron los nombres sobre los enemigos, los textos de estado ("PETRIFICANDO", "INMUNE"), el "!" de alerta, el "ECO" de las campanadas y el "VENENO" sobre el jugador (ahora salen burbujas verdes). La barra de vida tiene el mismo estilo que en el área 1 y se ubica sola encima de cada sprite. Al morir explotan con el mismo efecto azul del área 1 y el cadáver queda unos segundos en la sala.
- Lo visual de estos enemigos se separó en `Scripts/Enemies/crypt_enemy_art.gd` (animaciones por dirección, giro, flotación, estelas y cadáver). Para darle arte a un enemigo nuevo basta con un `AnimatedSprite2D` llamado `ArtSprite` (ver `docs/crypt-enemies.md`).
- **Códice:**
  - El bestiario muestra los idles animados de todos los enemigos de La Cripta; el orden ahora es área 1, La Cripta y jefes.
  - Descripciones nuevas para los enemigos de La Cripta y sus componentes.
  - La zona 2 muestra sus amenazas reales (antes mostraba perros, mechas y la apicultora).
  - Se corrigieron las amenazas de la zona 1 y un "Acá" en la zona 3.
- **Jefe de La Cripta: El Primogénito** (nombre, descripción del códice y cartel de la pelea).
  - **Gran salto:** desaparece hacia arriba, su sombra (con borde rojo que late) persigue al jugador, se queda quieta un instante y cae aplastando con un anillo de huesos. Cuando estás muy lejos lo usa para acercarse.
  - **Bilis:** escupe en abanico; cada escupitajo cae en arco y deja un charco de bilis que quema (`bile_glob.gd`, `bile_puddle.gd`, mismo pixel art que los charcos de los barriles).
  - **Invocación:** vomita ghouls y abejas carnívoras; también lo hace si te quedas pegado a él unos segundos.
  - **Fase 2 al 40%** (antes al 50%): además de lo que ya hacía, la sombra te alcanza más rápido, encadena dos grandes saltos, suelta más huesos y la bilis dura más.
- **Arreglo: en la cinemática de fase 2 de los jefes 1 y 2 la cámara se alejaba de más** y se veía el vacío negro con la niebla moviéndose. El zoom era fijo (1.35 y después 1.0) pero la cámara del jugador está en 2.4; ahora se acerca un 25% sobre el zoom de la pelea y vuelve exactamente al que tenía.

## 2026-10-15 (La Cripta: avisos de ataque, arte zombi, popups de O.M.N.I.A. y arreglos)

- **Arreglo: no cargaba `Level2_Room2.tscn`.** Un merge dejó la línea del TileSet `Level2.tres` sin cerrar y con un id que no coincidía. Se restauró la línea del rediseño de Uriel. Se revisaron todas las escenas y recursos: no hay más líneas rotas.
- **Enemigos de La Cripta más pulidos** (`crypt_enemy.gd`, nuevo `Scripts/Effects/crypt_telegraph.gd`):
  - Los conos y líneas planas se reemplazaron por avisos dibujados por código, con un estilo para cada enemigo: cono que se carga (gárgola, ghoul, ciempiés), rayo que apunta, se fija y dispara (ojo), mira con casillas (escuadrón y abeja), ondas de campana (campanero) y hexágonos donde van a salir las abejas (apicultora). Detalles en `docs/crypt-enemies.md`.
  - El "¡CUIDADO!" ahora es un "!" que salta sobre la barra de vida.
  - El ciempiés suelta gas de verdad (partículas) dentro del cono.
  - Destello y retroceso en cada disparo; el campanero suelta una onda en cada campanada.
  - Persiguen girando de forma gradual en vez de cambiar de dirección de golpe. El ghoul deja una estela cuando acelera por la espalda. La abeja y el ojo flotan.
  - Los enemigos con arte ahora parpadean al recibir daño (antes la gárgola no lo hacía) y al morir el cuerpo se aplasta y se desvanece (antes la gárgola quedaba visible hasta que terminaba el sonido).
  - "Ciempiés" bien escrito en la escena, el códice, el veneno y el menú de depuración.
- **Apicultora muerta y abeja carnívora con sprite propio**, hechos a partir de los originales: piel verdosa, ropa rota y manchada, ojos que brillan; la abeja es de carne con alas de hueso. Están en `Art/Enemies/Crypt/DeadBeekeeper/` y `Art/Enemies/Crypt/FleshBee/` (los originales no se tocaron). Las escenas usan un `ArtSprite` y el script elige sola la animación de caminar, atacar o invocar.
- **Popups de O.M.N.I.A. con el estilo del juego** (`Scripts/UI/omnia_reveal_popup.gd`):
  - Comprar una pista ya no usa el diálogo nativo de Godot: aparece una ventana con la ficha secreta, "PIEZA X DE Y", el costo y tu chatarra. Al comprar, la ficha se da vuelta, se revela el componente y cae el sello "PISTA OBTENIDA".
  - Al desbloquear una investigación aparece una ventana con su nombre, la pista evocativa, las piezas ya reveladas y el sello "INVESTIGACIÓN DESBLOQUEADA".
  - ESC cierra y Enter confirma.
- **Cartel de la sala** un 15% más chico y más arriba, para que no tape a Lázaro.
- **Cartel del tutorial del inventario** con el estilo nuevo: pestaña de título, tecla "I" animada y botones ENTENDIDO / ABRIR INVENTARIO.
- Textos en español neutro en el códice de La Cripta y en las investigaciones de sinergias.
- Se borró `tmp_prueba_bugs.gd`, un archivo de prueba que se había subido por error.

## 2026-10-14 (charcos de los barriles en pixel art)

- **Los charcos de los barriles ahora son pixel art**, en vez de circulos dibujados con `draw_circle`. La mancha se arma pixel a pixel (`Scripts/Effects/puddle_visuals.gd`, `PuddleVisuals`): borde irregular con ruido, bandas de color como una paleta de tiles y tramado. Se genera a media resolucion y se dibuja al doble, asi el tamaño de pixel coincide con el de los sprites. Cada charco sale un poco distinto.
  - **Fuego:** quemado tramado alrededor, lava en bandas, brasas cuadradas que suben, un poco de humo y la luz titila. **Cada tanto sale una llamarada** con las mismas particulas del lanzallamas (`FlameConeParticles`) desde un punto al azar del charco (a veces dos juntas).
  - **Hielo:** placa limpia con borde de escarcha, dos reflejos en diagonal y grietas de pixeles; destellos que titilan y una neblina fria muy suave.
  - Las particulas son cuadraditos de tamaño fijo (2 o 4 px) para que no se mezclen tamaños.
- La logica no cambio: el fuego sigue quemando cada 0,5 s y el hielo sigue ralentizando un 40%.

## 2026-10-14 (recetas de sinergias, sinergia revelada al armarla y sala de entrenamiento de prueba)

- **Comprar una sinergia en O.M.N.I.A. ahora es comprar su receta.**
  - Antes de comprarla, la receta es secreta: solo se ve el arma, las demas piezas son "?" y el texto va tachado en bloques.
  - Al comprarla se ven las piezas y que hace, pero el sprite sigue en silueta (estado "RECETA") hasta armarla en una run. El boton dice "COMPRAR RECETA".
  - **Animacion al comprar la receta:** las piezas "?" se dan vuelta una por una, un escaneo recorre la silueta y cae un sello dorado de "RECETA OBTENIDA".
  - Se arreglo que el destello de compra a veces apuntaba al detalle viejo (`_refresh_detail` ahora saca los nodos antes de liberarlos).
- **La sinergia se revela al armarla en una run.** La animacion nueva de "nueva sinergia" (la de `synergy_activation.tscn`) suma un paso al final: las tres piezas se juntan en el centro con una onda y chispas, y aparece una ficha del mismo estilo con el sprite de la sinergia, que se revela como en O.M.N.I.A. (la silueta se aclara y la ficha salta con un destello). Desde ese momento se ve en O.M.N.I.A., en el codice, en el armamento del codice y en el menu de seleccion de armas (`GameData.is_synergy_discovered`, que usa `activated_synergies`).
- **Codice, pestaña SINERGIAS:** tres estados. Bloqueada (como antes), receta (todo menos el sprite, con una lupa y "RECETA · ÁRMALA EN UNA RUN") y descubierta. El contador ahora cuenta las sinergias descubiertas.
- **Arreglo: lo que se probaba en la sala de entrenamiento quedaba desbloqueado.** Al entrar, `GameData.begin_sandbox()` guarda una copia del progreso (sinergias, sinergias vistas, mejoras, chatarra, piezas, equipo, armas elegidas, codice y stats de armas); cualquier guardado mientras se esta adentro escribe esa copia, y al salir (`end_sandbox()`) se vuelve a ella. Esto tambien aplica al tutorial: la Mente Colmena del tutorial ya no queda desbloqueada.
- Textos en español neutro en la sala de entrenamiento y en el terminal de sinergias ("Recoge", "equípalos", "Dispárale", "Elige").

## 2026-10-14 (duplicado de objetos al equipar y cartel de sala congelado)

- **Arreglo: los objetos se duplicaban al equiparlos con E.** El objeto quedaba seleccionado despues de equiparlo y, al volver a apretar E, se equipaba otra vez: las armas ocupaban el siguiente slot libre y las partes del cuerpo volvian a la mochila sin salir del slot. Ahora solo se equipa lo que esta en la mochila (`_equip_item_to_slot` y `_on_detail_equip_pressed` en `inventory_ui.gd`) y mantener E apretada ya no repite la accion.
- **Arreglo: el cartel de entrada a la sala quedaba congelado en pantalla** si se abria el inventario o el menu de pausa mientras aparecia. El cartel (`room_title_card.gd`) ahora sigue andando con el juego en pausa y, apenas se abre un menu, se desvanece en un instante.

## 2026-10-14 (arreglo del inventario, códice nuevo y menu de seleccion de armas)

- **Arreglo: el juego crasheaba al arrancar.** En `inventory_ui.gd`, `_apply_primary_button_style` seguia llamando a `_create_9slice_style` y a las texturas `tex_btn_primary_*`, que ya no existen desde que la UI paso a `inventory_ui.tscn` con el tema. Se borraron esas lineas: ahora el boton usa solo `theme_type_variation = "InventoryPrimary"`.
- **La escena nueva del inventario no traia el boton SINERGIAS del codice.** Si falta, `_ensure_synergies_button()` lo agrega copiando el estilo de los otros botones (no hace falta tocar la escena).
- **Codice: cada pestaña tiene su propio diseño** (`Scripts/UI/Codex/`):
  - **Bestiario:** grilla de especimenes con su idle animado en miniatura y una vitrina grande a la derecha con el idle, la descripcion y los stats en chips. Los jefes tienen marco dorado.
  - **Armamento:** un estante por tipo (distancia y cuerpo a cuerpo) con fichas anchas: el arma en grande, stats en chips y los iconos de sus sinergias (en silueta las que faltan).
  - **Items:** casilleros separados en Protesis y Piezas de arma, con una ficha al costado que muestra el objeto que tengas bajo el mouse. Los "+" van en verde y los "-" en naranja.
  - **NPCs:** retratos grandes sobre un pedestal con el idle animado. Se agrego a **Victoria** (la NPC de O.M.N.I.A.): se registra al abrir la terminal por primera vez.
  - **Zonas:** una franja por zona con el numero grande, el arte, un medidor de peligro y las caras de sus enemigos y su jefe.
  - Lo bloqueado se ve en silueta con candado, el nombre cifrado y la descripcion tachada en bloques.
  - Piezas comunes en `CodexKit`; la animacion idle sale de la escena de cada enemigo/NPC (`CodexAnim`), sin duplicar sprites.
- **Menu de seleccion de armas ("PREPARACIÓN DE INVASIÓN" y el terminal de entrenamiento)** con el estilo de la UI nueva: fichas con el sprite del arma, una linea corta e iconos de sus sinergias. Las armas bloqueadas quedan en silueta con candado. ESC cancela y Enter confirma.
- **Speed Demon usa su sprite** (`Art/Weapons/Melee/Dagger/synergy_speeddemon_sprite.png`, 4 cuadros con la sierra girando), tambien en O.M.N.I.A. y en el codice.
- `UIStyle.trimmed()` recorta el borde transparente de un sprite para mostrarlo grande en un marco.

## 2026-10-13 (sinergias Speed Demon y Snowman, pestaña de sinergias y carteles in-game)

- **Speed Demon (daga):** Sierra Circular + Motocicleta + Bateria. Pega muy rapido (se puede mantener apretado el ataque) y cada golpe empuja al jugador hacia donde apunta.
- **Snowman (escopeta):** Mezcladora + Cabeza Humana + Nitrogeno Liquido. Dispara una bola de nieve grande y lenta que atraviesa enemigos y congela a cada uno que toca; se rompe contra las paredes.
- Las dos estan en O.M.N.I.A., en el menu de debug y en el terminal de sinergias.
- **Pestaña SINERGIAS en el codice:** fichas grandes que muestran para que arma es cada sinergia. Las bloqueadas quedan en silueta, con el nombre cifrado, la receta tapada y un sello de rayas encima.
- **Carteles de interaccion nuevos** (`InteractPrompt`): placa oscura con la tecla dibujada e iconos en vez de texto (mano para agarrar, candado para desbloquear, carne + precio, aviso en rojo si falta carne). Los usan cofres, puertas, carteles, terminales, Ygor, hologramas, objetos y Victoria.
- Arreglo: los carteles de los hologramas de Ygor se agrandaban al acercarse y alejarse varias veces.

## 2026-10-13 (cartel nuevo al entrar a cada sala, a prueba)

- **Cartel de entrada a la sala con el estilo de la UI nueva** (`Scripts/UI/room_title_card.gd`). Esta a prueba: se puede volver al texto de antes apagando `use_new_room_title` en el nodo raiz de `HUD.tscn`.
  - Una franja oscura con filos de color se abre en el centro de la pantalla.
  - Arriba aparece una linea dorada chica, por ejemplo "ZONA 2 · SALA 04".
  - El nombre grande se "decodifica" como en una terminal: caracteres al azar que se van fijando de izquierda a derecha.
  - Debajo se dibuja una linea turquesa con un rombo y aparece el subtitulo.
  - Al irse, el nombre tiembla como con interferencia y la franja se cierra. Dura unos 3,5 s.
- **Textos de cada sala:**
  - Salas de combate: el nombre de la zona, con "Sector hostil".
  - Tesoro: "Sala del tesoro", con "Cargamento sin vigilancia".
  - Ygor: "Tienda de Ygor", con "Comercio clandestino".
  - Jefe: la zona con "Amenaza detectada", en rojo.
  - Laboratorio: "Base de operaciones", con "Zona segura".
  - O.M.N.I.A.: "Terminal de mejoras", con "Mejoras permanentes".
  - Entrenamiento: "Simulación".
- En O.M.N.I.A., Biomasa Eficiente usa el icono minimalista del torso en vez del sprite de la carne.

## 2026-10-13 (O.M.N.I.A. con el estilo del inventario y tileset nuevo en la zona 2)

- **La terminal O.M.N.I.A. se rehizo con la misma linea visual que el inventario y el menu de pausa.**
  - Arriba hay una pestaña por categoria (Estructura, Recursos, Arsenal, Sinergias, Protocolos), la chatarra y "Esc / Cerrar". Entra desde abajo como el inventario y se cierra con Esc.
  - A la izquierda va la lista de la categoria, con el progreso (niveles comprados o cuantas hay desbloqueadas). A la derecha, el detalle de lo elegido con el boton para comprar, y abajo el protocolo activo.
  - Las mejoras muestran el nivel con una barra de pasos. Los protocolos marcan cual esta activo.
- **Sinergias y armas con sprite.** Las sinergias usan su sprite (Mente Colmena, Roadkill, Heavy Metal para la Minigun, Cerberus para el Lanzallamas, The Bride, Nemesis y Wolfsbane). Las que todavia no tienen sprite usan el arma o la pieza principal de la receta.
  - **Lo que no esta desbloqueado se ve como silueta:** oscuro y algo borroso, con un borde turquesa que late y una linea de escaneo (`Art/Ui/shaders/silueta_bloqueada.gdshader`).
  - **Al comprarlo,** la silueta se revela con un destello y la ficha da un salto.
  - En el detalle de cada sinergia se ve la receta con los iconos del arma y las piezas. Las tres de cuerpo avisan que piden tener antes Mente Colmena y Roadkill.
- Los nombres y descripciones de las sinergias ahora salen de `SynergyManager` (los mismos que se ven en la run): "Bestia de Caza" pasa a ser "Instinto Canino" y "Trituradora Biomecánica" pasa a ser "Impulso Ligero". Precios y reglas de compra iguales que antes.
- Codigo: `Scripts/UI/omnia_catalog.gd` (`OmniaCatalog`) tiene que se vende, los precios y las compras; `Scripts/UI/omnia_menu.gd` (`OmniaMenu`) es la ventana. `npc_chatarra.gd` solo abre y cierra el menu. `UIStyle` suma estilos de slot y de barra de scroll.
- **Zona 2:** de `Level2_Room2` a `Level2_Room14BossFight` (salas del tesoro y tienda de Ygor 1 incluidas) usan el tileset nuevo `Art/Tileset/Level2.tres`, igual que `Level2_Room1`. `Level2_Room13(Ygor2)` queda como estaba, con el tileset de la zona 1.

## 2026-10-13 (menu de pausa con el estilo del inventario)

- **El menu de pausa (Esc) se rehizo con la misma linea visual que el inventario nuevo:** los paneles SVG de `Art/Ui/svg`, la pestaña de titulo "PAUSA", el contador de chatarra, "Esc / Cerrar" arriba a la derecha y la barra de atajos abajo. Entra desde abajo, igual que el inventario.
  - **Columna MENÚ:** Continuar (boton principal), Guardar partida, Más opciones y, separados abajo, Volver al menú principal y Salir del juego.
  - **Columna AUDIO:** sliders de Música y Efectos con el porcentaje al lado, con la paleta de la UI.
  - **Partida actual:** zona, sala, tiempo, enemigos eliminados y chatarra de la run. Solo aparece dentro de una sala de la run; en el Lab o en los menus se oculta.
- Todo lo que hacia el menu viejo sigue igual: pausa el juego, apaga la musica con el filtro, guarda los volumenes en las opciones, abre la pantalla de "Más opciones" y le pone el sonido de hover a todos los botones del juego.
- `options_menu.tscn` ahora es solo el nodo raiz: la ventana se arma por codigo, como el inventario.
- Nuevo `Scripts/UI/ui_style.gd` (`UIStyle`): colores, paneles, botones, pestaña, teclas y sliders del estilo del inventario, para reusar en otros menus.

## 2026-10-06 (victoria al vencer a Prometeo)

- **Vencer a Prometeo gana el juego.** Unos segundos despues de que explota (`victory_delay`, 3,5 s), aparece la pantalla de victoria con las estadisticas de la run, y el boton "Volver al laboratorio" lleva al Lab.
  - Funciona igual desde la run normal, la sala de prueba o el menu de debug, porque no depende de la zona en la que estes.
- Texto de la pantalla, segun el lore del GDD: "¡GANASTE EL JUEGO!" y "Venciste a Prometeo, el androide que automatizó la justicia y lideró la rebelión. Sin su líder, la rebelión se apaga. Victoria te espera en el laboratorio."
- `show_win_screen` del jugador ahora acepta titulo y subtitulo opcionales. Si no se pasan, muestra los textos de siempre.
- `GameData.win_run()` junta en un solo lugar lo que pasa al ganar la run: marca la victoria, guarda y devuelve el Lab. La usan la puerta del ultimo jefe y Prometeo.

## 2026-10-06 (zona 3 conectada, entrada de Prometeo y nombres de zonas)

- **La zona 3 ya forma parte de la run.** Al cruzar la puerta del boss 2 se pasa a la zona 3, con la misma logica de 7 a 10 salas antes del jefe.
  - Las salas salen de `Level3_Room1` a `Level3_Room3` (todo `Level3_Room*` que no sea de jefe entra solo al pool).
  - Despues va `Level3_Room4BossFight` y, al ganarle a Prometeo, se gana la run y se vuelve al Lab.
  - La zona 3 todavia no tiene tienda de Ygor ni musica propia: no aparece la tienda y las salas quedan en silencio en vez de arrastrar el tema de otra zona.
- **Entrada de Prometeo**, armada igual que la cinematica del boss 2 (`Scripts/Enemies/prometeo_intro.gd`):
  - Se congela al jugador y la camara va hasta el boss.
  - El humo se junta en un remolino, el cuerpo sale de la sombra estirandose y Prometeo ruge con brasas y el titulo "PROMETEO", sin subtitulo.
  - La camara vuelve al jugador con el zoom normal de la pelea (el que tenia antes de la cinematica), y recien ahi aparece la barra de vida y arranca la pelea.
  - Se ajusta con `intro_delay`. `intro_subtitle` queda vacio; si se le pone texto, sale debajo del nombre.
- Los carteles de cambio de fase de Prometeo dicen solo "FASE 2" y "FASE 3", sin subtitulo.
- **Zonas con nombre propio:** Zona 1 "Distrito Asphodel", Zona 2 "La Cripta" y Zona 3 "El Núcleo".
  - El cartel de inicio de sala ahora dice, por ejemplo, "LA CRIPTA / SALA - 3". En las salas de jefe dice "SALA DEL JEFE".
  - En el codice, el aviso dice "¡NUEVA ZONA DESCUBIERTA!" y la zona 3 se descubre al llegar.
  - La zona 2 ya no se llama "Núcleo de Mutación" para no chocar con la zona 3; tambien se ajusto la descripcion del boss 1, que la nombraba.
- **Iconos nuevos del codice** (archivos nuevos, los viejos siguen en el proyecto):
  - Zonas: un recorte del piso de cada zona (`Art/Codex/zona1..3_codex_icon.png`).
  - Jefe 2: el slime de verdad, en vez del placeholder (`Art/Enemy_Boss_2/boss2_codex_icon.png`).
  - Jefe 3: entrada nueva "Prometeo", con Lázaro en sombra (`Art/Enemies/Prometeo/prometeo_codex_icon.png`). Se desbloquea al vencerlo.

## 2026-10-06 (lanzallamas del jugador con la llamarada de Prometeo)

- **La sinergia Lanzallamas ahora usa la misma llamarada de particulas que el lanzallamas de Prometeo**, en vez del sprite descargado. El sprite (`Art/Effects/FlameStreamAnim.tres`) sigue en el proyecto.
  - El fuego crece junto con el alcance mientras se mantiene el disparo (de 55 a 125 px en 0,3 s, igual que antes) y deja estela al girar el arma.
  - Al soltar el disparo se corta la emision y las ultimas llamas se apagan solas antes de borrarse.
- **La zona que quema ahora es un cono del mismo tamaño que el fuego** (22 grados hacia cada lado), en vez del rectangulo finito de 22 px. Pega a todo lo que se ve adentro de la llamarada, asi que agarra mas enemigos que antes. Se puede cerrar con `cone_half_angle_degrees` en `FlameStream.tscn`.
- `use_particle_flame` en `FlameStream.tscn` vuelve al sprite viejo si hace falta.
- La llamarada quedo en un script propio, `Scripts/Effects/flame_cone_particles.gd`, que usan el jugador y Prometeo. Si se retoca ahi, cambian los dos.

## 2026-10-06 (boss 3: Prometeo)

- **Nuevo boss final, Prometeo** (`Scenes/Enemies/Boss3_Prometeo.tscn`). Es un espejo de Lazaro: usa todas las armas del jugador, cambia de arma cada 2 o 3 ataques, dashea y esquiva. La pelea esta pensada para esquivar y sobrevivir, no para pegarle a una bolsa de vida.
  - Sprite provisional: el de Lazaro teñido de negro (como una sombra) y 1,5 veces mas grande, con un aura de humo. Los frames son una copia aparte (`Art/Enemies/Prometeo/prometeo_frames.tres`), asi que cambiar el sprite del jugador no lo toca.
  - **Armas a distancia:** pistola (apunta adonde vas a estar), escopeta (se acerca con un dash y tira un abanico), uzi (rafaga moviendose), minigun (carga, despues barre con limite de giro), lanzallamas (cono de fuego) y colmena (abejas que te siguen un rato).
  - **Armas melee:** hacha (corte en arco), daga (estocadas encadenadas) y maza (salto con circulo de impacto, onda expansiva y anillo de balas).
  - Todos los ataques tienen aviso: linea naranja para los disparos y zona roja para los golpes. El dash del jugador atraviesa todo, como con cualquier daño.
- **IA:**
  - Orbita al jugador a la distancia que le conviene al arma que tiene. Elige la proxima arma segun la distancia y la fase, y nunca repite la anterior.
  - Castiga el dash: si el jugador gasta el dash, ataca enseguida.
  - Si te le pegas cuando tiene un arma de distancia, se aleja con un dash.
  - Esquiva algunas balas del jugador con un dash lateral invulnerable (35% / 50% / 65% de probabilidad segun la fase, con enfriamiento).
- **Fases (2600 de vida):**
  - **Fase 1:** pistola, escopeta, uzi, hacha y daga.
  - **Fase 2 (65%), "Espejo":** se suman minigun, lanzallamas, colmena y maza. Prometeo se desdobla y aparece un clon violeta con barra propia. El clon tiene el 18% de la vida y dura 18 s; usa solo armas de distancia, pega el 75% y ataca mas lento. Mientras el clon esta vivo, el original prefiere el cuerpo a cuerpo.
  - **Fase 3 (30%), "El fuego robado":** el clon se deshace y Prometeo se prende fuego. Va mas rapido, despues de cada golpe melee remata con la escopeta, y cada 4 acciones salta al centro y tira espirales de fuego.
  - En cada cambio de fase aparece un titulo, se borran las balas en pantalla y tiene 2 s de invulnerabilidad. Se puede poner musica distinta para las fases 2 y 3 (`phase_two_music` / `phase_three_music`).
- No recibe empuje y los golpes no lo frenan. El congelamiento le dura como mucho 0,8 s.
- Scripts nuevos:
  - `Scripts/Enemies/boss3_prometeo.gd`: el cerebro (movimiento, IA, fases y clon).
  - `Scripts/Enemies/prometeo_arsenal.gd`: las armas y sus ataques.
  - `Scripts/Enemies/boss_bar_helper.gd`: la barra grande de vida.
  - `Scripts/Effects/prometeo_telegraph.gd`: los avisos.
  - `Scripts/Effects/prometeo_flame_cone.gd`: el lanzallamas.
  - `Scripts/Projectiles/prometeo_projectile.gd` y `Scenes/Enemies/prometeo_projectile.tscn`: las balas.
- **Sala de prueba:** `Scenes/Rooms/Level3_BossPrometeo_Prueba.tscn`, una copia de la sala del boss 2 con musica provisional. Esta en el menu de debug, en teletransportes y en enemigos.
- **Pendiente:**
  - Musica propia.
  - Entrada del codice.
  - Ajustar `arena_half_extents` (por defecto 300x200 alrededor de donde aparece) a la sala final de la zona 3.

## 2026-10-04 (zona 3: colisiones del tileset)

- **Colisiones de `Tile_set_Area3_CursedLand.tres` armadas con la misma logica que las zonas 1 y 2.** Es el unico tileset que se va a usar en las salas de la zona 3. Las paredes y los objetos tienen colision de tile completo (16x16) y el piso no.
  - **Piso, sin colision (315 tiles):** la tierra plana de las plataformas, en los dos tonos (claro y oscuro), de la parte de arriba del atlas.
  - **Paredes, con colision (1078 tiles):** las caras de raices de los bordes, las raices que cuelgan debajo, los bordes de las plataformas que dan al vacio y los agujeros dentro del piso.
  - **Objetos, con colision (1117 tiles):** plantas, rocas, huevos, raices grandes y la pared con boca, de la parte de abajo del atlas (fila 35 en adelante).
  - **Sin colision:** los bordes finitos de los objetos (683 tiles con poco relleno, como puntas de raices y hojas sueltas), para que no frenen al jugador en el aire. Los 538 tiles vacios del atlas tampoco tienen colision.
- La capa de fisica del tileset pasa de layer/mask 1 a **7**, igual que `Tile_set.tres` (zona 1) y `Tile_set_Area2.tres` (zona 2), asi el jugador, los enemigos y las balas chocan igual que en el resto del juego.

## 2026-10-04 (master boss 1 fase 1)

- **Boss 1 fase 1 remezclado y masterizado.** Se armo a partir de los 7 stems del proyecto de Cakewalk y quedo en `Audio/Music/Boss1_Fase1_master.ogg`, a -14 LUFS con pico real de -1 dBTP, como el resto de los temas. El `Boss-Fight.ogg` original queda en el proyecto.
  - Graves: el bajo electrico tiene el sub y suma armonicos para que se escuche en parlantes chicos. Las cuerdas graves llevan el golpe ritmico y se les saco el barro de 250 Hz que chocaba con el piano.
  - Pianos y coro: se recorto la zona de 300-420 Hz, donde se amontonaba todo.
  - Melodia (cuerdas staccato) y leitmotiv: suben y tienen mas presencia en 2,5-3 kHz para quedar adelante.
  - Las melodias, el coro y un poco de los pianos comparten una reverb.
  - En el bus master hay compresion suave de pegamento y un poco de brillo arriba, porque el original sonaba muy oscuro.
- La pista "Instrumento" (Vista Synth, compases 5 a 12) queda afuera, igual que en el proyecto (estaba fuera del solo) y en el `.ogg` original.
- **Loop:** el tema dura 172 compases exactos (275,2 s) y repite desde el principio (`loop = true`, `loop_offset = 0`). La cola de los ultimos compases suena encima del arranque. El original duraba 0,16 s de mas y hacia un corte en cada vuelta.
- `Level1_Room15-BossFight.tscn` y `Level1_Room16-BossFight2.tscn` usan el master nuevo, a -5 dB como la sala del boss 2 (antes -6 dB, con un archivo mucho mas bajo).
- Los scripts de mezcla y de costura del loop quedaron en `Herramientas/` en la carpeta de musica (`mezcla_boss1_fase1.py`, `costura_inicio.py`).

## 2026-10-03 (boss 2: vuelta al loop)

- **Los temas del boss 2 ya no cortan de golpe al repetir.** Se agrego un remate en los dos ultimos compases que lleva de vuelta al principio del loop:
  - Redoble de taiko en crescendo (corcheas y despues semicorcheas).
  - Corrida de cuerdas que desemboca en la primera nota del loop (Sol# 4).
  - Campanada que anuncia la vuelta.
- Las notas estan en pistas nuevas de Cakewalk (Taiko 2, String Orchestra y Tubular Bells 2), asi que el resto del arreglo quedo igual.
- Se exportaron dos compases de mas para que las colas y la reverb del remate suenen encima del arranque del loop, en vez de cortarse.
- Los ultimos 10 ms de cada tema se funden con el audio que esta justo antes del `loop_offset`, asi la onda queda continua y no hace "click" en cada vuelta (`Herramientas/costura_loop.py` en la carpeta de musica).
- `Audio/Music/Boss2_Fase1.ogg` y `Boss2_Fase2.ogg` se reemplazaron por los masters nuevos, a -14 LUFS con pico real <= -1 dBTP. Los `loop_offset` no cambian: 15,238 s y 5,714 s.

## 2026-10-03 (master Ost Batalla)

- **Ost Batalla remezclada y masterizada:** se mezclo a partir de los 9 stems del proyecto de Cakewalk y quedo en `Audio/Music/Ost-Batalla_master.ogg`, a -14 LUFS con pico real de -1 dBTP, igual que el resto de los temas. Antes picaba +1 dBFS, o sea que saturaba.
- `scene_transition.gd` usa el master nuevo en la zona 1, con el mismo ajuste de -0,9 dB que Asphodel B, asi los dos temas suenan parejos. El `Ost-Batalla.ogg` original queda en el proyecto.
- **Fix (pop raro en la bateria):** la pista Electro Pop tenia 412 notas de duracion cero, que no se ven en el piano roll pero el sampler las dispara igual. Eran bombos y toms a velocidad 127 fuera de la grilla (por ejemplo el compas 16, tiempo 4.27, cada 8 compases), hi-hats y notas en C-1. Se borraron en Cakewalk con Proceso > Deglitch (duracion < 10 ms), se reexportaron las baterias y se rehizo el master. El pop tambien estaba en el `Ost-Batalla.ogg` original; con la compresion de la bateria se notaba mas.
- Se arreglo la costura del loop: el tema terminaba con la onda en -0,19 y volvia a arrancar en 0, lo que hacia un "click" en cada vuelta. Ahora tiene un micro fundido de 6 ms y la cola de la reverb suena sobre el arranque.

## 2026-10-03 (menu de slots)

- **Menu de seleccion de slot renovado** (`newgame.tscn` / `newgame.gd`):
  - Usa el mismo fondo animado que el menu principal: Lazaro respirando detras de los barrotes, con lluvia y nieve.
  - Un degrade oscuro hacia la derecha deja ver a Lazaro y hace legibles las tarjetas.
  - Respeta las opciones "Lluvia y nieve del menu" y "Fondo animado del menu".
- **Slots como tarjetas:**
  - Cada tarjeta muestra el numero grande, "PARTIDA GUARDADA" o "SLOT LIBRE", el nivel maximo, el tiempo jugado, los despliegues y la fecha de guardado.
  - Los slots libres muestran "Nueva partida" con un "+" que late.
  - Las tarjetas entran en cascada desde la derecha con un rebote y tienen los FX de boton del menu principal (`ButtonFX`): brillo, borde electrico, chispas y destello.
- **Borrar ahora pide confirmacion:** el primer click cambia el boton a "¿SEGURO?" durante 2,5 s y recien el segundo borra. La tarjeta sale hacia la derecha y vuelve como slot libre.
- **Popup del tutorial con el estilo nuevo:**
  - Panel oscuro con borde de acento, botones con FX y entrada con rebote.
  - Se puede cancelar con un click afuera o con Esc; antes no habia forma de cerrarlo.
- El titulo nuevo, "SELECCIONÁ UN SLOT", entra con una linea de acento que se estira, y "VOLVER" quedo abajo a la izquierda con FX.
- Se sacaron del `.tscn` el tinte turquesa (`ColorRect`) y el `Label` viejo del titulo, que ahora se arma por codigo.

## 2026-10-02 (boss 2: fase 2 y musica)

- **Musica nueva del boss 2** en `Audio/Music/`, masterizada a -14 LUFS. Esta en Do# frigio como la Cripta y usa recursos del boss 1: coro con acordes largos, pulso de octavas en cuerdas, arpegio de piano de 12 notas y una melodia de notas largas.
  - `Boss2_Fase1.ogg`, "La Cosa de la Cripta": 126 BPM (1,5 veces el tempo de la Cripta), pesada y a medio tiempo, con un ritmo de 3+3+2 que imita los saltos del blob. Tiene 8 compases de intro y despues repite en bucle desde el compas 9 (`loop_offset` 15,238 s).
  - `Boss2_Fase2.ogg`, "Despertar": 168 BPM (el doble que la Cripta). Abre con 4 compases que duran lo mismo que la cinematica (5,7 s) y el golpe de entrada cae justo cuando vuelve la pelea. En la seccion B aparece el motivo de Lazaro. Repite en bucle desde el compas 5 (`loop_offset` 5,714 s).
  - Los proyectos de Cakewalk, los bocetos MIDI y los masters quedaron en la carpeta de musica de Frankengun, junto con `Herramientas/masterizar_con_intro.py`, que masteriza temas con intro y bucle.
- **Boss 2 con fase 2 "Despertar"** (`boss2.gd`), con la misma logica que el boss 1 pero sin cambiar de sala:
  - Al 50% de vida se vuelve invulnerable, ruge, sacude la camara y muestra "FASE 2: DESPERTAR"; la musica de la fase 1 se apaga en 1,4 s.
  - Despues viene la misma cinematica del boss 1: jugador congelado, titulo, zoom al boss, rugido y curacion del 20% con particulas, y zoom de vuelta. Arranca la musica de la fase 2.
  - En la fase 2 todo va 1,5 veces mas rapido (patrones, persecucion, mordida), tira una tanda mas de escupitajos y los saltos tardan un poco menos en avisar, aunque siguen avisandose.
  - Durante la transicion los ataques que estaban en curso no lastiman al jugador congelado y los mutantes invocados se quedan quietos.
  - Todo se ajusta desde el inspector, en el grupo "Boss Fase 2 (Despertar)": umbral, curacion, multiplicador, musica y titulo.
- `Level2_Room14BossFight.tscn` ahora tiene su nodo `Boss_Fight_Music` (fase 1, bus Music, -5 dB como la musica de zona).

## 2026-10-02 (fix modo ventana)

- **Fix (modo ventana):** el juego ahora arranca en ventana de 1600x900 (Project Settings: `display/window/size/mode` = Ventana, con `window_width_override`/`window_height_override`) y `GameSettings` lo pasa a pantalla completa al abrir si esa es la opcion guardada (por defecto si). Antes arrancaba en pantalla completa y Windows guardaba el tamaño de la pantalla entera como "tamaño de ventana": al elegir "Ventana" el juego quedaba trabado en pantalla completa exclusiva. Probado: pantalla completa -> ventana -> pantalla completa funciona, y arrancar con "Ventana" guardado abre en ventana con barra de titulo.
- **Fix:** `game_settings.gd` tenia una linea con sangria de mas (`_center_window()`, linea 165) que impedia compilar el script y abrir el juego.

## 2026-10-02 (pantalla de opciones)

- **Pantalla de opciones nueva con pestañas** (`Scenes/UI/options_screen.tscn` + `Scripts/UI/options_screen.gd`): el boton "Opciones" del menu principal ya no abre el menu de pausa, abre esta pantalla. Tiene 4 pestañas (Video, Audio, Efectos, Juego). Cada fila se resalta al pasar el mouse y muestra abajo una descripcion de lo que hace. Abajo hay "Restablecer pestaña" (vuelve esa pestaña a los valores por defecto) y "Volver" (tambien se cierra con Esc).
  - **Video:** modo de pantalla (completa / ventana 1600x900 / ventana sin bordes), VSync, limite de FPS (sin limite, 30, 60, 120, 144) y contador de FPS.
  - **Audio:** volumen general (bus Master), musica, efectos y "silenciar al cambiar de ventana".
  - **Efectos** (para rendimiento, se prenden/apagan por separado): polvo ambiente, luces parpadeantes, viñeta, sombras, polvo y huellas al caminar, sacudida de camara, animacion de entrada a las salas, lluvia/nieve del menu y fondo animado del menu.
  - **Juego:** brujula de enemigos e indicador de direccion de daño.
- Fondo: desenfoca lo que hay atras (el menu sigue vivo pero borroso), lo oscurece con un tinte frio y suma lineas diagonales que se mueven lento, scanlines y viñeta (`Art/Menu/Animado/options_fondo.gdshader`). Entra con fade + el panel con un rebote, y las filas aparecen en cascada al cambiar de pestaña.
- **Autoload nuevo `GameSettings`** (`Scripts/System/game_settings.gd`, clase `FxSettings`, primero en el orden de autoloads): guarda todas las opciones en `user://opciones.cfg` (mismas claves de volumen que antes, no se pierde lo guardado) y las aplica al abrir el juego. Desde cualquier script: `FxSettings.on("sombras")` devuelve si esta activada, o escuchar `GameSettings.setting_changed` para reaccionar en vivo. Para sumar una opcion: clave en `DEFAULTS` + fila en `ROWS` de `options_screen.gd`.
- **Botones con los mismos FX del menu principal** en las pestañas y en el pie de la pantalla, con un helper reutilizable: `ButtonFX.attach(boton)` (`Scripts/UI/button_fx.gd`).
- Hooks de las opciones de Efectos/Juego: `drop_shadow.gd` (grupo `drop_shadows`), `footstep_fx.gd`, `room_reveal.gd`, `tile_rain_reveal.gd`, `enemy_compass.gd` (grupo `enemy_compass`), `damage_direction_indicator.gd` y `apply_camera_shake` / `apply_custom_camera_shake` en `player.gd`. Con todo activado el juego se ve y se juega exactamente igual que antes.
- **Menu de pausa:** los sliders de Musica/Efectos ahora leen y guardan a traves de `GameSettings` (quedan sincronizados con la pantalla nueva) y hay un boton nuevo "Más opciones" que abre la pantalla completa de opciones arriba de la pausa.

## 2026-10-02 (musica continua)

- **Lab <-> Omnia sin cortes:** el tema del lab (`Laboratorio.ogg`) ahora vive en `SceneTransition` (`lab_music`) en vez de un `Audio_lab` en cada escena. Al pasar del lab a Omnia (Core_Upgrade_Room) y volver, la musica sigue sin reiniciarse, igual que entre salas de una misma zona. Se sacaron los nodos `Audio_lab` de `lab_room.tscn` y `Core_Upgrade_Room.tscn`.
- **Musica durante el inventario y las opciones:** antes la musica se cortaba al pausar porque los reproductores se pausaban con el juego. Ahora toda la musica (menu, zonas, lab, boss, tienda de Ygor) sigue sonando con el juego en pausa, y al abrir el inventario o el menu de opciones se "embotella" con un filtro pasabajos propio (`set_menu_muffle`), separado del filtro de combate/sala limpia. Al cerrar vuelve a sonar normal.

## 2026-10-02 (menu animado)

- **Menu principal con vida:** el artwork de Lazaro ahora tiene un idle. Se separaron los barrotes en su propia capa fija (`Barrotes`) y el cuerpo quedo en `menu_lazaro_cuerpo.png` (lo que tapaban los barrotes se relleno). Un shader (`Art/Menu/Animado/menu_lazaro_idle.gdshader`) deforma suave por zonas pintadas en mascaras: el pecho respira, los hombros suben al inhalar, la cabeza sube y gira apenas, y los mechones se balancean. Las manos quedan quietas porque estan agarrando los barrotes.
- El fondo tiene niebla que se mueve lento y la luz de arriba a la izquierda late suave.
- El logo de Franken-Gun flota, respira al mismo ritmo y cada tanto tiene un chispazo (`main_menu.gd`).
- Respiracion mas marcada: nuevo parametro `respiracion_fuerza` en el shader (por defecto 2.2, antes equivalia a 1).
- **Botones del menu principal con FX** (`main_menu.gd` + `Art/Menu/Animado/menu_boton.gdshader`): entran en cascada con rebote, un brillo diagonal los recorre en cascada cada tanto, con el hover crecen, se inclinan apenas, se tiñen de cian, el borde titila como electricidad y saltan chispas; al hacer click se achican, destellan en blanco, saltan mas chispas y la columna de botones da un sacudon chiquito. El boton deshabilitado (Continuar sin partida) no reacciona.
- Todo se ajusta desde `menu_lazaro_idle_material.tres` (intensidad, duracion de la respiracion, giro de cabeza, fuerza de la niebla y pulso de la luz). El artwork original `lazaro artwork.jpg` no se toco.

## 2026-10-02 (fix audio)

- **Fix (slider de Efectos):** varios sonidos no iban por el bus SFX y salian directo por Master, asi que ignoraban el volumen de Efectos de Opciones. Ahora van por SFX: compra en la tienda holografica de Ygor, recoger en el holograma de tesoro, abrir cofre, recoger carne (flesh), ataque del enemigo Follower, disparo de armas por `main_weapon.gd`, sonido de sala limpia, explosion del barril de fuego, sonido del barril de hielo y explosion del ataque aereo del Boss 1.
- La musica de la tienda de Ygor (`Ygor_music`) ahora va por el bus Music, asi respeta el volumen de musica.
- **Opciones (Musica/Efectos):** los sliders ahora usan una curva de volumen al cuadrado (el 50% suena realmente a la mitad, antes casi no cambiaba hasta llegar abajo de todo), muestran el porcentaje en la etiqueta, son mas altos y van de a 5%. El volumen elegido se guarda en `user://opciones.cfg` y se aplica al abrir el juego. Al soltar el slider de Efectos suena un efecto de prueba.

## 2026-10-01 (musica)

- **Musica nueva in-game:** se sumaron 3 temas masterizados a -14 LUFS en `Audio/Music/`: `Asphodel_B.ogg` (zona 1, Tema B), `Cripta_A.ogg` (zona 2) y `Laboratorio.ogg` (lab).
- Zona 1: `scene_transition.gd` ahora elige al azar entre `Ost-Batalla.ogg` y `Asphodel_B.ogg` cada vez que arranca la musica de la zona (al entrar desde el lab, despues de la tienda de Ygor, etc.).
- Zona 2: `Cripta_A.ogg` reemplaza al placeholder `BossFight2.ogg` en las salas `Level2_Room*`.
- Lab y sala de Core Upgrades: `Laboratorio.ogg` reemplaza a `lab.ogg` (a -5 dB, igual que la musica de zona). La sala de Core Upgrades ahora tambien va por el bus Music, asi respeta el volumen de musica de Opciones.
- Ajuste fino de volumen por tema (`_music_trim_db`) para que los temas nuevos y Ost-Batalla suenen parejos, y al entrar al lab se abre el filtro pasabajos del bus Music para que no suene apagado si venias de una sala ya limpia.
- Menu principal: `Menu_Principal.ogg` (tema terminado con el motivo de Lazaro, 2:08 en loop) reemplaza a `sn2.ogg`, mismo volumen (-3 dB) porque ambos estan a -14 LUFS. `sn2.ogg` queda en el proyecto sin usar.
- `lab.ogg` queda en el proyecto sin usar por ahora (no se borro nada). `BossFight2.ogg` sigue sonando en su sala de boss como siempre.

## 2026-09-21 (feature)

- **Feature (Boss 2 -> Lab):** el nivel 2 usaba como placeholder la MISMA sala de pelea del Boss 1 (`Level1_Room15-BossFight.tscn`) para su boss fight; `Level2_Room14BossFight.tscn` (con el Boss2 real, el 'Monstro' que salta) ya estaba armada en la escena pero nunca se usaba en la progresion real.
- `GameData.get_boss_room()` ahora elige la sala segun `current_level`: nivel 1 sigue yendo a la pelea del Boss 1, nivel 2 (>=2) va a `Level2_Room14BossFight.tscn` con el Boss2.
- La puerta de esa sala tenia `is_boss_exit_door = false` y `start_locked = false` (quedaba abierta desde el inicio, sin depender de derrotar al boss). Se cambiaron a `true`/`true`, igual que la puerta de la sala del Boss 1. Con eso, el mecanismo generico que ya existia en `combat_room.gd` (detecta a Boss2 pre-colocado por su señal `enemy_died`, cierra la puerta al entrar, la abre cuando muere) queda conectado solo, sin logica nueva: al cruzar la puerta despues de vencer a Boss2, `GameData.get_post_boss_scene()` marca la run como ganada y lleva al Lab, igual que pasa con el Boss 1.

## 2026-09-21 (fix)

- **Fix (Area 3 tilesets — colisiones en Walls/Tile_Objects):** se reconstruyeron los 3 TileSets de Area 3 (Crawling Depths, Knowledge Temple, Cursed Land). Antes cada pack tenia 3 `TileSetAtlasSource` separadas (Floor/Walls/Objects como imagenes distintas) con colision asignada en bloque por fuente; eso permitia pintar cualquier tile en cualquier layer (Floor/Walls/Tile_Objects) sin relacion real con su colision, rompiendo la logica esperada.
- Ahora cada pack usa **una sola imagen combinada** (`CrawlingDepths_Atlas.png`, `KnowledgeTemple_Atlas.png`, `CursedLand_Atlas.png`) y **una sola `TileSetAtlasSource`** compartida por los 3 TileMapLayers, igual que `Tile_set_Area2.tres`. La colision ahora es **por tile individual** (no por layer ni por fuente): tiles de Floor = sin colision, tiles de Walls = con colision, tiles de Objects = sin colision (decorativos), excepto en Cursed Land donde Objects funciona como sustituto de Walls (ese pack no trae planilla de paredes propia) y sus tiles con contenido visible si tienen colision.
- Se re-detecto que `Level3_Room2` y `Level3_Room3` tenian el TileSet en memoria desactualizado (cache) apuntando a la version vieja de 2-3 fuentes; se forzo la recarga (`CACHE_MODE_REPLACE`) para que ambas salas usen la fuente unica nueva. `Level3_Room1` ya tenia piso pintado (203 tiles) y se preservo intacto: las coordenadas del piso no cambiaron de posicion dentro del atlas.
- Verificado: Area 1 y Area 2 sin cambios (mismos tamaños de `tile_map_data` y mismos `tile_set` de siempre).

# Changelog - Proyecto Lázaro

Registro corto de los cambios grandes que vamos sumando al proyecto con Claude. Cada sesión de trabajo se agrega como una entrada nueva arriba de todo, con fecha. No es detallado línea por línea, solo lo importante de cada tanda.

## 2026-09-21
- Importados 3 tilesets placeholder gratuitos para el Área 3 (Núcleo Sepulcral): Crawling Depths, Knowledge Temple y Cursed Land, cada uno como su propio TileSet (Floor sin colisión, Walls con colisión completa, Tile_Objects sin colisión por defecto).
- Level3_Room1/2/3 reasignadas cada una a un tileset distinto (antes tenían el tileset de Área 2 como placeholder duplicado); el tile_map_data viejo se limpió porque no correspondía a los nuevos atlas.
- Sumado un fondo animado psicodélico (Free Trippy Animated Backgrounds) detrás de cada sala de Área 3 vía CanvasLayer + TextureRect con AnimatedTexture, uno distinto por sala.

## 2026-09-16
- Ajuste **Relámpago**: en vez de ráfaga imprecisa, la UZI dispara normal pero cada bala tiene ~35% de chance de salir como bala relámpago. Además, ahora el enemigo se tiñe de amarillo fuerte y notorio mientras dura el aturdimiento (antes casi no se notaba), tanto en el impacto directo como en cada salto de la cadena.
- Nueva sinergia **Relámpago** (UZI + Cerebro + Aguijón Mecánico + Motocicleta): la bala relámpago electrifica al enemigo impactado; la electrificación aturde y se contagia en cadena a los enemigos cercanos (con chispazos, destello y sonido).
- Fix: `get_active_ranged_weapon_id()` nunca devolvía el id del arma a rango equipada (uzi/pistola/escopeta), así que las sinergias de arma a rango (Minigun, Mente Colmena, Roadkill, Lanzallamas, y ahora Relámpago) podían no detectarse bien; ahora sí resuelve el id correctamente.
- Fix: en la daga y el hacha, el sprite del arma (`melee_sprite`) no estaba conectado en la escena, así que los tintes de color de las sinergias (Daga del Odio, Hombre Lobo) no se veían in-game; ahora se resuelve solo si falta.
- Nueva sinergia **Hombre Lobo** (hacha + Cabeza Humana + Cabeza de Perro + Aguijón Mecánico): marca a un enemigo de la sala; el hacha le hace muchísimo más daño y, al golpearlo, la marca explota (daño en área) y aparece en otro enemigo.
- Nuevo sistema de diferenciación visual para armas con sinergia: cada una tiñe el sprite de un color distinto y lo agranda un poco (Daga del Odio: rojo pulsante según vida, Arrogancia: dorado, Hombre Lobo: violeta).
- Fix: la invulnerabilidad del 10% de vida de la sala de tutorial se quedaba activada el resto de la run; ahora se desactiva apenas salís de esa sala.
- Nueva sinergia **Arrogancia** (maza + Mezcladora + Cabeza Humana + Colmena): mientras atacás con la maza, las balas enemigas que te tocan durante el swing rebotan devueltas (nerfeadas) hacia los enemigos.
- Sinergia **Daga del Odio**: subí bastante los números (daño, velocidad, alcance, crítico) y el filo ahora se tiñe de rojo cuanta menos vida te queda.
- Fix: el popup de "sinergia desbloqueada" no se disparaba para sinergias de arma cuerpo a cuerpo (solo miraba el arma a rango); ahora sí.
- Nueva sinergia **Daga del Odio** (daga + Pulmones + Cabeza Humana + Sierra Circular): cuanto menos vida tenés, más fuerte pega la daga (daño, velocidad, alcance, crítico).
- Nueva sinergia **Lanzallamas** (escopeta + 3x Cabeza de Sabueso Metálica): quema al impactar y el alcance aumenta mientras mantenés presionado el disparo.
