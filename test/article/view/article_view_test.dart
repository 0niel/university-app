import 'dart:ui' show SemanticsAction, Tristate;

import 'package:app_ui/app_ui.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rtu_mirea_app/article/article.dart';
import 'package:rtu_mirea_app/categories/categories.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';

class _MockArticleBloc extends MockBloc<ArticleEvent, ArticleState>
    implements ArticleBloc {}

class _MockCategoriesBloc extends MockBloc<CategoriesEvent, CategoriesState>
    implements CategoriesBloc {}

class _Saved extends MockCubit<List<String>> implements SavedArticlesCubit {}

void main() {
  late SavedArticlesCubit saved;
  setUp(() {
    saved = _Saved();
    when(() => saved.state).thenReturn([]);
    when(() => saved.isSaved(any())).thenReturn(false);
  });
  testWidgets('article chrome is flat, responsive, and uses line actions', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final articleBloc = _MockArticleBloc();
    when(() => articleBloc.id).thenReturn('article-1');
    final categoriesBloc = _MockCategoriesBloc();
    final uri = Uri.parse('https://example.com/article');
    when(() => articleBloc.state).thenReturn(ArticleState(uri: uri));
    when(() => categoriesBloc.state).thenReturn(const CategoriesState());

    await tester.pumpWidget(
      MaterialApp(
        theme: NinjaTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(2),
          ),
          child: child!,
        ),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ArticleBloc>.value(value: articleBloc),
            BlocProvider<SavedArticlesCubit>.value(value: saved),
            BlocProvider<CategoriesBloc>.value(value: categoriesBloc),
          ],
          child: const ArticleView(isVideoArticle: false),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(AppHeaderCircleButton), findsNWidgets(3));
    expect(find.byType(AppLineIconWidget), findsNWidgets(3));
    final save = find.byKey(const Key('articlePage_saveButton'));
    final share = find.byKey(const Key('articlePage_shareButton'));
    expect(
      tester.getSize(share),
      const Size.square(AppControlSize.buttonMedium),
    );
    expect(
      tester.getSemantics(save).flagsCollection.isSelected,
      Tristate.isFalse,
    );
    expect(
      tester.getSemantics(share).flagsCollection.isEnabled,
      Tristate.isTrue,
    );

    await tester.tap(share);
    verify(
      () => articleBloc.add(ShareRequested(uri: uri)),
    ).called(1);
  });

  testWidgets('article failure is an inline retryable state, not a dialog', (
    tester,
  ) async {
    final articleBloc = _MockArticleBloc();
    when(() => articleBloc.id).thenReturn('article-1');
    when(() => saved.isSaved('article-1')).thenReturn(true);
    final categoriesBloc = _MockCategoriesBloc();
    when(() => articleBloc.state).thenReturn(
      const ArticleState(status: ArticleStatus.failure),
    );
    when(() => categoriesBloc.state).thenReturn(const CategoriesState());

    await tester.pumpWidget(
      MaterialApp(
        theme: NinjaTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ru'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ArticleBloc>.value(value: articleBloc),
            BlocProvider<SavedArticlesCubit>.value(value: saved),
            BlocProvider<CategoriesBloc>.value(value: categoriesBloc),
          ],
          child: const ArticleView(isVideoArticle: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NinjaDialog), findsNothing);
    expect(find.byType(NinjaErrorState), findsOneWidget);
    expect(find.byKey(const Key('articleContent_failure')), findsOneWidget);
    final save = find.byKey(const Key('articlePage_saveButton'));
    final share = find.byKey(const Key('articlePage_shareButton'));
    final saveButton = tester.widget<AppHeaderCircleButton>(save);
    final l10n = AppLocalizations.of(tester.element(save));
    expect(saveButton.foreground, tester.element(save).colors.accent);
    expect(tester.getSemantics(save).label, l10n.articleRemoveFromSaved);
    expect(
      tester.getSemantics(save).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      tester.getSemantics(share).flagsCollection.isEnabled,
      Tristate.isFalse,
    );
    expect(
      tester
          .getSemantics(share)
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isFalse,
    );

    await tester.tap(find.text('Повторить'));
    verify(() => articleBloc.add(const ArticleRequested())).called(1);
    await tester.tap(save);
    verify(() => saved.toggle('article-1')).called(1);
  });
}
