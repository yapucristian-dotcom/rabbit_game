# Rabbit Panic — Plan

Minijuego vertical de captura de territorio, con conejitos y gatitos. El anfitrión simula; los invitados pintan snapshots.

## Fase 1 — Paquete y arte
- [x] Crear `rabbit_panic` con Flutter, Flame y Flame Audio.
- [x] Copiar sprites, ítems y escenario del nivel 1.
- [x] Exportar `RabbitPanicShell` para MiwiChat.

## Fase 2 — Reglas
- [x] Máscara de territorio y flood-fill al cerrar un trazo.
- [x] 1 a 4 jugadores, vidas, porcentaje y meta del 80%.
- [x] Jefe, gatito flotante y gatito de borde.
- [x] Power-ups: velocidad, vida, congelar y escudo.
- [x] Modo cooperativo y competitivo.

## Fase 3 — Sesiones
- [x] `LocalGameSession` con `hostInputDelayTicks`.
- [x] `SnapshotGameSession` con predicción local y reconciliación por `seq`.

## Fase 4 — Pantalla
- [x] Menú en español, partida local, HUD, controles táctiles y teclado.
- [x] Recorte de la capa de tapa sobre la imagen revelada.
- [x] Victoria, derrota y silencio global.

## Fase 5 — Pruebas
- [x] Territorio, colisiones, power-ups, victoria y sesiones.
- [x] `flutter analyze` y `flutter test`.

## Fase 6 — Salas online
- [x] Tablas `salas_rabbit` y `participantes_rabbit`.
- [x] Salas, lobby, modo e invitaciones en MiwiChat.
- [x] El anfitrión simula y publica snapshots; los invitados envían dirección.
- [x] Respaldo HTTP de acciones y estado.

## Siguiente
- Publicar la API y aplicar el esquema cuando toque probar online en el servidor.
