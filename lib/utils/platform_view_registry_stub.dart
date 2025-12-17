// Stub for non-web platforms
class PlatformViewRegistryFix {
  static void registerViewFactory(String viewId, dynamic factory) {
    throw UnsupportedError('Platform views are not supported on this platform');
  }
}