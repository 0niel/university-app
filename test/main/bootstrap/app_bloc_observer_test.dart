import 'package:analytics_repository/analytics_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rtu_mirea_app/main/bootstrap/app_bloc_observer.dart';

class _State {
  @override
  String toString() => throw StateError('Formatted an application state');
}

class _Cubit extends Cubit<_State> {
  _Cubit() : super(_State());

  void update() => emit(_State());
}

void main() {
  test('observing an update does not format the state payload', () {
    final previous = Bloc.observer;
    Bloc.observer = const AppBlocObserver(
      analyticsRepository: AnalyticsRepository(),
    );
    addTearDown(() => Bloc.observer = previous);
    final cubit = _Cubit();
    addTearDown(cubit.close);

    final initial = cubit.state;
    cubit.update();
    expect(identical(cubit.state, initial), isFalse);
  });
}
