import 'dart:convert';
import 'dart:developer';

import 'package:egy_akin/app/constants/oauth_web_config.dart';
import 'package:egy_akin/app/services/deep_link_handler.dart';
import 'package:egy_akin/features/v4_centers/data/center_invite_link.dart';
import 'package:egy_akin/app/shared/functions/device_info_helper.dart';
import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/app/utilities/script_loader.dart';
import 'package:egy_akin/features/authentication/data/datasources/registration_form_cache.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_apple_usecase.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_link.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../exports.dart';

class AuthenticationCubit extends Cubit<AuthenticationState> {
  AuthenticationCubit(this._signInUsecase, this._registerUsecase,
      this._signInWithGoogleUsecase, this._signInWithAppleUsecase)
      : super(const AuthenticationState.initial()) {
    // Ready before the tap: a browser opens Apple's window only right after it.
    if (kIsWeb) loadAppleSignInScript().ignore();
  }

  final SignInUsecase _signInUsecase;
  final RegisterUsecase _registerUsecase;
  final SignInWithGoogleUsecase _signInWithGoogleUsecase;
  final SignInWithAppleUsecase _signInWithAppleUsecase;
  // final SendFCMTokenUsecase _sendFCMTokenUsecase;
  static AuthenticationCubit get(context) => BlocProvider.of(context);
  bool isConfirmationChecked = false;
  String fcmToken = '';
  Future<void>? _fcmTokenReady;

  Future<void> getFCMToken() =>
      _fcmTokenReady = sl<NotificationServices>().getDeviceToken().then(
        (value) => fcmToken = value ?? '',
      );

  /// Gives a token that is still on its way a moment, so a quick sign-in does
  /// not go up without it.
  Future<void> _waitForFCMToken() async {
    if (fcmToken.isNotEmpty) return;
    try {
      await _fcmTokenReady?.timeout(const Duration(seconds: 2));
    } catch (_) {
      // Sign in without it; it is sent once the home is open.
    }
  }

  int changedCounter = 0;
  refreshScreen() {
    emit(AuthenticationState.checkConfirmation(changedCounter));
    changedCounter += 1;
  }

  //! Sign in
  GlobalKey<FormState> signInFormKey = GlobalKey<FormState>();
  int signInErrorValidCounter = 0;
  String signInEmail = '';
  String signInPassword = '';

  bool signInObscureText = true;
  bool signInVisiblePasswordIcon = false;

  showPasswordFunction() {
    signInVisiblePasswordIcon = !signInVisiblePasswordIcon;
    signInObscureText = !signInObscureText;
    emit(AuthenticationState.changePasswordVisibility(
        signInObscureText, signInVisiblePasswordIcon));
  }

  signIn() async {
    if (signInFormKey.currentState!.validate()) {
      emit(const AuthenticationState.loading());
      await _waitForFCMToken();
      final String deviceId = await DeviceIdService.getPersistentDeviceId();
      await Future.delayed(const Duration(
          milliseconds: AppStrings.delayForAPIRequestInMilliseconds));
      debugPrint(deviceId);
      final result = await _signInUsecase.execute(
        SignInUseCaseInput(
          email: signInEmail,
          password: signInPassword,
          fcmToken: fcmToken == 'No fcmToken' ? null : fcmToken,
          deviceId: deviceId,
        ),
      );
      result.fold(
        (l) {
          emit(AuthenticationState.error(l.message));
        },
        (response) async {
          // Save permissions to local storage
          if (response.permissions != null &&
              response.permissions!.isNotEmpty) {
            final permissionsJson = jsonEncode(response.permissions);
            await sl<AppPreferences>()
                .setData(AppLocalStrings.permissions, permissionsJson);
            // Refresh permission cache
            await PermissionHelper.refreshPermissions();
          }

          emit(AuthenticationState.loaded(response, true, false));
        },
      );
    }
  }
  //! ---------------

