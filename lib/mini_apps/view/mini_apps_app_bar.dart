part of 'mini_apps_catalog.dart';

class _MiniAppsAppBar extends StatelessWidget {
  const _MiniAppsAppBar({
    required this.isSearching,
    required this.onSearchToggled,
    this.onBack,
    this.subtitle,
  });

  final bool isSearching;
  final VoidCallback onSearchToggled;
  final VoidCallback? onBack;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppInnerHeader(
      title: l10n.miniAppsTitle,
      subtitle: subtitle,
      onBack: onBack,
      backSemanticsLabel: l10n.back,
      actions: [
        AppHeaderAction(
          icon: isSearching ? AppLineIcon.close : AppLineIcon.search,
          semanticsLabel: isSearching
              ? MaterialLocalizations.of(context).closeButtonTooltip
              : l10n.miniAppsSearch,
          onTap: onSearchToggled,
        ),
      ],
    );
  }
}
