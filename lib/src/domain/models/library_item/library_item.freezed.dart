// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LibraryItem {

 String get id; String get name; ItemKind get kind; int get indexNumber; int? get discNumber; String? get discTitle; String? get discCoverArt; Duration get duration; String? get path; String? get collectionType; String? get playlistItemId; String? get overview; int? get productionYear; DateTime? get originalReleaseDate; DateTime? get dateAdded; List<String> get releaseTypes; String? get albumId; String? get albumName; String? get albumArtist; List<ArtistRef> get albumArtists; List<ArtistRef> get artists; List<String> get genres; ImageRefs get images; bool get hasLyrics; PlaybackUserData get userData; List<AudioSourceInfo> get audioSources; Map<String, String> get externalIds; double? get gain; double? get albumGain; bool get readOnly;/// How much is inside: songs of an album, playlist or genre, albums of an
/// artist or genre. Null when the server doesn't say.
 int? get songCount; int? get albumCount;/// Who made a playlist, and whether others on the server can see it.
 String? get owner; bool? get isPublic;/// Not in the library: streams from Octo, under an Octo ID in [id]. Such
/// an ID must never be sent to the media server.
 bool get octoExternal;/// Artwork of an [octoExternal] item, which the media server has none of.
 String? get externalCoverUrl;/// The browsed album an external item came from, as its catalogue JSON,
/// for "Go to album".
 Map<String, dynamic>? get externalAlbum;
/// Create a copy of LibraryItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryItemCopyWith<LibraryItem> get copyWith => _$LibraryItemCopyWithImpl<LibraryItem>(this as LibraryItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.indexNumber, indexNumber) || other.indexNumber == indexNumber)&&(identical(other.discNumber, discNumber) || other.discNumber == discNumber)&&(identical(other.discTitle, discTitle) || other.discTitle == discTitle)&&(identical(other.discCoverArt, discCoverArt) || other.discCoverArt == discCoverArt)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.path, path) || other.path == path)&&(identical(other.collectionType, collectionType) || other.collectionType == collectionType)&&(identical(other.playlistItemId, playlistItemId) || other.playlistItemId == playlistItemId)&&(identical(other.overview, overview) || other.overview == overview)&&(identical(other.productionYear, productionYear) || other.productionYear == productionYear)&&(identical(other.originalReleaseDate, originalReleaseDate) || other.originalReleaseDate == originalReleaseDate)&&(identical(other.dateAdded, dateAdded) || other.dateAdded == dateAdded)&&const DeepCollectionEquality().equals(other.releaseTypes, releaseTypes)&&(identical(other.albumId, albumId) || other.albumId == albumId)&&(identical(other.albumName, albumName) || other.albumName == albumName)&&(identical(other.albumArtist, albumArtist) || other.albumArtist == albumArtist)&&const DeepCollectionEquality().equals(other.albumArtists, albumArtists)&&const DeepCollectionEquality().equals(other.artists, artists)&&const DeepCollectionEquality().equals(other.genres, genres)&&(identical(other.images, images) || other.images == images)&&(identical(other.hasLyrics, hasLyrics) || other.hasLyrics == hasLyrics)&&(identical(other.userData, userData) || other.userData == userData)&&const DeepCollectionEquality().equals(other.audioSources, audioSources)&&const DeepCollectionEquality().equals(other.externalIds, externalIds)&&(identical(other.gain, gain) || other.gain == gain)&&(identical(other.albumGain, albumGain) || other.albumGain == albumGain)&&(identical(other.readOnly, readOnly) || other.readOnly == readOnly)&&(identical(other.songCount, songCount) || other.songCount == songCount)&&(identical(other.albumCount, albumCount) || other.albumCount == albumCount)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic)&&(identical(other.octoExternal, octoExternal) || other.octoExternal == octoExternal)&&(identical(other.externalCoverUrl, externalCoverUrl) || other.externalCoverUrl == externalCoverUrl)&&const DeepCollectionEquality().equals(other.externalAlbum, externalAlbum));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,name,kind,indexNumber,discNumber,discTitle,discCoverArt,duration,path,collectionType,playlistItemId,overview,productionYear,originalReleaseDate,dateAdded,const DeepCollectionEquality().hash(releaseTypes),albumId,albumName,albumArtist,const DeepCollectionEquality().hash(albumArtists),const DeepCollectionEquality().hash(artists),const DeepCollectionEquality().hash(genres),images,hasLyrics,userData,const DeepCollectionEquality().hash(audioSources),const DeepCollectionEquality().hash(externalIds),gain,albumGain,readOnly,songCount,albumCount,owner,isPublic,octoExternal,externalCoverUrl,const DeepCollectionEquality().hash(externalAlbum)]);

