# NiTRON — Pendientes

Hoja de ruta del juego. `[x]` = hecho, `[ ]` = pendiente.

## Decisiones tomadas

- **Vista 2.5D:** pseudo-3D estilo arcade clásico (opción B), con la cámara detrás del coche.
- **Motor:** la partida corre en [Flame](https://flame-engine.org); los menús son pantallas de Flutter.
- **Coches:** vista trasera, redibujados a mano y fieles a los originales (`arte/coches_traseros/`), exportados como WebP de 12–17 KB.
- **Lógica separada del dibujo:** el mundo se modela como carril (x) + distancia (z). Por eso el juego se ve y se juega igual en cualquier pantalla.

## Fase 0 — Arreglos inmediatos

- [x] Quitar el bloqueo por fecha del splash.
- [x] Arreglar los imports con mayúsculas (se reescribió todo `lib/`).
- [x] Aplicar el tema neón en `MaterialApp`.
- [x] Splash nativo negro con el logo (`flutter_native_splash`, incluido Android 12).
- [x] Splash animado: el logo se enciende como neón, "NiTRON" aparece letra a letra y precarga los recursos de verdad.
- [x] "Inicio" y "Menú" vuelven al menú, no al splash.
- [x] Borrar código, dependencias y assets sin uso.
- [x] `nueva_version.json` en UTF-8.
- [x] Workflow que analiza, prueba y compila el APK en cada push (y publica una release con tags `v*`).
- [x] Imágenes de coches optimizadas: de 9,8 MB a ~110 KB los 7 coches.
- [x] Configuración de Android actualizada (AGP, Gradle y Kotlin actuales; Java 21 para compilar).
- [x] README del proyecto.

## Fase 1 — Motor nuevo (Flame + pseudo-3D)

- [x] `NitronGame` con un bucle basado en `dt`.
- [x] Pista infinita por segmentos, con curvas y colinas que se vuelven más fuertes con la distancia.
- [x] Horizonte retro: sol con franjas, montañas, edificios y estrellas, con paralaje en las curvas.
- [x] Rejilla neón en el suelo, bordes y líneas de carril, y niebla en la distancia.
- [x] Tráfico que escala con la profundidad, se dibuja de lejos a cerca y queda tapado por las colinas.
- [x] Colisiones en coordenadas del mundo según el ancho real de cada coche.
- [x] Pantalla responsive: la proyección se adapta a teléfono, tablet y escritorio.
- [x] Controles: inclinación calibrada al empezar (con zona muerta y sensibilidad), táctil por mitades de pantalla y teclado (flechas o A/D, espacio para el nitro).
- [x] Pausa con botón, con "atrás" y automática al salir de la app.
- [x] Sprites en vista trasera para el jugador y el tráfico.
- [ ] Probar en un teléfono real: inclinación, rendimiento y sonido. Hasta ahora solo se probó en navegador.

## Fase 2 — Diversión

- [x] Puntos por distancia y velocidad; km/h y distancia en el HUD.
- [x] Rozones con multiplicador de combo (hasta ×10).
- [x] Nitro: se carga con rozones, acelera, da invulnerabilidad, atraviesa coches y tiene efectos de velocidad, zoom, llamas y vibración.
- [x] Dificultad progresiva: más tráfico, más rápido, más cambios de carril y más obstáculos.
- [x] Efectos: temblor de cámara, cámara lenta y destello al chocar, chispas, humo, estela de luces y vibración.
- [x] El sonido del motor cambia de tono con la velocidad.
- [x] Récord por modo y aviso de "¡NUEVO RÉCORD!".
- [x] Game Over con estadísticas y reintento con un toque.
- [x] Cuenta atrás 3-2-1 al empezar.

## Fase 3 — Progresión y personalización

- [x] Monedas en la carretera y contador que se guarda.
- [x] Garaje: comprar, elegir y ver las características de cada coche.
- [x] Mejoras de motor, nitro y manejo (4 niveles cada una).
- [x] Estilo dibujado por código: luz bajo el coche, llama del nitro, estela, matrícula y pegatina.
- [ ] Cambiar el color de la carrocería (necesita una máscara por coche).
- [x] Misiones que se renuevan y suben de dificultad con el nivel de piloto.
- [x] Recompensa diaria con racha de 7 días.
- [x] Menú principal, ajustes (volumen, controles, sensibilidad, vibración) y tutorial.

## Fase 4 — Contenido y extras

- [x] Curvas y colinas.
- [x] Escenarios cada 2,5 km: Ciudad neón, Atardecer retro, Túnel (arcos de neón) y Lluvia (con relámpagos).
- [x] Coches que cambian de carril avisando con el intermitente.
- [x] Conos y manchas de aceite.
- [x] Potenciadores: imán de monedas, escudo, puntos ×2 y recarga de nitro.
- [x] Modos: Infinito, Contrarreloj (checkpoints que suman tiempo) y Doble sentido (carril contrario con faros y puntos ×2).
- [ ] Camiones y vehículos más grandes en el tráfico.
- [ ] Generador vectorial en Dart para crear variantes de tráfico con colores aleatorios.

### Tu coche en NiTRON

- [x] Pantalla "Crear mi coche" con tres opciones: tomar foto, generar con IA (copiar prompt) y subir imagen.
- [x] Cámara con silueta neón según la carrocería, esquinas de encuadre, línea a la altura de las luces y consejos.
- [x] Formulario que arma el prompt (modelo, color, detalles) y botón "Copiar prompt".
- [x] Quitar el fondo en el teléfono: relleno desde los bordes, máscara de la silueta y núcleo protegido.
- [x] Recorte, filtro de estilo neón, opción de tapar la matrícula y PNG de máx. 512 px.
- [x] Guardar el coche en el garaje y borrarlo.
- [ ] Indicador "Encuadre correcto" en tiempo real (hay que analizar la vista previa de la cámara).
- [ ] Segmentación con IA en el teléfono (ML Kit en Android, Vision en iOS) para fondos complicados.
- [ ] Borrador/pincel para corregir bordes a mano.
- [ ] Probar la cámara en Android e iOS reales.

## Antes de publicar en tiendas

- [ ] Usar nombres inventados y quitar los emblemas de marcas reales (Ferrari, Lamborghini, Kia, Mazda, Chevrolet).
- [ ] Publicar una política de privacidad (la app usa la cámara y las fotos).
- [ ] Preparar el icono y las capturas para la tienda.
- [ ] Firmar el APK/AAB con una clave propia (hoy usa la clave de depuración).
- [ ] Cambiar `applicationId` (`com.example.game_project`) por uno definitivo.

## Para desarrollar

- `flutter run`: juego normal.
- `flutter run --dart-define=AUTOPILOTO=true --dart-define=INICIO_M=4900`: conduce solo y empieza a 4,9 km. Sirve para revisar escenarios y efectos.
- `flutter test`: pruebas de la pista, el progreso y el procesado de imágenes.
