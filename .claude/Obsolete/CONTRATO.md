# CONTRATO DEL PROYECTO — Juego Traductor

> Documento de especificación funcional y técnica.  
> Versión 0.1 — generada en sesión inicial a partir de descripción verbal del producto.

---

## 1. Visión General

**Nombre tentativo:** Juego Traductor (nombre final pendiente)  
**Plataforma:** Android, iOS, Web (Flutter)  
**Motor de juego:** Flutter + Flame Engine (2D game engine sobre Flutter)  
**Género:** Typing game / RPG de acción top-down  
**Referencia visual:** Brotato (vista cenital 2D, sprites 2D, mundo con enemigos)

El jugador avanza por capítulos eliminando hordas de zombies. La única forma de atacar es **traducir palabras correctamente usando el teclado físico o virtual del dispositivo**. El juego combina mecánicas de mecanografía/traducción con un entorno de acción 2D.

---

## 2. Modos de Juego

### 2.1 Modo Local (Campaña)

- Un solo jugador.
- Mundo con historia dividida en **capítulos**.
- Cada capítulo tiene: mapa propio, horda de zombies con cantidad definida, jefe final opcional, y palabras temáticas (vocabulario contextual al capítulo).
- Al completar un capítulo se desbloquea el siguiente.
- El jugador tiene un **personaje** con estadísticas (vida, velocidad de ataque, etc.) que pueden crecer entre capítulos.

### 2.2 Modo Multijugador

> **⚠️ AMBIGÜEDAD DETECTADA:** El usuario mencionó modo multijugador sin especificar si es:
> - (a) Cooperativo online (varios jugadores vs. zombies juntos)  
> - (b) Competitivo online (carrera de traducción, quién mata más)  
> - (c) Local en el mismo dispositivo (turnos o pantalla compartida)  
>
> **Decisión provisional:** Se asume **competitivo online** (dos o más jugadores compiten por traducir más palabras y matar más zombies en la misma ronda). Esta decisión debe confirmarse antes de implementar.

- Partidas en salas con código o matchmaking.
- Cada jugador ve su propia pantalla/estadísticas.
- Al final de la ronda se muestra un marcador comparativo.
- Infraestructura propuesta: **Firebase Realtime Database o Supabase** para sincronización de estado en tiempo real.

---

## 3. Mecánica de Juego Central

### 3.1 Flujo de combate

1. Los zombies aparecen en el mapa y caminan hacia el personaje del jugador.
2. Cada zombie tiene una **palabra en el idioma de origen** flotando sobre su cabeza (visible en el mundo del juego).
3. El jugador escribe la **traducción correcta** de esa palabra usando el teclado.
4. Al validar la traducción:
   - **Correcto:** el zombie muere (animación de muerte). Puede generarse un disparo/ataque visual desde el personaje.
   - **Incorrecto:** la palabra se sacude visualmente, el jugador pierde tiempo (y los zombies avanzan).
5. El jugador puede borrar lo que escribió y reintentar.
6. Si un zombie llega al personaje: el personaje pierde vida (daño por tiempo/contacto).

### 3.2 Entrada del jugador

- Input principal: **teclado** (físico en PC/web, virtual en móvil).
- El campo de texto es siempre visible en la parte inferior de la pantalla.
- El jugador puede escribir libremente; la app valida la palabra al presionar Enter o al completar un match exacto.

> **Decisión de diseño:** La validación puede ser on-the-fly (en tiempo real, letra a letra) o al presionar Enter. Se recomienda **Enter** para no penalizar errores tipográficos intermedios.

### 3.3 Selección de objetivo

- Si hay múltiples zombies en pantalla, el jugador **elige implícitamente** su objetivo escribiendo la traducción que corresponde a cualquier zombie visible.
- Si la traducción coincide con más de un zombie a la vez, se mata al más cercano.
- El jugador puede también **seleccionar manualmente** un zombie (tap o click) para fijar el objetivo.

### 3.4 Par de idiomas

