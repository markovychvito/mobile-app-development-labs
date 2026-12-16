import 'package:flutter_bloc/flutter_bloc.dart';

/// Ігнорує emit після close().
///
/// Запит до сервера може завершитися, коли користувач уже пішов з
/// екрана і BlocProvider закрив Cubit. Без цієї перевірки emit кинув би
/// StateError.
mixin SafeEmit<S> on Cubit<S> {
  @override
  void emit(S state) {
    if (!isClosed) super.emit(state);
  }
}
