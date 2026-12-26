import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/consultation_from_ai/presentation/cubit/consultation_from_ai_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _History extends Fake implements GetAiConsultationHistoryUsecase {
  final pages = <int>[];
  final Map<int, Either<Failure, GetAiConsultationHistoryModelResponse>>
  answers = {};
  Completer<void>? hold;

  @override
  Future<Either<Failure, GetAiConsultationHistoryModelResponse>> execute(
    GetAiConsultationHistoryUsecaseInput input,
  ) async {
    pages.add(input.page);
    final answer = answers[input.page]!;
    if (input.page > 1) await hold?.future;
    return answer;
  }
}

class _Send extends Fake implements SendAiConsultationRequestUsecase {}

Right<Failure, GetAiConsultationHistoryModelResponse> _page(int page) => Right(
  GetAiConsultationHistoryModelResponse(
    history: ConsultationHistory(
      currentPage: page,
      lastPage: 3,
      data: [ConsultationData(id: page)],
    ),
  ),
);

void main() {
  late _History history;
  late ConsultationFromAICubit cubit;

  setUp(() async {
    history = _History()
      ..answers.addAll({1: _page(1), 2: _page(2), 3: _page(3)});
    cubit = ConsultationFromAICubit(history, _Send());
    await cubit.getAIConsultationHistory('7');
  });
  tearDown(() => cubit.close());

  /// As the screens ask for it.
  Future<void> scroll() async {
    if (cubit.isLastPage || cubit.isLoadingMoreForScroll) return;
    cubit.isLoadingMoreForScroll = true;
    cubit.loadMorePatients('7');
    await Future<void>.delayed(Duration.zero);
  }

  List<Object?> shown() => cubit.state.maybeMap(
    loaded: (s) => [for (final o in s.aiHistoryResponse.history!.data!) o.id],
    orElse: () => const [],
  );

  test('a page that failed is asked for again', () async {
    history.answers[2] = Left(Failure(500, 'No'));
    await scroll();
    history.answers[2] = _page(2);
    await scroll();
    expect(history.pages, [1, 2, 2]);
    expect(shown(), [1, 2]);
  });

  test('an answer without a list ends the paging quietly', () async {
    history.answers[2] = const Right(GetAiConsultationHistoryModelResponse());
    await scroll();
    expect(shown(), [1]);
    await scroll();
    expect(history.pages, [1, 2, 3]);
    expect(cubit.isLastPage, isTrue);
  });

  test('reading the list again from the top drops a page on its way', () async {
    history.hold = Completer<void>();
    await scroll();
    await cubit.getAIConsultationHistory('7');
    history.hold!.complete();
    await Future<void>.delayed(Duration.zero);
    expect(shown(), [1]);
    await scroll();
    expect(shown(), [1, 2]);
  });
}
