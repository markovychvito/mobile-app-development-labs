import 'package:flutter_bloc/flutter_bloc.dart';

/// Найпростіший Cubit: увесь стан — один bool.
///
/// Використовується для «показати / приховати пароль»: навіть локальний
/// стан віджета змінюється через emit, а не через setState.
class ToggleCubit extends Cubit<bool> {
  ToggleCubit({bool initial = false}) : super(initial);

  void toggle() => emit(!state);
}
