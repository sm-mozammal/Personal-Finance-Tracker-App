import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/sync/bloc/sync_bloc.dart';
import '../../core/sync/bloc/sync_state.dart';
import 'sync_status_banner.dart';

class AppScaffold extends StatelessWidget {
  final Widget child;

  const AppScaffold({super.key, required this.child});

  int _locationToIndex(String location) {
    if (location.startsWith('/transactions')) return 1;
    if (location.startsWith('/analytics')) return 2;
    return 0;
  }

  void _onDestinationSelected(BuildContext context, int index) {
    switch (index) {
      case 1:
        context.go('/transactions');
        break;
      case 2:
        context.go('/analytics');
        break;
      default:
        context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selectedIndex = _locationToIndex(location);

    return BlocListener<SyncBloc, SyncState>(
      listenWhen:
          (previous, current) =>
              current.status == SyncStatus.success &&
              current.message != null &&
              current.message != previous.message,
      listener: (context, state) {
        final message = state.message;
        if (message == null) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              BlocBuilder<SyncBloc, SyncState>(
                builder: (context, state) {
                  if (state.isOnline) {
                    return const SizedBox.shrink();
                  }
                  return const SyncStatusBanner();
                },
              ),
              Expanded(child: child),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected:
              (value) => _onDestinationSelected(context, value),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_horiz_outlined),
              label: 'Transactions',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart_outlined),
              label: 'Analytics',
            ),
          ],
        ),
      ),
    );
  }
}
