import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The browser tab says which page is open: "Patients · EGYAKIN". It never
/// names a patient, since the tab and the history are seen by others.
class WebPageTitle extends StatelessWidget {
  const WebPageTitle({super.key, required this.child, this.enabled = kIsWeb});

  static const app = 'EGYAKIN App';

  final Widget child;
  final bool enabled;

  static const _pages = {
    AppRoutes.home: 'Home',
    AppRoutes.patients: 'Patients',
    '/registry': 'Registry',
    '/patient': 'Patient file',
    AppRoutes.addPatient: 'New patient',
    AppRoutes.profilePatients: 'Patients',
    AppRoutes.search: 'Search',
    AppRoutes.community: 'Community',
    AppRoutes.communitySearch: 'Search',
    AppRoutes.allGroupsInCommunity: 'Groups',
    '/group': 'Group',
    '/post': 'Community',
    AppRoutes.savedPosts: 'Saved Posts',
    '/doctor': 'Doctor profile',
    AppRoutes.inbox: 'Chats',
    AppRoutes.chatRoom: 'Chats',
    AppRoutes.notification: 'Notifications',
    AppRoutes.profile: 'Profile',
    AppRoutes.doctorProfile: 'Edit Profile',
    AppRoutes.changePassword: 'Change Password',
    AppRoutes.aboutUs: 'About us',
    AppRoutes.contactUs: 'Contact us',
    AppRoutes.achievements: 'Achievements',
    AppRoutes.consultation: 'Consultations',
    AppRoutes.gfrCalculator: 'Calculators',
    WebAddress.calculators: 'Calculators',
    '/tool': 'Tools',
    WebAddress.followUpDue: 'Follow-up due',
    WebAddress.myRegistries: 'My registries',
    WebAddress.myResearch: 'My research',
    '/study': 'My research',
    WebAddress.myTemplates: 'My templates',
    WebAddress.findPatient: 'Find patient',
    WebAddress.caseRequests: 'Case requests',
    WebAddress.weeklyChallenge: 'Weekly challenge',
    WebAddress.leaderboard: 'Leaderboard',
    AppRoutes.signIn: 'Sign in',
    AppRoutes.register: 'Create account',
  };

  /// Pages about one patient have their own name.
  static const _aboutPatient = {
    'labs': 'Labs',
    'comments': 'Comments',
    'ask-ai': 'Ask AI',
    'ask-doctor': 'Ask a doctor',
  };

  /// The English name of the page at [address]; null for one without a name.
  static String? nameOf(String? address) {
    final parts = Uri.tryParse(address ?? '')?.pathSegments ?? const [];
    if (parts.isEmpty) return null;
    return (parts.length > 2 && parts.first == 'patient'
            ? _aboutPatient[parts[2]]
            : null) ??
        _pages['/${parts.first}'];
  }

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return ValueListenableBuilder(
      valueListenable: WebAddress.shown,
      child: child,
      builder: (context, address, child) {
        final page = nameOf(address);
        return Title(
          title: page == null ? app : '${context.tr(page)} · EGYAKIN',
          color: const Color(0xFF000000),
          child: child!,
        );
      },
    );
  }
}
