import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rtu_mirea_app/community/cubit/deadlines/deadlines.dart';
import 'package:rtu_mirea_app/config/config.dart';
import 'package:rtu_mirea_app/home/cubit/home_gamification_cubit.dart';
import 'package:rtu_mirea_app/home/cubit/home_identity_cubit.dart';
import 'package:rtu_mirea_app/home/cubit/home_stories_cubit.dart';
import 'package:rtu_mirea_app/home/view/home_dashboard_content.dart';
import 'package:rtu_mirea_app/home/view/home_dashboard_metrics.dart';
import 'package:rtu_mirea_app/navigation/tab_reselect_notifier.dart';
import 'package:rtu_mirea_app/profile/cubit/ui_preferences_cubit.dart';
import 'package:rtu_mirea_app/promo/promo.dart';
import 'package:rtu_mirea_app/schedule/schedule.dart';
import 'package:rtu_mirea_app/schedule/view/schedule_page/schedule_clock_ticker.dart';
import 'package:rtu_mirea_app/services/services.dart';
import 'package:rtu_mirea_app/top_discussions/top_discussions.dart';

class HomeDashboardPage extends StatefulWidget {
  const HomeDashboardPage({super.key});

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage>
    with ScheduleClockTicker<HomeDashboardPage> {
  final _scrollController = ScrollController();
  final GlobalKey _searchKey = GlobalKey();
  late final DeadlinesCubit _deadlines;
  late final DiscourseBloc _discourse;
  late final HomeGamificationCubit _gamification;
  late final HomeIdentityCubit _identity;
  final HomeStoriesCubit _stories = HomeStoriesCubit();
  DateTime _now = clock.now();
  late DateTime _selectedDay = DateUtils.dateOnly(_now);
  StreamSubscription<ScheduleState>? _scheduleSubscription;
  bool _catalogRequested = false;

  @override
  void initState() {
    super.initState();
    TabReselectNotifier.instance.addListener(_onTabReselect);
    _deadlines = DeadlinesCubit(repository: context.read());
    _discourse = DiscourseBloc(context.read());
    _gamification = HomeGamificationCubit(context.read());
    _identity = HomeIdentityCubit(
      context.read(),
      context.read<UniversityConfig>().organizationId,
    );
    unawaited(_deadlines.load());
    unawaited(_gamification.load());
    unawaited(_identity.load());
    unawaited(context.read<ExamReadinessCubit>().load());
    unawaited(_loadChanges());
    _scheduleSubscription = context.read<ScheduleBloc>().stream.listen((_) {
      unawaited(_loadChanges());
    });
  }

  Future<void> _loadChanges({bool force = false}) async {
    final cubit = context.read<ScheduleChangesCubit>();
    final target = homeScheduleTarget(
      context.read<ScheduleBloc>().state.selectedSchedule,
    );
    if (target == null) {
      cubit.clear();
    } else if (force || !cubit.matchesTarget(target.$1, target.$2)) {
      await cubit.load(targetType: target.$1, target: target.$2);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_catalogRequested) {
      _catalogRequested = true;
      final locale = Localizations.localeOf(context).languageCode;
      unawaited(context.read<ServiceCatalogCubit>().load(locale: locale));
      unawaited(context.read<PromoBannersCubit>().load(locale: locale));
    }
  }

  @override
  bool get isClockTickNeeded => true;

  bool get _showDiscussions => context
      .read<UiPreferencesCubit>()
      .state
      .isSectionEnabled(HomeSection.trending);

  @override
  void onClockTick() {
    if (_showDiscussions) _discourse.refreshIfStale();
    final next = clock.now();
    if (DateUtils.isSameDay(next, _now) &&
        next.hour == _now.hour &&
        next.minute == _now.minute &&
        next.timeZoneOffset == _now.timeZoneOffset) {
      return;
    }
    setState(() {
      if (DateUtils.isSameDay(_selectedDay, _now)) {
        _selectedDay = DateUtils.dateOnly(next);
      }
      _now = next;
    });
  }

  void _onTabReselect() {
    if (TabReselectNotifier.instance.tabIndex != 0 ||
        _scrollController.positions.length != 1) {
      return;
    }
    final position = _scrollController.position;
    if (!position.hasContentDimensions) return;
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _scrollController.jumpTo(0);
    } else {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _refresh() async {
    final schedule = context.read<ScheduleBloc>();
    final waits = [
      _deadlines.load().then<void>((_) => null),
      _gamification.load(),
      _identity.load(),
      _loadChanges(force: true),
      if (_showDiscussions)
        _discourse.stream
            .firstWhere(
              (state) =>
                  state.status == DiscourseStatus.loaded ||
                  state.status == DiscourseStatus.failure,
            )
            .then<void>((_) => null),
      if (homeWaitsForScheduleRefresh(schedule.state.selectedSchedule))
        schedule.stream
            .firstWhere(
              (state) =>
                  state.status == ScheduleStatus.loaded ||
                  state.status == ScheduleStatus.failure,
            )
            .then<void>((_) => null),
    ];
    schedule.add(const SelectedScheduleRefreshRequested(manual: true));
    if (_showDiscussions) _discourse.add(const DiscourseTopTopicsRequested());
    await Future.wait(
      waits.map(
        (future) => future
            .timeout(const Duration(seconds: 15), onTimeout: () => null)
            .catchError((Object error) {
              debugPrint('Home refresh failed: $error');
            }),
      ),
    );
  }

  @override
  void dispose() {
    TabReselectNotifier.instance.removeListener(_onTabReselect);
    _scrollController.dispose();
    unawaited(_scheduleSubscription?.cancel());
    unawaited(_deadlines.close());
    unawaited(_discourse.close());
    unawaited(_gamification.close());
    unawaited(_identity.close());
    unawaited(_stories.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _deadlines),
      BlocProvider.value(value: _discourse),
      BlocProvider.value(value: _gamification),
      BlocProvider.value(value: _identity),
      BlocProvider.value(value: _stories),
    ],
    child: Scaffold(
      backgroundColor: context.colors.canvas,
      body: RefreshIndicator(
        color: context.colors.accent,
        backgroundColor: context.colors.surface,
        onRefresh: _refresh,
        child: HomeDashboardContent(
          now: _now,
          selectedDay: _selectedDay,
          scrollController: _scrollController,
          searchKey: _searchKey,
          onRetry: () => unawaited(_refresh()),
          onSelectedDay: (day) =>
              setState(() => _selectedDay = DateUtils.dateOnly(day)),
        ),
      ),
    ),
  );
}
