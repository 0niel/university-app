import 'dart:async';

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:app_ui/app_ui.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_repository/friends_repository.dart';
import 'package:gamification_repository/gamification_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:local_notifications_repository/local_notifications_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:preferences_repository/preferences_repository.dart';
import 'package:promo_repository/promo_repository.dart';
import 'package:rtu_mirea_app/app/bloc/app_bloc.dart';
import 'package:rtu_mirea_app/app/locale/locale_cubit.dart';
import 'package:rtu_mirea_app/app/theme/app_color_schemes.dart';
import 'package:rtu_mirea_app/app/theme/cubit/theme_cubit.dart';
import 'package:rtu_mirea_app/app/view/app_router_view.dart';
import 'package:rtu_mirea_app/app/widgets/adaptive_theme_wrapper.dart';
import 'package:rtu_mirea_app/app/widgets/app_router.dart';
import 'package:rtu_mirea_app/app/widgets/user_preferences_scope.dart';
import 'package:rtu_mirea_app/config/config.dart';
import 'package:rtu_mirea_app/home/cubit/home_cubit.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/nfc_pass/nfc_pass.dart';
import 'package:rtu_mirea_app/notifications/cubit/notifications_cubit.dart';
import 'package:rtu_mirea_app/notifications/data/notification_inbox_repository.dart';
import 'package:rtu_mirea_app/profile/cubit/geo_sharing_cubit.dart';
import 'package:rtu_mirea_app/profile/cubit/startup_screen_cubit.dart';
import 'package:rtu_mirea_app/profile/cubit/ui_preferences_cubit.dart';
import 'package:rtu_mirea_app/schedule/bloc/schedule_bloc.dart';
import 'package:rtu_mirea_app/schedule/cubit/cubit.dart';
import 'package:rtu_mirea_app/watch/bloc/bloc.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:user_repository/user_repository.dart';

class _Storage extends Mock implements Storage {}

class _Users extends Mock implements UserRepository {}

class _Preferences extends Mock implements PreferencesRepository {}

class _Friends extends Mock implements FriendsRepository {}

class _Inbox extends Mock implements NotificationInboxRepository {}

class _Promos extends Mock implements PromoRepository {}

class _Gamification extends Mock implements GamificationRepository {}

class _LocalNotifications extends Mock
    implements LocalNotificationsRepository {}

class _Watch extends MockCubit<WatchConnectivityState>
    implements WatchConnectivityCubit {}

class _Schedule extends MockBloc<ScheduleEvent, ScheduleState>
    implements ScheduleBloc {}

class _Pass extends MockCubit<NfcPassState> implements NfcPassCubit {}

class _ScheduleChanges extends MockCubit<ScheduleChangesState>
    implements ScheduleChangesCubit {}

class _SchedulePreferences extends MockCubit<SchedulePreferencesState>
    implements SchedulePreferencesCubit {}

class _ScheduleComparison extends MockCubit<ScheduleComparisonState>
    implements ScheduleComparisonCubit {}

class _Activities extends MockCubit<UserActivitiesState>
    implements UserActivitiesCubit {}

final class _AsyncPreferences extends SharedPreferencesAsyncPlatform {
  final _values = <String, String>{};

  @override
  Future<String?> getString(
    String key,
    SharedPreferencesOptions options,
  ) async => _values[key];

  @override
  Future<void> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    _values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  registerFallbackValue(DateTime(2026));
  const user = User(id: 'student-a', isNewUser: false);
  const otherUser = User(id: 'student-b', isNewUser: false);
  late AppBloc app;
  late _Users users;
  late _Preferences preferences;
  late _Friends friends;
  late _Inbox inbox;
  late _Promos promos;
  late _Gamification gamification;
  late _LocalNotifications localNotifications;
  late _Watch watch;
  late _Schedule schedule;
  late _Pass pass;
  late _ScheduleChanges changes;
  late _SchedulePreferences schedulePreferences;
  late _ScheduleComparison comparison;
  late _Activities activities;
  late ScheduleDisplayCubit display;
  late LessonRemindersCubit reminders;
  late ThemeCubit theme;
  late LocaleCubit locale;
  late HomeCubit home;
  late UiPreferencesCubit ui;
  SharedPreferencesAsyncPlatform? previousAsyncPreferences;

