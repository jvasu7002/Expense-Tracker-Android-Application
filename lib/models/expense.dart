class Expense {
  final int? id;
  final String title;
  final double amount;
  final String category;
  final String date;
  final String? notes;

  const Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title.trim(),
      'amount': amount,
      'category': category,
      'date': date,
      'notes': (notes != null && notes!.trim().isNotEmpty)
          ? notes!.trim()
          : null,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      category: map['category'] as String? ?? 'Other',
      date: map['date'] as String? ?? '',
      notes: map['notes'] as String?,
    );
  }

  Expense copyWith({
    int? id,
    String? title,
    double? amount,
    String? category,
    String? date,
    String? notes,
    bool clearNotes = false,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Expense &&
        other.id == id &&
        other.title == title &&
        other.amount == amount &&
        other.category == category &&
        other.date == date &&
        other.notes == notes;
  }

  @override
  int get hashCode => Object.hash(id, title, amount, category, date, notes);

  @override
  String toString() {
    return 'Expense(id: $id, title: $title, amount: $amount, '
        'category: $category, date: $date, notes: $notes)';
  }
}