@override
String toString() {
  return 'LibraryItem(id: $id, name: $name, kind: $kind, indexNumber: $indexNumber, discNumber: $discNumber, discTitle: $discTitle, discCoverArt: $discCoverArt, duration: $duration, path: $path, collectionType: $collectionType, playlistItemId: $playlistItemId, overview: $overview, productionYear: $productionYear, originalReleaseDate: $originalReleaseDate, dateAdded: $dateAdded, releaseTypes: $releaseTypes, albumId: $albumId, albumName: $albumName, albumArtist: $albumArtist, albumArtists: $albumArtists, artists: $artists, genres: $genres, images: $images, hasLyrics: $hasLyrics, userData: $userData, audioSources: $audioSources, externalIds: $externalIds, gain: $gain, albumGain: $albumGain, readOnly: $readOnly, songCount: $songCount, albumCount: $albumCount, owner: $owner, isPublic: $isPublic, octoExternal: $octoExternal, externalCoverUrl: $externalCoverUrl, externalAlbum: $externalAlbum)';
}


}

/// @nodoc
abstract mixin class $LibraryItemCopyWith<$Res>  {
  factory $LibraryItemCopyWith(LibraryItem value, $Res Function(LibraryItem) _then) = _$LibraryItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, ItemKind kind, int indexNumber, int? discNumber, String? discTitle, String? discCoverArt, Duration duration, String? path, String? collectionType, String? playlistItemId, String? overview, int? productionYear, DateTime? originalReleaseDate, DateTime? dateAdded, List<String> releaseTypes, String? albumId, String? albumName, String? albumArtist, List<ArtistRef> albumArtists, List<ArtistRef> artists, List<String> genres, ImageRefs images, bool hasLyrics, PlaybackUserData userData, List<AudioSourceInfo> audioSources, Map<String, String> externalIds, double? gain, double? albumGain, bool readOnly, int? songCount, int? albumCount, String? owner, bool? isPublic, bool octoExternal, String? externalCoverUrl, Map<String, dynamic>? externalAlbum
});


