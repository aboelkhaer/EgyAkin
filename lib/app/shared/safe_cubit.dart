import 'package:flutter_bloc/flutter_bloc.dart';

/// A cubit whose answer may arrive after its screen was left: a closed cubit
/// has nobody to tell, so [emit] then does nothing instead of throwing.
abstract class SafeCubit<State> extends Cubit<State> {
  SafeCubit(super.initialState);

  @override
  void emit(State state) {
    if (isClosed) return;
    super.emit(state);
  }
}
