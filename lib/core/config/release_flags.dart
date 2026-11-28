class ReleaseFlags {
  const ReleaseFlags._();

  /// Pass --dart-define=RELEASE_STAGE=1..5 when building APKs.
  static const int releaseStage = int.fromEnvironment(
    'RELEASE_STAGE',
    defaultValue: 1,
  );

  static int effectiveStage([int? overrideStage]) {
    final raw = overrideStage ?? releaseStage;
    if (raw < 1) return 1;
    if (raw > 5) return 5;
    return raw;
  }

  static bool isStageUnlocked(int stage, {int? overrideStage}) {
    return stage <= effectiveStage(overrideStage);
  }
}
