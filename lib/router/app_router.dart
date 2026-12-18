import 'package:go_router/go_router.dart';

import '../models/payment_request.dart';
import '../providers/user_provider.dart';
import '../screens/booking_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/bookings_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/membership_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/payment_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/registration_screen.dart';
import '../screens/scan_screen.dart';
import '../screens/schedule_screen.dart';
import '../screens/success_screen.dart';
import '../screens/trainer_screen.dart';
import '../screens/workout_details_screen.dart';

const _authPages = ['/onboarding', '/login', '/register'];

/// All screens of the app.
/// '/product/:id' also opens from the deep link `narxoz://store/product/<id>`.
GoRouter createRouter(UserProvider user) {
  return GoRouter(
    initialLocation: '/',
    // When the user finishes onboarding, logs in or logs out,
    // redirect runs again and opens the right screen.
    refreshListenable: user,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final onAuthPage = _authPages.contains(location);

      if (!user.isRegistered) {
        if (!user.onboardingSeen) {
          return location == '/onboarding' ? null : '/onboarding';
        }
        if (location == '/login' || location == '/register') return null;
        return '/login';
      }
      if (onAuthPage) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegistrationScreen(),
      ),
      // Bottom navigation: Home / Schedule / Profile.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/schedule',
                builder: (context, state) => const ScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) =>
            WorkoutDetailsScreen(classId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/booking/:id',
        builder: (context, state) => BookingScreen(
          classId: state.pathParameters['id']!,
          date: state.uri.queryParameters['date'],
        ),
      ),
      GoRoute(
        path: '/payment',
        // Payment needs data from the previous screen; without it go Home.
        redirect: (context, state) =>
            state.extra is PaymentRequest ? null : '/',
        builder: (context, state) =>
            PaymentScreen(request: state.extra! as PaymentRequest),
      ),
      GoRoute(
        path: '/success',
        redirect: (context, state) => state.extra is PaymentResult ? null : '/',
        builder: (context, state) =>
            SuccessScreen(result: state.extra! as PaymentResult),
      ),
      GoRoute(
        path: '/memberships',
        builder: (context, state) => const MembershipScreen(),
      ),
      GoRoute(
        path: '/trainer/:id',
        builder: (context, state) =>
            TrainerScreen(trainerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/bookings',
        builder: (context, state) => const BookingsScreen(),
      ),
      GoRoute(path: '/scan', builder: (context, state) => const ScanScreen()),
    ],
  );
}
