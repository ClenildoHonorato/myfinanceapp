import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/providers/auth_provider.dart';
import 'core/providers/finance_provider.dart';
import 'repositories/account_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/category_repository.dart';
import 'repositories/dashboard_repository.dart';
import 'repositories/recurring_repository.dart';
import 'repositories/transaction_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/configuration_missing_screen.dart';
import 'screens/main_shell_screen.dart';
import 'services/auth_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

class MyFinanceApp extends StatelessWidget {
  const MyFinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Base services/repositories injected once for the app lifecycle.
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<AuthRepository>(
          create: (context) =>
              AuthRepository(authService: context.read<AuthService>()),
        ),
        Provider<AccountRepository>(create: (_) => AccountRepository()),
        Provider<CategoryRepository>(create: (_) => CategoryRepository()),
        Provider<TransactionRepository>(create: (_) => TransactionRepository()),
        Provider<RecurringRepository>(create: (_) => RecurringRepository()),
        Provider<DashboardRepository>(create: (_) => DashboardRepository()),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) =>
              AuthProvider(authRepository: context.read<AuthRepository>())
                ..initialize(),
        ),
        ChangeNotifierProxyProvider6<
          AuthProvider,
          AccountRepository,
          CategoryRepository,
          TransactionRepository,
          RecurringRepository,
          DashboardRepository,
          FinanceProvider
        >(
          create: (context) => FinanceProvider(
            accountRepository: context.read<AccountRepository>(),
            categoryRepository: context.read<CategoryRepository>(),
            transactionRepository: context.read<TransactionRepository>(),
            recurringRepository: context.read<RecurringRepository>(),
            dashboardRepository: context.read<DashboardRepository>(),
          ),
          update:
              (
                context,
                authProvider,
                accountRepository,
                categoryRepository,
                transactionRepository,
                recurringRepository,
                dashboardRepository,
                financeProvider,
              ) {
                final provider =
                    financeProvider ??
                    FinanceProvider(
                      accountRepository: accountRepository,
                      categoryRepository: categoryRepository,
                      transactionRepository: transactionRepository,
                      recurringRepository: recurringRepository,
                      dashboardRepository: dashboardRepository,
                    );

                provider.bindUser(authProvider.currentUserId);
                return provider;
              },
        ),
      ],
      child: MaterialApp(
        title: 'MyFinanceApp',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AppGate(),
      ),
    );
  }
}

class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (!SupabaseService.isConfigured) {
      return const ConfigurationMissingScreen();
    }

    // Auth gate: not authenticated -> login, authenticated -> app shell.
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isInitializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authProvider.isAuthenticated) {
          return const MainShellScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
