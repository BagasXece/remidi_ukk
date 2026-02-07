class ReportSummary {
  final int total;
  final int completed;
  final int pending;
  final int approved;
  final int rejected;
  final int lateReturns;
  final double totalFines;
  final int activeLoans;

  const ReportSummary({
    required this.total,
    required this.completed,
    required this.pending,
    required this.approved,
    required this.rejected,
    required this.lateReturns,
    required this.totalFines,
    required this.activeLoans,
  });

  factory ReportSummary.fromJson(Map<String, dynamic> json) {
    return ReportSummary(
      total: json['total'] ?? 0,
      completed: json['completed'] ?? 0,
      pending: json['pending'] ?? 0,
      approved: json['approved'] ?? 0,
      rejected: json['rejected'] ?? 0,
      lateReturns: json['late_returns'] ?? 0,
      totalFines: (json['total_fines'] ?? 0).toDouble(),
      activeLoans: json['active_loans'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'completed': completed,
      'pending': pending,
      'approved': approved,
      'rejected': rejected,
      'late_returns': lateReturns,
      'total_fines': totalFines,
      'active_loans': activeLoans,
    };
  }
}