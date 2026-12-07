import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';

class AttendanceHeader extends StatelessWidget {
  const AttendanceHeader({required this.onAdd, super.key});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppInnerHeader(
      title: l10n.attendanceTitle,
      backSemanticsLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      actions: [
        AppHeaderAction(
          icon: AppLineIcon.plus,
          semanticsLabel: l10n.attendanceAddAbsence,
          onTap: onAdd,
        ),
      ],
    );
  }
}
