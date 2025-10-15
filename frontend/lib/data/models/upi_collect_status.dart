/// UPI Collect status
enum UpiCollectStatus { initiated, success, failed, expired, cancelled }

extension UpiCollectStatusExtension on UpiCollectStatus {
  String get value {
    switch (this) {
      case UpiCollectStatus.initiated:
        return 'initiated';
      case UpiCollectStatus.success:
        return 'success';
      case UpiCollectStatus.failed:
        return 'failed';
      case UpiCollectStatus.expired:
        return 'expired';
      case UpiCollectStatus.cancelled:
        return 'cancelled';
    }
  }

  static UpiCollectStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'initiated':
        return UpiCollectStatus.initiated;
      case 'success':
        return UpiCollectStatus.success;
      case 'failed':
        return UpiCollectStatus.failed;
      case 'expired':
        return UpiCollectStatus.expired;
      case 'cancelled':
        return UpiCollectStatus.cancelled;
      default:
        return UpiCollectStatus.failed;
    }
  }
}
