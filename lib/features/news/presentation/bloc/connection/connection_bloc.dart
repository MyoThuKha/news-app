import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:news/core/network/connectivity_service.dart';

part 'connection_event.dart';
part 'connection_state.dart';
part 'connection_bloc.freezed.dart';

class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  ConnectionBloc({required ConnectivityService connectionService})
    : _connectionService = connectionService,
      super(.state(isOnline: true)) {
    on<_Loaded>(_onConnectionStarted);
  }
  late final ConnectivityService _connectionService;

  Future<void> _onConnectionStarted(
    _Loaded event,
    Emitter<ConnectionState> emit,
  ) async {
    await emit.forEach<List<ConnectivityResult>>(
      _connectionService.onChanged,
      onData: (results) {
        final offline =
            results.isEmpty || results.contains(ConnectivityResult.none);

        print(results);

        return .state(isOnline: !offline);
      },
    );
  }
}
