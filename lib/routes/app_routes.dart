import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/employee/presentation/screens/add_employee_screen.dart';
import '../features/employee/presentation/screens/employee_list_screen.dart';
import '../features/student/presentation/screens/student_form_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  // final authNotifier = ref.watch(authProvider.notifier);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) async {
      final isLoggedIn = await ref.read(authRepositoryProvider).isLoggedIn();
      final isLoginPage = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoginPage) return '/login';
      if (isLoggedIn && isLoginPage) return '/employees';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/employees',
        builder: (_, _) => const EmployeeListScreen(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (_, _) => const AddEmployeeScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/student',
        builder: (_, _) => const StudentFormScreen(),
      ),
    ],
  );
});