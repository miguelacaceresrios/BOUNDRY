<p align="center">
  <img src="assets/banner.svg" alt="BOUNDRY" width="100%">
</p>

<h1 align="center">BOUNDRY</h1>

<p align="center">
  <b>Construye la máquina. Sobrevive a lo que intente romperla.</b><br>
  <sub>Pinball · Roguelite · Construcción modular</sub>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Godot-4.5%2B-478cbf?logo=godotengine&logoColor=white" alt="Godot 4.5+">
  <img src="https://img.shields.io/badge/estado-prototipo%20v0.3-ff4f8b" alt="Estado: prototipo v0.3">
  <img src="https://img.shields.io/badge/hecho%20con-GDScript-6c6c9a" alt="GDScript">
  <img src="https://img.shields.io/badge/mods-preparado-5cffa1" alt="Preparado para mods">
</p>

---

**BOUNDRY** es un roguelite de pinball donde el tablero no viene dado: **lo construyes tú, run tras run**.

Cada partida empieza con un patrón de casillas distinto. Colocas bumpers, anillos y otras piezas para armar una máquina que encadene combos, mientras un enemigo patrulla el tablero intentando sabotearla: apaga tus piezas, congela tus flippers, succiona tu bola hacia el drenaje. Tus puntos son tu daño. Si se te acaban las bolas antes de vencerlo, la run termina… pero lo que aprendes y desbloqueas se queda contigo.

## El bucle

```mermaid
flowchart LR
    A["🎲 Nueva run<br>patrón al azar"] --> B["🔧 Coloca piezas<br>en las casillas"]
    B --> C["💥 Golpea y encadena<br>combos = daño"]
    C --> D{"👾 ¿Vences<br>al enemigo?"}
    D -- Sí --> E["◆ Bonus y<br>siguiente ronda"]
    E --> B
    D -- "Sin bolas" --> F["⚙️ Chatarra y<br>desbloqueos"]
    F --> A
```

## Pilares

> **El tablero es la mecánica.**
> Construirlo y reorganizarlo es el centro del juego, no un adorno.

> **Cada run es distinta.**
> Patrones, enemigos y ofertas cambian. Ninguna máquina ganadora sirve dos veces igual.

> **Sinergias.**
> Las piezas se potencian entre sí. Optimizar la máquina *es* el juego.

> **Física en la que puedes confiar.**
> La bola tiene que sentirse bien y comportarse siempre igual.

## v0.3: las runs

BOUNDRY se vuelve roguelite.

- [x] **Patrones de casillas**: cada run elige una plantilla (Panal, Anillos, Diamante, Aspa) y la muta. Quita casillas y vuelve algunas **especiales ×2**
- [x] **Rondas contra enemigos físicos**: patrullan el tablero, tienen vida y tus puntos les hacen daño. Golpearlos con la bola duele más
- [x] **Sabotajes con aviso**: un anillo rojo se cierra sobre el enemigo justo antes de actuar
- [x] **3 bolas por ronda**: si se acaban, pierdes la run
- [x] **Semillas**: cada run tiene la suya, para repetirla o compartirla
- [x] **Progreso permanente**: cada run da **chatarra** y guarda tu mejor ronda
- [x] **Preparado para mods**: piezas, enemigos, habilidades y patrones son datos que se cargan desde carpetas

### Enemigos

| Enemigo | Desde | Sabotaje |
|---|:-:|---|
| 🟢 Gremlin | Ronda 1 | Apaga una de tus piezas durante unos segundos |
| 🟣 Tragabolas | Ronda 1 | Succiona la bola hacia el drenaje |
| 🔵 Escarcha | Ronda 2 | Congela uno de tus flippers |
| 🟠 Caos | Ronda 4 | Mezcla todos los sabotajes, y es más rápido |

### Piezas

| Pieza | Precio base | Qué hace |
|---|:-:|---|
| Bumper | ◆ 30 | Repele la bola. 10 puntos por golpe |
| Anillo | ◆ 60 | Se atraviesa. 5 puntos y +2 al combo. Ponlo antes de un bumper |

Los combos suben el multiplicador +0.1 por golpe, hasta **×5**. En una casilla ×2, la pieza paga el doble.

### Controles

| | Acción | Teclas |
|:-:|---|---|
| ◀ | Flipper izquierdo | `A` · `←` |
| ▶ | Flipper derecho | `D` · `→` |
| ▲ | Lanzar | Mantén `Espacio` · `↓` para cargar y suelta para disparar |
| 🛠️ | Colocar pieza | Elige una en el taller y haz clic en una casilla libre |
| ✖ | Cancelar colocación | Clic derecho · `Esc` |
| 🔁 | Nueva run | `R` (tras perder) |

<details>
<summary><b>Historial: v0.1 y v0.2</b></summary>

- **v0.1, la primera bola:** tablero, lanzador con carga, flippers, bumpers, combos y moneda.
- **v0.2, el taller:** comprar y colocar piezas, precio creciente, el anillo y feedback visual (estela y pulso).

