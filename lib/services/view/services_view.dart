import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rtu_mirea_app/config/config.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/navigation/tab_reselect_notifier.dart';
import 'package:rtu_mirea_app/nfc_pass/nfc_pass_availability.dart';
import 'package:rtu_mirea_app/schedule/bloc/schedule_bloc.dart';
import 'package:rtu_mirea_app/search/widgets/global_search_button.dart';
import 'package:rtu_mirea_app/services/cubit/cubit.dart';
import 'package:rtu_mirea_app/services/data/services_directory.dart';
import 'package:rtu_mirea_app/services/models/service_entry.dart';
import 'package:rtu_mirea_app/services/view/widgets/service_row.dart';
import 'package:rtu_mirea_app/services/view/widgets/services_feature_card.dart';
import 'package:rtu_mirea_app/services/view/widgets/services_grid.dart';
import 'package:rtu_mirea_app/services/view/widgets/services_grid_skeleton.dart';
import 'package:rtu_mirea_app/services/view/widgets/services_nfc_card.dart';
import 'package:rtu_mirea_app/services/view/widgets/services_section.dart';
import 'package:rtu_mirea_app/tour/tour.dart';
import 'package:schedule_repository/schedule_repository.dart';

class ServicesView extends StatefulWidget {
  const ServicesView({super.key, this.initialEditMode = false});

  final bool initialEditMode;

  @override
  State<ServicesView> createState() => _ServicesViewState();
}

class _ServicesViewState extends State<ServicesView> {
  final ScrollController _scrollController = ScrollController();
  late bool _editMode = widget.initialEditMode;
  bool _catalogLoadRequested = false;
  bool _inDirectory = false;
  String? _sectionKey;
  double _overviewOffset = 0;

  @override
  void initState() {
    super.initState();
    TabReselectNotifier.instance.addListener(_onTabReselect);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_catalogLoadRequested) return;
    _catalogLoadRequested = true;
    unawaited(
      context.read<ServiceCatalogCubit>().load(
        locale: Localizations.localeOf(context).languageCode,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant ServicesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialEditMode != widget.initialEditMode) {
      _editMode = widget.initialEditMode;
    }
  }

  @override
  void dispose() {
    TabReselectNotifier.instance.removeListener(_onTabReselect);
    _scrollController.dispose();
    super.dispose();
  }

  void _onTabReselect() {
    if (TabReselectNotifier.instance.tabIndex != 3) return;
    if (_scrollController.positions.length != 1) return;
    final position = _scrollController.position;
    if (!position.hasContentDimensions) return;
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _scrollController.jumpTo(0);
      return;
    }
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _toggleEditMode() {
    final next = !_editMode;
    setState(() => _editMode = next);
    if (!next && widget.initialEditMode) context.replace('/services');
  }

  void _toggleFavorite(ServiceEntry entry) {
    unawaited(context.read<FavoriteServicesCubit>().toggle(entry.model));
  }

  void _open(ServiceEntry entry) {
    if (_editMode) {
      _toggleFavorite(entry);
    } else {
      entry.open(context);
    }
  }

  void _openSection(String? key) {
    _overviewOffset = _scrollController.offset;
    _scrollController.jumpTo(0);
    setState(() {
      _inDirectory = true;
      _sectionKey = key;
    });
  }

