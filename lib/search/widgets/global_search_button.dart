import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/search/view/search_sheet.dart';

void openGlobalSearch(BuildContext context, {String? query}) {
  unawaited(showSearchSheet(context, query: query));
}

AppHeaderAction globalSearchAction(BuildContext context, {String? query}) =>
    AppHeaderAction(
      icon: AppLineIcon.search,
      semanticsLabel: context.l10n.search,
      onTap: () => openGlobalSearch(context, query: query),
    );

class GlobalSearchButton extends StatelessWidget {
  const GlobalSearchButton({super.key, this.query});

  final String? query;

  @override
  Widget build(BuildContext context) => AppHeaderCircleButton(
    action: globalSearchAction(context, query: query),
  );
}
