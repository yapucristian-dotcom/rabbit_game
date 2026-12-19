import 'package:flutter/foundation.dart';

class AudioSettings extends ChangeNotifier {
  AudioSettings._();

  static final AudioSettings instance = AudioSettings._();

  bool muted = false;

  void toggle() {
    muted = !muted;
    notifyListeners();
  }
}
