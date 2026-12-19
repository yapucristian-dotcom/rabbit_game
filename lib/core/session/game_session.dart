import '../events/game_event.dart';
import '../models/game_state.dart';

abstract interface class GameSession {
  GameState get state;

  void apply(GameEvent event);

  void applyRemote(GameEvent event);

  void addListener(void Function() listener);

  void removeListener(void Function() listener);
}
