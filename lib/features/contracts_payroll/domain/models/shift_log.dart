enum ShiftWorkStatus {
  started,
  completed;

  static ShiftWorkStatus fromValue(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'completed':
        return ShiftWorkStatus.completed;
      case 'started':
      default:
        return ShiftWorkStatus.started;
    }
  }

  String get value =>
      this == ShiftWorkStatus.completed ? 'completed' : 'started';
}

enum ShiftPaymentStatus {
  notPaid,
  processing,
  paid;

  static ShiftPaymentStatus fromValue(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'processing':
        return ShiftPaymentStatus.processing;
      case 'paid':
        return ShiftPaymentStatus.paid;
      case 'not_paid':
      default:
        return ShiftPaymentStatus.notPaid;
    }
  }

  String get value {
    switch (this) {
      case ShiftPaymentStatus.notPaid:
        return 'not_paid';
      case ShiftPaymentStatus.processing:
        return 'processing';
      case ShiftPaymentStatus.paid:
        return 'paid';
    }
  }
}

class ShiftLog {
  const ShiftLog({
    required this.id,
    required this.contractId,
    required this.matchId,
    required this.jobId,
    required this.conversationId,
    required this.employerUid,
    required this.workerUid,
    required this.shiftStatus,
    required this.paymentStatus,
    required this.hourlyRate,
    required this.hoursWorked,
    required this.totalPay,
    required this.startedAt,
    required this.updatedAt,
    this.completedAt,
    this.jobTitle = '',
    this.companyName = '',
    this.scheduleLabel = '',
    this.jobLocation = '',
    this.shiftNotes = '',
    this.attachmentUrl,
    this.attachmentName,
    this.shiftStartAt,
    this.shiftEndAt,
    this.payRateLabel = '',
  });

  final String id;
  final String contractId;
  final String matchId;
  final String jobId;
  final String conversationId;
  final String employerUid;
  final String workerUid;
  final ShiftWorkStatus shiftStatus;
  final ShiftPaymentStatus paymentStatus;
  final double hourlyRate;
  final double hoursWorked;
  final double totalPay;
  final DateTime startedAt;
  final DateTime? completedAt;
  final DateTime updatedAt;
  final String jobTitle;
  final String companyName;
  final String scheduleLabel;
  final String jobLocation;
  final String shiftNotes;
  final String? attachmentUrl;
  final String? attachmentName;
  final DateTime? shiftStartAt;
  final DateTime? shiftEndAt;
  final String payRateLabel;
}