  //! Register
  GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();
  final TextEditingController registerPasswordController =
      TextEditingController();
  String registerFirstName = '',
      registerLastName = '',
      registerEmail = '',
      registerPasswordConformation = '',
      registerPhone = '',
      registerAge = '',
      registerJop = '',
      registerWorkplace = '',
      registerRegistrationNumber = '',
      registerSpecialty = '',
      registerHighestDegree = '';
  /// Manual 4-digit code from the invitation email.
  String registerInviteCode = '';
  /// Deep-link token (`egyakin://invite/{token}`) — no typing needed.
  String? registerInviteToken;
  /// Center invite token (`/tools/invite/{token}`), sent as `center_token`.
  String? registerCenterToken;
  /// A colleague's invite (`/invite/dr-…`), sent as `doctor_token`.
  String? registerDoctorToken;
  bool inviteEmailLocked = false;
  bool isMedicalStatistics = false;
  int registerErrorValid = 0;

  /// Cached `GET /registration/questions` schema (null while loading / missing).
  List<RegistrationFieldModel> registrationFields = [];
  final Map<String, dynamic> registerValues = {};
  final Map<String, String?> registerFieldErrors = {};
  bool registrationFormLoading = false;
  bool registrationFormFailed = false;
  bool get hasDynamicRegistrationForm => registrationFields.isNotEmpty;

  String get selectedUserType =>
      isMedicalStatistics ? 'medical_statistics' : 'normal';

  void toggleMedicalStatistics(bool value) {
    isMedicalStatistics = value;
    registerValues['user_type'] = selectedUserType;
    // Clear dependent values that no longer apply to the new type.
    for (final field in registrationFields) {
      final key = field.key;
      if (key == null || key == 'user_type') continue;
      if (!fieldVisibleForUserType(field, selectedUserType)) {
        registerValues.remove(key);
      }
    }
    refreshScreen();
  }

  /// Prefill invite credentials from a deep link (`egyakin://invite/{token}`).
  void applyInviteToken(String token, {String? email}) {
    registerInviteToken = token.trim();
    if (email != null && email.trim().isNotEmpty) {
      registerEmail = email.trim();
      registerValues['email'] = registerEmail;
      inviteEmailLocked = true;
    }
    refreshScreen();
  }

  Future<void> loadRegistrationForm({bool forceNetwork = false}) async {
    registrationFormLoading = true;
    registrationFormFailed = false;
    refreshScreen();
    try {
      RegistrationQuestionsResponse? form =
          await RegistrationFormCache.instance.getStoredForm();
      if (forceNetwork || form == null || form.data.isEmpty) {
        final raw = await sl<ApiServices>().getRegistrationQuestions();
        form = RegistrationQuestionsResponse.fromJson(raw);
        if (form.data.isNotEmpty || form.version != null) {
          await RegistrationFormCache.instance.save(form);
        }
      }
      registrationFields = List<RegistrationFieldModel>.from(form.data);
      registerValues.putIfAbsent('user_type', () => selectedUserType);
      if (registerEmail.isNotEmpty) {
        registerValues['email'] = registerEmail;
      }
      registrationFormFailed = registrationFields.isEmpty;
    } catch (e) {
      debugPrint('loadRegistrationForm failed: $e');
      registrationFormFailed = registrationFields.isEmpty;
    } finally {
      registrationFormLoading = false;
      refreshScreen();
    }
  }

  void setRegisterValue(String key, dynamic value) {
    registerValues[key] = value;
    registerFieldErrors.remove(key);
    _syncLegacyRegisterField(key, value);

    // Clear dependent selects when parent changes.
    for (final field in registrationFields) {
      if (field.dependsOnKey == key) {
        final childKey = field.key;
        if (childKey == null) continue;
        final options = optionsForParent(
          byParent: field.valuesByParent,
          dependsOnQuestionId: field.dependsOnQuestionId,
          parentValue: value?.toString(),
          fallbackValues: field.values,
          savedAnswer: registerValues[childKey],
        );
        final current = registerValues[childKey]?.toString();
        if (current != null &&
            current.isNotEmpty &&
            !options.map((e) => e.toString()).contains(current)) {
          registerValues.remove(childKey);
        }
      }
    }
    refreshScreen();
  }