$ImageRefsCopyWith<$Res> get images;$PlaybackUserDataCopyWith<$Res> get userData;

}
/// @nodoc
class _$LibraryItemCopyWithImpl<$Res>
    implements $LibraryItemCopyWith<$Res> {
  _$LibraryItemCopyWithImpl(this._self, this._then);

  final LibraryItem _self;
  final $Res Function(LibraryItem) _then;

/// Create a copy of LibraryItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? indexNumber = null,Object? discNumber = freezed,Object? discTitle = freezed,Object? discCoverArt = freezed,Object? duration = null,Object? path = freezed,Object? collectionType = freezed,Object? playlistItemId = freezed,Object? overview = freezed,Object? productionYear = freezed,Object? originalReleaseDate = freezed,Object? dateAdded = freezed,Object? releaseTypes = null,Object? albumId = freezed,Object? albumName = freezed,Object? albumArtist = freezed,Object? albumArtists = null,Object? artists = null,Object? genres = null,Object? images = null,Object? hasLyrics = null,Object? userData = null,Object? audioSources = null,Object? externalIds = null,Object? gain = freezed,Object? albumGain = freezed,Object? readOnly = null,Object? songCount = freezed,Object? albumCount = freezed,Object? owner = freezed,Object? isPublic = freezed,Object? octoExternal = null,Object? externalCoverUrl = freezed,Object? externalAlbum = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ItemKind,indexNumber: null == indexNumber ? _self.indexNumber : indexNumber // ignore: cast_nullable_to_non_nullable
as int,discNumber: freezed == discNumber ? _self.discNumber : discNumber // ignore: cast_nullable_to_non_nullable
as int?,discTitle: freezed == discTitle ? _self.discTitle : discTitle // ignore: cast_nullable_to_non_nullable
as String?,discCoverArt: freezed == discCoverArt ? _self.discCoverArt : discCoverArt // ignore: cast_nullable_to_non_nullable
as String?,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,collectionType: freezed == collectionType ? _self.collectionType : collectionType // ignore: cast_nullable_to_non_nullable
as String?,playlistItemId: freezed == playlistItemId ? _self.playlistItemId : playlistItemId // ignore: cast_nullable_to_non_nullable
as String?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,productionYear: freezed == productionYear ? _self.productionYear : productionYear // ignore: cast_nullable_to_non_nullable
as int?,originalReleaseDate: freezed == originalReleaseDate ? _self.originalReleaseDate : originalReleaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,dateAdded: freezed == dateAdded ? _self.dateAdded : dateAdded // ignore: cast_nullable_to_non_nullable
as DateTime?,releaseTypes: null == releaseTypes ? _self.releaseTypes : releaseTypes // ignore: cast_nullable_to_non_nullable
as List<String>,albumId: freezed == albumId ? _self.albumId : albumId // ignore: cast_nullable_to_non_nullable
as String?,albumName: freezed == albumName ? _self.albumName : albumName // ignore: cast_nullable_to_non_nullable
as String?,albumArtist: freezed == albumArtist ? _self.albumArtist : albumArtist // ignore: cast_nullable_to_non_nullable
as String?,albumArtists: null == albumArtists ? _self.albumArtists : albumArtists // ignore: cast_nullable_to_non_nullable
as List<ArtistRef>,artists: null == artists ? _self.artists : artists // ignore: cast_nullable_to_non_nullable
as List<ArtistRef>,genres: null == genres ? _self.genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as ImageRefs,hasLyrics: null == hasLyrics ? _self.hasLyrics : hasLyrics // ignore: cast_nullable_to_non_nullable
as bool,userData: null == userData ? _self.userData : userData // ignore: cast_nullable_to_non_nullable
as PlaybackUserData,audioSources: null == audioSources ? _self.audioSources : audioSources // ignore: cast_nullable_to_non_nullable
as List<AudioSourceInfo>,externalIds: null == externalIds ? _self.externalIds : externalIds // ignore: cast_nullable_to_non_nullable
as Map<String, String>,gain: freezed == gain ? _self.gain : gain // ignore: cast_nullable_to_non_nullable
as double?,albumGain: freezed == albumGain ? _self.albumGain : albumGain // ignore: cast_nullable_to_non_nullable
as double?,readOnly: null == readOnly ? _self.readOnly : readOnly // ignore: cast_nullable_to_non_nullable
as bool,songCount: freezed == songCount ? _self.songCount : songCount // ignore: cast_nullable_to_non_nullable
as int?,albumCount: freezed == albumCount ? _self.albumCount : albumCount // ignore: cast_nullable_to_non_nullable
as int?,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String?,isPublic: freezed == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool?,octoExternal: null == octoExternal ? _self.octoExternal : octoExternal // ignore: cast_nullable_to_non_nullable
as bool,externalCoverUrl: freezed == externalCoverUrl ? _self.externalCoverUrl : externalCoverUrl // ignore: cast_nullable_to_non_nullable
as String?,externalAlbum: freezed == externalAlbum ? _self.externalAlbum : externalAlbum // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}
/// Create a copy of LibraryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageRefsCopyWith<$Res> get images {
  
  return $ImageRefsCopyWith<$Res>(_self.images, (value) {
    return _then(_self.copyWith(images: value));
  });
}/// Create a copy of LibraryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaybackUserDataCopyWith<$Res> get userData {
  
  return $PlaybackUserDataCopyWith<$Res>(_self.userData, (value) {
    return _then(_self.copyWith(userData: value));
  });
}
}


