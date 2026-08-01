// lib/core/network/auth_event_bus.dart

import 'dart:async';

import 'package:injectable/injectable.dart';

/// App-wide bus used to broadcast forced-logout events (e.g. a 401 from the
/// interceptor) without creating a circular dependency between the network
/// layer and the presentation/router layer.
@lazySingleton
class AuthEventBus {
  final _unauthorizedController = StreamController<void>.broadcast();

  Stream<void> get unauthorizedStream => _unauthorizedController.stream;

  void emitUnauthorized() => _unauthorizedController.sink.add(null);

  @disposeMethod
  void dispose() => _unauthorizedController.close();
}
