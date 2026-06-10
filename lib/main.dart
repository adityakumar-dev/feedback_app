import 'package:feedback_app/core/di/service_locator.dart';
import 'package:feedback_app/data/repositories/feedback_repository.dart';
import 'package:feedback_app/presentations/bloc/auth_bloc/auth_bloc.dart';
import 'package:feedback_app/presentations/bloc/feedback_bloc/feedback_bloc.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_bloc.dart';
import 'package:feedback_app/presentations/screens/login_screen.dart';
import 'package:feedback_app/presentations/screens/splash_screen.dart';
import 'package:feedback_app/presentations/screens/user_details_screen.dart';
import 'package:feedback_app/presentations/screens/thank_you_screen.dart';
import 'package:feedback_app/firebase_options.dart';
import 'package:feedback_app/data/services/auth_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(sl<AuthService>()),
        ),

        BlocProvider<UserStepBloc>(
          create: (context) => UserStepBloc(sl<FeedbackRepository>()),
        ),

        BlocProvider<FeedbackBloc>(
          create: (context) => sl<FeedbackBloc>(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: SplashScreen.route,
        routes: {
          LoginScreen.route: (context) => const LoginScreen(),
          SplashScreen.route: (context) => const SplashScreen(),
          UserDetailsScreen.route: (context) => const UserDetailsScreen(),
          ThankYouScreen.route: (context) => const ThankYouScreen(),
        },
      ),
    );
  }
}
