part of 'connection_bloc.dart';

@freezed
abstract class ConnectionState with _$ConnectionState {
  const factory ConnectionState.state({required bool isOnline}) = _State;
}
