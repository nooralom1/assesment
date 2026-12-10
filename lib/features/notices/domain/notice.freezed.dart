// ignore_for_file: avoid_init_to_null, use_super_parameters, no_leading_underscores_for_local_identifiers

part of 'notice.dart';

T _$identity<T>(T value) => value;
final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$Notice {
  String get id => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  String get titleEn => throw _privateConstructorUsedError;
  String get titleBn => throw _privateConstructorUsedError;
  String get bodyEn => throw _privateConstructorUsedError;
  String get bodyBn => throw _privateConstructorUsedError;
  String get publishedAt => throw _privateConstructorUsedError;
  bool get isRead => throw _privateConstructorUsedError;
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NoticeCopyWith<Notice> get copyWith => throw _privateConstructorUsedError;
}

abstract class $NoticeCopyWith<$Res> {
  factory $NoticeCopyWith(Notice value, $Res Function(Notice) then) =
      _$NoticeCopyWithImpl<$Res, Notice>;
  @useResult
  $Res call({
    String id,
    String category,
    String titleEn,
    String titleBn,
    String bodyEn,
    String bodyBn,
    String publishedAt,
    bool isRead,
  });
}

class _$NoticeCopyWithImpl<$Res, $Val extends Notice>
    implements $NoticeCopyWith<$Res> {
  _$NoticeCopyWithImpl(this._value, this._then);
  final $Val _value;
  final $Res Function($Val) _then;
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? category = null,
    Object? titleEn = null,
    Object? titleBn = null,
    Object? bodyEn = null,
    Object? bodyBn = null,
    Object? publishedAt = null,
    Object? isRead = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            category: null == category ? _value.category : category as String,
            titleEn: null == titleEn ? _value.titleEn : titleEn as String,
            titleBn: null == titleBn ? _value.titleBn : titleBn as String,
            bodyEn: null == bodyEn ? _value.bodyEn : bodyEn as String,
            bodyBn: null == bodyBn ? _value.bodyBn : bodyBn as String,
            publishedAt: null == publishedAt
                ? _value.publishedAt
                : publishedAt as String,
            isRead: null == isRead ? _value.isRead : isRead as bool,
          )
          as $Val,
    );
  }
}

abstract class _$$NoticeImplCopyWith<$Res> implements $NoticeCopyWith<$Res> {
  factory _$$NoticeImplCopyWith(
    _$NoticeImpl value,
    $Res Function(_$NoticeImpl) then,
  ) = __$$NoticeImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String category,
    String titleEn,
    String titleBn,
    String bodyEn,
    String bodyBn,
    String publishedAt,
    bool isRead,
  });
}

class __$$NoticeImplCopyWithImpl<$Res>
    extends _$NoticeCopyWithImpl<$Res, _$NoticeImpl>
    implements _$$NoticeImplCopyWith<$Res> {
  __$$NoticeImplCopyWithImpl(
    _$NoticeImpl _value,
    $Res Function(_$NoticeImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? category = null,
    Object? titleEn = null,
    Object? titleBn = null,
    Object? bodyEn = null,
    Object? bodyBn = null,
    Object? publishedAt = null,
    Object? isRead = null,
  }) {
    return _then(
      _$NoticeImpl(
        id: null == id ? _value.id : id as String,
        category: null == category ? _value.category : category as String,
        titleEn: null == titleEn ? _value.titleEn : titleEn as String,
        titleBn: null == titleBn ? _value.titleBn : titleBn as String,
        bodyEn: null == bodyEn ? _value.bodyEn : bodyEn as String,
        bodyBn: null == bodyBn ? _value.bodyBn : bodyBn as String,
        publishedAt: null == publishedAt
            ? _value.publishedAt
            : publishedAt as String,
        isRead: null == isRead ? _value.isRead : isRead as bool,
      ),
    );
  }
}

class _$NoticeImpl implements _Notice {
  const _$NoticeImpl({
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
  String toString() {
    return 'Notice(id: $id, category: $category, titleEn: $titleEn, titleBn: $titleBn, bodyEn: $bodyEn, bodyBn: $bodyBn, publishedAt: $publishedAt, isRead: $isRead)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NoticeImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.titleEn, titleEn) || other.titleEn == titleEn) &&
            (identical(other.titleBn, titleBn) || other.titleBn == titleBn) &&
            (identical(other.bodyEn, bodyEn) || other.bodyEn == bodyEn) &&
            (identical(other.bodyBn, bodyBn) || other.bodyBn == bodyBn) &&
            (identical(other.publishedAt, publishedAt) ||
                other.publishedAt == publishedAt) &&
            (identical(other.isRead, isRead) || other.isRead == isRead));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    category,
    titleEn,
    titleBn,
    bodyEn,
    bodyBn,
    publishedAt,
    isRead,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NoticeImplCopyWith<_$NoticeImpl> get copyWith =>
      __$$NoticeImplCopyWithImpl<_$NoticeImpl>(this, _$identity);
}

abstract class _Notice implements Notice {
  const factory _Notice({
    required final String id,
    required final String category,
    required final String titleEn,
    required final String titleBn,
    required final String bodyEn,
    required final String bodyBn,
    required final String publishedAt,
    required final bool isRead,
  }) = _$NoticeImpl;

  @override
  String get id;
  @override
  String get category;
  @override
  String get titleEn;
  @override
  String get titleBn;
  @override
  String get bodyEn;
  @override
  String get bodyBn;
  @override
  String get publishedAt;
  @override
  bool get isRead;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NoticeImplCopyWith<_$NoticeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