  void _syncLegacyRegisterField(String key, dynamic value) {
    final text = value?.toString() ?? '';
    switch (key) {
      case 'name':
        registerFirstName = text;
        break;
      case 'lname':
        registerLastName = text;
        break;
      case 'email':
        registerEmail = text;
        break;
      case 'password':
        if (registerPasswordController.text != text) {
          registerPasswordController.text = text;
        }
        break;
      case 'password_confirmation':
        registerPasswordConformation = text;
        break;
      case 'phone':
        registerPhone = text;
        break;
      case 'age':
        registerAge = text;
        break;
      case 'job':
        registerJop = text;
        break;
      case 'workingplace':
        registerWorkplace = text;
        break;
      case 'registration_number':
        registerRegistrationNumber = text;
        break;
      case 'specialty':
        registerSpecialty = text;
        break;
      case 'highestdegree':
        registerHighestDegree = text;
        break;
      case 'user_type':
        isMedicalStatistics = text == 'medical_statistics';
        break;
    }
  }

  List<RegistrationFieldModel> visibleRegistrationFields() {
    return registrationFields
        .where((f) => fieldVisibleForUserType(f, selectedUserType))
        .where((f) => f.key != null && f.key!.isNotEmpty)
        .toList();
  }

  @visibleForTesting
  Map<String, dynamic> registerBodyForTest(String deviceId) =>
      _buildRegisterBody(deviceId);

  /// Prefill the center from an invite link (`/tools/invite/{token}`).
  void applyCenterToken(String? token) {
    final t = token?.trim();
    registerCenterToken = t == null || t.isEmpty ? null : t;
    refreshScreen();
  }

  Map<String, dynamic> _buildRegisterBody(String deviceId) {
    final body = <String, dynamic>{
      'dynamic_form': true,
      'user_type': selectedUserType,
      'fcmToken': fcmToken == 'No fcmToken' ? null : fcmToken,
      'deviceId': deviceId,
      'password_confirmation': registerPasswordConformation.isNotEmpty
          ? registerPasswordConformation
          : registerValues['password_confirmation'],
    };

    if (hasDynamicRegistrationForm) {
      for (final field in visibleRegistrationFields()) {
        final key = field.key!;
        if (key == 'user_type') continue;
        // Confirm password stays outside the schema payload key set.
        if (key == 'password_confirmation') continue;
        final value = registerValues[key];
        if (value == null) continue;
        if (value is String && value.trim().isEmpty) continue;
        if (value is List && value.isEmpty) continue;
        body[key] = value;
      }
      // Password may be held in the text controller.
      final password = registerPasswordController.text.trim().isNotEmpty
          ? registerPasswordController.text
          : registerValues['password']?.toString();
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      }
    } else {
      body.addAll({
        'name': registerFirstName,
        'lname': registerLastName,
        'email': registerEmail,
        'password': registerPasswordController.text,
        if (isMedicalStatistics) ...{
          if (registerPhone.isNotEmpty) 'phone': registerPhone,
          if (registerAge.isNotEmpty) 'age': registerAge,
          if (registerJop.isNotEmpty) 'job': registerJop,
          if (registerWorkplace.isNotEmpty) 'workingplace': registerWorkplace,
          if (registerRegistrationNumber.isNotEmpty)
            'registration_number': registerRegistrationNumber,
          if (registerSpecialty.isNotEmpty) 'specialty': registerSpecialty,
          if (registerHighestDegree.isNotEmpty)
            'highestdegree': registerHighestDegree,
        },
      });
    }

