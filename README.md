# Señal — Reproductor M3U/IPTV (Flutter)

Proyecto base para Android (y web/iOS a futuro sin reescribir nada). No incluye
ningún canal ni lista por defecto: el usuario carga la suya por URL, archivo
o texto pegado, igual que en el prototipo web.

## Requisitos

- Flutter SDK instalado (https://flutter.dev)
- Un dispositivo Android conectado, o un emulador

## Cómo correrlo

```bash
cd senal_app
flutter pub get
flutter run
```

## Cómo generar el APK para instalar

```bash
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Estructura

```
lib/
  main.dart                  # Tema visual y arranque de la app
  models/channel.dart        # Modelo de un canal
  services/m3u_parser.dart   # Interpreta el texto M3U
  services/storage_service.dart  # Guarda la última lista en el dispositivo
  screens/home_screen.dart   # Banner + carruseles por categoría
  screens/player_screen.dart # Reproductor de video (HLS vía ExoPlayer)
  widgets/load_list_sheet.dart   # Hoja para cargar por URL/archivo/texto
```

## Notas

- A diferencia del prototipo web (que corre en una vista previa con red
  restringida), aquí "Desde URL" funciona directo: la app puede hacer
  peticiones HTTP normales.
- La reproducción usa `video_player` (ExoPlayer en Android), que soporta HLS
  nativamente — no se necesita hls.js como en la web.
- Si un canal no carga, el error que se muestra viene directo de la
  excepción del reproductor; típicamente indica si el servidor bloqueó la
  conexión o si el stream ya no existe.
