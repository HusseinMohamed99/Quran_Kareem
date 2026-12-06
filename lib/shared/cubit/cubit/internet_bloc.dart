import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moshaf_app/shared/enum/enum.dart';

// A Cubit (a state management class) to manage internet connectivity.
class InternetCubit extends Cubit<InternetState> {
  InternetCubit({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity(),
        super(InternetState.initial) {
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_emitFromResults);
    unawaited(checkConnection());
  }

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  static bool hasConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<void> checkConnection() async {
    final results = await _connectivity.checkConnectivity();
    _emitFromResults(results);
  }

  void _emitFromResults(List<ConnectivityResult> results) {
    if (isClosed) return;
    emit(hasConnection(results) ? InternetState.gained : InternetState.lost);
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }
}
