import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_gpu/gpu.dart' as gpu;

bool get compositesGlass =>
    Platform.isAndroid && !ui.ImageFilter.isShaderFilterSupported;

bool get compositesSheets => Platform.isAndroid;

bool supportsFlutterGpu() {
  try {
    gpu.gpuContext.defaultColorFormat;
    return true;
  } on Object {
    return false;
  }
}
