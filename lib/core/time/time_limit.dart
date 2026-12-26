/// The daily time limit a grown-up sets. Pure logic, no clocks inside.
class TimeLimit {
  const TimeLimit({required this.limitMinutes, required this.usedSeconds, this.bonusMinutes = 0});

  /// 0 means no limit.
  final int limitMinutes;
  final int usedSeconds;
  final int bonusMinutes;

  static const options = [0, 10, 15, 20, 30, 45, 60];

  bool get unlimited => limitMinutes <= 0;

  int get allowedSeconds => (limitMinutes + bonusMinutes) * 60;

  /// Seconds left today, or null when there is no limit.
  int? get remainingSeconds => unlimited ? null : (allowedSeconds - usedSeconds).clamp(0, allowedSeconds);

  bool get isOver => !unlimited && usedSeconds >= allowedSeconds;

  /// A gentle heads-up in the last two minutes, so the end never feels abrupt.
  bool get isNearlyOver => !unlimited && !isOver && remainingSeconds! <= 120;
}
