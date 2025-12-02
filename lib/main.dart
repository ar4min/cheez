import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/chat/chat_bloc.dart';
import 'bloc/poi/poi_bloc.dart';
import 'constants/app_colors.dart';
import 'services/ai_chat_service.dart';
import 'services/auth_service.dart';
import 'services/poi_service.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/phone_auth_screen.dart';
import 'ui/screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // تنظیم رنگ Status Bar و Navigation Bar
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: AppColors.background, // رنگ خاکستری ملایم برای دیده شدن آیکون‌ها
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthService()),
        RepositoryProvider(create: (context) => PoiService()),
        RepositoryProvider(create: (context) => AiChatService()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
              authService: context.read<AuthService>(),
            )..add(AuthCheckRequested()),
          ),
          BlocProvider(
            create: (context) => PoiBloc(
              poiService: context.read<PoiService>(),
              authService: context.read<AuthService>(),
            ),
          ),
          BlocProvider(
            create: (context) => ChatBloc(
              chatService: context.read<AiChatService>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'Nearby Explorer',
          debugShowCheckedModeBanner: false,
          // RTL Configuration
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('fa', 'IR'), // Persian
          ],
          locale: const Locale('fa', 'IR'),
          // Theme
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: AppColors.background,
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
            cardTheme: CardThemeData(
              color: AppColors.cardBackground,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.error),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            // Persian Font (using system default for now)
            fontFamily: 'Vazirmatn',
            textTheme: const TextTheme(
              displayLarge: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              displayMedium: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              displaySmall: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              headlineMedium: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              bodyLarge: TextStyle(
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
              bodyMedium: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          // Initial Route - Start with Splash Screen
          home: SplashScreen(
            nextScreen: BlocBuilder<AuthBloc, AuthState>(
              buildWhen: (previous, current) {
                // Don't rebuild for intermediate states (AuthLoading, AuthOtpSent)
                // Only rebuild for final states: AuthAuthenticated, AuthUnauthenticated, AuthInitial
                if (current is AuthLoading || current is AuthOtpSent) {
                  return false; // Don't rebuild
                }
                return true; // Rebuild for other states
              },
              builder: (context, state) {
                if (state is AuthInitial) {
                  return const Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (state is AuthAuthenticated) {
                  return const HomeScreen();
                }

                // For AuthUnauthenticated, AuthError, and any other state
                return const PhoneAuthScreen();
              },
            ),
          ),
          // Force RTL
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            );
          },
        ),
      ),
    );
  }
}
