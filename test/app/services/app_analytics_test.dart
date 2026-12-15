import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

void main() {
  group('environmentFor', () {
    test(
      'reports production only for a release build on the production API',
      () {
        expect(
          AppAnalytics.environmentFor(
            apiBaseUrl: 'https://api.egyakin.com',
            isReleaseMode: true,
            allowStaging: false,
          ),
          'production',
        );
      },
    );

    test('sends nothing from staging or debug builds unless asked', () {
      expect(
        AppAnalytics.environmentFor(
          apiBaseUrl: 'https://test.egyakin.com',
          isReleaseMode: true,
          allowStaging: false,
        ),
        isNull,
      );
      expect(
        AppAnalytics.environmentFor(
          apiBaseUrl: 'https://api.egyakin.com',
          isReleaseMode: false,
          allowStaging: false,
        ),
        isNull,
      );
      expect(
        AppAnalytics.environmentFor(
          apiBaseUrl: 'https://test.egyakin.com',
          isReleaseMode: true,
          allowStaging: true,
        ),
        'staging',
      );
    });
  });

  group('screenNameFor', () {
    test('keeps the app\'s own route names', () {
      expect(AppAnalytics.screenNameFor('/patientSection'), '/patientSection');
      expect(AppAnalytics.screenNameFor('/'), '/');
      expect(
        AppAnalytics.screenNameFor('/showSingleFeed?postId=42&q=Ahmed'),
        '/showSingleFeed',
      );
    });

    test('sends anything else as other', () {
      expect(AppAnalytics.screenNameFor('/invite/abcToken'), 'other');
      expect(AppAnalytics.screenNameFor('/patient/4242'), 'other');
      expect(AppAnalytics.screenNameFor('/Ahmed Ali'), 'other');
    });

    test('ignores empty names', () {
      expect(AppAnalytics.screenNameFor(null), isNull);
      expect(AppAnalytics.screenNameFor('  '), isNull);
    });
  });

  test(
    'safeProperties keeps only allowlisted keys with short fixed values',
    () {
      expect(
        AppAnalytics.safeProperties({
          'type': 'GroupPost',
          'equation': 'nkf',
          'name': 'Dr Mona',
          'reason': 'Patient Ahmed Ali has stage 4',
          'source': 'calculator',
        }),
        {'type': 'GroupPost', 'equation': 'nkf', 'source': 'calculator'},
      );
    },
  );

  test('scrubEvent strips error messages and widget descriptions', () {
    final event = PostHogEvent(
      event: r'$exception',
      properties: {
        r'$exception_list': [
          {'type': 'DioException', 'value': 'GET /patients/4242 failed'},
        ],
        'flutter_error_details': {'information': 'Text("Ahmed Ali")'},
      },
    );

    final scrubbed = AppAnalytics.scrubEvent(event)!;

    expect(scrubbed.properties!.containsKey('flutter_error_details'), isFalse);
    expect((scrubbed.properties![r'$exception_list'] as List).single, {
      'type': 'DioException',
    });
  });

  test('scrubEvent leaves other events alone', () {
    final event = PostHogEvent(
      event: 'egfr_calculated',
      properties: {'equation': 'nkf'},
    );
    expect(AppAnalytics.scrubEvent(event)!.properties, {'equation': 'nkf'});
  });

  test('tracking calls are no-ops while analytics is off', () async {
    expect(AppAnalytics.isEnabled, isFalse);
    await AppAnalytics.track('egfr_calculated', {'equation': 'nkf'});
    await AppAnalytics.identify(5);
    await AppAnalytics.tab('home');
    await AppAnalytics.reset();
  });
}
