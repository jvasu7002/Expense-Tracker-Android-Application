class MonthlySalary {
  final int? id;
  final String monthYear; // Format: yyyy-MM
  final double amount;
  final String updatedAt; // ISO-8601 timestamp

  const MonthlySalary({
    this.id,
    required this.monthYear,
    required this.amount,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'month_year': monthYear,
      'amount': amount,
      'updated_at': updatedAt,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory MonthlySalary.fromMap(Map<String, dynamic> map) {
    return MonthlySalary(
      id: map['id'] as int?,
      monthYear: map['month_year'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      updatedAt: map['updated_at'] as String? ?? '',
    );
  }

  MonthlySalary copyWith({
    int? id,
    String? monthYear,
    double? amount,
    String? updatedAt,
  }) {
    return MonthlySalary(
      id: id ?? this.id,
      monthYear: monthYear ?? this.monthYear,
      amount: amount ?? this.amount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MonthlySalary &&
        other.id == id &&
        other.monthYear == monthYear &&
        other.amount == amount &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(id, monthYear, amount, updatedAt);

  @override
  String toString() {
    return 'MonthlySalary(id: $id, monthYear: $monthYear, '
        'amount: $amount, updatedAt: $updatedAt)';
  }
}
