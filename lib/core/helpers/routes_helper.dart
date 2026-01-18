import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/views/login_screen.dart';
import '../../features/home/presentation/views/home_screen.dart';
import '../../features/ticket/presentation/view/tickets_screen.dart';
import '../../features/notifications/presentation/widgets/notifications_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: LoginScreen.routeName, // Starting route
  routes: [
    GoRoute(
      path: LoginScreen.routeName,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: HomeScreen.routeName,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: TicketsScreen.routeName,
      builder: (context, state) => const TicketsScreen(),
    ),
    GoRoute(
      path: NotificationsScreen.routeName,
      builder: (context, state) => const NotificationsScreen(),
    ),
    // GoRoute(
    //   path: '/details/:id',  // Path param example
    //   builder: (context, state) {
    //     final int id = int.parse(state.pathParameters['id']!);  // Type-safe access
    //     final String? query = state.uri.queryParameters['search'];  // Query param
    //     return DetailsScreen(id: id, searchQuery: query ?? '');
    //   },
    // ),
  ],
  // Optional: Error page for invalid routes
  //errorBuilder: (context, state) => const ErrorScreen(),
);
