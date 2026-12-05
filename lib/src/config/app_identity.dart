/// Rondo's identity on the Dart side. The Android side lives at the top of
/// android/app/build.gradle; keep the two in step.
abstract final class AppIdentity {
  static const name = 'Rondo';
  static const projectUrl = 'https://github.com/arbeck03/Rondo';

  /// The Kotlin package (Gradle namespace). Debug builds append `.debug` to
  /// the application id, but classes and channels keep this name.
  static const androidPackage = 'beer.vitalvoi.rondo';
  static const scheme = 'rondo';

  /// The running application id; [androidPackage] until main() reads the
  /// real one, which carries the `.debug` suffix in debug builds.
  static String applicationId = androidPackage;
}
