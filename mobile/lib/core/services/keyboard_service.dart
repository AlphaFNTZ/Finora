import 'package:flutter/widgets.dart';

class KeyboardService extends ChangeNotifier with WidgetsBindingObserver {
  KeyboardService() {
    WidgetsBinding.instance.addObserver(this);
    _update();
  }

  bool _isVisible = false;
  bool get isVisible => _isVisible;

  @override
  void didChangeMetrics() {
    _update();
  }

  void _update() {
    final bottomInset = WidgetsBinding
        .instance
        .platformDispatcher
        .views
        .first
        .viewInsets
        .bottom;
    final visible = bottomInset > 0;

    if (visible != _isVisible) {
      _isVisible = visible;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