> **⚠️ AMBIGÜEDAD DETECTADA:** No se especificó el par de idiomas.  
> **Decisión provisional:** Español → Inglés como par principal (dado el mercado y nombre del proyecto). La arquitectura debe soportar múltiples pares configurables (Inglés → Francés, etc.) aunque inicialmente solo se implemente uno.

---

## 4. Sistema de Palabras

### 4.1 Banco de palabras

- Palabras almacenadas **localmente en JSON/SQLite** para funcionar offline (modo campaña).
- Cada palabra tiene: `id`, `idioma_origen`, `idioma_destino`, `texto_origen`, `texto_destino`, `nivel_dificultad` (1-5), `categoria` (animales, verbos, colores, etc.).
- El vocabulario de cada capítulo es un subset curado del banco general, temático al capítulo.

### 4.2 Dificultad progresiva

- Capítulos tempranos: palabras cortas, nivel 1-2.
- Capítulos avanzados: palabras compuestas, nivel 3-5, mayor velocidad de zombies.
- La dificultad de la palabra y la velocidad del zombie escalan juntas.

### 4.3 Aceptación de respuestas

- Se acepta la respuesta ignorando mayúsculas/minúsculas.
- No se aceptan errores tipográficos (debe ser la traducción exacta).
- Para palabras con variantes válidas (e.g., "color"/"colour"), todas las variantes aceptadas se listan en el banco de datos.

---

## 5. Personaje y Progresión

### 5.1 Estadísticas del personaje

| Estadística       | Descripción                                              |
|-------------------|----------------------------------------------------------|
| Vida (HP)         | Cuánto daño puede recibir antes de morir                |
| Velocidad ataque  | Tiempo mínimo entre kills validados (anti-spam)         |
| Radio de defensa  | Distancia a la que los zombies empiezan a hacerle daño  |

### 5.2 Progresión entre capítulos

- Al terminar un capítulo se otorgan puntos de experiencia (XP) o monedas.
- El jugador puede usar los recursos para mejorar estadísticas (similar a Brotato).
- Las mejoras son persistentes en la campaña.

### 5.3 Game over

- Si el personaje muere (HP = 0), el capítulo se reinicia desde el inicio.
- No hay checkpoints dentro de un capítulo (a menos que se defina uno por dificultad).

---

## 6. Estructura de Capítulos

### 6.1 Anatomía de un capítulo

```
Capítulo
├── Introducción (texto/cutscene breve, opcional)
├── Oleadas (N oleadas de zombies, cantidad creciente)
│   ├── Oleada 1: N zombies lentos, palabras fáciles
│   ├── ...
│   └── Oleada final: zombies rápidos + jefe (opcional)
├── Resultado (XP ganado, palabras aprendidas, palabras falladas)
└── Transición al siguiente capítulo
```

### 6.2 Jefe de capítulo

- El jefe tiene más HP: requiere N traducciones correctas consecutivas para morir.
- Palabra del jefe puede ser una frase corta en lugar de una sola palabra.

---

## 7. Interfaz de Usuario

### 7.1 Pantallas principales

| Pantalla               | Descripción                                               |
|------------------------|-----------------------------------------------------------|
| Menú principal         | Selección de modo (Local / Multijugador), ajustes         |
| Selección de capítulo  | Mapa de capítulos desbloqueados (modo local)              |
| Pantalla de juego      | Vista top-down del mapa + campo de texto en la parte inf. |
| Resultado de capítulo  | Estadísticas, XP, palabras falladas                       |
| Sala multijugador      | Creación/unión de sala, lista de jugadores, inicio        |
| Ajustes                | Par de idiomas, volumen, tamaño de texto del input        |

### 7.2 HUD en pantalla de juego

- Barra de vida del personaje (parte superior izquierda).
- Campo de texto (parte inferior, siempre enfocado).
- Indicador de oleada actual / zombies restantes.
- En multijugador: puntuación de cada jugador en tiempo real.

---

## 8. Arquitectura Técnica

### 8.1 Stack

