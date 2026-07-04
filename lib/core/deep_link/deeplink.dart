// core/deeplink/deep_link_service.dart
import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class DeepLinkService {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _subscription;

  final _linkController = StreamController<Uri>.broadcast();
  Stream<Uri> get onLink => _linkController.stream;

  void init() {
    // Handles a link tapped while the app is already running (background/foreground)
    _subscription = _appLinks.uriLinkStream.listen(
          (uri) {
        debugPrint('Deep link received (running app): $uri');
        _linkController.add(uri);
      },
      onError: (err) => debugPrint('Deep link error: $err'),
    );

    // Handles a link that launched the app from fully closed/terminated
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) {
        debugPrint('Deep link received (cold start): $uri');
        _linkController.add(uri);
      }
    });
  }

  void dispose() {
    _subscription?.cancel();
    _linkController.close();
  }
}