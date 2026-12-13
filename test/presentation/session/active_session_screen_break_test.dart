import 'dart:async';

import 'package:clock/clock.dart';
import 'package:ensayo/application/theme/theme_cubit.dart';
import 'package:ensayo/domain/plan/focus_tag.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:ensayo/domain/theme/selected_theme.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/injection.dart';
import 'package:ensayo/presentation/core/widgets/brand_title.dart';
import 'package:ensayo/presentation/dashboard/widgets/daily_goal_card.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:ensayo/presentation/session/piece_log_form.dart';
import 'package:ensayo/presentation/session/widgets/session_goal_row.dart';
import 'package:ensayo/presentation/session/widgets/session_timer_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/v2_fonts.dart';

const _nocturne = Piece(id: 1, title: 'Nocturne');
const _etude = Piece(id: 2, title: 'Etude');
const _gigue = Piece(id: 3, title: 'Gigue');

final _keepPracticing = find.byKey(const ValueKey('keep-practicing-button'));
final _leaveDiscard = find.byKey(const ValueKey('leave-discard-button'));
final _discardConfirm = find.byKey(const ValueKey('discard-confirm-button'));
final _discardCancel = find.byKey(const ValueKey('discard-cancel-button'));
final _hero = find.byType(SessionTimerCard);

/// How Active Session is shown: locale, appearance, logical width and
/// text scale.
typedef _Look = ({bool spanish, bool dark, double width, double scale});

String _describe(_Look look) =>
    '${look.spanish ? 'es' : 'en'}, ${look.dark ? 'dark' : 'light'}, '
    '${look.width.toInt()} pt, text x${look.scale}';

