# Godot Explained — Hybrid 2D/3D Narrative Short (Godot 4.3+)

Proyecto completo 100% procedimental en **Godot 4.3+ (`gl_compatibility`)** diseñado para replicar el estilo visual y cinematográfico de videos narrativos híbridos verticales (**1080×1920 / 9:16**): personajes 2D estilo ilustración minimalista con cabeza redonda blanca y extremidades tipo stickman dentro de una sala 3D cálida y estilizada.

No requiere activos externos: todas las texturas 3D (papel tapiz, duela de madera, alfombra multicolor, cortina a cuadros, cielo nocturno, copos de nieve) y todo el arte 2D (anciano articulado, retrato de la esposa, reloj a las 6:00 y pantalla interactiva del teléfono) se generan procedimentalmente por código.

## Estructura del Proyecto

- `project.godot`: Configuración 1080×1920 (`canvas_items`, `keep`), renderizador `gl_compatibility` para escritorio y Android, escena principal `res://scenes/main_video.tscn`.
- `scenes/living_room_3d.tscn` + `scripts/living_room_3d.gd`: Sala 3D con paredes crema con papel tapiz sutil, zócalo azul-grisáceo, suelo de madera cálida, alfombra circular multicolor, ventana con cortina a cuadros, cielo nocturno con `GPUParticles3D` de nieve, mesa y sillas de madera, suéter amarillo colgado, radiador blanco, reloj marcando las 6:00, estante con libros, retrato 2D de la esposa y lámpara colgante con `OmniLight3D`.
- `scenes/character_rig.tscn` + `scripts/character_rig.gd` + `scripts/character_canvas.gd`: Personaje 2D del anciano dibujado vía `_draw()` en un `SubViewport` (768×1024) proyectado en un `Sprite3D` (billboard Y, unshaded, transparente). Incluye `set_expression(tipo)`, `talk(activo)`, `wave_hand()` y `hold_phone(activo)`.
- `scenes/phone_prop.tscn` + `scripts/phone_prop.gd` + `scripts/phone_screen_2d.gd`: Teléfono 3D con soporte sobre la mesa (y modo sostenido en mano para primer plano) con pantalla `SubViewport` 2D animada (`"calling"` / `"voicemail"`).
- `scenes/main_video.tscn` + `scripts/director.gd` + `scripts/subtitle_overlay.gd`: Secuencia automática de 12 segundos ("Every Sunday at six...") con 3 planos cinematográficos, subtítulos palabra por palabra estilo TikTok/Reels y exportación opcional cuadro a cuadro (`export_png_sequence = true`).

## Exportar Secuencia PNG

En `scenes/main_video.tscn`, selecciona el nodo raíz `MainVideo` y activa en el Inspector:
- `export_png_sequence = true`
- `export_fps = 30` (por defecto)
- `export_dir = "res://renders"`

Al ejecutar la escena, se guardarán `frame_0000.png` .. `frame_0359.png` y la aplicación se cerrará automáticamente al completar los 12 segundos.