/// Adds pattern-matching-related methods to [LibraryItem].
extension LibraryItemPatterns on LibraryItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryItem value)  $default,){
final _that = this;
switch (_that) {
case _LibraryItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryItem value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  ItemKind kind,  int indexNumber,  int? discNumber,  String? discTitle,  String? discCoverArt,  Duration duration,  String? path,  String? collectionType,  String? playlistItemId,  String? overview,  int? productionYear,  DateTime? originalReleaseDate,  DateTime? dateAdded,  List<String> releaseTypes,  String? albumId,  String? albumName,  String? albumArtist,  List<ArtistRef> albumArtists,  List<ArtistRef> artists,  List<String> genres,  ImageRefs images,  bool hasLyrics,  PlaybackUserData userData,  List<AudioSourceInfo> audioSources,  Map<String, String> externalIds,  double? gain,  double? albumGain,  bool readOnly,  int? songCount,  int? albumCount,  String? owner,  bool? isPublic,  bool octoExternal,  String? externalCoverUrl,  Map<String, dynamic>? externalAlbum)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibraryItem() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.indexNumber,_that.discNumber,_that.discTitle,_that.discCoverArt,_that.duration,_that.path,_that.collectionType,_that.playlistItemId,_that.overview,_that.productionYear,_that.originalReleaseDate,_that.dateAdded,_that.releaseTypes,_that.albumId,_that.albumName,_that.albumArtist,_that.albumArtists,_that.artists,_that.genres,_that.images,_that.hasLyrics,_that.userData,_that.audioSources,_that.externalIds,_that.gain,_that.albumGain,_that.readOnly,_that.songCount,_that.albumCount,_that.owner,_that.isPublic,_that.octoExternal,_that.externalCoverUrl,_that.externalAlbum);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  ItemKind kind,  int indexNumber,  int? discNumber,  String? discTitle,  String? discCoverArt,  Duration duration,  String? path,  String? collectionType,  String? playlistItemId,  String? overview,  int? productionYear,  DateTime? originalReleaseDate,  DateTime? dateAdded,  List<String> releaseTypes,  String? albumId,  String? albumName,  String? albumArtist,  List<ArtistRef> albumArtists,  List<ArtistRef> artists,  List<String> genres,  ImageRefs images,  bool hasLyrics,  PlaybackUserData userData,  List<AudioSourceInfo> audioSources,  Map<String, String> externalIds,  double? gain,  double? albumGain,  bool readOnly,  int? songCount,  int? albumCount,  String? owner,  bool? isPublic,  bool octoExternal,  String? externalCoverUrl,  Map<String, dynamic>? externalAlbum)  $default,) {final _that = this;
switch (_that) {
case _LibraryItem():
return $default(_that.id,_that.name,_that.kind,_that.indexNumber,_that.discNumber,_that.discTitle,_that.discCoverArt,_that.duration,_that.path,_that.collectionType,_that.playlistItemId,_that.overview,_that.productionYear,_that.originalReleaseDate,_that.dateAdded,_that.releaseTypes,_that.albumId,_that.albumName,_that.albumArtist,_that.albumArtists,_that.artists,_that.genres,_that.images,_that.hasLyrics,_that.userData,_that.audioSources,_that.externalIds,_that.gain,_that.albumGain,_that.readOnly,_that.songCount,_that.albumCount,_that.owner,_that.isPublic,_that.octoExternal,_that.externalCoverUrl,_that.externalAlbum);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  ItemKind kind,  int indexNumber,  int? discNumber,  String? discTitle,  String? discCoverArt,  Duration duration,  String? path,  String? collectionType,  String? playlistItemId,  String? overview,  int? productionYear,  DateTime? originalReleaseDate,  DateTime? dateAdded,  List<String> releaseTypes,  String? albumId,  String? albumName,  String? albumArtist,  List<ArtistRef> albumArtists,  List<ArtistRef> artists,  List<String> genres,  ImageRefs images,  bool hasLyrics,  PlaybackUserData userData,  List<AudioSourceInfo> audioSources,  Map<String, String> externalIds,  double? gain,  double? albumGain,  bool readOnly,  int? songCount,  int? albumCount,  String? owner,  bool? isPublic,  bool octoExternal,  String? externalCoverUrl,  Map<String, dynamic>? externalAlbum)?  $default,) {final _that = this;
switch (_that) {
case _LibraryItem() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.indexNumber,_that.discNumber,_that.discTitle,_that.discCoverArt,_that.duration,_that.path,_that.collectionType,_that.playlistItemId,_that.overview,_that.productionYear,_that.originalReleaseDate,_that.dateAdded,_that.releaseTypes,_that.albumId,_that.albumName,_that.albumArtist,_that.albumArtists,_that.artists,_that.genres,_that.images,_that.hasLyrics,_that.userData,_that.audioSources,_that.externalIds,_that.gain,_that.albumGain,_that.readOnly,_that.songCount,_that.albumCount,_that.owner,_that.isPublic,_that.octoExternal,_that.externalCoverUrl,_that.externalAlbum);case _:
  return null;

}
}

}

