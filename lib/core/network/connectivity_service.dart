import 'package:connectivity_plus/connectivity_plus.dart';

abstract class ConnectivityService {
  Stream<List<ConnectivityResult>> get onChanged;
}

class ConnectivityServiceImpl implements ConnectivityService {

  ConnectivityServiceImpl(Connectivity connectivity)
    : _connectivity = connectivity;
  late final Connectivity _connectivity;

  @override
  Stream<List<ConnectivityResult>> get onChanged =>
      _connectivity.onConnectivityChanged;
}
