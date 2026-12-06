import 'package:app_ui/src/colors/colors.dart';
import 'package:app_ui/src/typography/typography.dart';
import 'package:flutter/widgets.dart';

class AppHeaderTitle extends StatelessWidget {
  const AppHeaderTitle(this.title, {super.key, this.style});

  final String title;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    headingLevel: 1,
    child: Text(
      title,
      overflow: TextOverflow.clip,
      style: (style ?? AppText.appBarTitle).copyWith(color: context.colors.ink),
    ),
  );
}
