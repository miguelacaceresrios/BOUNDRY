<p align="center">
  <img src="assets/banner.svg" alt="BOUNDRY" width="100%">
</p>

# BOUNDRY

Juego indie que mezcla **pinball**, **incremental/idle** y **construcción modular**, hecho en **Godot**.

El jugador no solo sube estadísticas: **edita y construye su propio tablero**. La bola genera recursos con impactos, rebotes, combos y multiplicadores, y esas ganancias se usan para desbloquear, colocar y combinar piezas nuevas.

## Pilares

- **El tablero es la mecánica.** Construirlo y reorganizarlo es lo central, no un adorno.
- **Decisiones, no solo números.** Cada mejora debe notarse y abrir opciones nuevas.
- **Sinergias.** Las piezas interactúan entre sí; optimizar la máquina es el juego.
- **Física consistente.** La bola tiene que sentirse bien y comportarse siempre igual.

## Sistemas previstos

- Economía incremental basada en impactos y puntuación
- Piezas desbloqueables y colocables (bumpers, flippers, rampas, imanes, portales…)
- Automatización progresiva
- Prestigio y progresión a largo plazo
- Zonas y componentes nuevos

## Hoja de ruta

| Fase | Objetivo | Estado |
|---|---|---|
| 1 | Conceptualización: identidad, fantasía y diferenciadores | En curso |
| 2 | Game Design Document | Pendiente |
| 3 | Diseño técnico y arquitectura | Pendiente |
| 4 | Prototipo jugable (física + piezas) | Pendiente |
| 5 | Expansión: economía, construcción, progresión | Pendiente |
| 6 | Pulido: rendimiento, UI, balanceo, efectos | Pendiente |

## Requisitos

- [Godot Engine](https://godotengine.org/) 4.5 (versión de Steam o la oficial)

## Abrir el proyecto

1. Abre Godot y en el gestor de proyectos elige **Importar**.
2. Selecciona `project.godot` en la raíz del repo.

## Estructura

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

## Autor

**Miguel Ángel Cáceres Ríos** — [@miguelacaceresrios](https://github.com/miguelacaceresrios)
