import 'dart:ui';

import 'package:flame/game.dart';

import '../config/game_config.dart';
import '../core/models/enemy_state.dart';
import '../core/models/game_state.dart';
import '../core/models/match_mode.dart';
import '../core/models/player_state.dart';
import '../core/models/territory_mask.dart';
import '../core/session/game_session.dart';
import '../core/session/snapshot_game_session.dart';
import '../theme/rabbit_theme.dart';
import 'assets/game_assets.dart';

class _Muestra {
  _Muestra(this.cuando, this.estado);

  final DateTime cuando;
  final GameState estado;
}

class _PasoVisual {
  _PasoVisual({
    required this.desdeX,
    required this.desdeY,
    required this.haciaX,
    required this.haciaY,
    required this.inicio,
    required this.duracionMs,
  });

  double desdeX;
  double desdeY;
  double haciaX;
  double haciaY;
  DateTime inicio;
  double duracionMs;
}

class RabbitFlameGame extends FlameGame {
  RabbitFlameGame(
    this.sesion, {
    this.comoPaquete = false,
    this.slotLocal = 0,
  });

  final GameSession sesion;
  final bool comoPaquete;
  final int slotLocal;
  Image? _tapa;
  Image? _revelado;
  final Map<String, Image> _sprites = {};
  final Map<String, _PasoVisual> _pasos = {};
  final List<_Muestra> _muestras = [];
  int _vidasLocales = -1;

  bool get _esInvitado => sesion is SnapshotGameSession;

  @override
  Color backgroundColor() => const Color(0xFFFFF4FB);

