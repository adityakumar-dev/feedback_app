import 'package:feedback_app/core/di/service_locator.dart';
import 'package:feedback_app/data/models/feedback_model.dart';
import 'package:feedback_app/data/repositories/feedback_repository.dart';
import 'package:feedback_app/data/services/auth_service.dart';
import 'package:feedback_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeFeedbackRepository implements FeedbackRepository {
  final List<FeedbackModel> _list = [];

  @override
  Future<int> insertFeedback(FeedbackModel feedback) async {
    _list.add(feedback);
    return _list.length;
  }

  @override
  Future<List<FeedbackModel>> getAllFeedback() async {
    return List.from(_list);
  }
}

class FakeAuthService implements AuthService {
  @override
  Future<bool> signInWithGoogle() async {
    return true; // Simulate successful sign-in
  }

  @override
  Future<void> signOut() async {
    // No-op
  }
}

void main() {
  setUp(() async {
    await sl.reset();
    sl.registerLazySingleton<FeedbackRepository>(() => FakeFeedbackRepository());
    sl.registerLazySingleton<AuthService>(() => FakeAuthService());
  });

  testWidgets('Full stepwise feedback flow integration test', (WidgetTester tester) async {
    // 1. Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify we are on the LoginScreen.
    expect(find.text('Feedback Collector'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);

    // 2. Click "Continue with Google" to navigate to UserDetailsScreen (Step 1).
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    // Verify Step 1 is loaded.
    expect(find.text('Who is reporting?'), findsOneWidget);
    expect(find.text('Step 1 of 4'), findsOneWidget);

    // 3. Fill in Contact Form inputs.
    final nameField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.hintText == 'Full Name');
    final emailField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.hintText == 'Email Address');
    final phoneField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.hintText == 'Phone Number');

    await tester.enterText(nameField, 'Jane Doe');
    await tester.enterText(emailField, 'jane.doe@example.com');
    await tester.enterText(phoneField, '123-456-7890');
    await tester.pump();

    // Tap "Next" button.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // 4. Verify Step 2 (Describe the issue) is loaded.
    expect(find.text('Describe the issue'), findsOneWidget);
    expect(find.text('Step 2 of 4'), findsOneWidget);

    // Fill in bug description.
    final descField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.hintText == 'Describe the bug in detail...');
    await tester.enterText(descField, 'The app crashes when clicking checkout.');
    await tester.pump();

    // Tap "Next" button.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // 5. Verify Step 3 (Attach Media) is loaded.
    expect(find.text('Add a screenshot or video'), findsOneWidget);
    expect(find.text('Step 3 of 4'), findsOneWidget);

    // Tap "Skip — no media" button.
    await tester.tap(find.text('Skip — no media'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // 6. Verify ThankYouScreen is loaded.
    expect(find.text('Thank You!'), findsOneWidget);
    expect(find.text('Feedback submitted and saved.'), findsOneWidget);

    // 7. Wait for the 3-second auto-redirect timer to fire.
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Verify we are redirected back to Step 1.
    expect(find.text('Who is reporting?'), findsOneWidget);
    expect(find.text('Step 1 of 4'), findsOneWidget);
  });
}
