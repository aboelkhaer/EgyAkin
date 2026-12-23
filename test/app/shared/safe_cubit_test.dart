import 'package:egy_akin/app/shared/safe_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _Count extends SafeCubit<int> {
  _Count() : super(0);

  void add() => emit(state + 1);
}

void main() {
  test('an answer after the screen was left is dropped, not thrown', () async {
    final cubit = _Count()..add();
    expect(cubit.state, 1);
    await cubit.close();
    expect(cubit.add, returnsNormally);
    expect(cubit.state, 1);
  });
}