/// @nodoc


class _LibraryItem extends LibraryItem {
  const _LibraryItem({required this.id, required this.name, required this.kind, this.indexNumber = 0, this.discNumber, this.discTitle, this.discCoverArt, this.duration = Duration.zero, this.path, this.collectionType, this.playlistItemId, this.overview, this.productionYear, this.originalReleaseDate, this.dateAdded, final  List<String> releaseTypes = const [], this.albumId, this.albumName, this.albumArtist, final  List<ArtistRef> albumArtists = const [], final  List<ArtistRef> artists = const [], final  List<String> genres = const [], this.images = const ImageRefs(), this.hasLyrics = false, this.userData = const PlaybackUserData(), final  List<AudioSourceInfo> audioSources = const [], final  Map<String, String> externalIds = const {}, this.gain, this.albumGain, this.readOnly = false, this.songCount, this.albumCount, this.owner, this.isPublic, this.octoExternal = false, this.externalCoverUrl, final  Map<String, dynamic>? externalAlbum}): _releaseTypes = releaseTypes,_albumArtists = albumArtists,_artists = artists,_genres = genres,_audioSources = audioSources,_externalIds = externalIds,_externalAlbum = externalAlbum,super._();
  

@override final  String id;
@override final  String name;
@override final  ItemKind kind;
@override@JsonKey() final  int indexNumber;
@override final  int? discNumber;
@override final  String? discTitle;
@override final  String? discCoverArt;
@override@JsonKey() final  Duration duration;
@override final  String? path;
@override final  String? collectionType;
@override final  String? playlistItemId;
@override final  String? overview;
@override final  int? productionYear;
@override final  DateTime? originalReleaseDate;
@override final  DateTime? dateAdded;
 final  List<String> _releaseTypes;
@override@JsonKey() List<String> get releaseTypes {
  if (_releaseTypes is EqualUnmodifiableListView) return _releaseTypes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_releaseTypes);
}

@override final  String? albumId;
@override final  String? albumName;
@override final  String? albumArtist;
 final  List<ArtistRef> _albumArtists;
@override@JsonKey() List<ArtistRef> get albumArtists {
  if (_albumArtists is EqualUnmodifiableListView) return _albumArtists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_albumArtists);
}

 final  List<ArtistRef> _artists;
@override@JsonKey() List<ArtistRef> get artists {
  if (_artists is EqualUnmodifiableListView) return _artists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_artists);
}

 final  List<String> _genres;
@override@JsonKey() List<String> get genres {
  if (_genres is EqualUnmodifiableListView) return _genres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genres);
}

@override@JsonKey() final  ImageRefs images;
@override@JsonKey() final  bool hasLyrics;
@override@JsonKey() final  PlaybackUserData userData;
 final  List<AudioSourceInfo> _audioSources;
@override@JsonKey() List<AudioSourceInfo> get audioSources {
  if (_audioSources is EqualUnmodifiableListView) return _audioSources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_audioSources);
}

 final  Map<String, String> _externalIds;
