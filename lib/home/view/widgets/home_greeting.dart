import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

class HomeGreeting extends StatelessWidget {
  const HomeGreeting({
    required this.greeting,
    required this.name,
    required this.subtitle,
    this.nameLoading = false,
    super.key,
  });

  final String greeting;
  final String name;
  final String subtitle;
  final bool nameLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final title = AppText.displayMedium.copyWith(color: colors.ink);
    return Column(
      crossAxisAlignment: .start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.xs,
          ),
          child: nameLoading
              ? Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(greeting, style: title),
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: AppSkeleton(
                        key: Key('homeGreeting_nameSkeleton'),
                        width: 108,
                        height: 26,
                        radius: AppRadius.skeletonThin,
                      ),
                    ),
                  ],
                )
              : Text('$greeting$name', style: title),
        ),
        Text(
          subtitle,
          style: AppText.bodyRegular.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}