void main() {
  late MockISessionFacade session;
  late MockIPlanFacade plan;
  late MockIMetricsFacade metrics;
  late SessionStore store;
  final storageError = Exception('disk I/O error');

  setUp(() {
    session = MockISessionFacade();
    plan = MockIPlanFacade();
    metrics = MockIMetricsFacade();
    store = stubSessionStorage(session);
    stubPlan(plan, [_nocturne, _etude, _gigue]);
    stubMetrics(metrics);
  });

  Future<void> startSession(WidgetTester tester) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('back, then Keep Practicing, keeps the page open and the '
      'timer running', (tester) async {
    await startSession(tester);
    await tester.pump(const Duration(seconds: 30));

    await pressBack(tester);
    expect(find.text(en.session.leave.title), findsOneWidget);
    await tester.tap(_keepPracticing);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    expect(textOf(tester, elapsedText), startsWith('00:00:3'));
    verifyNever(session.finishSession(any, any));
    verifyNever(session.discardSession(any));
  });

  testWidgets('Discard, then Cancel, leaves the session unchanged and the '
      'page open', (tester) async {
    await startSession(tester);

    await tester.tap(closeButton);
    await tester.pumpAndSettle();
    await tester.tap(_leaveDiscard);
    await tester.pumpAndSettle();
    expect(find.text(en.session.discardDialog.title), findsOneWidget);
    await tester.tap(_discardCancel);
    await tester.pumpAndSettle();

    verifyNever(session.discardSession(any));
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    expect(find.text('PIECE 1 OF 3'), findsOneWidget);
  });

  testWidgets('back, Discard and confirm close the page; the Dashboard shows '
      'Start Session and the session is nowhere', (tester) async {
    await startSession(tester);
    await tapVisible(tester, logButton);

    await pressBack(tester);
    await tester.tap(_leaveDiscard);
    await tester.pumpAndSettle();
    await tester.tap(_discardConfirm);
    await tester.pumpAndSettle();

    verify(session.discardSession(1)).called(1);
    expect(find.byType(ActiveSessionScreen), findsNothing);
    expect(navBar, findsOneWidget);
    expect(tester.widget<NavigationBar>(navBar).selectedIndex, 0);
    expect(startButton, findsOneWidget);
    expect(store.logs, isEmpty);
    expect(find.text('0 days'), findsOneWidget);

    // Logs now live inside Progress.
    await tester.tap(find.text(en.nav.progress));
    await tester.pumpAndSettle();
    expect(find.text(en.logs.empty), findsOneWidget);
  });

  testWidgets('an empty plan runs as free practice with no logger, and '
      'Finish still works', (tester) async {
    stubPlan(plan, []);
    await startSession(tester);

    expect(find.text(en.session.freePractice), findsOneWidget);
    expect(find.byType(PieceLogForm), findsNothing);
    await tester.pump(const Duration(minutes: 20));
    await tapVisible(tester, finishButton);

    verify(session.finishSession(1, any)).called(1);
    expect(find.byType(ActiveSessionScreen), findsNothing);
    expect(store.finished.single.pieceCount, 0);
  });

  testWidgets('after the last piece the all-done message replaces the '
      'logger, the timer keeps running and Finish stays available', (
    tester,
  ) async {
    stubPlan(plan, [_nocturne]);
    await startSession(tester);

    await tapVisible(tester, logButton);
    expect(find.text(en.session.queueDone), findsOneWidget);
    expect(find.byType(PieceLogForm), findsNothing);
    final before = textOf(tester, elapsedText);
    await tester.pump(const Duration(seconds: 3));
    expect(textOf(tester, elapsedText), isNot(before));
    expect(finishButton, findsOneWidget);
  });

  testWidgets('a failed finish shows a calm message, keeps the page and '
      'timer, and Finish can be tapped again', (tester) async {
    await startSession(tester);
    when(session.finishSession(any, any)).thenThrow(storageError);

    await tapVisible(tester, finishButton);

    expect(find.text(en.session.failure.finish), findsOneWidget);
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    await scrollTo(tester, elapsedText);
    final before = textOf(tester, elapsedText);
    await tester.pump(const Duration(seconds: 2));
    expect(textOf(tester, elapsedText), isNot(before));

    // The snackbar covers the bottom of the page until it times out.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    when(session.finishSession(any, any)).thenAnswer((_) async {});
    await tapVisible(tester, finishButton);
    expect(find.byType(ActiveSessionScreen), findsNothing);
    expect(startButton, findsOneWidget);
  });

  testWidgets('a failed discard shows a calm message and keeps the page', (
    tester,
  ) async {
    await startSession(tester);
    when(session.discardSession(any)).thenThrow(storageError);

    await pressBack(tester);
    await tester.tap(_leaveDiscard);
    await tester.pumpAndSettle();
    await tester.tap(_discardConfirm);
    await tester.pumpAndSettle();

    expect(find.text(en.session.failure.discard), findsOneWidget);
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
  });

  testWidgets('a double tap on Finish saves once and closes the page once', (
    tester,
  ) async {
    await startSession(tester);
    final pending = Completer<void>();
    when(session.finishSession(any, any)).thenAnswer((_) => pending.future);

    await scrollTo(tester, finishButton);
    await tester.tap(finishButton);
    await tester.tap(finishButton);
    await tester.pump();
    pending.complete();
    await tester.pumpAndSettle();

    verify(session.finishSession(any, any)).called(1);
    expect(find.byType(ActiveSessionScreen), findsNothing);
    // Closing twice would have popped the Dashboard's shell too.
    expect(navBar, findsOneWidget);
    expect(startButton, findsOneWidget);
  });

  testWidgets('time passing in the background is counted: one hour later '
      'the timer reads 01:00:00', (tester) async {
    await startSession(tester);

    // Backgrounding pauses frames, not the wall clock.
    void moveTo(List<AppLifecycleState> states) {
      for (final state in states) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    moveTo(const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    await tester.pump(const Duration(hours: 1));
    moveTo(const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pump();

    expect(textOf(tester, elapsedText), '01:00:00');
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
  });

  testWidgets('after a restart mid-session the Dashboard offers Resume, '
      'which shows the original timer, count and remaining queue', (
    tester,
  ) async {
    final now = clock.now();
    store.unfinished = PracticeSession(
      id: 4,
      startedAt: now.subtract(const Duration(minutes: 5)),
      loggedSongIds: {1},
      completedCount: 1,
      lastLoggedAt: now.subtract(const Duration(minutes: 2)),
    );

    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    expect(resumeButton, findsOneWidget);
    expect(startButton, findsNothing);
    await tester.tap(resumeButton);
    await tester.pumpAndSettle();

    verifyNever(session.startSession(any));
    expect(textOf(tester, elapsedText), startsWith('00:05:0'));
    expect(find.text('1 piece completed'), findsOneWidget);
    expect(find.text('PIECE 1 OF 2'), findsOneWidget);
    expect(find.text('Etude'), findsOneWidget);
  });

  testWidgets('the session goal row adds the running time to minutes '
      'finished earlier today; the Dashboard does not until finishing', (
    tester,
  ) async {
    stubSessionStorage(
      session,
      finished: [
        SessionSummary(
          id: 9,
          startedAt: clock.now().subtract(const Duration(minutes: 1)),
          duration: const Duration(minutes: 30),
          pieceCount: 1,
          loggedMinutes: 20,
        ),
      ],
    );
    await startSession(tester);
    await tester.pump(const Duration(minutes: 12));

    expect(
      find.descendant(
        of: find.byType(SessionGoalRow),
        matching: find.text('32 / 60 min'),
      ),
      findsOneWidget,
    );
    final dashboardGoal = find.byType(DailyGoalCard, skipOffstage: false);
    expect(
      find.descendant(
        of: dashboardGoal,
        matching: find.text('20', skipOffstage: false),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
  });

  // Spec: Active Session visual hierarchy — failed action stays retryable.
  testWidgets('after a failed finish the snackbar leaves Finish in the hero '
      'uncovered, and tapping it again at once finishes', (tester) async {
    await startSession(tester);
    when(session.finishSession(any, any)).thenThrow(storageError);

    await tester.tap(finishButton);
    await tester.pumpAndSettle();

    final snackBar = find.byType(SnackBar);
    expect(
      find.descendant(
        of: snackBar,
        matching: find.text(en.session.failure.finish),
      ),
      findsOneWidget,
    );
    expect(
      tester.getRect(snackBar).overlaps(tester.getRect(finishButton)),
      isFalse,
    );
    expect(finishButton.hitTestable(), findsOneWidget);

    when(session.finishSession(any, any)).thenAnswer((_) async {});
    await tester.tap(finishButton);
    await tester.pumpAndSettle();
    verify(session.finishSession(1, any)).called(2);
    expect(find.byType(ActiveSessionScreen), findsNothing);
    expect(startButton, findsOneWidget);
  });

  // Spec: Interruption does not alter elapsed time.
  testWidgets('backgrounding for ten minutes keeps the chosen mood, note '
      'and tempo, and the timer includes the time away', (tester) async {
    await startSession(tester);
    await tapVisible(tester, moodChip('inspired'));
    await tester.enterText(noteField, 'Phone rang mid-phrase');
    await tester.enterText(tempoField, '84');

    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(minutes: 10));
    for (final state in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    void expectInputKept() {
      expect(tester.widget<ChoiceChip>(moodChip('inspired')).selected, isTrue);
      expect(fieldText(tester, noteField), 'Phone rang mid-phrase');
      expect(fieldText(tester, tempoField), '84');
    }

    expectInputKept();
    // Scrolling up to read the timer must not rebuild the logger empty.
    await scrollTo(tester, elapsedText);
    expect(textOf(tester, elapsedText), startsWith('00:10:'));
    await scrollTo(tester, logButton);
    expectInputKept();
    await tapVisible(tester, logButton);
    final log =
        verify(session.logPiece(captureAny)).captured.single as PieceLog;
    expect(log.note, 'Phone rang mid-phrase');
    expect(log.tempoBpm, 84);
    expect(log.minutes, 10);
  });

  // Spec: Unsupported V2 elements remain absent — session mockup extras.
  group('no recording, media, pause, Up Next or metronome control', () {
    void expectNoMockupExtras(WidgetTester tester, String when) {
      for (final icon in [
        Icons.mic,
        Icons.mic_none,
        Icons.mic_rounded,
        Icons.fiber_manual_record,
        Icons.radio_button_checked,
        Icons.pause,
        Icons.pause_rounded,
        Icons.pause_circle,
        Icons.play_arrow,
        Icons.play_arrow_rounded,
        Icons.stop,
        Icons.audiotrack,
        Icons.library_music,
        Icons.queue_music,
        Icons.music_video,
        Icons.videocam,
        Icons.video_library,
        Icons.picture_as_pdf,
        Icons.description,
        Icons.attach_file,
        Icons.upload_file,
        Icons.skip_next,
        Icons.timer,
        Icons.av_timer,
        Icons.more_vert,
      ]) {
        expect(find.byIcon(icon), findsNothing, reason: '$when: $icon');
      }
      expect(
        find.textContaining(
          RegExp(
            'record|pause|up next|metronome|audio|video|score|sheet music',
            caseSensitive: false,
          ),
        ),
        findsNothing,
        reason: when,
      );
      // The session page adds no bars or toggles of its own; the shell's
      // tab bar sits outside it and holds only the four app tabs.
      final page = find.byType(ActiveSessionScreen);
      for (final bar in [
        find.byType(BottomAppBar),
        find.byType(NavigationBar),
        find.byType(BottomNavigationBar),
        find.byType(FloatingActionButton),
        find.byType(ToggleButtons),
        find.byType(SegmentedButton<Object>),
      ]) {
        expect(
          find.descendant(of: page, matching: bar),
          findsNothing,
          reason: '$when: $bar',
        );
      }
      expect(find.byType(BottomAppBar), findsNothing, reason: when);
      expect(find.byType(BottomNavigationBar), findsNothing, reason: when);
      expect(navBar, findsOneWidget, reason: when);
      expect(
        tester
            .widget<NavigationBar>(navBar)
            .destinations
            .map((d) => (d as NavigationDestination).label),
        [en.nav.home, en.nav.plan, en.nav.session, en.nav.progress],
        reason: when,
      );
      // The app bar holds only Close and the LIVE pill.
      expect(
        find.descendant(
          of: find.descendant(of: page, matching: find.byType(AppBar)),
          matching: find.byType(IconButton),
        ),
        findsOneWidget,
        reason: when,
      );
    }

    testWidgets('while logging, after a failure and once the queue is done', (
      tester,
    ) async {
      stubPlan(plan, [_nocturne]);
      await startSession(tester);
      await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expectNoMockupExtras(tester, 'logging');
      // Every button on the page is one of the existing session controls.
      const known = {
        'close-session-button',
        'finish-session-button',
        'tempo-decrease',
        'tempo-increase',
        'log-piece-button',
        'skip-piece-button',
      };
      final page = find.byType(ActiveSessionScreen);
      final seen = <String>{};
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(ListView).last,
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      for (final top in [true, false]) {
        position.jumpTo(top ? 0 : position.maxScrollExtent);
        await tester.pumpAndSettle();
        final buttons = find.descendant(
          of: page,
          matching: find.byWidgetPredicate(
            (w) =>
                w is IconButton ||
                w is FilledButton ||
                w is TextButton ||
                w is OutlinedButton ||
                w is ElevatedButton,
          ),
        );
        for (final button in tester.widgetList(buttons)) {
          final key = (button.key as ValueKey<String>?)?.value;
          expect(known, contains(key), reason: '$button');
          seen.add(key!);
        }
      }
      expect(seen, known);
      expect(
        find.descendant(of: page, matching: find.byType(Slider)),
        findsOneWidget,
      );

      when(session.logPiece(any)).thenThrow(storageError);
      await tapVisible(tester, logButton);
      expectNoMockupExtras(tester, 'after a failed log');

      when(session.logPiece(any)).thenAnswer((_) async {});
      await tapVisible(tester, logButton);
      expect(find.text(en.session.queueDone), findsOneWidget);
      expectNoMockupExtras(tester, 'queue done');
    });

    testWidgets('in free practice', (tester) async {
      stubPlan(plan, []);
      await startSession(tester);
      expect(find.text(en.session.freePractice), findsOneWidget);
      expectNoMockupExtras(tester, 'free practice');
    });
  });

  // Spec: Responsive and localized presentation.
  group('lays out without overflow', () {
    setUpAll(loadV2Fonts);

    final longPiece = Piece(
      id: 1,
      title:
          'Preludio y fuga en do sostenido menor, BWV 849 — 荒城の月 '
          '${'Ñ' * 20}',
      composer: 'Johann Sebastian Bach (arr. Ferruccio Busoni) Ü',
      targetBpm: 300,
      tags: {...FocusTag.values},
    );

    /// Every paragraph laid out under [scope] is whole and on screen.
    /// [except] leaves out paragraphs judged by a separate test.
    void expectReadable(
      WidgetTester tester,
      Finder scope,
      String when, {
      Finder? except,
    }) {
      final width = tester.view.physicalSize.width / 3;
      final paragraphs = find.descendant(
        of: scope,
        matching: find.byType(RichText),
      );
      final skipped = except?.evaluate().toSet() ?? const {};
      for (final element in paragraphs.evaluate()) {
        if (skipped.contains(element)) continue;
        final p = element.renderObject! as RenderParagraph;
        if (!p.attached || !p.hasSize) continue;
        final text = p.text.toPlainText();
        expect(p.didExceedMaxLines, isFalse, reason: '$when: $text');
        // Painted bounds, so text in a scale-down FittedBox counts as fitted.
        final rect = MatrixUtils.transformRect(
          p.getTransformTo(null),
          Offset.zero & p.size,
        );
        expect(rect.left, greaterThanOrEqualTo(-0.5), reason: '$when: $text');
        expect(
          rect.right,
          lessThanOrEqualTo(width + 0.5),
          reason: '$when: $text',
        );
      }
    }

    void expectBrandTitleWhole(WidgetTester tester, Translations t) {
      final title = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(BrandTitle),
          matching: find.text(t.home.title),
        ),
      );
      expect(title.didExceedMaxLines, isFalse, reason: 'brand title cut');
      final live = tester.getRect(find.text(t.session.live));
      expect(
        tester.getRect(find.byType(BrandTitle)).right,
        lessThan(live.left),
      );
    }

    Future<AppLocale> mount(WidgetTester tester, _Look look) async {
      final locale = look.spanish ? AppLocale.es : AppLocale.en;
      if (look.spanish) {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
        addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
      }
      tester.platformDispatcher.textScaleFactorTestValue = look.scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpEnsayoApp(
        tester,
        session: session,
        plan: plan,
        metrics: metrics,
      );
      tester.view.physicalSize = Size(look.width * 3, 2532);
      if (look.dark) getIt<ThemeCubit>().setTheme(SelectedTheme.dark);
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.text(locale.buildSync().quickStartCard.startSession),
      );
      expect(find.byType(ActiveSessionScreen), findsOneWidget);
      return locale;
    }

    for (final look in <_Look>[
      (spanish: false, dark: false, width: 390, scale: 1.0),
      (spanish: true, dark: false, width: 390, scale: 1.0),
      (spanish: true, dark: true, width: 390, scale: 1.0),
      (spanish: false, dark: true, width: 320, scale: 1.3),
      (spanish: true, dark: false, width: 320, scale: 1.3),
      (spanish: true, dark: true, width: 320, scale: 1.3),
    ]) {
      testWidgets('Active Session (${_describe(look)})', (tester) async {
        stubPlan(plan, [longPiece, _etude]);
        final errors = <FlutterErrorDetails>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = errors.add;
        try {
          final t = (await mount(tester, look)).buildSync();
          expect(
            Theme.of(tester.element(_hero)).brightness,
            look.dark ? Brightness.dark : Brightness.light,
          );
          // A long session: the timer's widest realistic reading.
          await tester.pump(const Duration(hours: 10, minutes: 58));
          await tester.pumpAndSettle();

          // The just-fixed spots: app bar and hero at the top. The brand
          // title's own truncation is judged by the 6.F1 test below.
          expectReadable(
            tester,
            find.byType(AppBar),
            'app bar',
            except: find.descendant(
              of: find.byType(BrandTitle),
              matching: find.byType(RichText),
            ),
          );
          expectReadable(tester, _hero, 'hero');
          final heroRect = tester.getRect(_hero);
          for (final part in [elapsedText, finishButton]) {
            final rect = tester.getRect(part);
            expect(heroRect.contains(rect.topLeft), isTrue, reason: '$part');
            expect(
              heroRect.contains(rect.bottomRight - const Offset(1, 1)),
              isTrue,
              reason: '$part',
            );
          }
          expect(finishButton.hitTestable(), findsOneWidget);
          expect(
            find.descendant(
              of: _hero,
              matching: find.text(t.session.finishSession),
            ),
            findsOneWidget,
          );

          // Every part of the logger, including a validation message.
          await tester.enterText(tempoField, '0');
          await tapVisible(tester, logButton);
          expect(
            find.text(t.session.validation.tempoOutOfRange(min: 1, max: 300)),
            findsOneWidget,
          );
          final list = find.byType(ListView).last;
          for (var i = 0; i < 12; i++) {
            expectReadable(tester, list, 'logger, step $i');
            await tester.drag(list, const Offset(0, -250));
            await tester.pumpAndSettle();
          }
          expect(logButton.hitTestable(), findsOneWidget);
          expect(skipButton.hitTestable(), findsOneWidget);

          // Queue done and its message.
          await tester.enterText(tempoField, '120');
          await tapVisible(tester, logButton);
          await tapVisible(tester, logButton);
          expect(find.text(t.session.queueDone), findsOneWidget);
          expectReadable(tester, list, 'queue done');

          final exception = tester.takeException();
          if (exception != null) {
            errors.add(FlutterErrorDetails(exception: exception));
          }
        } finally {
          FlutterError.onError = previousOnError;
        }
        expect(errors.map((e) => e.exceptionAsString()), isEmpty);
      });
    }

    for (final look in <_Look>[
      (spanish: false, dark: false, width: 320, scale: 1.3),
      (spanish: true, dark: false, width: 390, scale: 1.3),
    ]) {
      testWidgets('the whole Ensayo brand title shows beside LIVE '
          '(${_describe(look)})', (tester) async {
        final t = (await mount(tester, look)).buildSync();
        expectBrandTitleWhole(tester, t);
      });
    }

    // 6.F1 (fixed): the brand title used to be cut to an ellipsis beside
    // the wider "EN VIVO" pill.
    testWidgets(
      'the whole Ensayo brand title shows beside EN VIVO (es, light, 320 pt, '
      'text x1.3)',
      (tester) async {
        final t = (await mount(tester, (
          spanish: true,
          dark: false,
          width: 320,
          scale: 1.3,
        ))).buildSync();
        expectBrandTitleWhole(tester, t);
      },
    );

    testWidgets('the leave sheet and discard dialog fit in Spanish at 320 pt '
        'with large text, and Keep practicing, Cancel and Discard still '
        'work', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        final es = (await mount(tester, (
          spanish: true,
          dark: true,
          width: 320,
          scale: 1.3,
        ))).buildSync();

        await tester.tap(closeButton);
        await tester.pumpAndSettle();
        expect(find.text(es.session.leave.title), findsOneWidget);
        expectReadable(tester, find.byType(BottomSheet), 'leave sheet');
        for (final action in [
          find.byKey(const ValueKey('leave-finish-button')),
          _leaveDiscard,
          _keepPracticing,
        ]) {
          expect(action.hitTestable(), findsOneWidget, reason: '$action');
        }
        await tester.tap(_keepPracticing);
        await tester.pumpAndSettle();
        expect(find.byType(ActiveSessionScreen), findsOneWidget);

        await pressBack(tester);
        await tester.tap(_leaveDiscard);
        await tester.pumpAndSettle();
        expect(find.text(es.session.discardDialog.title), findsOneWidget);
        expectReadable(tester, find.byType(AlertDialog), 'discard dialog');
        await tester.tap(_discardCancel);
        await tester.pumpAndSettle();
        verifyNever(session.discardSession(any));

        await pressBack(tester);
        await tester.tap(_leaveDiscard);
        await tester.pumpAndSettle();
        await tester.tap(_discardConfirm);
        await tester.pumpAndSettle();
        verify(session.discardSession(1)).called(1);
        expect(find.byType(ActiveSessionScreen), findsNothing);
        expect(find.text(es.quickStartCard.startSession), findsOneWidget);
        final exception = tester.takeException();
        if (exception != null) {
          errors.add(FlutterErrorDetails(exception: exception));
        }
      } finally {
        FlutterError.onError = previousOnError;
      }
      expect(errors.map((e) => e.exceptionAsString()), isEmpty);
    });

    // An unscrolled sheet is capped at 9/16 of the height left by the system
    // bars; without their insets the first two sizes would just fit.
    for (final (size, scale, statusBar, systemNav) in const [
      (Size(320, 711), 1.3, 24.0, 48.0),
      (Size(375, 667), 1.35, 20.0, 0.0),
      (Size(320, 568), 2.0, 20.0, 0.0),
    ]) {
      testWidgets('every leave sheet action is reachable and works in Spanish '
          '(${size.width.toInt()}x${size.height.toInt()}, text x$scale)', (
        tester,
      ) async {
        final es = (await mount(tester, (
          spanish: true,
          dark: false,
          width: size.width,
          scale: scale,
        ))).buildSync();
        final insets = FakeViewPadding(
          top: statusBar * 3,
          bottom: systemNav * 3,
        );
        tester.view
          ..physicalSize = size * 3
          ..padding = insets
          ..viewPadding = insets;
        await tester.pumpAndSettle();

        Future<void> leaveWith(Finder action) async {
          await pressBack(tester);
          expect(find.text(es.session.leave.title), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'sheet layout');
          // The tab bar stays below the sheet, so the sheet's own edge is
          // the limit, not the screen's.
          final bottom = tester.getRect(find.byType(BottomSheet)).bottom;
          if (tester.getRect(action).bottom > bottom) {
            await tester.drag(
              find.byType(BottomSheet),
              Offset(0, -size.height),
            );
            await tester.pumpAndSettle();
          }
          expect(
            tester.getRect(action).bottom,
            lessThanOrEqualTo(bottom),
            reason: '$action cut off',
          );
          expect(action.hitTestable(), findsOneWidget);
          await tester.tap(action);
          await tester.pumpAndSettle();
          expect(find.text(es.session.leave.title), findsNothing);
        }

        await leaveWith(_keepPracticing);
        expect(find.byType(ActiveSessionScreen), findsOneWidget);

        await leaveWith(_leaveDiscard);
        expect(find.text(es.session.discardDialog.title), findsOneWidget);
        await tester.tap(_discardCancel);
        await tester.pumpAndSettle();
        verifyNever(session.discardSession(any));
        verifyNever(session.finishSession(any, any));

        await leaveWith(find.byKey(const ValueKey('leave-finish-button')));
        verify(session.finishSession(1, any)).called(1);
        expect(find.byType(ActiveSessionScreen), findsNothing);
      });
    }
  });
}
