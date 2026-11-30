# NiTRON

NiTRON es un juego de carreras arcade con estética neón retro y una carretera en pseudo-3D. Esquiva el tráfico, encadena rozones para cargar el nitro y recoge monedas para mejorar tu coche.

## Capturas

| Menú principal | En carrera | Gira Neón |
| --- | --- | --- |
| <img src="docs/capturas/menu.jpg" width="225" alt="Menú principal de NiTRON con acceso a los modos de juego y al garaje"> | <img src="docs/capturas/carrera.jpg" width="225" alt="Coche en carrera con el velocímetro y el botón de nitro"> | <img src="docs/capturas/gira-neon.jpg" width="225" alt="Etapas de Gira Neón con objetivos y estrellas"> |

Las capturas muestran la versión de prueba de Gira Neón.

## Descargar APK para Android

| Versión publicada | Descarga |
| --- | --- |
| [v1.0.2](https://github.com/AndresBerre23/game_project/releases/tag/v1.0.2) | [Descargar APK](https://github.com/AndresBerre23/game_project/releases/download/v1.0.2/app-release.apk) |
| [v1.0.1](https://github.com/AndresBerre23/game_project/releases/tag/v1.0.1) | [Descargar APK](https://github.com/AndresBerre23/game_project/releases/download/v1.0.1/app-release.apk) |

Los APK publicados son versiones anteriores a Gira Neón. Inicia sesión con acceso al repositorio para descargar el archivo y ábrelo en tu Android para instalarlo.

Para probar la rama `main`, abre la última ejecución exitosa de [Compilar APK](https://github.com/AndresBerre23/game_project/actions/workflows/build-apk.yml?query=branch%3Amain+is%3Asuccess), descarga el artefacto `nitron-apk` y extrae `app-release.apk` del ZIP.

## Modos de juego

| Modo | Objetivo |
| --- | --- |
| **Infinito** | Llega lo más lejos posible y supera tu récord. |
| **Contrarreloj** | Cruza los puntos de control para ganar tiempo y evita choques que te restan segundos. |
| **Doble sentido** | Suma el doble de puntos en el carril contrario mientras esquivas el tráfico que viene de frente. |
| **Gira Neón** *(en prueba)* | Completa tres etapas con meta y objetivos opcionales. Gana estrellas para desbloquear pistas y la Estela Aurora. |

En Android puedes dirigir el coche inclinando el teléfono o manteniendo pulsado un lado de la pantalla. Con teclado puedes girar con las flechas o A/D y activar el nitro con la barra espaciadora.

Recoge monedas, esquiva conos y aceite, y aprovecha poderes como el escudo y el imán. En el garaje puedes comprar y mejorar coches, personalizarlos con luces, estelas y pegatinas, o crear uno a partir de una imagen.

## Desarrollo

El juego usa Flutter y Flame. La compilación de Android en GitHub Actions utiliza Flutter 3.50.1, el SDK de Android y JDK 21.

```bash
flutter pub get
flutter run
flutter test
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`. Consulta la [hoja de ruta](PENDIENTES.md) y el [diseño de Gira Neón](GIRA_NEON.md).
