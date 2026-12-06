import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_apps_repository/mini_apps_repository.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/mini_apps/cubit/mini_apps_catalog_cubit.dart';
import 'package:rtu_mirea_app/mini_apps/view/mini_apps_catalog.dart';

import '../../gallery/gallery_fonts.dart';

class _CatalogDriver {
  _CatalogDriver(MiniAppsCatalogState initial, {this.refreshCompletion})
    : state = ValueNotifier(initial),
      allApps = initial.apps;

  final ValueNotifier<MiniAppsCatalogState> state;
  final List<MiniApp> allApps;
  final opened = <String>[];
  final actions = <String>[];
  final queries = <String>[];
  final sorts = <MiniAppSort>[];
  final categories = <MiniAppCategory?>[];
  final Completer<void>? refreshCompletion;
  int refreshRequests = 0;
  int resetRequests = 0;

  Future<void> refresh() async {
    refreshRequests++;
    state.value = state.value.copyWith(status: MiniAppsCatalogStatus.loading);
    final completion = refreshCompletion;
    if (completion != null) await completion.future;
  }

  void queryChanged(String query) {
    queries.add(query);
    state.value = state.value.copyWith(query: query);
  }

  void categoryChanged(MiniAppCategory? category) {
    categories.add(category);
    state.value = state.value.copyWith(
      category: category,
      apps: [
        for (final app in allApps)
          if (category == null || app.category == category) app,
      ],
    );
  }

  void sortChanged(MiniAppSort sort) {
    sorts.add(sort);
    state.value = state.value.copyWith(sort: sort);
  }

  void searchToggled() {
    final current = state.value;
    final searching = !current.isSearching;
    state.value = current.copyWith(
      isSearching: searching,
      query: searching ? current.query : '',
    );
  }

  void resetFilters() {
    resetRequests++;
    state.value = state.value.copyWith(query: '', category: null);
  }

  Widget get catalog => ValueListenableBuilder<MiniAppsCatalogState>(
    valueListenable: state,
    builder: (context, value, _) => MiniAppsCatalog(
      state: value,
      onRefresh: refresh,
      onQueryChanged: queryChanged,
      onCategoryChanged: categoryChanged,
      onSortChanged: sortChanged,
      onSearchToggled: searchToggled,
      onResetFilters: resetFilters,
      onOpen: (app) => opened.add(app.id),
      onActions: (app) => actions.add(app.id),
      onCreate: () {},
    ),
  );
}