| Capa                | Tecnología                                          |
|---------------------|-----------------------------------------------------|
| UI + Lógica         | Flutter 3.x + Dart                                  |
| Motor de juego 2D   | Flame Engine (flame_audio, flame_svg, etc.)         |
| Estado de la app    | Riverpod (gestión de estado fuera del game loop)    |
| Estado del juego    | Flame's internal component system                   |
| Base de datos local | SQLite via `sqflite` o `drift`                      |
| Multijugador        | Firebase Realtime DB o Supabase Realtime             |
| Assets              | Sprites 2D, tilemaps (Tiled), efectos de sonido     |

### 8.2 Estructura de carpetas propuesta

```
lib/
├── core/
│   ├── constants/       ← colores, tamaños, strings globales
│   ├── theme/           ← AppTheme
│   └── utils/           ← helpers, extensiones
├── features/
│   ├── sandbox/         ← pantalla de prueba durante desarrollo
│   ├── menu/            ← menú principal y navegación
│   ├── campaign/        ← lógica y UI de modo campaña
│   │   ├── data/        ← repositorio de capítulos y palabras
│   │   ├── domain/      ← entidades y casos de uso
│   │   └── presentation/← screens y widgets
│   ├── game/            ← Flame game loop, componentes 2D
│   │   ├── components/  ← PlayerComponent, ZombieComponent, etc.
│   │   ├── overlays/    ← HUD, campo de texto sobre el juego
│   │   └── world/       ← mapas, generación de oleadas
│   └── multiplayer/     ← salas, sincronización en tiempo real
├── shared/
│   └── widgets/         ← widgets reutilizables entre features
└── main.dart
```

### 8.3 Flujo de datos en combate

```
[Teclado] → [InputField widget] → [GameBloc/Controller]
    → valida contra banco de palabras
    → si correcto: emite evento KillZombie al GameWorld (Flame)
    → ZombieComponent recibe evento → muere (animación)
    → ScoreController actualiza puntuación
```

---

## 9. Casos Límite

| Caso                                     | Manejo propuesto                                             |
|------------------------------------------|--------------------------------------------------------------|
| Zombie llega al personaje mientras escribe | Aplica daño; el texto escrito no se borra                  |
| Todos los zombies muertos antes de terminar de escribir | Se limpia el campo de texto automáticamente    |
| Sin conexión en modo multijugador        | Mensaje de error; redirige al menú principal                 |
| Palabra con tilde vs sin tilde           | Se acepta con o sin tilde (normalización Unicode)            |
| Dispositivo sin teclado físico           | Se despliega el teclado virtual al enfocar el campo de texto |
| Jugador escribe muy rápido (spam)        | El campo acepta un kill por segundo como mínimo (configurable)|
| Capítulo sin conexión en modo local      | Totalmente offline; todos los assets y palabras son locales  |

---

## 10. Fuera del Alcance (versión inicial)

- Editor de niveles para usuarios finales.
- Sistema de cuentas de usuario / login (puede venir en v2).
- Tablas de clasificación globales (puede venir en v2).
- Soporte para más de un par de idiomas en la versión 1.
- Modo historia con cutscenes animadas (texto estático es suficiente en v1).
- Monetización / compras dentro de la app.

---

## 11. Preguntas Abiertas (requieren decisión del producto)

1. **Modo multijugador:** ¿Cooperativo, competitivo, o ambos?
2. **Par de idiomas:** ¿Solo ES→EN en v1, o se incluye selector desde el inicio?
3. **Número de capítulos en v1:** ¿Cuántos capítulos debe tener el juego para considerarse "lanzable"?
4. **Persistencia de progreso:** ¿Se guarda localmente (solo en el dispositivo) o en la nube (requiere login)?
5. **Personaje único o seleccionable:** ¿El jugador elige entre múltiples personajes con diferentes stats?
6. **Movimiento del personaje:** ¿El personaje se mueve automáticamente al centro del mapa, o el jugador lo puede mover con teclas/joystick?
