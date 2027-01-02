import 'dart:convert';

class NexusEntry {
  final String id;
  final String title;
  final String notes;
  final String status; // 'active' | 'pending' | 'done'
  final int progress; // 0..100
  final DateTime updatedAt;

  const NexusEntry({
    required this.id,
    required this.title,
    required this.notes,
    required this.status,
    required this.progress,
    required this.updatedAt,
  });

  NexusEntry copyWith({
    String? title,
    String? notes,
    String? status,
    int? progress,
    DateTime? updatedAt,
  }) {
    return NexusEntry(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'status': status,
      'progress': progress,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NexusEntry.fromMap(Map<String, dynamic> map) {
    return NexusEntry(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      status: map['status'] as String? ?? 'active',
      progress: (map['progress'] as num?)?.toInt().clamp(0, 100) ?? 0,
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static String encodeList(List<NexusEntry> items) {
    return jsonEncode(items.map((e) => e.toMap()).toList());
  }

  static List<NexusEntry> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    final result = <NexusEntry>[];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        result.add(NexusEntry.fromMap(item));
      } else if (item is Map) {
        result.add(NexusEntry.fromMap(Map<String, dynamic>.from(item)));
      }
    }
    return result;
  }
}
