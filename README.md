<p align="center">
  <img src="assets/banner.svg" alt="BOUNDRY" width="100%">
</p>

<h1 align="center">BOUNDRY</h1>

<p align="center">
  <b>Construye la máquina. Deja que la bola trabaje.</b><br>
  <sub>Pinball · Incremental · Construcción modular</sub>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Godot-4.5%2B-478cbf?logo=godotengine&logoColor=white" alt="Godot 4.5+">
  <img src="https://img.shields.io/badge/estado-prototipo%20v0.2-ff4f8b" alt="Estado: prototipo v0.2">
  <img src="https://img.shields.io/badge/hecho%20con-GDScript-6c6c9a" alt="GDScript">
</p>

---

**BOUNDRY** es un juego indie donde el tablero de pinball no viene dado: **lo construyes tú**.

Cada rebote, cada bumper y cada combo genera recursos. Con ellos desbloqueas piezas nuevas, las colocas donde quieras y las combinas hasta que el tablero se convierte en una máquina que juega casi sola. Aquí no solo subes números: diseñas el circuito que los produce.

## El bucle

```mermaid
flowchart LR
    A["🎯 Lanza la bola"] --> B["💥 Golpea piezas<br>y encadena combos"]
    B --> C["◆ Gana recursos"]
    C --> D["🔧 Desbloquea y<br>coloca piezas"]
    D --> E["⚙️ Tu tablero<br>rinde más"]
    E --> A
```

## Pilares

> **El tablero es la mecánica.**
> Construirlo y reorganizarlo es el centro del juego, no un adorno.

> **Decisiones, no solo números.**
> Cada mejora tiene que notarse y abrir caminos nuevos.

> **Sinergias.**
> Las piezas se potencian entre sí. Optimizar la máquina *es* el juego.

> **Física en la que puedes confiar.**
> La bola tiene que sentirse bien y comportarse siempre igual.

## v0.1: la primera bola

El primer prototipo jugable ya está aquí. Es pequeño, pero la bola rueda, rebota y paga.

- [x] **Tablero** con paredes, carril de lanzamiento, rampas y drenaje
- [x] **Lanzador con carga**: cuanto más mantienes la tecla, más fuerte sale la bola
- [x] **Flippers** izquierdo y derecho
- [x] **Bumpers** que repelen la bola, se iluminan y dan puntos
- [x] **Combos**: los golpes seguidos suben el multiplicador (+0.1 por golpe, hasta **×5**). Si pasa 1.5 s sin golpes o pierdes la bola, el combo se rompe
- [x] **Moneda ◆** con textos flotantes en cada impacto
- [x] **Física estable**: detección continua de colisiones para que la bola nunca atraviese una pared

## v0.2: el taller

La moneda ya sirve para algo: **construir tu propio tablero**.

- [x] **Taller** a la derecha de la pantalla: compra piezas con ◆
- [x] **Colocación con el ratón** y vista previa en verde o rojo según si la posición es válida
- [x] **Precio creciente**: cada pieza que compras encarece la siguiente del mismo tipo
- [x] **Anillo**, la primera pieza de sinergia: se atraviesa, da pocos puntos y suma **+2 al combo**. Ponlo antes de un bumper y cobra el multiplicador
- [x] **Más feedback**: estela de la bola y bumpers que laten al golpearlos

| Pieza | Precio base | Qué hace |
|---|:-:|---|
| Bumper | ◆ 30 | Repele la bola. 10 puntos por golpe |
| Anillo | ◆ 60 | Se atraviesa. 5 puntos y +2 al combo |

> [!TIP]
> Las piezas son escenas independientes y sus datos viven en `resources/parts/*.tres`. Para añadir una pieza nueva al taller: crea su escena, su `.tres` y súmala a `PartCatalog`.

### Controles

