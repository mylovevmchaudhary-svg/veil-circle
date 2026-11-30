/// Utility helpers for relative timestamps and 24-hour snap expiry timers.
class TimeFormatter {
  const TimeFormatter._();

  static String timeAgo(DateTime timestamp, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(timestamp);
    if (diff.inSeconds < 45) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static String expiresInLabel(DateTime expiresAt, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final remaining = expiresAt.difference(current);
    if (remaining.isNegative || remaining.inSeconds == 0) {
      return 'Expired';
    }
    if (remaining.inHours >= 1) {
      final mins = remaining.inMinutes.remainder(60);
      return '${remaining.inHours}h ${mins}m left';
    }
    return '${remaining.inMinutes.clamp(1, 59)}m left';
  }

  static String compactCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}