  void _closeSection() {
    setState(() {
      _inDirectory = false;
      _sectionKey = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients || _inDirectory) {
        return;
      }
      final position = _scrollController.position;
      _scrollController.jumpTo(
        _overviewOffset.clamp(0.0, position.maxScrollExtent),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final favorites = context.watch<FavoriteServicesCubit>().state;
    final catalogState = context.watch<ServiceCatalogCubit>().state;
    final config = context.read<UniversityConfig>();
    final examDays = context.select<ScheduleBloc, int?>(
      (bloc) => nearestExamDays(bloc.state.selectedSchedule?.schedule),
    );
    final sections = ServicesDirectory.sections(
      context,
      config: config,
      catalog: catalogState.catalog,
      examDays: examDays,
    );
    final loadingCatalog =
        catalogState.isLoading && catalogState.catalog == null;

    final showNfc =
        NfcPassAvailability.isSupported && config.isEnabled(.nfcPass);
    final entries = sections.expand((section) => section.entries).toList();
    final feature = entries
        .where(
          (entry) => entry.model.routePath == '/services/apps',
        )
        .firstOrNull;
    final pinned = ServicesDirectory.orderedEntries(entries, favorites.ids)
        .where(
          (entry) =>
              entry.id != feature?.id &&
              (!showNfc || entry.model.routePath != '/services/nfc'),
        )
        .toList();
    const quickRoutes = [
      '/services/map',
      '/services/free-rooms',
      '/services/deadlines',
      '/services/collab-notes',
    ];
    final featuredIds = <String>{
      ?feature?.id,
      if (showNfc) '/services/nfc',
      ...favorites.ids,
    };
    final quick = <ServiceEntry>[
      for (final path in quickRoutes)
        for (final entry in entries)
          if (entry.model.routePath == path && featuredIds.add(entry.id)) entry,
      for (final entry
          in sections
              .where((s) => s.key == ServicesDirectory.sectionFirstParty)
              .expand((s) => s.entries))
        if (featuredIds.add(entry.id)) entry,
    ];
    final selected = sections
        .where((section) => section.key == _sectionKey)
        .firstOrNull;
    final overview = !_inDirectory;
    final directory = selected?.entries ?? entries;
    final title =
        selected?.title ?? (overview ? l10n.services : l10n.servicesSectionAll);
    const side = EdgeInsets.symmetric(horizontal: AppSpacing.screen);
    return PopScope(
      canPop: overview,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !overview) _closeSection();
      },
      child: CustomScrollView(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: AppScreenHeader(
              title: title,
              leading: overview
                  ? null
                  : AppHeaderCircleButton.back(
                      key: const ValueKey('services-back'),
                      semanticsLabel: l10n.back,
                      onTap: _closeSection,
                    ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppHeaderCircleButton(
                    key: const ValueKey('services-edit-toggle'),
                    action: AppHeaderAction(
                      icon: _editMode ? .check : .tune,
                      semanticsLabel: _editMode
                          ? l10n.servicesEditDone
                          : l10n.servicesConfigure,
                      onTap: _toggleEditMode,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppTourAnchor(
                    target: .servicesCatalog,
                    child: AppHeaderCircleButton(
                      key: const ValueKey('services-search'),
                      action: AppHeaderAction(
                        icon: .search,
                        semanticsLabel: l10n.search,
                        onTap: () => openGlobalSearch(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: side,
            sliver: SliverList.list(
              children: [
                if (catalogState.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: AppBanner(
                      key: const ValueKey('services-catalog-error'),
                      message: l10n.loadingError,
                      tone: AppBannerTone.warn,
                      actionLabel: l10n.retry,
                      onAction: () => unawaited(
                        context.read<ServiceCatalogCubit>().load(
                          locale: Localizations.localeOf(context).languageCode,
                        ),
                      ),
                    ),
                  ),
                AnimatedSize(
                  duration: NinjaMotion.of(context),
                  curve: NinjaMotion.enter,
                  alignment: Alignment.topCenter,
                  child: _editMode
                      ? Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: AppBanner(
                            key: const ValueKey('services-edit-banner'),
                            message: l10n.servicesEditBanner,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (overview) ...[
                  const SizedBox(height: AppSpacing.sm),
                  if (showNfc) ...[
                    const ServicesNfcCard(),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = ServicesGrid.columnsFor(
                        context,
                        constraints.maxWidth,
                      );
                      final shortcuts = <Widget>[
                        if (feature != null)
                          ServicesFeatureCard(
                            entry: feature,
                            editMode: _editMode,
                            favorite: favorites.ids.contains(feature.id),
                            onTap: () => _open(feature),
                            onToggleFavorite: () => _toggleFavorite(feature),
                          ),
                        for (final entry in quick.take(
                          12 - (feature == null ? 0 : 1) - (showNfc ? 1 : 0),
                        ))
                          ServiceRow(
                            entry: entry,
                            editMode: _editMode,
                            onTap: () => _open(entry),
                            onToggleFavorite: () => _toggleFavorite(entry),
                          ),
                      ];
                      return Column(
                        children: [
                          for (var i = 0; i < shortcuts.length; i += columns)
                            ServicesGrid.row(
                              i,
                              columns,
                              shortcuts.length,
                              (_, index) => shortcuts[index],
                              context,
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          if (overview && pinned.isNotEmpty)
            SliverPadding(
              padding: side,
              sliver: ServicesSection.sliver(
                key: const ValueKey('services-spotlight'),
                section: ServiceSectionEntries(
                  key: 'pinned',
                  title: l10n.servicesSectionPinned,
                  entries: pinned,
                ),
                editMode: _editMode,
                isFavorite: (entry) => favorites.ids.contains(entry.id),
                onOpen: _open,
                onToggleFavorite: _toggleFavorite,
              ),
            ),
          if (overview)
            AppCategorySection(
              key: const ValueKey('services-categories'),
              title: l10n.miniAppsCatalogSection,
              rows: [
                AppCategoryRow(
                  key: const ValueKey('services-all'),
                  title: l10n.servicesSectionAll,
                  icon: AppLineIcon.grid,
                  onTap: () => _openSection(null),
                ),
                for (final section in sections)
                  AppCategoryRow(
                    key: ValueKey('services-category-${section.key}'),
                    title: section.title,
                    icon: switch (section.key) {
                      ServicesDirectory.sectionCampus => AppLineIcon.map,
                      ServicesDirectory.sectionStudy => AppLineIcon.book,
                      ServicesDirectory.sectionCommunity => AppLineIcon.people,
                      ServicesDirectory.sectionStudentLife => AppLineIcon.spark,
                      ServicesDirectory.sectionUseful => AppLineIcon.bag,
                      _ => AppLineIcon.grid,
                    },
                    onTap: () => _openSection(section.key),
                  ),
              ],
            ),
          if (!overview)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.md,
                AppSpacing.screen,
                0,
              ),
              sliver: SliverList.separated(
                key: ValueKey('services-section-${selected?.key ?? 'all'}'),
                itemCount: directory.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.cardGap),
                itemBuilder: (context, index) {
                  final entry = directory[index];
                  return ServiceRow(
                    key: ValueKey(entry.id),
                    entry: entry,
                    showDescription: true,
                    editMode: _editMode,
                    favorite: favorites.ids.contains(entry.id),
                    onTap: () => _open(entry),
                    onToggleFavorite: () => _toggleFavorite(entry),
                  );
                },
              ),
            ),
          if (loadingCatalog)
            const SliverPadding(
              padding: side,
              sliver: SliverToBoxAdapter(child: ServicesGridSkeleton()),
            ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: AppBottomBar.extentOf(context) + AppSpacing.screen,
            ),
          ),
        ],
      ),
    );
  }
}

int? nearestExamDays(List<SchedulePart>? schedule) {
  if (schedule == null) return null;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime? nearest;
  for (final lesson in schedule.whereType<LessonSchedulePart>()) {
    if (switch (lesson.lessonType) {
      LessonType.exam || LessonType.credit => false,
      LessonType.practice ||
      LessonType.lecture ||
      LessonType.laboratoryWork ||
      LessonType.individualWork ||
      LessonType.physicalEducation ||
      LessonType.consultation ||
      LessonType.courseWork ||
      LessonType.courseProject ||
      LessonType.unknown => true,
    }) {
      continue;
    }
    for (final date in lesson.dates) {
      if (date.isBefore(today)) continue;
      if (nearest == null || date.isBefore(nearest)) nearest = date;
    }
  }
  return nearest?.difference(today).inDays;
}