| | Acción | Teclas |
|:-:|---|---|
| ◀ | Flipper izquierdo | `A` · `←` |
| ▶ | Flipper derecho | `D` · `→` |
| ▲ | Lanzar | Mantén `Espacio` · `↓` para cargar y suelta para disparar |
| 🛠️ | Colocar pieza | Elige una en el taller y haz clic izquierdo en el tablero |
| ✖ | Cancelar colocación | Clic derecho · `Esc` |

## Lo que viene

- 🧲 **Más piezas**: rampas, imanes, portales, multiplicadores…
- 🛠️ **Construcción avanzada**: mover, vender y mejorar piezas
- 🤖 **Automatización** progresiva
- 🔁 **Prestigio** y progresión a largo plazo
- 🗺️ **Zonas** y componentes nuevos

## Hoja de ruta

| Fase | Objetivo | Estado |
|:-:|---|:-:|
| 1 | Conceptualización: identidad, fantasía y diferenciadores | 🟡 En curso |
| 2 | Game Design Document | ⚪ Pendiente |
| 3 | Diseño técnico y arquitectura | ⚪ Pendiente |
| 4 | Prototipo jugable (física + piezas) | 🟡 v0.2 con taller |
| 5 | Expansión: economía, construcción, progresión | ⚪ Pendiente |
| 6 | Pulido: rendimiento, UI, balanceo, efectos | ⚪ Pendiente |

## Jugar el prototipo

**Requisitos:** [Godot Engine](https://godotengine.org/) 4.5 o superior (probado con 4.7.2, versión de Steam o la oficial).

1. Clona el repo.
2. En el gestor de proyectos de Godot elige **Importar** y selecciona `project.godot`.
3. Pulsa **F5**. ¡A jugar!

## Bajo el capó

<details>
<summary><b>Estructura del proyecto</b></summary>

```
assets/      sprites, audio, fuentes
scenes/      main, tablero, piezas, interfaz
scripts/
  core/        autoloads y bus de eventos
  simulation/  física de la bola y piezas
  economy/     recursos, mejoras, prestigio
  building/    edición del tablero
  ui/          interfaz
resources/   datos de piezas (.tres)
docs/        diseño y documentación
tests/       pruebas
```

</details>

<details>
<summary><b>Arquitectura</b></summary>

Los sistemas no se conocen entre sí: se comunican a través del bus de eventos `GameEvents` (autoload). Así se pueden añadir piezas o sistemas nuevos sin tocar los existentes.

```mermaid
flowchart LR
    Bumper -- part_hit --> Economy
    Ring -- part_hit<br>combo_boosted --> Economy
    HUD -- build_requested --> BuildController
    BuildController -- try_buy --> Economy
    Economy -- currency_changed<br>combo_changed --> HUD
    Economy -- points_awarded --> Main["Main<br>(texto flotante)"]
    Board["Board<br>(drenaje)"] -- ball_drained --> Main
    Board -- ball_drained --> Economy
```

| Archivo | Responsabilidad |
|---|---|
| `scripts/core/main.gd` | Controles, lanzador y respawn de la bola |
| `scripts/core/game_events.gd` | Bus de eventos global |
| `scripts/simulation/board.gd` | Paredes, carril y drenaje |
| `scripts/simulation/ball.gd` | Física de la bola |
| `scripts/simulation/flipper.gd` | Flippers |
| `scripts/simulation/bumper.gd` | Bumpers |
| `scripts/simulation/ring.gd` | Anillos |
| `scripts/economy/economy.gd` | Moneda, combos y compras |
| `scripts/building/build_controller.gd` | Vista previa, validación y colocación de piezas |
| `scripts/building/part_definition.gd` | Datos de una pieza comprable (`.tres`) |
| `scripts/building/part_catalog.gd` | Piezas disponibles en el taller |
| `scripts/ui/hud.gd` | Interfaz y taller |

</details>

---

<p align="center">
  Hecho con ♥ y física de rebotes por <b>Miguel Ángel Cáceres Ríos</b><br>
  <a href="https://github.com/miguelacaceresrios">@miguelacaceresrios</a>
</p>
