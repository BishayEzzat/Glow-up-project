import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'router/app_router.dart';
import 'cubit/auth_cubit.dart';
import 'api/auth_service.dart';
import 'cubit/feed_cubit.dart';
import 'api/posts_service.dart';
import 'theme/app_theme.dart';
import 'widgets/performance_monitor.dart';
// Feature folders (to be implemented)
// import 'api/api_service.dart';
// import 'models/user.dart';
// import 'screens/login_screen.dart';
// import 'widgets/custom_button.dart';
// import 'theme/app_theme.dart';

void main() {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Run the app with error handling
  runZonedGuarded(() {
    runApp(const GlowUpApp());
  }, (error, stack) {
    print('Unhandled error: $error');
    print('Stack trace: $stack');
  });
}

class GlowUpApp extends StatelessWidget {
  const GlowUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PerformanceMonitor(
      enabled: true, // Set to false in production
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>(
            create: (_) => AuthCubit(AuthService()),
          ),
          BlocProvider<FeedCubit>(
            // TODO: Provide the actual logged-in userId here
            create: (_) => FeedCubit(PostsService(), 51), // Replace 0 with the actual userId
          ),
        ],
        child: MaterialApp.router(
          title: 'GlowUp',
          theme: AppTheme.lightTheme,
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
          // Performance optimizations
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
              child: child!,
            );
          },
        ),
      ),
    );
  }
}
// TODO: Create folders: api/, models/, cubit/, screens/, widgets/, router/, theme/
