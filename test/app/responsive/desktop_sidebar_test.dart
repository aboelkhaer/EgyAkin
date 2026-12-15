import 'package:egy_akin/app/responsive/desktop_sidebar.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/features/authentication/data/models/authentication_model_response.dart';
import 'package:egy_akin/features/home/domain/usecases/get_home_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/get_role_permissions_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/get_user_me_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/upload_syndicate_card_usecase.dart';
import 'package:egy_akin/features/home/presentation/cubit/home_cubit.dart';
import 'package:egy_akin/features/profile/domain/usecases/sign_out_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _GetHome implements GetHomeUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Upload implements UploadSyndicateCardUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SignOut implements SignOutUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Permissions implements GetRolePermissionsUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UserMe implements GetUserMeUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

HomeCubit _cubit({String userType = 'doctor', int tab = 0}) {
  final cubit = HomeCubit(
    _GetHome(),
    _Upload(),
    _SignOut(),
    _Permissions(),
    _UserMe(),
  );
  cubit.currentDoctorModel = DoctorModel(userType: userType);
  cubit.tabsController.index = tab;
  return cubit;
}

DesktopDestination? _selected(HomeCubit cubit, String? page) =>
    DesktopSidebar.selectedFor(topPageName: page, homeCubit: cubit);

void main() {
  group('doctor (clinical tabs)', () {
    test('home tabs map to their items', () {
      const expected = {
        0: DesktopDestination.home,
        1: DesktopDestination.patients,
        2: DesktopDestination.community,
        3: DesktopDestination.chats,
        4: DesktopDestination.profile,
      };
      expected.forEach((tab, destination) {
        expect(_selected(_cubit(tab: tab), AppRoutes.home), destination);
      });
    });

    test('pushed pages highlight their section', () {
      final cubit = _cubit();
      expect(
        _selected(cubit, AppRoutes.patientSections),
        DesktopDestination.patients,
      );
      expect(_selected(cubit, AppRoutes.chatRoom), DesktopDestination.chats);
      expect(
        _selected(cubit, AppRoutes.postDetails),
        DesktopDestination.community,
      );
      expect(
        _selected(cubit, AppRoutes.notification),
        DesktopDestination.notifications,
      );
      expect(
        _selected(cubit, AppRoutes.gfrCalculator),
        DesktopDestination.gfrCalculator,
      );
      expect(
        _selected(cubit, AppRoutes.achievements),
        DesktopDestination.profile,
      );
      expect(_selected(cubit, AppRoutes.addPatient), isNull);
      expect(_selected(cubit, null), isNull);
    });
  });

  group('normal user (no clinical tabs)', () {
    test('home tabs map to their items', () {
      const expected = {
        0: DesktopDestination.community,
        1: DesktopDestination.chats,
        2: DesktopDestination.notifications,
        3: DesktopDestination.profile,
      };
      expected.forEach((tab, destination) {
        expect(
          _selected(_cubit(userType: 'normal', tab: tab), AppRoutes.home),
          destination,
        );
      });
    });

    test('patient pages highlight nothing', () {
      final cubit = _cubit(userType: 'normal');
      expect(_selected(cubit, AppRoutes.patientSections), isNull);
      expect(_selected(cubit, AppRoutes.chatRoom), DesktopDestination.chats);
    });
  });
}
