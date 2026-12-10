import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ConnectionStatus { unknown, online, offline }

class ConnectionStatusController extends Notifier<ConnectionStatus> {
  @override
  ConnectionStatus build() => ConnectionStatus.unknown;

  void markOnline() {
    if (state != ConnectionStatus.online) {
      state = ConnectionStatus.online;
    }
  }

  void markOffline() {
    if (state != ConnectionStatus.offline) {
      state = ConnectionStatus.offline;
    }
  }
}

final connectionStatusProvider =
    NotifierProvider<ConnectionStatusController, ConnectionStatus>(
      ConnectionStatusController.new,
    );
