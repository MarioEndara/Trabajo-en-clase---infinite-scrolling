Pokédex con Scroll Infinito en Flutter


Repositorio de la práctica de Scroll Infinito. Tomé el código base que nos pasaron de la PokéAPI y lo modifiqué para que en lugar de cargar 50 pokémon de golpe y hacer 50 peticiones (lo cual tardaba bastante), fuera cargando de 20 en 20 a medida que uno baja en la pantalla.

¿Qué se hizo?
Se agregó el paquete infinite_scroll_pagination (en su versión 6.0.0).

Se cambió la lógica de red. Ahora se usa el limit y offset de la PokéAPI.

Se optimizó la carga de imágenes usando Future.wait para que las 20 imágenes de cada página se pidan al mismo tiempo y no una por una.

Se agregaron indicadores visuales: un spinner al inicio, otro al final cuando bajas, y un botón para reintentar si falla el internet.

Notas de la migración
El proyecto original tenía un problema porque usaba un paquete llamado material_ui que no es el estándar y daba error en mi versión de Flutter. Lo que hice fue regresar los imports a package:flutter/material.dart y limpiar el pubspec.yaml. También tuve que arreglar el archivo de test porque daba error de compilación al buscar una clase MyApp que ya no existía.

Capturas
Aquí están las capturas de cómo corre en Chrome:


1. Cargando la primera página
https://screenshots/captura1.png

2. Bajando y cargando más
https://screenshots/captura2.png

3. Llegando al final de la lista
https://screenshots/captura3.png


# Pokédex con Scroll Infinito en Flutter

Hola, este repositorio es mi entrega para la práctica de Scroll Infinito. Tomé el código base que nos pasaron de la PokéAPI y lo modifiqué para que en lugar de cargar 50 pokémon de golpe y hacer 50 peticiones (lo cual tardaba bastante), fuera cargando de 20 en 20 a medida que uno baja en la pantalla.

## ¿Qué se hizo?
* Se agregó el paquete `infinite_scroll_pagination` (en su versión 6.0.0).
* Se cambió la lógica de red. Ahora se usa el `limit` y `offset` de la PokéAPI.
* Se optimizó la carga de imágenes usando `Future.wait` para que las 20 imágenes de cada página se pidan al mismo tiempo y no una por una.
* Se agregaron indicadores visuales: un spinner al inicio, otro al final cuando bajas, y un botón para reintentar si falla el internet.

## Notas de la migración
El proyecto original tenía un problema porque usaba un paquete llamado `material_ui` que no es el estándar y daba error en mi versión de Flutter. Lo que hice fue regresar los imports a `package:flutter/material.dart` y limpiar el `pubspec.yaml`. 

Además, tuve que actualizar las dependencias nativas de Android (Gradle, el Plugin de Android y Kotlin) para que el proyecto viejo fuera compatible con la versión actual de mi Flutter, porque de lo contrario el APK no compilaba.

## Capturas
Aquí están las capturas de cómo corre en mi celular:

**1. Cargando la primera página**
![Inicio](screenshots/captura1.png)

**2. Bajando y cargando más**
![Scroll](screenshots/captura2.png)

**3. Cargando la siguiente página**
![Final](screenshots/captura3.png)

## Cómo ejecutarlo en tu máquina
Si quieres probarlo, solo necesitas clonar el repo y correr los comandos de siempre:

```bash
git clone https://github.com/TU_USUARIO/pokemonapi_flutter.git
cd pokemonapi_flutter
flutter pub get
flutter run