Future<void> _pumpCatalog(
  WidgetTester tester,
  _CatalogDriver driver, {
  double width = 320,
  double height = 900,
  double textScale = 2,
  bool reduceMotion = true,
}) async {
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(driver.state.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.darkTheme,
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
          padding: const EdgeInsets.only(top: 24, bottom: 34),
        ),
        child: child!,
      ),
      home: driver.catalog,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadGalleryFonts);

  const app = MiniApp(
    id: 'campus',
    slug: 'campus',
    name: 'План кампуса',
    description: 'Аудитории и сервисы',
    category: MiniAppCategory.campus,
  );
  const populated = MiniAppsCatalogState(
    status: MiniAppsCatalogStatus.populated,
    apps: [app],
  );

  Finder toggleSearch(WidgetTester tester, _CatalogDriver driver) {
    final context = tester.element(find.byType(MiniAppsCatalog));
    return find.byTooltip(
      driver.state.value.isSearching
          ? MaterialLocalizations.of(context).closeButtonTooltip
          : context.l10n.miniAppsSearch,
    );
  }

  Finder field() => find.descendant(
    of: find.byType(AppSearchField),
    matching: find.byType(TextField),
  );

  Finder verticalList() => find
      .descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      )
      .first;

  testWidgets(
    'eight apps per page stay interactive after swipes',
    (tester) async {
      final apps = List.generate(
        17,
        (index) => MiniApp(
          id: 'app-$index',
          slug: 'app-$index',
          name: 'Приложение $index',
        ),
      );
      final driver = _CatalogDriver(populated.copyWith(apps: apps));
      await _pumpCatalog(
        tester,
        driver,
        width: 768,
        textScale: 1,
        reduceMotion: false,
      );
      Finder tile(int index) => find.byKey(ValueKey('catalog-app-$index'));
      final pager = find.byType(PageView);
      expect(tile(0).hitTestable(), findsOneWidget);
      expect(tile(7), findsOneWidget);
      expect(tile(8).hitTestable(), findsNothing);
      await tester.drag(pager, const Offset(-700, 0));
      await tester.pumpAndSettle();
      expect(tile(0).hitTestable(), findsNothing);
      await tester.tap(tile(8));
      await tester.longPress(tile(8));
      expect(driver.opened, ['app-8']);
      expect(driver.actions, ['app-8']);
      await tester.drag(pager, const Offset(-700, 0));
      await tester.pumpAndSettle();
      expect(tile(16).hitTestable(), findsOneWidget);
      expect(tile(17), findsNothing);
      await tester.tap(find.byKey(const ValueKey('catalog-page-0')));
      await tester.pumpAndSettle();
      expect(tile(0).hitTestable(), findsOneWidget);
      tester.widget<PageView>(pager).controller!.jumpToPage(2);
      await tester.pump();
      expect(tile(16).hitTestable(), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'one featured app returns to search and category results',
    (tester) async {
      const featured = MiniApp(
        id: 'floor-plan',
        slug: 'floor-plan',
        name: 'План этажей',
        description: 'Найдите аудиторию по номеру корпуса и этажу.',
        category: MiniAppCategory.campus,
        isFeatured: true,
      );
      const quiz = MiniApp(
        id: 'quiz',
        slug: 'quiz',
        name: 'Карточки терминов',
        description: 'Повторяйте термины перед семинаром.',
        category: MiniAppCategory.study,
        isFeatured: true,
      );
      final driver = _CatalogDriver(
        populated.copyWith(apps: [app, featured, quiz]),
      );
      await _pumpCatalog(tester, driver, width: 390, textScale: 1);
      final l10n = tester.element(find.byType(MiniAppsCatalog)).l10n;
      final hero = find.byKey(const ValueKey('featured-floor-plan'));
      final tile = find.byKey(const ValueKey('catalog-floor-plan'));
      final quizTile = find.byKey(const ValueKey('catalog-quiz'));
      expect(hero.hitTestable(), findsOneWidget);
      expect(
        find.descendant(of: hero, matching: find.text(featured.name)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.text(featured.description)),
        findsOneWidget,
      );
      expect(tile, findsNothing);
      expect(find.byKey(const ValueKey('featured-quiz')), findsNothing);
      expect(
        find.descendant(of: quizTile, matching: find.text(quiz.description)),
        findsOneWidget,
      );
      await tester.tap(hero);
      await tester.longPress(hero);
      expect(driver.opened, [featured.id]);
      expect(driver.actions, [featured.id]);
      final focus = tester
          .widget<FocusableActionDetector>(
            find.descendant(
              of: hero,
              matching: find.byType(FocusableActionDetector),
            ),
          )
          .focusNode!;
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(driver.actions, [featured.id, featured.id]);

      await tester.tap(toggleSearch(tester, driver));
      await tester.pumpAndSettle();
      expect(hero, findsNothing);
      expect(
        find.descendant(of: tile, matching: find.text(featured.description)),
        findsOneWidget,
      );
      await tester.tap(tile);
      expect(driver.opened, [featured.id, featured.id]);
      await tester.tap(toggleSearch(tester, driver));
      await tester.pumpAndSettle();
      expect(hero, findsOneWidget);
      final campusRow = find.byKey(const ValueKey('browse-category-campus'));
      await tester.scrollUntilVisible(
        campusRow,
        180,
        scrollable: verticalList(),
      );
      await tester.pumpAndSettle();
      await tester.tap(campusRow);
      await tester.pumpAndSettle();
      expect(hero, findsNothing);
      expect(tile.hitTestable(), findsOneWidget);
      expect(quizTile, findsNothing);
      expect(find.text(l10n.miniAppsSearchResultsCount(2)), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'categories scroll to matches and Back or All restores browsing',
    (tester) async {
      const study = MiniApp(
        id: 'study-app',
        slug: 'study-app',
        name: 'Зачётка',
        category: MiniAppCategory.study,
      );
      final driver = _CatalogDriver(
        populated.copyWith(
          apps: [
            app,
            for (var i = 0; i < 18; i++)
              MiniApp(id: 'extra-$i', slug: 'extra-$i', name: 'Сервис $i'),
            study,
          ],
        ),
      );
      await _pumpCatalog(tester, driver, width: 390, height: 510, textScale: 1);
      final l10n = tester.element(find.byType(MiniAppsCatalog)).l10n;
      final studyRow = find.byKey(const ValueKey('browse-category-study'));
      final chips = find.byKey(const ValueKey('mini-apps-categories'));
      for (final useBack in [true, false]) {
        await tester.scrollUntilVisible(
          studyRow,
          180,
          scrollable: verticalList(),
        );
        await tester.pumpAndSettle();
        expect(studyRow.hitTestable(), findsOneWidget);
        expect(
          tester.state<ScrollableState>(verticalList()).position.pixels,
          greaterThan(0),
        );
        await tester.tap(studyRow);
        await tester.pumpAndSettle();
        expect(
          tester.state<ScrollableState>(verticalList()).position.pixels,
          0,
        );
        expect(chips.hitTestable(), findsOneWidget);
        expect(find.text(l10n.miniAppsSearchResultsCount(1)), findsOneWidget);
        expect(
          find.byKey(const ValueKey('catalog-study-app')).hitTestable(),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('catalog-campus')), findsNothing);
        await tester.tap(
          useBack
              ? find.byTooltip(l10n.back)
              : find.descendant(
                  of: chips,
                  matching: find.text(l10n.miniAppsCategoryAll),
                ),
        );
        await tester.pumpAndSettle();
        expect(chips.hitTestable(), findsNothing);
        expect(
          find.byKey(const ValueKey('catalog-campus')).hitTestable(),
          findsOneWidget,
        );
      }
      expect(driver.categories, [
        MiniAppCategory.study,
        null,
        MiniAppCategory.study,
        null,
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('sort popover changes once and ignores the active option', (
    tester,
  ) async {
    final driver = _CatalogDriver(populated);
    await _pumpCatalog(tester, driver);
    final l10n = tester.element(find.byType(MiniAppsCatalog)).l10n;
    final sortButton = find.byKey(const ValueKey('mini-apps-sort-button'));
    final createButton = find.byKey(const ValueKey('mini-apps-create-button'));
    await tester.scrollUntilVisible(
      sortButton,
      180,
      scrollable: verticalList(),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(sortButton).overlaps(tester.getRect(createButton)),
      isFalse,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(sortButton);
    await tester.pumpAndSettle();
    final popover = find.byType(AppPopover);
    expect(popover, findsOneWidget);
    expect(tester.getSize(popover).width, lessThanOrEqualTo(280));
    await tester.tap(
      find.descendant(of: popover, matching: find.text(l10n.miniAppsSortNew)),
    );
    await tester.pumpAndSettle();
    expect(driver.sorts, [MiniAppSort.newest]);
    expect(driver.state.value.sort, MiniAppSort.newest);
    expect(popover, findsNothing);
    expect(
      find.descendant(
        of: sortButton,
        matching: find.text(l10n.miniAppsSortNew),
      ),
      findsOneWidget,
    );

    await tester.tap(sortButton);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: popover, matching: find.text(l10n.miniAppsSortNew)),
    );
    await tester.pumpAndSettle();
    expect(driver.sorts, [MiniAppSort.newest]);
    expect(popover, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'query debounce cancels on close and rapid reopen retains focus',
    (
      tester,
    ) async {
      final driver = _CatalogDriver(populated);
      await _pumpCatalog(
        tester,
        driver,
        width: 390,
        textScale: 1,
        reduceMotion: false,
      );
      await tester.tap(toggleSearch(tester, driver));
      await tester.pump();
      await tester.pump();
      final input = tester.widget<TextField>(field());
      expect(input.focusNode!.hasFocus, isTrue);

      await tester.enterText(field(), 'phys');
      await tester.pump(const Duration(milliseconds: 249));
      expect(driver.queries, isEmpty);
      await tester.enterText(field(), 'physics');
      await tester.pump(const Duration(milliseconds: 249));
      expect(driver.queries, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(driver.queries, ['physics']);

      await tester.enterText(field(), 'late query');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(toggleSearch(tester, driver));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(driver.queries, ['physics']);
      expect(driver.state.value.isSearching, isFalse);
      expect(field().hitTestable(), findsNothing);

      await tester.tap(toggleSearch(tester, driver));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(toggleSearch(tester, driver));
      await tester.pump();
      await tester.tap(toggleSearch(tester, driver));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pump();
      expect(driver.state.value.isSearching, isTrue);
      final reopened = tester.widget<TextField>(field());
      expect(reopened.controller, same(input.controller));
      expect(reopened.focusNode, same(input.focusNode));
      expect(input.controller!.text, isEmpty);
      expect(input.focusNode!.hasFocus, isTrue);
      expect(driver.queries, ['physics']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('query echo preserves newer input before the next frame', (
    tester,
  ) async {
    final driver = _CatalogDriver(populated.copyWith(isSearching: true));
    await _pumpCatalog(tester, driver, width: 390, textScale: 1);
    final input = tester.widget<TextField>(field());
    await tester.enterText(field(), 'q1');
    (List<String>, String)? beforeInput;
    final newerInput = Timer(const Duration(milliseconds: 250), () {
      beforeInput = (List.of(driver.queries), driver.state.value.query);
      tester.testTextInput.enterText('q2');
    });
    addTearDown(newerInput.cancel);

    await tester.pump(const Duration(milliseconds: 250));
    expect(beforeInput!.$1, ['q1']);
    expect(beforeInput!.$2, 'q1');
    expect(input.controller!.text, 'q2');
    expect(input.focusNode!.hasFocus, isTrue);
    expect(driver.queries, ['q1']);
    await tester.pump(const Duration(milliseconds: 249));
    expect(driver.queries, ['q1']);
    await tester.pump(const Duration(milliseconds: 1));
    expect(driver.queries, ['q1', 'q2']);
    expect(driver.state.value.query, 'q2');
    expect(input.controller!.text, 'q2');
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset clears query and category through one callback', (
    tester,
  ) async {
    final driver = _CatalogDriver(
      const MiniAppsCatalogState(
        status: MiniAppsCatalogStatus.populated,
        isSearching: true,
        query: 'physics',
      ),
    );
    await _pumpCatalog(tester, driver);
    final l10n = tester.element(find.byType(MiniAppsCatalog)).l10n;
    final categories = find.byKey(const ValueKey('mini-apps-categories'));
    await tester.tap(
      find.descendant(
        of: categories,
        matching: find.text(l10n.miniAppsCategoryStudy),
      ),
    );
    await tester.pumpAndSettle();
    expect(driver.categories, [MiniAppCategory.study]);
    expect(driver.state.value.category, MiniAppCategory.study);

    await tester.enterText(field(), 'late reset query');
    final reset = find.text(l10n.resetFilter);
    await tester.ensureVisible(reset);
    await tester.pump();
    await tester.tap(reset);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    expect(driver.resetRequests, 1);
    expect(driver.state.value.query, isEmpty);
    expect(driver.state.value.category, isNull);
    expect(tester.widget<TextField>(field()).controller!.text, isEmpty);
    expect(driver.queries, isEmpty);
    expect(driver.categories, [MiniAppCategory.study]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('refresh and failure retain cards with visible inline feedback', (
    tester,
  ) async {
    final driver = _CatalogDriver(
      populated,
      refreshCompletion: Completer<void>(),
    );
    await _pumpCatalog(tester, driver);
    final l10n = tester.element(find.byType(MiniAppsCatalog)).l10n;
    final card = find.byKey(const ValueKey('catalog-campus'));
    final element = tester.element(card);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 350));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(driver.refreshRequests, 1);
    expect(driver.state.value.status, MiniAppsCatalogStatus.loading);
    expect(tester.element(card), same(element));
    expect(find.byType(LinearProgressIndicator).hitTestable(), findsOneWidget);

    driver.state.value = driver.state.value.copyWith(
      status: MiniAppsCatalogStatus.failure,
    );
    driver.refreshCompletion!.complete();
    await tester.pumpAndSettle();
    expect(tester.element(card), same(element));
    expect(card.hitTestable(), findsOneWidget);
    expect(find.text(l10n.loadingError).hitTestable(), findsOneWidget);
    final retry = find.text(l10n.retry).hitTestable();
    expect(retry, findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(retry);
    await tester.pump();
    expect(driver.refreshRequests, 2);
    expect(tester.element(card), same(element));
    driver.state.value = driver.state.value.copyWith(
      status: MiniAppsCatalogStatus.populated,
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.loadingError).hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
