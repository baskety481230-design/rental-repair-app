import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/admin/admin_chat_screen.dart';
import '../features/admin/admin_dashboard_screen.dart';
import '../features/admin/admin_owners_screen.dart';
import '../features/admin/admin_repairs_screen.dart';
import '../features/admin/admin_shell.dart';
import '../features/auth/login_screen.dart';
import '../features/chat/chat_list_screen.dart';
import '../features/chat/chat_room_screen.dart';
import '../features/contracts/contract_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/inspections/inspection_screen.dart';
import '../features/invoices/invoice_screen.dart';
import '../features/notifications/notification_screen.dart';
import '../features/properties/property_detail_screen.dart';
import '../features/properties/property_list_screen.dart';
import '../features/repairs/new_repair_screen.dart';
import '../features/repairs/repair_detail_screen.dart';
import '../features/repairs/repair_list_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/owner_shell.dart';
import '../providers/providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: kIsWeb ? '/admin' : '/dashboard',
    refreshListenable: GoRouterRefreshNotifier(ref),
    redirect: (context, state) {
      final loggedIn = auth.value != null;
      final goingLogin = state.matchedLocation == '/login';

      if (!loggedIn && !goingLogin) return '/login';
      if (loggedIn && goingLogin) {
        return kIsWeb ? '/admin' : '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),

      // Owner mobile shell
      ShellRoute(
        builder: (context, state, child) => OwnerShell(child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
          GoRoute(path: '/repairs', builder: (_, __) => const RepairListScreen()),
          GoRoute(path: '/chat', builder: (_, __) => const ChatListScreen()),
          GoRoute(path: '/properties', builder: (_, __) => const PropertyListScreen()),
          GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        ],
      ),

      GoRoute(
        path: '/repairs/new',
        builder: (_, __) => const NewRepairScreen(),
      ),
      GoRoute(
        path: '/repairs/:id',
        builder: (_, state) => RepairDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (_, state) => ChatRoomScreen(threadId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/properties/:id',
        builder: (_, state) => PropertyDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/contracts',
        builder: (_, __) => const ContractScreen(),
      ),
      GoRoute(
        path: '/invoices',
        builder: (_, __) => const InvoiceScreen(),
      ),
      GoRoute(
        path: '/inspections',
        builder: (_, __) => const InspectionScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationScreen(),
      ),

      // Web admin shell
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen()),
          GoRoute(path: '/admin/repairs', builder: (_, __) => const AdminRepairsScreen()),
          GoRoute(path: '/admin/owners', builder: (_, __) => const AdminOwnersScreen()),
          GoRoute(path: '/admin/chat', builder: (_, __) => const AdminChatScreen()),
        ],
      ),
    ],
  );
});

class GoRouterRefreshNotifier extends ChangeNotifier {
  GoRouterRefreshNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
  }
}