  @override
  Future<void> onLoad() async {
    images.prefix = comoPaquete ? 'packages/rabbit_panic/' : '';
    _tapa = await images.load(GameAssets.tapa);
    _revelado = await images.load(GameAssets.revelado);
    for (var slot = 0; slot < 4; slot++) {
      _sprites[GameAssets.conejo(slot)] = await images.load(GameAssets.conejo(slot));
    }
    _sprites[GameAssets.jefe] = await images.load(GameAssets.jefe);
    _sprites[GameAssets.flotante] = await images.load(GameAssets.flotante);
    _sprites[GameAssets.chispa] = await images.load(GameAssets.chispa);
    _sprites[GameAssets.zanahoria] = await images.load(GameAssets.zanahoria);
    _sprites[GameAssets.corazon] = await images.load(GameAssets.corazon);
    _sprites[GameAssets.reloj] = await images.load(GameAssets.reloj);
    _sprites[GameAssets.estrella] = await images.load(GameAssets.estrella);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _recordarMuestra();
    _actualizarPasos();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final estado = sesion.state;
    final ancho = size.x;
    final alto = size.y;
    final destino = campo(ancho, alto);
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, ancho, alto));
    if (_revelado != null) {
      canvas.drawImageRect(
        _revelado!,
        Rect.fromLTWH(0, 0, _revelado!.width.toDouble(), _revelado!.height.toDouble()),
        destino,
        Paint(),
      );
    }
    _pintarTapa(canvas, estado, destino);
    _pintarBordes(canvas, estado, destino);
    _pintarItems(canvas, estado, ancho, alto);
    _pintarEnemigos(canvas, estado, ancho, alto);
    _pintarJugadores(canvas, estado, ancho, alto);
    canvas.restore();
  }

  /// Deja aire arriba y a los lados para que el sprite del borde se vea entero.
  static Rect campo(double ancho, double alto) {
    final lado = (ancho / GameConfig.columnas) * GameConfig.escalaJefe * 2.2;
    final margenX = (lado * 0.55).clamp(8.0, ancho * 0.12);
    final margenTop = lado.clamp(12.0, alto * 0.16);
    final margenBottom = (lado * 0.18).clamp(4.0, alto * 0.05);
    return Rect.fromLTRB(margenX, margenTop, ancho - margenX, alto - margenBottom);
  }

  /// El conejo pisa la celda: los pies quedan en el centro del trazo.
  static Rect rectanguloSprite({
    required num x,
    required num y,
    required double ancho,
    required double alto,
    required double escala,
    bool piesEnCelda = false,
  }) {
    final area = campo(ancho, alto);
    final celdaW = area.width / GameConfig.columnas;
    final celdaH = area.height / GameConfig.filas;
    final lado = celdaW * escala * 2.2;
    final cx = area.left + (x + 0.5) * celdaW;
    final cy = area.top + (y + 0.5) * celdaH;
    if (piesEnCelda) {
      return Rect.fromLTWH(cx - lado / 2, cy - lado, lado, lado);
    }
    return Rect.fromCenter(center: Offset(cx, cy), width: lado, height: lado);
  }

  void _recordarMuestra() {
    if (!_esInvitado) {
      return;
    }
    final ahora = DateTime.now();
    if (_muestras.isNotEmpty && ahora.difference(_muestras.last.cuando).inMilliseconds < 16) {
      _muestras[_muestras.length - 1] = _Muestra(ahora, sesion.state.copia());
    } else {
      _muestras.add(_Muestra(ahora, sesion.state.copia()));
    }
    while (_muestras.length > 8) {
      _muestras.removeAt(0);
    }
  }

  void _actualizarPasos() {
    final estado = sesion.state;
    final ahora = DateTime.now();
    for (final jugador in estado.jugadores) {
      final clave = 'j${jugador.slot}';
      final ticks = jugador.rapido(estado.tick)
          ? GameConfig.ticksPorPasoRapido
          : GameConfig.ticksPorPaso;
      _seguirCelda(
        clave,
        jugador.x.toDouble(),
        jugador.y.toDouble(),
        ticks * 1000 / GameConfig.ticksPorSegundo,
        ahora,
        suave: _esInvitado && jugador.slot == slotLocal,
      );
    }
    for (var i = 0; i < estado.enemigos.length; i++) {
      final enemigo = estado.enemigos[i];
      final ticks = switch (enemigo.tipo) {
        TipoEnemigo.jefe => GameConfig.ticksPorPasoJefe,
        TipoEnemigo.flotante => GameConfig.ticksPorPasoFlotante,
        TipoEnemigo.chispa => GameConfig.ticksPorPasoChispa,
      };
      _seguirCelda(
        'e$i',
        enemigo.x.toDouble(),
        enemigo.y.toDouble(),
        ticks * 1000 / GameConfig.ticksPorSegundo,
        ahora,
      );
    }
    final local = _jugadorLocal(estado);
    if (local != null) {
      _vidasLocales = local.vidas;
    }
  }

  void _seguirCelda(
    String clave,
    double x,
    double y,
    double duracionMs,
    DateTime ahora, {
    bool suave = false,
  }) {
    final previo = _pasos[clave];
    if (previo == null) {
      _pasos[clave] = _PasoVisual(
        desdeX: x,
        desdeY: y,
        haciaX: x,
        haciaY: y,
        inicio: ahora,
        duracionMs: duracionMs,
      );
      return;
    }
    if (previo.haciaX == x && previo.haciaY == y) {
      return;
    }
    final actual = _puntoPaso(previo, ahora);
    final dist = (x - previo.haciaX).abs() + (y - previo.haciaY).abs();
    final dura = dist > 6 || (suave && _vidasCambiaron());
    _pasos[clave] = _PasoVisual(
      desdeX: dura ? x : actual.$1,
      desdeY: dura ? y : actual.$2,
      haciaX: x,
      haciaY: y,
      inicio: ahora,
      duracionMs: dura
          ? 1
          : (suave && dist > 1 ? 100 : duracionMs),
    );
  }

  bool _vidasCambiaron() {
    final local = _jugadorLocal(sesion.state);
    if (local == null || _vidasLocales < 0) {
      return false;
    }
    return local.vidas != _vidasLocales || !local.vivo;
  }

  (double, double) _puntoPaso(_PasoVisual paso, DateTime ahora) {
    final t = (ahora.difference(paso.inicio).inMilliseconds / paso.duracionMs).clamp(0.0, 1.0);
    return (
      paso.desdeX + (paso.haciaX - paso.desdeX) * t,
      paso.desdeY + (paso.haciaY - paso.desdeY) * t,
    );
  }

  (double, double) _posicionJugador(PlayerState jugador) {
    if (_esInvitado && jugador.slot != slotLocal) {
      return _posicionRetrasada(
        (estado) => _jugadorPorSlot(estado, jugador.slot),
        jugador.x.toDouble(),
        jugador.y.toDouble(),
      );
    }
    return _posicionClave('j${jugador.slot}', jugador.x.toDouble(), jugador.y.toDouble());
  }

  (double, double) _posicionEnemigo(int indice, EnemyState enemigo) {
    if (_esInvitado) {
      return _posicionRetrasada(
        (estado) {
          if (indice >= estado.enemigos.length) {
            return null;
          }
          final otro = estado.enemigos[indice];
          return (otro.x.toDouble(), otro.y.toDouble());
        },
        enemigo.x.toDouble(),
        enemigo.y.toDouble(),
      );
    }
    return _posicionClave('e$indice', enemigo.x.toDouble(), enemigo.y.toDouble());
  }

  (double, double) _posicionClave(String clave, double x, double y) {
    final paso = _pasos[clave];
    if (paso == null) {
      return (x, y);
    }
    return _puntoPaso(paso, DateTime.now());
  }

  (double, double) _posicionRetrasada(
    (double, double)? Function(GameState estado) leer,
    double x,
    double y,
  ) {
    if (_muestras.length < 2) {
      return (x, y);
    }
    final objetivo = DateTime.now().subtract(const Duration(milliseconds: 90));
    _Muestra? antes;
    _Muestra? despues;
    for (final muestra in _muestras) {
      if (!muestra.cuando.isAfter(objetivo)) {
        antes = muestra;
      } else {
        despues = muestra;
        break;
      }
    }
    antes ??= _muestras.first;
    despues ??= _muestras.last;
    final a = leer(antes.estado);
    final b = leer(despues.estado);
    if (a == null || b == null) {
      return (x, y);
    }
    final span = despues.cuando.difference(antes.cuando).inMilliseconds;
    final t = span <= 0
        ? 1.0
        : (objetivo.difference(antes.cuando).inMilliseconds / span).clamp(0.0, 1.0);
    return (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t);
  }

  (double, double)? _jugadorPorSlot(GameState estado, int slot) {
    for (final jugador in estado.jugadores) {
      if (jugador.slot == slot) {
        return (jugador.x.toDouble(), jugador.y.toDouble());
      }
    }
    return null;
  }

  PlayerState? _jugadorLocal(GameState estado) {
    for (final jugador in estado.jugadores) {
      if (jugador.slot == slotLocal) {
        return jugador;
      }
    }
    return null;
  }

  void _pintarTapa(Canvas canvas, GameState estado, Rect destino) {
    if (_tapa == null) {
      return;
    }
    final celdaW = destino.width / GameConfig.columnas;
    final celdaH = destino.height / GameConfig.filas;
    final srcW = _tapa!.width / GameConfig.columnas;
    final srcH = _tapa!.height / GameConfig.filas;
    for (var y = 0; y < GameConfig.filas; y++) {
      for (var x = 0; x < GameConfig.columnas; x++) {
        if (estado.mascara.en(x, y) == TerritoryMask.segura) {
          continue;
        }
        canvas.drawImageRect(
          _tapa!,
          Rect.fromLTWH(x * srcW, y * srcH, srcW + 0.5, srcH + 0.5),
          Rect.fromLTWH(
            destino.left + x * celdaW,
            destino.top + y * celdaH,
            celdaW + 0.4,
            celdaH + 0.4,
          ),
          Paint(),
        );
      }
    }
  }

  void _pintarBordes(Canvas canvas, GameState estado, Rect destino) {
    final celdaW = destino.width / GameConfig.columnas;
    final celdaH = destino.height / GameConfig.filas;
    for (final jugador in estado.jugadores) {
      final color = RabbitTheme.colores[jugador.slot % 4];
      final pintura = Paint()..color = color;
      final marca = estado.mascara.trazoDe(jugador.slot);
      for (var y = 0; y < GameConfig.filas; y++) {
        for (var x = 0; x < GameConfig.columnas; x++) {
          if (estado.mascara.en(x, y) == marca) {
            canvas.drawRect(
              Rect.fromLTWH(
                destino.left + x * celdaW,
                destino.top + y * celdaH,
                celdaW,
                celdaH,
              ),
              pintura,
            );
          }
        }
      }
    }
  }

  void _pintarJugadores(Canvas canvas, GameState estado, double ancho, double alto) {
    for (final jugador in estado.jugadores) {
      if (!jugador.vivo) {
        continue;
      }
      final punto = _posicionJugador(jugador);
      _sprite(
        canvas,
        GameAssets.conejo(jugador.slot),
        punto.$1,
        punto.$2,
        ancho,
        alto,
        GameConfig.escalaConejo,
        piesEnCelda: true,
      );
    }
  }

  void _pintarEnemigos(Canvas canvas, GameState estado, double ancho, double alto) {
    for (var i = 0; i < estado.enemigos.length; i++) {
      final enemigo = estado.enemigos[i];
      final ruta = switch (enemigo.tipo) {
        TipoEnemigo.jefe => GameAssets.jefe,
        TipoEnemigo.flotante => GameAssets.flotante,
        TipoEnemigo.chispa => GameAssets.chispa,
      };
      final punto = _posicionEnemigo(i, enemigo);
      _sprite(
        canvas,
        ruta,
        punto.$1,
        punto.$2,
        ancho,
        alto,
        enemigo.tipo == TipoEnemigo.jefe ? GameConfig.escalaJefe : GameConfig.escalaGato,
        piesEnCelda: true,
        espejo: enemigo.tipo == TipoEnemigo.chispa && enemigo.mira < 0,
      );
    }
  }

  void _pintarItems(Canvas canvas, GameState estado, double ancho, double alto) {
    for (final item in estado.items) {
      final ruta = switch (item.tipo) {
        TipoItem.zanahoria => GameAssets.zanahoria,
        TipoItem.corazon => GameAssets.corazon,
        TipoItem.reloj => GameAssets.reloj,
        TipoItem.estrella => GameAssets.estrella,
      };
      _sprite(canvas, ruta, item.x, item.y, ancho, alto, 1.4);
    }
  }

  void _sprite(
    Canvas canvas,
    String ruta,
    num x,
    num y,
    double ancho,
    double alto,
    double escala, {
    bool piesEnCelda = false,
    bool espejo = false,
  }) {
    final imagen = _sprites[ruta];
    if (imagen == null) {
      return;
    }
    final destino = rectanguloSprite(
      x: x,
      y: y,
      ancho: ancho,
      alto: alto,
      escala: escala,
      piesEnCelda: piesEnCelda,
    );
    canvas.save();
    if (espejo) {
      canvas.translate(destino.center.dx, destino.center.dy);
      canvas.scale(-1, 1);
      canvas.translate(-destino.center.dx, -destino.center.dy);
    }
    canvas.drawImageRect(
      imagen,
      Rect.fromLTWH(0, 0, imagen.width.toDouble(), imagen.height.toDouble()),
      destino,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }
}
