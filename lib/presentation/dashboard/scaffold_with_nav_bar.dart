import 'package:ensayo/application/session/session_bloc.dart';
import 'package:ensayo/domain/session/session_failure.dart';
import 'package:ensayo/domain/session/session_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Branch order in the router: Home, Plan, Session, Progress.
const _homeBranch = 0;
const _sessionBranch = 2;

/// Owns session navigation for every tab, so a start from Home or from the
/// Session tab switches tabs (or reports a failure) exactly once.
class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  bool _shouldReact(SessionState previous, SessionState current) {
    final started =
        previous.status == SessionStatus.starting &&
        current.status == SessionStatus.active;
    final ended =
        previous.status == SessionStatus.active &&
        current.status == SessionStatus.idle;
    final startFailed =
        current.failure == SessionFailure.start &&
        previous.failure != current.failure;
    return started || ended || startFailed;
  }

  void _react(BuildContext context, SessionState state) {
    if (state.failure == SessionFailure.start) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.t.session.failure.start)));
      return;
    }
    navigationShell.goBranch(
      state.status == SessionStatus.active ? _sessionBranch : _homeBranch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return BlocListener<SessionBloc, SessionState>(
      listenWhen: _shouldReact,
      listener: _react,
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: navigationShell.goBranch,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: t.nav.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month_rounded),
              label: t.nav.plan,
            ),
            NavigationDestination(
              icon: const Icon(Icons.graphic_eq_rounded),
              label: t.nav.session,
            ),
            NavigationDestination(
              icon: const Icon(Icons.trending_up_rounded),
              label: t.nav.progress,
            ),
          ],
        ),
      ),
    );
  }
}