    final code = registerInviteCode.trim();
    final token = registerInviteToken?.trim();
    if (code.isNotEmpty) body['invite_code'] = code;
    if (token != null && token.isNotEmpty) body['invite_token'] = token;
    final centerToken = registerCenterToken?.trim();
    if (centerToken != null && centerToken.isNotEmpty) {
      body['center_token'] = centerToken;
    }
    final doctorToken = registerDoctorToken;
    if (doctorToken != null) body['doctor_token'] = doctorToken;
    return body;
  }

  Future register(context) async {
    if (isConfirmationChecked) {
      registerErrorValid = 1;
      if (registerFormKey.currentState!.validate()) {
        emit(const AuthenticationState.loading());
        await _waitForFCMToken();
        final String deviceId = await DeviceIdService.getPersistentDeviceId();
        await Future.delayed(const Duration(
            milliseconds: AppStrings.delayForAPIRequestInMilliseconds));
        debugPrint(deviceId);
        final result = await _registerUsecase.execute(
          RegisterUsecaseInput(body: _buildRegisterBody(deviceId)),
        );
        result.fold(
          (l) {
            _applyRegisterFieldErrors(l.message);
            emit(AuthenticationState.error(l.message));
          },
          (response) async {
            // Save permissions to local storage (same as signIn)
            if (response.permissions != null &&
                response.permissions!.isNotEmpty) {
              final permissionsJson = jsonEncode(response.permissions);
              await sl<AppPreferences>()
                  .setData(AppLocalStrings.permissions, permissionsJson);
              await PermissionHelper.refreshPermissions();
            }

            final invite = response.invite;
            if (invite?.accepted == true &&
                invite?.consultationIds != null &&
                invite!.consultationIds!.isNotEmpty) {
              await sl<AppPreferences>().setData(
                AppLocalStrings.pendingInviteConsultationId,
                invite.consultationIds!.first.toString(),
              );
            }
            // Clear one-time invite credentials after a successful register.
            registerInviteToken = null;
            registerCenterToken = null;
            await CenterInviteLink.clear();
            registerDoctorToken = null;
            await DoctorInviteLink.clear();
            registerInviteCode = '';
            inviteEmailLocked = false;
            await DeepLinkHandler().clearPendingInviteToken();

            emit(AuthenticationState.loaded(response, false, true));
          },
        );
      } else {
        refreshScreen();
      }
    } else {
      customSnackBar(
          context: context,
          message: LocalizationService.instance
              .translate(AppStrings.youMustAgreeToThePrivacyPolicy));
    }
  }

  void _applyRegisterFieldErrors(String message) {
    registerFieldErrors.clear();
    refreshScreen();
  }
  //! ---------------

  //! Sign in with Google
  signInWithGoogle() async {
    emit(const AuthenticationState.loading());

    try {
      if (kIsWeb && !OAuthWebConfig.hasGoogleWebClient) {
        emit(const AuthenticationState.error(
          'Google Sign-In on web needs a Web OAuth client ID. '
          'Pass --dart-define=GOOGLE_WEB_CLIENT_ID=YOUR_ID.apps.googleusercontent.com '
          'and add this origin under Authorized JavaScript origins in Google Cloud.',
        ));
        return;
      }

      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: const ['email', 'profile'],
        clientId: kIsWeb ? OAuthWebConfig.googleWebClientId : null,
      );

      GoogleSignInAccount? googleUser;
      try {
        googleUser = await googleSignIn.signIn();
      } on PlatformException catch (e) {
        log('Google Sign-In PlatformException: ${e.code} - ${e.message}');
        String errorMessage = 'Google Sign-In failed';

        if (e.code == 'sign_in_canceled') {
          // User cancelled - just return to initial state
          emit(const AuthenticationState.initial());
          return;
        } else if (e.code == 'sign_in_failed' ||
            e.code == 'network_error' ||
            e.code == 'channel-error') {
          errorMessage =
              'Network error. Please check your connection and try again.';
        } else if (e.message?.contains('GIDClientID') == true ||
            e.message?.contains('No active configuration') == true ||
            e.message?.contains('Info.plist') == true) {
          errorMessage =
              'Google Sign-In is not configured. Please contact support.';
        } else if (e.message != null && e.message!.isNotEmpty) {
          errorMessage = 'Google Sign-In error: ${e.message}';
        }

        emit(AuthenticationState.error(errorMessage));
        return;
      } catch (e) {
        log('Google Sign-In error: $e');
        emit(const AuthenticationState.error(
            'Google Sign-In failed. Please try again.'));
        return;
      }

      if (googleUser == null) {
        // User cancelled the sign-in
        emit(const AuthenticationState.initial());
        return;
      }

      GoogleSignInAuthentication googleAuth;
      try {
        googleAuth = await googleUser.authentication;
      } catch (e) {
        log('Error getting authentication: $e');
        emit(const AuthenticationState.error(
            'Failed to authenticate with Google. Please try again.'));
        return;
      }

      final String? accessToken = googleAuth.accessToken;

      if (accessToken == null) {
        emit(const AuthenticationState.error(
            'Failed to get access token from Google. Please try again.'));
        return;
      }

      await _waitForFCMToken();
      final String deviceId = await DeviceIdService.getPersistentDeviceId();
      await Future.delayed(const Duration(
          milliseconds: AppStrings.delayForAPIRequestInMilliseconds));

      debugPrint(deviceId);

      final result = await _signInWithGoogleUsecase.execute(
        SignInWithGoogleUseCaseInput(
          accessToken: accessToken,
          deviceId: deviceId,
          fcmToken: fcmToken == 'No fcmToken' ? null : fcmToken,
        ),
      );
      result.fold(
        (l) {
          emit(AuthenticationState.error(l.message));
        },
        (response) async {
          // Save token and doctor data (same as signIn function)
          // Ensure token is saved before emitting loaded state
          final token = response.data!.token ?? '';
          if (token.isNotEmpty) {
            await sl<AppPreferences>().setData(AppLocalStrings.keyToken, token);
            // Verify token was saved
            final savedToken =
                await sl<AppPreferences>().getString(AppLocalStrings.keyToken);
            log('Token saved: ${(savedToken ?? '').isNotEmpty ? "Success" : "Failed"}');
            // Small delay to ensure SharedPreferences is fully committed
            await Future.delayed(const Duration(milliseconds: 50));
          }
          await sl<AppPreferences>().setDoctorData(response.data!.doctorModel!);

          // Save permissions to local storage
          if (response.data!.permissions != null &&
              response.data!.permissions!.isNotEmpty) {
            final permissionsJson = jsonEncode(response.data!.permissions);
            await sl<AppPreferences>()
                .setData(AppLocalStrings.permissions, permissionsJson);
            // Refresh permission cache
            await PermissionHelper.refreshPermissions();
          }

          // Convert AuthenticationWithGoogleModelResponse to AuthenticationModelResponse
          // since they have the same structure
          final authenticationResponse = AuthenticationModelResponse(
            value: true, // Success indicator for authentication
            token: response.data!.token,
            doctorModel: response.data!.doctorModel,
            provider: response.data!.provider,
            permissions: response.data!.permissions,
          );
          emit(AuthenticationState.loaded(authenticationResponse, true, false));
        },
      );
    } on PlatformException catch (e) {
      log('PlatformException in signInWithGoogle: ${e.code} - ${e.message}');
      String errorMessage = 'Google Sign-In failed';

      if (e.code == 'sign_in_canceled') {
        emit(const AuthenticationState.initial());
        return;
      } else if (e.message?.contains('GIDClientID') == true ||
          e.message?.contains('No active configuration') == true) {
        errorMessage =
            'Google Sign-In is not configured. Please contact support.';
      } else if (e.message != null && e.message!.isNotEmpty) {
        errorMessage = 'Google Sign-In error: ${e.message}';
      }

      emit(AuthenticationState.error(errorMessage));
    } catch (e, stackTrace) {
      log('Unexpected error in signInWithGoogle: $e');
      log('Stack trace: $stackTrace');
      emit(const AuthenticationState.error(
          'An unexpected error occurred. Please try again.'));
    }
  }

  //! Sign in with Apple
  signInWithApple() async {
    emit(const AuthenticationState.loading());

    try {
      if (kIsWeb && !OAuthWebConfig.hasAppleWebConfig) {
        emit(const AuthenticationState.error(
          'Apple Sign-In on web needs a Services ID. '
          'Pass --dart-define=APPLE_SERVICE_ID=your.service.id '
          'and register the redirect URL in Apple Developer.',
        ));
        return;
      }

      if (kIsWeb) await loadAppleSignInScript();

      // Check if Apple Sign-In is available (native / JS SDK).
      final isAvailable = await SignInWithApple.isAvailable();
      if (!isAvailable) {
        emit(const AuthenticationState.error(
          'Apple Sign-In is not available on this device.',
        ));
        return;
      }

      // Request Apple Sign-In (web needs Services ID + redirect URI).
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        webAuthenticationOptions: kIsWeb
            ? WebAuthenticationOptions(
                clientId: OAuthWebConfig.appleServiceId,
                redirectUri: Uri.parse(OAuthWebConfig.appleRedirectUri),
              )
            : null,
      );

      final String? identityToken = appleCredential.identityToken;
      final String authorizationCode = appleCredential.authorizationCode;

      if (identityToken == null) {
        emit(const AuthenticationState.error(
            'Failed to get credentials from Apple. Please try again.'));
        return;
      }

      await _waitForFCMToken();
      final String deviceId = await DeviceIdService.getPersistentDeviceId();
      await Future.delayed(const Duration(
          milliseconds: AppStrings.delayForAPIRequestInMilliseconds));

      debugPrint(deviceId);

      final result = await _signInWithAppleUsecase.execute(
        SignInWithAppleUseCaseInput(
          identityToken: identityToken,
          authorizationCode: authorizationCode,
          deviceId: deviceId,
          fcmToken: fcmToken == 'No fcmToken' ? null : fcmToken,
        ),
      );
      result.fold(
        (l) {
          emit(AuthenticationState.error(l.message));
        },
        (response) async {
          // Save token and doctor data (same as signIn function)
          // Ensure token is saved before emitting loaded state
          final token = response.data!.token ?? '';
          if (token.isNotEmpty) {
            await sl<AppPreferences>().setData(AppLocalStrings.keyToken, token);
            // Verify token was saved
            final savedToken =
                await sl<AppPreferences>().getString(AppLocalStrings.keyToken);
            log('Token saved: ${(savedToken ?? '').isNotEmpty ? "Success" : "Failed"}');
            // Small delay to ensure SharedPreferences is fully committed
            await Future.delayed(const Duration(milliseconds: 50));
          }
          await sl<AppPreferences>().setDoctorData(response.data!.doctorModel!);

          // Save permissions to local storage
          if (response.data!.permissions != null &&
              response.data!.permissions!.isNotEmpty) {
            final permissionsJson = jsonEncode(response.data!.permissions);
            await sl<AppPreferences>()
                .setData(AppLocalStrings.permissions, permissionsJson);
            // Refresh permission cache
            await PermissionHelper.refreshPermissions();
          }

          // Convert AuthenticationWithGoogleModelResponse to AuthenticationModelResponse
          // since they have the same structure
          final authenticationResponse = AuthenticationModelResponse(
            value: true, // Success indicator for authentication
            token: response.data!.token,
            doctorModel: response.data!.doctorModel,
            provider: response.data!.provider,
            permissions: response.data!.permissions,
          );
          emit(AuthenticationState.loaded(authenticationResponse, true, false));
        },
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      log('Apple Sign-In AuthorizationException: ${e.code} - ${e.message}');
      String errorMessage = 'Apple Sign-In failed';

      if (e.code == AuthorizationErrorCode.canceled) {
        // User cancelled - just return to initial state
        emit(const AuthenticationState.initial());
        return;
      } else if (e.code == AuthorizationErrorCode.unknown) {
        // Error 1000 - Configuration issue
        errorMessage =
            'Apple Sign-In is not properly configured. Please ensure:\n'
            '1. Sign in with Apple capability is enabled in your Apple Developer account\n'
            '2. The capability is enabled in Xcode project settings\n'
            '3. Your app is signed with a valid provisioning profile\n'
            '4. The bundle identifier matches your Apple Developer account';
      } else if (e.code == AuthorizationErrorCode.failed ||
          e.code == AuthorizationErrorCode.invalidResponse ||
          e.code == AuthorizationErrorCode.notHandled) {
        errorMessage =
            'Network error. Please check your connection and try again.';
      } else if (e.message.isNotEmpty) {
        errorMessage = 'Apple Sign-In error: ${e.message}';
      }

      emit(AuthenticationState.error(errorMessage));
    } catch (e, stackTrace) {
      log('Unexpected error in signInWithApple: $e');
      log('Stack trace: $stackTrace');
      emit(const AuthenticationState.error(
          'An unexpected error occurred. Please try again.'));
    }
  }
}
