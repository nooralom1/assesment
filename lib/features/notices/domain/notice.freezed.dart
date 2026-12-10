// Bootstrap companion, checked in to allow launch before running codegen.
// Replace with canonical Freezed output using dart run build_runner build.
// ignore_for_file: type=lint
part of 'notice.dart';

mixin _$Notice {
  String get id => throw UnsupportedError('Notice factory implementation required');
  String get category => throw UnsupportedError('Notice factory implementation required');
  String get titleEn => throw UnsupportedError('Notice factory implementation required');
  String get titleBn => throw UnsupportedError('Notice factory implementation required');
  String get bodyEn => throw UnsupportedError('Notice factory implementation required');
  String get bodyBn => throw UnsupportedError('Notice factory implementation required');
  String get publishedAt => throw UnsupportedError('Notice factory implementation required');
  bool get isRead => throw UnsupportedError('Notice factory implementation required');

  Notice copyWith({
    String? id,
    String? category,
    String? titleEn,
    String? titleBn,
    String? bodyEn,
    String? bodyBn,
    String? publishedAt,
    bool? isRead,
  }) => throw UnsupportedError('Notice factory implementation required');
}

final class _Notice implements Notice {
  const _Notice({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
  });

  @override
  final String id;
  @override
  final String category;
  @override
  final String titleEn;
  @override
  final String titleBn;
  @override
  final String bodyEn;
  @override
  final String bodyBn;
  @override
  final String publishedAt;
  @override
  final bool isRead;

  @override
  Notice copyWith({
    String? id,
    String? category,
    String? titleEn,
    String? titleBn,
    String? bodyEn,
    String? bodyBn,
    String? publishedAt,
    bool? isRead,
  }) => _Notice(
    id: id ?? this.id,
    category: category ?? this.category,
    titleEn: titleEn ?? this.titleEn,
    titleBn: titleBn ?? this.titleBn,
    bodyEn: bodyEn ?? this.bodyEn,
    bodyBn: bodyBn ?? this.bodyBn,
    publishedAt: publishedAt ?? this.publishedAt,
    isRead: isRead ?? this.isRead,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _Notice &&
      other.id == id &&
      other.category == category &&
      other.titleEn == titleEn &&
      other.titleBn == titleBn &&
      other.bodyEn == bodyEn &&
      other.bodyBn == bodyBn &&
      other.publishedAt == publishedAt &&
      other.isRead == isRead;

  @override
  int get hashCode => Object.hash(id, category, titleEn, titleBn, bodyEn, bodyBn, publishedAt, isRead);

  @override
  String toString() => 'Notice(id: $id, category: $category, titleEn: $titleEn, titleBn: $titleBn, bodyEn: $bodyEn, bodyBn: $bodyBn, publishedAt: $publishedAt, isRead: $isRead)';
}
