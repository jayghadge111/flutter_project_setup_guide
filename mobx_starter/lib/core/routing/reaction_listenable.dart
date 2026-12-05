import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart' hide Listenable;

/// Turns a MobX observable expression into the [Listenable] GoRouter wants
/// for `refreshListenable`.
class ReactionListenable<T> extends ChangeNotifier {
  ReactionListenable(T Function() expression) {
    _dispose = reaction<T>((_) => expression(), (_) => notifyListeners());
  }

  late final ReactionDisposer _dispose;

  @override
  void dispose() {
    _dispose();
    super.dispose();
  }
}