  void initialize({
    User initialUser = user,
    Map<String, String> startupScreens = const {},
  }) {
    previousAsyncPreferences = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance = _AsyncPreferences();
    final storage = _Storage();
    when(() => storage.read(any())).thenAnswer((call) {
      final key = call.positionalArguments.first as String;
      const prefix = 'StartupScreenCubit';
      if (key.startsWith(prefix)) {
        final screen = startupScreens[key.substring(prefix.length)];
        if (screen != null) return <String, dynamic>{'screen': screen};
      }
      return null;
    });
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    HydratedBloc.storage = storage;
    users = _Users();
    when(() => users.user).thenAnswer((_) => const Stream.empty());
    preferences = _Preferences();
    when(() => preferences.get(any())).thenAnswer((_) async => null);
    friends = _Friends();
    when(() => friends.userIdChanges).thenAnswer((_) => const Stream.empty());
    promos = _Promos();
    when(
      () => promos.getDismissals(userId: any(named: 'userId')),
    ).thenAnswer((_) async => []);
    inbox = _Inbox();
    when(() => inbox.load(any())).thenAnswer(
      (_) async => const NotificationInboxSnapshot(items: []),
    );
    gamification = _Gamification();
    when(
      gamification.getSettings,
    ).thenAnswer((_) async => const UserSettings());
    when(
      () => gamification.ensureAcademicProfile(any()),
    ).thenAnswer((_) async {});
    when(() => gamification.getProfileOverview(any())).thenThrow(
      Exception('offline fixture'),
    );
    localNotifications = _LocalNotifications();
    when(() => localNotifications.interactions).thenAnswer(
      (_) => const Stream<String>.empty(),
    );
    when(localNotifications.initialize).thenAnswer((_) async {});
    when(localNotifications.hasPermission).thenAnswer((_) async => true);
    when(localNotifications.takePendingInteraction).thenReturn(null);
    watch = _Watch();
    when(() => watch.state).thenReturn(const WatchConnectivityState());
    schedule = _Schedule();
    when(() => schedule.state).thenReturn(const ScheduleState());
    changes = _ScheduleChanges();
    schedulePreferences = _SchedulePreferences();
    comparison = _ScheduleComparison();
    activities = _Activities();
    when(() => changes.state).thenReturn(const ScheduleChangesState());
    when(
      () => schedulePreferences.state,
    ).thenReturn(const SchedulePreferencesState());
    when(() => comparison.state).thenReturn(const ScheduleComparisonState());
    when(() => activities.state).thenReturn(const UserActivitiesState());
    when(
      () => activities.load(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async {});
    pass = _Pass();
    when(() => pass.state).thenReturn(const NfcPassState());
    app = AppBloc(
      firebaseMessaging: null,
      userRepository: users,
      user: initialUser,
    );
    display = ScheduleDisplayCubit();
    reminders = LessonRemindersCubit();
    theme = ThemeCubit();
    locale = LocaleCubit();
    home = HomeCubit();
    ui = UiPreferencesCubit();
  }

  tearDown(() async {
    await Future.wait([
      app.close(),
      display.close(),
      reminders.close(),
      theme.close(),
      locale.close(),
      home.close(),
      ui.close(),
      watch.close(),
      schedule.close(),
      pass.close(),
      changes.close(),
      schedulePreferences.close(),
      comparison.close(),
      activities.close(),
    ]);
    debugDefaultTargetPlatformOverride = null;
    SharedPreferencesAsyncPlatform.instance = previousAsyncPreferences;
  });

  Widget shell(Widget child) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: UniversityConfig.fromEnvironment()),
      RepositoryProvider<UserRepository>.value(value: users),
      RepositoryProvider<PreferencesRepository>.value(value: preferences),
      RepositoryProvider<FriendsRepository>.value(value: friends),
      RepositoryProvider<NotificationInboxRepository>.value(value: inbox),
      RepositoryProvider<PromoRepository>.value(value: promos),
      RepositoryProvider<GamificationRepository>.value(value: gamification),
      RepositoryProvider<LocalNotificationsRepository>.value(
        value: localNotifications,
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider<AppBloc>.value(value: app),
        BlocProvider<ScheduleDisplayCubit>.value(value: display),
        BlocProvider<LessonRemindersCubit>.value(value: reminders),
        BlocProvider<ThemeCubit>.value(value: theme),
        BlocProvider<LocaleCubit>.value(value: locale),
        BlocProvider<HomeCubit>.value(value: home),
        BlocProvider<UiPreferencesCubit>.value(value: ui),
        BlocProvider<WatchConnectivityCubit>.value(value: watch),
        BlocProvider<ScheduleBloc>.value(value: schedule),
        BlocProvider<NfcPassCubit>.value(value: pass),
        BlocProvider<ScheduleChangesCubit>.value(value: changes),
        BlocProvider<SchedulePreferencesCubit>.value(
          value: schedulePreferences,
        ),
        BlocProvider<ScheduleComparisonCubit>.value(value: comparison),
        BlocProvider<UserActivitiesCubit>.value(value: activities),
      ],
      child: UserPreferencesScope(child: child),
    ),
  );

  testWidgets('account appearance loads before a profile route is visited', (
    tester,
  ) async {
    initialize();
    when(() => preferences.currentUserId).thenReturn(user.id);
    when(
      () => gamification.getAccountPersona(
        organizationId: any(named: 'organizationId'),
        expectedUserId: user.id,
      ),
    ).thenAnswer((_) async => AccountPersona.empty);
    when(
      gamification.getSettings,
    ).thenAnswer((_) async => const UserSettings(accentColor: 'violet'));

    await tester.pumpWidget(shell(const SizedBox()));
    await tester.pump();

    expect(theme.state.colorScheme, AppColorScheme.violet);
    verify(gamification.getSettings).called(1);
    verifyNever(() => gamification.ensureProfile(any()));
    verifyNever(() => gamification.getProfileOverview(any()));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'push wrappers have localization and navigate once across remounts',
    (
      tester,
    ) async {
      initialize();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const Text('Start')),
          GoRoute(path: '/profile', builder: (_, _) => const Text('Profile')),
        ],
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        router.dispose();
      });
      app.add(
        InteractedMessageReceived(
          const RemoteMessage(messageId: 'cold', data: {'route': '/profile'}),
          userId: user.id,
        ),
      );
      await tester.pump();

      Widget view(Key key) => AppRouter(
        key: key,
        router: router,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
      );

      await tester.pumpWidget(shell(view(const ValueKey('first'))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(router.routeInformationProvider.value.uri.path, '/profile');
      final context = tester.element(find.text('Profile'));
      expect(
        context.read<LocalNotificationsRepository>(),
        same(localNotifications),
      );
      verify(localNotifications.initialize).called(1);
      final notifications = context.read<NotificationsCubit>();
      expect(notifications.state.pushes, hasLength(1));
      expect(
        notifications.state.pushes.single.title,
        context.l10n.notifPushDefaultTitle,
      );

      router.go('/');
      await tester.pumpAndSettle();
      await tester.pumpWidget(shell(view(const ValueKey('remounted'))));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/');
      expect(notifications.state.pushes, hasLength(1));
      expect(app.state.notificationNavigationId, 1);
      expect(tester.takeException(), isNull);

      app.add(
        InteractedMessageReceived(
          const RemoteMessage(messageId: 'live', data: {'route': '/profile'}),
          userId: user.id,
        ),
      );
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/profile');
      expect(notifications.state.pushes, hasLength(2));
      expect(app.state.notificationNavigationId, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('theme and glass sync preserve navigation and user scopes', (
    tester,
  ) async {
    initialize();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('Theme probe')),
        GoRoute(
          path: '/details',
          builder: (_, _) => const Text('Theme details'),
        ),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      router.dispose();
    });
    await tester.pumpWidget(shell(AdaptiveThemeWrapper(router: router)));
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/details'));
    await tester.pumpAndSettle();
    final firstContext = tester.element(find.text('Theme details'));
    final initialLocation = router.routeInformationProvider.value.uri;
    final manager = AdaptiveTheme.of(firstContext);
    final initialNotifications = firstContext.read<NotificationsCubit>()
      ..recordPush(title: 'Keep history');
    final staleDark = AppTheme.generateTheme(
      AppColors.dark.copyWith(
        surface: const Color(0xFF1C1C1C),
        surface2: const Color(0xFF262626),
        muted: const Color(0x99FFFFFF),
      ),
      Brightness.dark,
    );

    void expectPalette(AppColors expected, {bool glassEnabled = true}) {
      final context = tester.element(find.text('Theme details'));
      expect(context.colors.canvas, expected.canvas, reason: 'active canvas');
      expect(
        context.colors.surface,
        expected.surface,
        reason: 'active surface',
      );
      expect(context.colors, expected);
      expect(AppGlassTheme.of(context).enabled, glassEnabled);
      expect(
        manager.lightTheme.extension<AppGlassTheme>()!.enabled,
        glassEnabled,
      );
      expect(
        manager.darkTheme.extension<AppGlassTheme>()!.enabled,
        glassEnabled,
      );
      expect(context.read<NotificationsCubit>(), same(initialNotifications));
      expect(initialNotifications.state.pushes.single.title, 'Keep history');
      expect(context.read<UiPreferencesCubit>(), same(ui));
      expect(context.read<HomeCubit>(), same(home));
      expect(context.read<ScheduleDisplayCubit>(), same(display));
      expect(context.read<LessonRemindersCubit>(), same(reminders));
      expect(context.read<ThemeCubit>(), same(theme));
      expect(
        tester.widget<AppRouter>(find.byType(AppRouter)).router,
        same(router),
      );
      expect(router.routeInformationProvider.value.uri, initialLocation);
      expect(GoRouterState.of(context).uri.path, '/details');
      expect(router.canPop(), isTrue);
    }

    manager
      ..setDark()
      ..setTheme(light: theme.getLightTheme(), dark: staleDark);
    await tester.pumpAndSettle();
    expectPalette(AppColors.dark, glassEnabled: false);
    expect(manager.darkTheme.colors, AppColors.dark);

    manager.setLight();
    await tester.pumpAndSettle();
    manager.setTheme(light: theme.getLightTheme(), dark: staleDark);
    await tester.pumpAndSettle();
    expectPalette(
      AppColorSchemes.getLightColors(AppColorScheme.blue),
      glassEnabled: false,
    );
    expect(manager.darkTheme.colors, AppColors.dark);

    final lightNavigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    theme
      ..setColorScheme(AppColorScheme.violet)
      ..setGlassEnabled(enabled: false);
    await tester.pumpAndSettle();
    expectPalette(
      AppColors.light.withAccent(AppAccent.violet),
      glassEnabled: false,
    );
    expect(
      tester.state<NavigatorState>(find.byType(Navigator).first),
      same(lightNavigator),
    );
    final darkColors = AppColors.dark.withAccent(AppAccent.violet);
    expect(manager.darkTheme.colors, darkColors);
    manager.setDark();
    await tester.pumpAndSettle();
    expectPalette(darkColors, glassEnabled: false);
    final darkNavigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    expect(darkNavigator, same(lightNavigator));
    theme.setGlassEnabled(enabled: true);
    await tester.pumpAndSettle();
    expectPalette(darkColors);
    expect(
      tester.state<NavigatorState>(find.byType(Navigator).first),
      same(darkNavigator),
    );
    manager.setLight();
    await tester.pumpAndSettle();
    expectPalette(AppColors.light.withAccent(AppAccent.violet));
    final restoredLightNavigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    theme.setGlassEnabled(enabled: false);
    await tester.pumpAndSettle();
    expectPalette(
      AppColors.light.withAccent(AppAccent.violet),
      glassEnabled: false,
    );
    expect(
      tester.state<NavigatorState>(find.byType(Navigator).first),
      same(restoredLightNavigator),
    );
    expect(tester.takeException(), isNull);
  });

  for (final fromLink in [false, true]) {
    testWidgets(
      fromLink
          ? 'platform link survives account restoration and startup preference'
          : 'restored account opens its saved screen and push still wins',
      (
        tester,
      ) async {
        if (fromLink) {
          tester.platformDispatcher.defaultRouteNameTestValue =
              '/schedule/changes';
          addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
        }
        initialize(
          initialUser: User.anonymous,
          startupScreens: {user.id: StartupScreen.schedule.name},
        );
        home.closeOnboarding();
        addTearDown(() => tester.pumpWidget(const SizedBox()));
        await tester.pumpWidget(shell(const AppRouterView()));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        app.add(const AppUserChanged(user));
        await tester.pumpAndSettle();
        final router = tester.widget<AppRouter>(find.byType(AppRouter)).router;
        expect(
          router.routeInformationProvider.value.uri.path,
          fromLink ? '/schedule/changes' : '/schedule',
        );
        expect(tester.takeException(), isNull);
        app.add(
          InteractedMessageReceived(
            const RemoteMessage(
              messageId: 'startup-choice',
              data: {'route': '/schedule/changes'},
            ),
            userId: user.id,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          router.routeInformationProvider.value.uri.path,
          '/schedule/changes',
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('account changes recreate the router and user cubits only', (
    tester,
  ) async {
    initialize();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(shell(const AppRouterView()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final firstRouter = tester.widget<AppRouter>(find.byType(AppRouter)).router;
    final firstView = tester.state(find.byType(AppRouterView));
    final firstContext = tester.element(find.byType(AppRouter));
    final firstHistory = firstContext.read<NotificationsCubit>();
    final firstGeo = firstContext.read<GeoSharingCubit>();
    firstHistory.recordPush(title: 'Private A');
    expect(firstContext.read<ScheduleDisplayCubit>(), same(display));
    expect(firstContext.read<LessonRemindersCubit>(), same(reminders));
    await tester.pumpAndSettle();

    app.add(const AppUserChanged(otherUser));
    await tester.pumpAndSettle();
    await tester.pump();
    expect(tester.takeException(), isNull);
    final nextRouter = tester.widget<AppRouter>(find.byType(AppRouter)).router;
    final nextContext = tester.element(find.byType(AppRouter));
    final nextHistory = nextContext.read<NotificationsCubit>();
    final nextGeo = nextContext.read<GeoSharingCubit>();
    expect(nextRouter, isNot(same(firstRouter)));
    expect(firstView.mounted, isFalse);
    expect(firstHistory.isClosed, isTrue);
    await tester.runAsync(
      () => firstGeo.stream.drain<void>().timeout(const Duration(seconds: 1)),
    );
    expect(firstGeo.isClosed, isTrue);
    expect(nextHistory.state.userId, otherUser.id);
    expect(nextHistory.state.pushes, isEmpty);
    expect(nextGeo, isNot(same(firstGeo)));
    expect(nextContext.read<ScheduleDisplayCubit>(), same(display));
    expect(nextContext.read<LessonRemindersCubit>(), same(reminders));
    await tester.pumpAndSettle();
    expect(nextGeo.state.sharing, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });
}