@override@JsonKey() Map<String, String> get externalIds {
  if (_externalIds is EqualUnmodifiableMapView) return _externalIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_externalIds);
}

@override final  double? gain;
@override final  double? albumGain;
@override@JsonKey() final  bool readOnly;
/// How much is inside: songs of an album, playlist or genre, albums of an
/// artist or genre. Null when the server doesn't say.
@override final  int? songCount;
@override final  int? albumCount;
/// Who made a playlist, and whether others on the server can see it.
@override final  String? owner;
@override final  bool? isPublic;
/// Not in the library: streams from Octo, under an Octo ID in [id]. Such
/// an ID must never be sent to the media server.
@override@JsonKey() final  bool octoExternal;
/// Artwork of an [octoExternal] item, which the media server has none of.
@override final  String? externalCoverUrl;
/// The browsed album an external item came from, as its catalogue JSON,
/// for "Go to album".
 final  Map<String, dynamic>? _externalAlbum;
/// The browsed album an external item came from, as its catalogue JSON,
/// for "Go to album".
@override Map<String, dynamic>? get externalAlbum {
  final value = _externalAlbum;
  if (value == null) return null;
  if (_externalAlbum is EqualUnmodifiableMapView) return _externalAlbum;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of LibraryItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryItemCopyWith<_LibraryItem> get copyWith => __$LibraryItemCopyWithImpl<_LibraryItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.indexNumber, indexNumber) || other.indexNumber == indexNumber)&&(identical(other.discNumber, discNumber) || other.discNumber == discNumber)&&(identical(other.discTitle, discTitle) || other.discTitle == discTitle)&&(identical(other.discCoverArt, discCoverArt) || other.discCoverArt == discCoverArt)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.path, path) || other.path == path)&&(identical(other.collectionType, collectionType) || other.collectionType == collectionType)&&(identical(other.playlistItemId, playlistItemId) || other.playlistItemId == playlistItemId)&&(identical(other.overview, overview) || other.overview == overview)&&(identical(other.productionYear, productionYear) || other.productionYear == productionYear)&&(identical(other.originalReleaseDate, originalReleaseDate) || other.originalReleaseDate == originalReleaseDate)&&(identical(other.dateAdded, dateAdded) || other.dateAdded == dateAdded)&&const DeepCollectionEquality().equals(other._releaseTypes, _releaseTypes)&&(identical(other.albumId, albumId) || other.albumId == albumId)&&(identical(other.albumName, albumName) || other.albumName == albumName)&&(identical(other.albumArtist, albumArtist) || other.albumArtist == albumArtist)&&const DeepCollectionEquality().equals(other._albumArtists, _albumArtists)&&const DeepCollectionEquality().equals(other._artists, _artists)&&const DeepCollectionEquality().equals(other._genres, _genres)&&(identical(other.images, images) || other.images == images)&&(identical(other.hasLyrics, hasLyrics) || other.hasLyrics == hasLyrics)&&(identical(other.userData, userData) || other.userData == userData)&&const DeepCollectionEquality().equals(other._audioSources, _audioSources)&&const DeepCollectionEquality().equals(other._externalIds, _externalIds)&&(identical(other.gain, gain) || other.gain == gain)&&(identical(other.albumGain, albumGain) || other.albumGain == albumGain)&&(identical(other.readOnly, readOnly) || other.readOnly == readOnly)&&(identical(other.songCount, songCount) || other.songCount == songCount)&&(identical(other.albumCount, albumCount) || other.albumCount == albumCount)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic)&&(identical(other.octoExternal, octoExternal) || other.octoExternal == octoExternal)&&(identical(other.externalCoverUrl, externalCoverUrl) || other.externalCoverUrl == externalCoverUrl)&&const DeepCollectionEquality().equals(other._externalAlbum, _externalAlbum));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,name,kind,indexNumber,discNumber,discTitle,discCoverArt,duration,path,collectionType,playlistItemId,overview,productionYear,originalReleaseDate,dateAdded,const DeepCollectionEquality().hash(_releaseTypes),albumId,albumName,albumArtist,const DeepCollectionEquality().hash(_albumArtists),const DeepCollectionEquality().hash(_artists),const DeepCollectionEquality().hash(_genres),images,hasLyrics,userData,const DeepCollectionEquality().hash(_audioSources),const DeepCollectionEquality().hash(_externalIds),gain,albumGain,readOnly,songCount,albumCount,owner,isPublic,octoExternal,externalCoverUrl,const DeepCollectionEquality().hash(_externalAlbum)]);

