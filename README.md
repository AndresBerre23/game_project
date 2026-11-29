# NiTRON

Juego de carreras arcade con estética neón retro y vista **pseudo-3D**. La cámara va detrás del coche, la carretera tiene curvas y colinas, y tienes que esquivar el tráfico pasando lo más cerca posible.

## Cómo se juega

- **Girar:** inclina el teléfono o mantén pulsado un lado de la pantalla. En computadora: flechas o A/D.
- **Rozones:** pasar muy cerca de un coche sin chocar da puntos, sube el combo y carga el nitro.
- **Nitro (N₂O):** más velocidad, zoom y atraviesas el tráfico. En computadora: barra espaciadora.
- **Monedas y poderes:** imán, escudo, puntos ×2 y nitro. Evita conos y aceite.
- **Modos:** Infinito, Contrarreloj y Doble sentido.

Con las monedas compras y mejoras coches en el garaje y los personalizas con luz bajo el coche, llama del nitro, estela, matrícula y pegatinas. También puedes **crear tu propio coche** con una foto, con una imagen generada por IA (la app te da el prompt) o subiendo una imagen.

## Requisitos

- Flutter 3.50 o superior (`flutter upgrade`).
- Java 21 para compilar en Android.

```bash
flutter pub get
flutter run            # en el teléfono o emulador
flutter test           # pruebas
flutter build apk      # APK de release
```

GitHub Actions compila el APK en cada push; descárgalo en la pestaña *Actions*, en el artefacto `nitron-apk`. Al crear un tag `v*` se publica como release.

## Estructura

```
lib/
  main.dart               App y tema
  tema.dart               Colores neón
  data/                   Catálogo de coches, progreso guardado, misiones
  game/                   Motor pseudo-3D (Flame): pista, tráfico, dibujo, paletas
  screens/                Splash, menú, partida + HUD, garaje, misiones, ajustes, crear coche
  servicios/              Audio, silueta y procesado de imágenes
  widgets/neon.dart       Componentes de interfaz neón
arte/                     Fuentes: coches originales, coches traseros (SVG) y splash
assets/                   Imágenes optimizadas (WebP) y sonidos
```

La hoja de ruta está en [PENDIENTES.md](PENDIENTES.md).
