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
    AppRoutes.more: 'Settings',
    AppRoutes.blockedUsers: 'Blocked users',
    AppRoutes.deleteAccount: 'Delete account',
    AppRoutes.consultation: 'Consultations',
    AppRoutes.sendConsultation: 'Ask a doctor',
    AppRoutes.consultationFromAi: 'Ask AI',
    AppRoutes.comments: 'Comments',
    AppRoutes.outcome: 'Outcome',
    AppRoutes.markedPatients: 'Marked Patients',
    AppRoutes.createPostInCommunity: 'New post',
    AppRoutes.createPoll: 'Create Poll',
    AppRoutes.createGroupInCommunity: 'Create Group',
    AppRoutes.webTool: 'Tools',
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
    return switch (parts) {
          ['patient', _, final about, ...] => _aboutPatient[about],
          ['consultation', _, ...] => 'Consultation',
          ['doctor', _, 'posts', ...] => 'Posts',
          _ => null,
        } ??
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