@override
String toString() {
  return 'LibraryItem(id: $id, name: $name, kind: $kind, indexNumber: $indexNumber, discNumber: $discNumber, discTitle: $discTitle, discCoverArt: $discCoverArt, duration: $duration, path: $path, collectionType: $collectionType, playlistItemId: $playlistItemId, overview: $overview, productionYear: $productionYear, originalReleaseDate: $originalReleaseDate, dateAdded: $dateAdded, releaseTypes: $releaseTypes, albumId: $albumId, albumName: $albumName, albumArtist: $albumArtist, albumArtists: $albumArtists, artists: $artists, genres: $genres, images: $images, hasLyrics: $hasLyrics, userData: $userData, audioSources: $audioSources, externalIds: $externalIds, gain: $gain, albumGain: $albumGain, readOnly: $readOnly, songCount: $songCount, albumCount: $albumCount, owner: $owner, isPublic: $isPublic, octoExternal: $octoExternal, externalCoverUrl: $externalCoverUrl, externalAlbum: $externalAlbum)';
}


}

/// @nodoc
abstract mixin class _$LibraryItemCopyWith<$Res> implements $LibraryItemCopyWith<$Res> {
  factory _$LibraryItemCopyWith(_LibraryItem value, $Res Function(_LibraryItem) _then) = __$LibraryItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, ItemKind kind, int indexNumber, int? discNumber, String? discTitle, String? discCoverArt, Duration duration, String? path, String? collectionType, String? playlistItemId, String? overview, int? productionYear, DateTime? originalReleaseDate, DateTime? dateAdded, List<String> releaseTypes, String? albumId, String? albumName, String? albumArtist, List<ArtistRef> albumArtists, List<ArtistRef> artists, List<String> genres, ImageRefs images, bool hasLyrics, PlaybackUserData userData, List<AudioSourceInfo> audioSources, Map<String, String> externalIds, double? gain, double? albumGain, bool readOnly, int? songCount, int? albumCount, String? owner, bool? isPublic, bool octoExternal, String? externalCoverUrl, Map<String, dynamic>? externalAlbum
});