</details>

## Mods

BOUNDRY está pensado para que la comunidad añada contenido sin tocar el código. Todo el contenido se carga desde carpetas:

| Tipo | Carpeta | Recurso |
|---|---|---|
| Piezas | `parts/` | `PartDefinition` + su escena |
| Enemigos | `enemies/` | `EnemyDefinition` con su lista de habilidades |
| Habilidades | (dentro del enemigo) | Script que hereda de `EnemyAbility` |
| Patrones | `patterns/` | `SlotPattern` |

El juego base lee `res://resources/<tipo>/`. Cada mod es un `.pck` o `.zip` en la carpeta `mods/` de los datos del usuario, con sus archivos bajo `res://mods/<nombre_del_mod>/<tipo>/`.

> [!NOTE]
> El cargador de mods ya existe, pero todavía no se ha probado con un mod real empaquetado. La integración con **Steam Workshop** llegará más adelante con GodotSteam.

## Lo que viene

- 🛒 **Tienda entre rondas**: ofertas al azar, volver a tirar y vender
- 🔓 **Gastar la chatarra**: desbloquear piezas, patrones y pequeñas ventajas iniciales
- 🧲 **Más piezas**: rampas, imanes, portales, multiplicadores…
- 👾 **Más enemigos** y jefes cada pocas rondas
- 🚪 **Compuerta** en el carril del lanzador
- 🎮 **Steam**: logros, Workshop y run diaria con semilla compartida

## Hoja de ruta

| Fase | Objetivo | Estado |
|:-:|---|:-:|
| 1 | Conceptualización: identidad, fantasía y diferenciadores | 🟢 Roguelite de pinball |
| 2 | Game Design Document | ⚪ Pendiente |
| 3 | Diseño técnico y arquitectura | 🟡 Base modulable |
| 4 | Prototipo jugable (física + piezas) | 🟡 v0.3 con runs |
| 5 | Expansión: tienda, desbloqueos, contenido | ⚪ Pendiente |
| 6 | Pulido: rendimiento, UI, balanceo, efectos | ⚪ Pendiente |
| 7 | Steam: página, logros, Workshop | ⚪ Pendiente |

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
scenes/      main, tablero, piezas, enemigo, interfaz
scripts/
  core/        bus de eventos, registro de contenido, mods, progreso
  simulation/  física de la bola, tablero y piezas
  run/         rondas, enemigos y habilidades
  economy/     moneda, combos y compras
  building/    casillas, patrones y colocación
  ui/          interfaz
resources/
  parts/       piezas (.tres)
  enemies/     enemigos (.tres)
  patterns/    patrones de casillas (.tres)
docs/        diseño y documentación
tests/       pruebas
```

</details>

<details>
<summary><b>Arquitectura</b></summary>

Los sistemas no se conocen entre sí: se comunican a través del bus de eventos `GameEvents` (autoload). Así se pueden añadir piezas, enemigos o sistemas nuevos sin tocar los existentes.

```mermaid
flowchart LR
    Pieza["Bumper / Anillo / Enemigo"] -- part_hit --> Economy
    Economy -- points_awarded --> RunManager
    RunManager -- take_damage --> Enemy
    Enemy -- "sabotajes (EnemyAbility)" --> Board
    Board -- ball_drained --> RunManager
    RunManager -- "round_started / run_lost" --> HUD
    HUD -- build_requested --> BuildController
    BuildController -- try_buy --> Economy
    ContentRegistry -. contenido .-> RunManager
    ContentRegistry -. contenido .-> HUD
```

| Archivo | Responsabilidad |
|---|---|
| `scripts/core/game_events.gd` | Bus de eventos global |
| `scripts/core/content_registry.gd` | Carga piezas, enemigos y patrones (base + mods) |
| `scripts/core/mod_loader.gd` | Monta los mods del usuario |
| `scripts/core/meta_progress.gd` | Chatarra y récords entre runs |
| `scripts/core/main.gd` | Controles, lanzador y respawn |
| `scripts/run/run_manager.gd` | Semilla, rondas, bolas, victoria y derrota |
| `scripts/run/enemy.gd` | Enemigo físico: patrulla, vida y sabotajes |
| `scripts/run/enemy_ability.gd` | Base de las habilidades (heredable por mods) |
| `scripts/simulation/board.gd` | Paredes, drenaje y casillas |
| `scripts/building/slot_pattern.gd` | Plantillas de casillas y mutaciones |
| `scripts/building/build_controller.gd` | Colocación de piezas en casillas |
| `scripts/economy/economy.gd` | Moneda, combos y compras |
| `scripts/ui/hud.gd` | Interfaz, taller y pantalla de derrota |

</details>

---

<p align="center">
  Hecho con ♥ y física de rebotes por <b>Miguel Ángel Cáceres Ríos</b><br>
  <a href="https://github.com/miguelacaceresrios">@miguelacaceresrios</a>
</p>
