import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../community/data/models/get_posts_community_model_response.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import 'doctor_profile_models.dart';

/// The two lists behind a doctor's follow counts.
enum FollowList { followers, following }

/// Doctors' professional profiles and following. Throws
/// [PatientApiException].
abstract class DoctorProfileApi {
  Future<DoctorProfile> profile(String doctorId);

  Future<DoctorProfile> myProfile();

  Future<ProfileOptions> options();

  /// Saves only the given parts. [privacy] may name only the changed
  /// sections. Answers my whole profile, like every save below.
  Future<DoctorProfile> saveProfile({
    String? headline,
    String? about,
    List<String>? interests,
    Map<String, bool>? shownSections,
    bool? publicProfile,
  });

  /// Adds a job, or replaces the one with [id].
  Future<DoctorProfile> savePosition(PositionDraft draft, {int? id});

  Future<DoctorProfile> deletePosition(int id);

  /// Adds a degree, or replaces the one with [id].
  Future<DoctorProfile> saveEducation(EducationDraft draft, {int? id});

  Future<DoctorProfile> deleteEducation(int id);

  Future<FollowResult> setFollowing(String doctorId, bool follow);

  Future<DoctorCardPage> doctors(FollowList list, String doctorId, int page);

  Future<List<DoctorCard>> suggested();

  /// Posts of the doctors I follow, in the shape of the community feed.
  Future<GetPostsCommunityModelResponse> followingFeed(int page);
}

/// The server has no profiles yet: the address itself is unknown, which its
/// answer marks with an `errors` block. A doctor who was not found has none.
extension DoctorProfileErrors on PatientApiException {
  bool get profilesUnsupported =>
      failure == PatientApiFailure.notFound && errors.isNotEmpty;
}

class DioDoctorProfileApi implements DoctorProfileApi {
  DioDoctorProfileApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  static T _found<T extends Object>(T? value) =>
      value ?? (throw const PatientApiException(PatientApiFailure.failed));

  Future<DoctorProfile> _profile(
    String method,
    String path, {
    Object? body,
  }) async =>
      _found(DoctorProfile.fromResponse(await _send(method, path, body: body)));

  @override
  Future<DoctorProfile> profile(String doctorId) =>
      _profile('GET', '/doctors/$doctorId/profile');

  @override
  Future<DoctorProfile> myProfile() => _profile('GET', '/me/profile');

  @override
  Future<ProfileOptions> options() async =>
      ProfileOptions.fromResponse(await _send('GET', '/me/profile/options'));

  @override
  Future<DoctorProfile> saveProfile({
    String? headline,
    String? about,
    List<String>? interests,
    Map<String, bool>? shownSections,
    bool? publicProfile,
  }) => _profile(
    'PUT',
    '/me/profile',
    body: {
      'headline': ?headline?.trim(),
      'about': ?about?.trim(),
      'interests': ?interests,
      if (shownSections != null)
        'privacy': {
          for (final e in shownSections.entries)
            e.key: e.value ? 'app' : 'nobody',
        },
      'public_profile': ?publicProfile,
    },
  );

  Future<DoctorProfile> _saveEntry(
    String path,
    int? id,
    Map<String, Object?> body,
  ) => id == null
      ? _profile('POST', path, body: body)
      : _profile('PUT', '$path/$id', body: body);

  @override
  Future<DoctorProfile> savePosition(PositionDraft draft, {int? id}) =>
      _saveEntry('/me/positions', id, draft.toBody());

  @override
  Future<DoctorProfile> deletePosition(int id) =>
      _profile('DELETE', '/me/positions/$id');

  @override
  Future<DoctorProfile> saveEducation(EducationDraft draft, {int? id}) =>
      _saveEntry('/me/education', id, draft.toBody());

  @override
  Future<DoctorProfile> deleteEducation(int id) =>
      _profile('DELETE', '/me/education/$id');

  @override
  Future<FollowResult> setFollowing(String doctorId, bool follow) async =>
      _found(
        FollowResult.fromResponse(
          await _send(follow ? 'POST' : 'DELETE', '/doctors/$doctorId/follow'),
        ),
      );

  @override
  Future<DoctorCardPage> doctors(
    FollowList list,
    String doctorId,
    int page,
  ) async => DoctorCardPage.fromResponse(
    await _send(
      'GET',
      '/doctors/$doctorId/${list.name}',
      query: {'page': page},
    ),
  );

  @override
  Future<List<DoctorCard>> suggested() async =>
      DoctorCard.listFromResponse(await _send('GET', '/doctors/suggested'));

  @override
  Future<GetPostsCommunityModelResponse> followingFeed(int page) async {
    final body = await _send(
      'GET',
      '/feed/posts',
      query: {'scope': 'following', 'page': page},
    );
    if (body is! Map<String, dynamic>) {
      throw const PatientApiException(PatientApiFailure.failed);
    }
    return GetPostsCommunityModelResponse.fromJson(body);
  }
}
