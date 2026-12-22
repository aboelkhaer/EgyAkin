import 'package:dartz/dartz.dart';
import 'package:egy_akin/app/network/failure.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_api.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeChatSearch extends Fake implements ChatRoomRepository {
  final asked = <String>[];
  Either<Failure, ChatUsersSearchModelResponse>? answer;

  @override
  Future<Either<Failure, ChatUsersSearchModelResponse>> searchUsers(
    String query,
  ) async {
    asked.add(query);
    return answer ??
        const Right(
          ChatUsersSearchModelResponse(
            value: true,
            data: [
              ChatUserModel(
                id: 71,
                name: 'Mona',
                lname: 'Fathy',
                specialty: 'Nephrology',
                workingplace: 'Mansoura',
              ),
              ChatUserModel(id: 72, name: 'Mona', lname: 'Adel'),
            ],
          ),
        );
  }
}

class FakeInviteApi implements DoctorInviteApi {
  DoctorInvite invite = const DoctorInvite(
    url: 'https://api.egyakin.com/invite/dr-abc',
    text: 'Join me: https://api.egyakin.com/invite/dr-abc',
    joined: 3,
    verified: 1,
  );
  DoctorInviter doctor = const DoctorInviter(name: 'Dr. Mona Fathy');

  /// Thrown by every call while set.
  PatientApiFailure? failure;
  int mineCalls = 0;
  final previewed = <String>[];
  final accepted = <String>[];

  Future<T> _answer<T>(T value) async {
    if (failure case final failure?) throw PatientApiException(failure);
    return value;
  }

  @override
  Future<DoctorInvite> mine() {
    mineCalls++;
    return _answer(invite);
  }

  @override
  Future<DoctorInviter> inviter(String token) {
    previewed.add(token);
    return _answer(doctor);
  }

  @override
  Future<String> accept(String token) {
    accepted.add(token);
    return _answer('Thank you. We noted that Dr. Mona Fathy invited you.');
  }
}
