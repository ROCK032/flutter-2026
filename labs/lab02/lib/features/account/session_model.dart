import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/storage/secure_store.dart';

class SessionModel extends ChangeNotifier {
  SessionModel(this._store, {required this.signedIn});

  final SecureStore _store;
  bool signedIn;
  bool busy = false;
  String? error;

  Future<void> signIn() async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      // The classroom app supports explicitly simulated authentication.
      await _store.saveToken('reading-tracker-demo');
      signedIn = true;
    } on PlatformException {
      error = 'Secure storage is unavailable. Try again.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (!signedIn || busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await _store.clear();
      signedIn = false;
    } on PlatformException {
      error = 'Could not clear the session. Try again.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
