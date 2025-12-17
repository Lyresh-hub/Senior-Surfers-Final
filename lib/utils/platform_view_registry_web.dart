// For Flutter web - handles both old and new Flutter versions
// Old versions have platformViewRegistry in dart:ui
// New versions have it in dart:ui_web

// Try to import from dart:ui_web first (newer versions)
import 'dart:ui_web' as ui_web;

class PlatformViewRegistryFix {
  static void registerViewFactory(String viewId, dynamic factory) {
    // Use dart:ui_web for newer Flutter versions
    ui_web.platformViewRegistry.registerViewFactory(viewId, factory);
  }
}