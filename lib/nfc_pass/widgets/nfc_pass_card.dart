import 'dart:async';
import 'dart:io' as io;
import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:video_player/video_player.dart';

part 'nfc_card_background.dart';
part 'nfc_card_content.dart';
part 'nfc_card_decoration.dart';

class NfcPassCard extends StatelessWidget {
  const NfcPassCard({
    required this.passId,
    required this.localFilePath,
    required this.isVideo,
    this.emulationOff = false,
    super.key,
  });

  final String passId;
  final String? localFilePath;
  final bool isVideo;
  final bool emulationOff;

  static const double aspectRatio = 1.6;
  static const double maxWidth = 440;
  static const double previewWidth = 280;
  static const double textScrimOpacity = .72;

  static Color backgroundColor(BuildContext context) => Color.alphaBlend(
    context.colors.accent.withValues(alpha: .12),
    AppColors.dark.surface,
  );

  @override
  Widget build(BuildContext context) {
    final filePath = localFilePath;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: LayoutBuilder(
          builder: (context, constraints) => ClipRRect(
            key: const ValueKey('nfc-pass-wallet'),
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: ColoredBox(
              color: backgroundColor(context),
              child: Stack(
                children: [
                  if (filePath == null)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _NfcCardDecoration(
                          accent: context.colors.accent,
                        ),
                      ),
                    )
                  else ...[
                    Positioned.fill(
                      child: _NfcCardBackground(
                        filePath: filePath,
                        isVideo: isVideo,
                      ),
                    ),
                    const Positioned.fill(
                      child: ColoredBox(
                        key: ValueKey('nfc-pass-media-scrim'),
                        color: Color.fromRGBO(0, 0, 0, textScrimOpacity),
                      ),
                    ),
                  ],
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxWidth / aspectRatio,
                    ),
                    child: _NfcCardContent(
                      passId: passId,
                      emulationOff: emulationOff,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
