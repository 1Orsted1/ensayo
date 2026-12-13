import 'package:ensayo/application/logs/logs_bloc.dart';
import 'package:ensayo/application/logs/session_log_detail_bloc.dart';
import 'package:ensayo/domain/session/i_session_facade.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/session_details.dart';
import 'package:ensayo/injection.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/core/app_router.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';

import 'session_details_fixtures.dart';
import 'session_mocks.dart';

export 'session_details_fixtures.dart';
export 'session_mocks.dart';

final en = AppLocale.en.buildSync();

Finder pieceLog(int id) => find.byKey(ValueKey('piece-log-$id'));
Finder pieceLogMood(int id) => find.byKey(ValueKey('piece-log-$id-mood'));
Finder pieceLogEdit(int id) => find.byKey(ValueKey('piece-log-$id-edit'));
Finder moodChip(String name) => find.byKey(ValueKey('mood-$name'));
final moodSave = find.byKey(const ValueKey('piece-mood-save'));
final moodCancel = find.byKey(const ValueKey('piece-mood-cancel'));
final moodRemove = find.byKey(const ValueKey('piece-mood-remove'));
final moodSaveFailure = find.byKey(const ValueKey('piece-mood-save-failure'));
final anyEditButton = find.byWidgetPredicate(
  (widget) =>
      widget.key is ValueKey<String> &&
      (widget.key! as ValueKey<String>).value.endsWith('-edit'),
);

/// The text shown inside a log's mood row.
String moodText(WidgetTester tester, int id) => tester
    .widgetList<Text>(
      find.descendant(of: pieceLogMood(id), matching: find.byType(Text)),
    )
    .map((text) => text.data)
    .join();

bool chipSelected(WidgetTester tester, String name) =>
    tester.widget<ChoiceChip>(moodChip(name)).selected;

/// Mounts the Logs branch with its real detail sub-routes. Blocs are
/// created inside fake-async so their events advance with `pump`.
Future<({LogsBloc logs, GoRouter router})> pumpLogsApp(
  WidgetTester tester,
  ISessionFacade facade, {
  String initialLocation = '/logs',
  bool settle = true,
  Size physicalSize = const Size(1170, 2532),
  ThemeData? theme,
}) async {
  // Defaults to the 390 pt design width.
  tester.view.physicalSize = physicalSize;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  if (getIt.isRegistered<SessionLogDetailBloc>()) {
    getIt.unregister<SessionLogDetailBloc>();
  }
  getIt.registerFactory<SessionLogDetailBloc>(
    () => SessionLogDetailBloc(facade),
  );
  addTearDown(() {
    // A test may pump the app twice; only the first teardown has work left.
    if (getIt.isRegistered<SessionLogDetailBloc>()) {
      getIt.unregister<SessionLogDetailBloc>();
    }
  });

  final logs = LogsBloc(facade)..add(const LogsEvent.started());
  addTearDown(logs.close);
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/logs',
        // LogsScreen is sliver content; host it the way ProgressScreen does.
        builder: (_, _) =>
            const Scaffold(body: CustomScrollView(slivers: [LogsScreen()])),
        routes: logsSubRoutes,
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    TranslationProvider(
      child: BlocProvider.value(
        value: logs,
        child: MaterialApp.router(theme: theme, routerConfig: router),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return (logs: logs, router: router);
}

/// The top page's location, including pushed pages.
String currentPath(GoRouter router) => router.state.uri.path;

/// Backs [facade] with an in-memory copy of [sessions] so saves are
/// visible on the next read, like real storage.
Map<int, SessionDetails> stubSessionStorage(
  MockISessionFacade facade,
  List<SessionDetails> sessions,
) {
  final store = {for (final s in sessions) s.session.id: s};
  when(
    facade.getFinishedSessions(),
  ).thenAnswer((_) async => [for (final s in store.values) summaryOf(s)]);
  when(
    facade.getFinishedSessionDetails(any),
  ).thenAnswer((invocation) async => store[invocation.positionalArguments[0]]);
  when(
    facade.updatePieceMood(logId: anyNamed('logId'), mood: anyNamed('mood')),
  ).thenAnswer((invocation) async {
    final id = invocation.namedArguments[#logId] as int;
    final mood = invocation.namedArguments[#mood] as PieceMood?;
    for (final entry in store.entries) {
      final index = entry.value.logs.indexWhere((log) => log.id == id);
      if (index < 0) continue;
      final updated = entry.value.logs[index].copyWith(mood: mood);
      store[entry.key] = entry.value.copyWith(
        logs: [...entry.value.logs]..[index] = updated,
      );
      return updated;
    }
    throw StateError('log $id not found');
  });
  return store;
}