@override $ImageRefsCopyWith<$Res> get images;@override $PlaybackUserDataCopyWith<$Res> get userData;

}
/// @nodoc
class __$LibraryItemCopyWithImpl<$Res>
    implements _$LibraryItemCopyWith<$Res> {
  __$LibraryItemCopyWithImpl(this._self, this._then);

  final _LibraryItem _self;
  final $Res Function(_LibraryItem) _then;

/// Create a copy of LibraryItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? indexNumber = null,Object? discNumber = freezed,Object? discTitle = freezed,Object? discCoverArt = freezed,Object? duration = null,Object? path = freezed,Object? collectionType = freezed,Object? playlistItemId = freezed,Object? overview = freezed,Object? productionYear = freezed,Object? originalReleaseDate = freezed,Object? dateAdded = freezed,Object? releaseTypes = null,Object? albumId = freezed,Object? albumName = freezed,Object? albumArtist = freezed,Object? albumArtists = null,Object? artists = null,Object? genres = null,Object? images = null,Object? hasLyrics = null,Object? userData = null,Object? audioSources = null,Object? externalIds = null,Object? gain = freezed,Object? albumGain = freezed,Object? readOnly = null,Object? songCount = freezed,Object? albumCount = freezed,Object? owner = freezed,Object? isPublic = freezed,Object? octoExternal = null,Object? externalCoverUrl = freezed,Object? externalAlbum = freezed,}) {
  return _then(_LibraryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ItemKind,indexNumber: null == indexNumber ? _self.indexNumber : indexNumber // ignore: cast_nullable_to_non_nullable
as int,discNumber: freezed == discNumber ? _self.discNumber : discNumber // ignore: cast_nullable_to_non_nullable
as int?,discTitle: freezed == discTitle ? _self.discTitle : discTitle // ignore: cast_nullable_to_non_nullable
as String?,discCoverArt: freezed == discCoverArt ? _self.discCoverArt : discCoverArt // ignore: cast_nullable_to_non_nullable
as String?,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,collectionType: freezed == collectionType ? _self.collectionType : collectionType // ignore: cast_nullable_to_non_nullable
as String?,playlistItemId: freezed == playlistItemId ? _self.playlistItemId : playlistItemId // ignore: cast_nullable_to_non_nullable
as String?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,productionYear: freezed == productionYear ? _self.productionYear : productionYear // ignore: cast_nullable_to_non_nullable
as int?,originalReleaseDate: freezed == originalReleaseDate ? _self.originalReleaseDate : originalReleaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,dateAdded: freezed == dateAdded ? _self.dateAdded : dateAdded // ignore: cast_nullable_to_non_nullable
as DateTime?,releaseTypes: null == releaseTypes ? _self._releaseTypes : releaseTypes // ignore: cast_nullable_to_non_nullable
as List<String>,albumId: freezed == albumId ? _self.albumId : albumId // ignore: cast_nullable_to_non_nullable
as String?,albumName: freezed == albumName ? _self.albumName : albumName // ignore: cast_nullable_to_non_nullable
as String?,albumArtist: freezed == albumArtist ? _self.albumArtist : albumArtist // ignore: cast_nullable_to_non_nullable
as String?,albumArtists: null == albumArtists ? _self._albumArtists : albumArtists // ignore: cast_nullable_to_non_nullable
as List<ArtistRef>,artists: null == artists ? _self._artists : artists // ignore: cast_nullable_to_non_nullable
as List<ArtistRef>,genres: null == genres ? _self._genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as ImageRefs,hasLyrics: null == hasLyrics ? _self.hasLyrics : hasLyrics // ignore: cast_nullable_to_non_nullable
as bool,userData: null == userData ? _self.userData : userData // ignore: cast_nullable_to_non_nullable
as PlaybackUserData,audioSources: null == audioSources ? _self._audioSources : audioSources // ignore: cast_nullable_to_non_nullable
as List<AudioSourceInfo>,externalIds: null == externalIds ? _self._externalIds : externalIds // ignore: cast_nullable_to_non_nullable
as Map<String, String>,gain: freezed == gain ? _self.gain : gain // ignore: cast_nullable_to_non_nullable
as double?,albumGain: freezed == albumGain ? _self.albumGain : albumGain // ignore: cast_nullable_to_non_nullable
as double?,readOnly: null == readOnly ? _self.readOnly : readOnly // ignore: cast_nullable_to_non_nullable
as bool,songCount: freezed == songCount ? _self.songCount : songCount // ignore: cast_nullable_to_non_nullable
as int?,albumCount: freezed == albumCount ? _self.albumCount : albumCount // ignore: cast_nullable_to_non_nullable
as int?,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String?,isPublic: freezed == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool?,octoExternal: null == octoExternal ? _self.octoExternal : octoExternal // ignore: cast_nullable_to_non_nullable
as bool,externalCoverUrl: freezed == externalCoverUrl ? _self.externalCoverUrl : externalCoverUrl // ignore: cast_nullable_to_non_nullable
as String?,externalAlbum: freezed == externalAlbum ? _self._externalAlbum : externalAlbum // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

/// Create a copy of LibraryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageRefsCopyWith<$Res> get images {
  
  return $ImageRefsCopyWith<$Res>(_self.images, (value) {
    return _then(_self.copyWith(images: value));
  });
}/// Create a copy of LibraryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaybackUserDataCopyWith<$Res> get userData {
  
  return $PlaybackUserDataCopyWith<$Res>(_self.userData, (value) {
    return _then(_self.copyWith(userData: value));
  });
}
}

// dart format on
