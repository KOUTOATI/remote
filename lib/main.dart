import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'core/constants/app_colors.dart';
import 'data/providers/auth_provider.dart';
import 'data/providers/websocket_provider.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/websocket_repository.dart';
import 'logic/auth_cubit/auth_cubit.dart';
import 'logic/remote_cubit/remote_cubit.dart';
import 'screens/auth/auth_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize providers
    final httpClient = http.Client();
    final authProvider = AuthProvider(httpClient: httpClient);
    final webSocketProvider = WebSocketProvider();

    // Initialize repositories
    final authRepository = AuthRepository(authProvider: authProvider);
    final webSocketRepository =
        WebSocketRepository(webSocketProvider: webSocketProvider);

    return MultiBlocProvider(
      providers: [
        // Authentication Cubit
        BlocProvider(
          create: (context) => AuthCubit(authRepository: authRepository),
        ),
        // Remote Control Cubit
        BlocProvider(
          create: (context) =>
              RemoteCubit(webSocketRepository: webSocketRepository),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Contrôle Distant',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            filled: true,
            fillColor: AppColors.background,
          ),
          scaffoldBackgroundColor: AppColors.background,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.dark,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
          ),
        ),
        themeMode: ThemeMode.light,
        home: const AuthScreen(),
      ),
    );
  }
}
