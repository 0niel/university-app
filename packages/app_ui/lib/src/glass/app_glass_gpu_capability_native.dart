import 'dart:io';

import 'package:flutter_gpu/gpu.dart' as gpu;

bool get compositesGlass => Platform.isAndroid;

bool supportsFlutterGpu() {
  try {
    gpu.gpuContext.defaultColorFormat;
    return true;
  } on Object {
    return false;
  }
}
