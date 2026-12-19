import 'dart:ui';

import 'package:flame/game.dart';

import '../config/game_config.dart';
import '../core/models/game_state.dart';
import '../core/models/match_mode.dart';
import '../core/models/territory_mask.dart';
import '../core/session/game_session.dart';
import '../theme/rabbit_theme.dart';
import 'assets/game_assets.dart';

class RabbitFlameGame extends FlameGame {
  RabbitFlameGame(this.sesion, {this.comoPaquete = false});

  final GameSession sesion;
  final bool comoPaquete;
  Image? _tapa;
  Image? _revelado;
  final Map<String, Image> _sprites = {};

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
  void render(Canvas canvas) {
    super.render(canvas);
    final estado = sesion.state;
    final ancho = size.x;
    final alto = size.y;
    final destino = Rect.fromLTWH(0, 0, ancho, alto);
    canvas.save();
    canvas.clipRect(destino);
    if (_revelado != null) {
      canvas.drawImageRect(
        _revelado!,
        Rect.fromLTWH(0, 0, _revelado!.width.toDouble(), _revelado!.height.toDouble()),
        destino,
        Paint(),
      );
    }
    _pintarTapa(canvas, estado, destino);
    _pintarBordes(canvas, estado, ancho, alto);
    _pintarItems(canvas, estado, ancho, alto);
    _pintarEnemigos(canvas, estado, ancho, alto);
    _pintarJugadores(canvas, estado, ancho, alto);
    canvas.restore();
  }

  /// El conejo pisa la celda: los pies quedan en el centro del trazo.
  static Rect rectanguloSprite({
    required int x,
    required int y,
    required double ancho,
    required double alto,
    required double escala,
    bool piesEnCelda = false,
  }) {
    final celdaW = ancho / GameConfig.columnas;
    final celdaH = alto / GameConfig.filas;
    final lado = celdaW * escala * 2.2;
    final cx = (x + 0.5) * celdaW;
    final cy = (y + 0.5) * celdaH;
    if (piesEnCelda) {
      return Rect.fromLTWH(cx - lado / 2, cy - lado, lado, lado);
    }
    return Rect.fromCenter(center: Offset(cx, cy), width: lado, height: lado);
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
          Rect.fromLTWH(x * celdaW, y * celdaH, celdaW + 0.4, celdaH + 0.4),
          Paint(),
        );
      }
    }
  }

  void _pintarBordes(Canvas canvas, GameState estado, double ancho, double alto) {
    final celdaW = ancho / GameConfig.columnas;
    final celdaH = alto / GameConfig.filas;
    for (final jugador in estado.jugadores) {
      final color = RabbitTheme.colores[jugador.slot % 4];
      final pintura = Paint()..color = color;
      final marca = estado.mascara.trazoDe(jugador.slot);
      for (var y = 0; y < GameConfig.filas; y++) {
        for (var x = 0; x < GameConfig.columnas; x++) {
          if (estado.mascara.en(x, y) == marca) {
            canvas.drawRect(
              Rect.fromLTWH(x * celdaW, y * celdaH, celdaW, celdaH),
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
      _sprite(
        canvas,
        GameAssets.conejo(jugador.slot),
        jugador.x,
        jugador.y,
        ancho,
        alto,
        GameConfig.escalaConejo,
        piesEnCelda: true,
      );
    }
  }

  void _pintarEnemigos(Canvas canvas, GameState estado, double ancho, double alto) {
    for (final enemigo in estado.enemigos) {
      final ruta = switch (enemigo.tipo) {
        TipoEnemigo.jefe => GameAssets.jefe,
        TipoEnemigo.flotante => GameAssets.flotante,
        TipoEnemigo.chispa => GameAssets.chispa,
      };
      _sprite(
        canvas,
        ruta,
        enemigo.x,
        enemigo.y,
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
    int x,
    int y,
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
