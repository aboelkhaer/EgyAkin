import 'package:egy_akin/features/contact_us/presentation/cubit/contact_us_state.dart';

import '../../../../exports.dart';

/// The server's own answer speaks of a "contact".
const messageReceived = 'Thank you. We received your message.';

/// As many letters as the server takes.
const feedbackMaxLength = 1000;

class ContactUsCubit extends SafeCubit<ContactUsState> {
  ContactUsCubit(this._addContactUsUsecase)
      : super(const ContactUsState.initial());
  final AddContactUsUsecase _addContactUsUsecase;
  static ContactUsCubit get(context) => BlocProvider.of(context);
  GlobalKey<FormState> feedbackFormKey = GlobalKey<FormState>();
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// The typed message; Send listens to it.
  final ValueNotifier<String> feedbackText = ValueNotifier('');
  String get feedback => feedbackText.value;
  set feedback(String value) => feedbackText.value = value;

  @override
  Future<void> close() {
    feedbackText.dispose();
    return super.close();
  }

  addContactUs() async {
    if (formKey.currentState!.validate()) {
      emit(const ContactUsState.loading());

      final result = await _addContactUsUsecase.execute(feedback);
      result.fold(
        (l) {
          emit(ContactUsState.error(l.message));
        },
        (r) async {
          emit(const ContactUsState.loaded(messageReceived));
        },
      );
    }
  }
}
