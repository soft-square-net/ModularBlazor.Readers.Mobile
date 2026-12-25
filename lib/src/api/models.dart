// The Readers API's answers, read by hand (no code generation). Unknown fields are ignored and missing optional ones
// are null, so the service can grow its answers without breaking older apps.

typedef Json = Map<String, dynamic>;

String? _string(Object? value) => value is String && value.isNotEmpty ? value : null;
int? _int(Object? value) => value is int ? value : (value is num ? value.toInt() : null);
List<Json> _objects(Object? value) =>
    value is List ? value.whereType<Map<dynamic, dynamic>>().map((m) => m.cast<String, dynamic>()).toList() : const [];
DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value) : null;

/// Who an author is: from their record, or only the name their posts show.
class Author {
  const Author({required this.name, this.bio, this.photoUrl, this.links = const []});
  final String name;
  final String? bio;
  final String? photoUrl;

  /// Label and web address.
  final List<({String label, Uri url})> links;

  static Author fromJson(Map<String, dynamic> json) => Author(
    name: _string(json['name']) ?? '',
    bio: _string(json['bio']),
    photoUrl: _string(json['photoUrl']),
    links: [
      for (final link in _objects(json['links']))
        if ((_string(link['label']), Uri.tryParse(_string(link['url']) ?? '')) case (final label?, final url?)
            when url.isScheme('https') || url.isScheme('http'))
          (label: label, url: url),
    ],
  );
}

class NamedRef {
  const NamedRef(this.id, this.name);
  final String id;
  final String name;

  static NamedRef? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = _string(json['id']);
    return id == null ? null : NamedRef(id, _string(json['name']) ?? id);
  }
}

/// One rendition of an image (Storage), with its own immutable URL.
class ImageSize {
  const ImageSize(this.width, this.height, this.url);
  final int width;
  final int height;
  final String url;
}

class Media {
  const Media({
    required this.id,
    required this.url,
    this.alt,
    this.width,
    this.height,
    this.role,
    this.sizes = const [],
    this.withdrawn = false,
  });

  final String id;

  /// Empty when [withdrawn].
  final String url;

  /// The newsroom took the file down: no address; a placeholder of its size is shown.
  final bool withdrawn;
  final String? alt;
  final int? width;
  final int? height;
  final String? role;

  /// Smallest first.
  final List<ImageSize> sizes;

  double? get aspectRatio => width != null && height != null && height! > 0 ? width! / height! : null;

  /// The smallest rendition at least [pixels] wide, else the largest, else the file itself.
  String urlFor(double pixels) {
    if (sizes.isEmpty) return url;
    for (final size in sizes) {
      if (size.width >= pixels) return size.url;
    }
    return sizes.last.url;
  }

  static Media? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = _string(json['id']);
    final url = _string(json['url']);
    if (id != null && json['withdrawn'] is Map) {
      return Media(
        id: id,
        url: '',
        width: _int(json['width']),
        height: _int(json['height']),
        role: _string(json['role']),
        withdrawn: true,
      );
    }
    if (id == null || url == null) return null;
    final sizes =
        _objects(json['sizes'])
            .map((s) => (_int(s['width']), _int(s['height']), _string(s['url'])))
            .where((s) => s.$1 != null && s.$2 != null && s.$3 != null)
            .map((s) => ImageSize(s.$1!, s.$2!, s.$3!))
            .toList()
          ..sort((a, b) => a.width.compareTo(b.width));
    return Media(
      id: id,
      url: url,
      alt: _string(json['alt']),
      width: _int(json['width']),
      height: _int(json['height']),
      role: _string(json['role']),
      sizes: sizes,
    );
  }
}

/// One post in a list.
class PostCard {
  const PostCard({
    required this.publicId,
    required this.title,
    required this.permalink,
    required this.publishedAt,
    this.summary,
    this.leadMedia,
    this.section,
    this.kind,
    this.readingMinutes,
    this.archived = false,
    required this.json,
  });

  final String publicId;
  final String title;
  final String? summary;
  final String permalink;
  final Media? leadMedia;
  final DateTime publishedAt;
  final NamedRef? section;
  final String? kind;
  final int? readingMinutes;
  final bool archived;

  /// As the API sent it: kept with a saved post so it shows offline.
  final Json json;

  static PostCard? fromJson(Json json) {
    final id = _string(json['publicId']);
    final title = _string(json['title']);
    final published = _date(json['publishedAt']);
    if (id == null || title == null || published == null) return null;
    return PostCard(
      publicId: id,
      title: title,
      summary: _string(json['summary']),
      permalink: _string(json['permalink']) ?? '/',
      leadMedia: Media.fromJson(json['leadMedia']),
      publishedAt: published,
      section: NamedRef.fromJson(json['section']),
      kind: _string(json['kind']),
      readingMinutes: _int(json['readingMinutes']),
      archived: json['archived'] == true,
      json: json,
    );
  }
}

/// A page of a list; [next] is null on the last page.
class PostPage {
  const PostPage(this.items, this.next);
  final List<PostCard> items;
  final String? next;

  factory PostPage.fromJson(Json json) =>
      PostPage(_objects(json['items']).map(PostCard.fromJson).whereType<PostCard>().toList(), _string(json['next']));
}

class NavEntry {
  const NavEntry(this.kind, this.id, this.name);
  final String kind;
  final String id;
  final String name;
}

class Branding {
  const Branding({this.logoUrl, this.primaryColor, this.accentColor});
  final String? logoUrl;
  final String? primaryColor;
  final String? accentColor;
}

/// The site as the app starts it.
class SiteInfo {
  const SiteInfo({
    required this.name,
    required this.culture,
    required this.defaultCulture,
    required this.cultures,
    this.branding,
    this.navigation = const [],
  });

  final String name;
  final String culture;
  final String defaultCulture;
  final List<String> cultures;
  final Branding? branding;
  final List<NavEntry> navigation;

  factory SiteInfo.fromJson(Json json) {
    final branding = json['branding'];
    return SiteInfo(
      name: _string(json['name']) ?? '',
      culture: _string(json['culture']) ?? 'ar',
      defaultCulture: _string(json['defaultCulture']) ?? 'ar',
      cultures: (json['cultures'] as List?)?.whereType<String>().toList() ?? const ['ar'],
      branding: branding is Map
          ? Branding(
              logoUrl: _string(branding['logoUrl']),
              primaryColor: _string(branding['primaryColor']),
              accentColor: _string(branding['accentColor']),
            )
          : null,
      navigation: _objects(json['navigation'])
          .where((n) => _string(n['kind']) != null && _string(n['id']) != null)
          .map((n) => NavEntry(n['kind'] as String, n['id'] as String, _string(n['name']) ?? n['id'] as String))
          .toList(),
    );
  }
}

class SectionEntry {
  const SectionEntry(this.id, this.name, this.posts, this.inNavigation);
  final String id;
  final String name;
  final int posts;
  final bool inNavigation;

  static List<SectionEntry> listFromJson(Json json) => _objects(json['items'])
      .where((s) => _string(s['id']) != null)
      .map(
        (s) => SectionEntry(
          s['id'] as String,
          _string(s['name']) ?? s['id'] as String,
          _int(s['posts']) ?? 0,
          s['inNavigation'] == true,
        ),
      )
      .toList();
}

/// One post in one culture: what the post screen shows around the body.
class ReaderPost {
  const ReaderPost({
    required this.publicId,
    required this.culture,
    required this.title,
    required this.permalink,
    required this.publishedAt,
    this.summary,
    this.updatedAt,
    this.kind,
    this.section,
    this.authors = const [],
    this.keywords = const [],
    this.media = const [],
    this.languages = const [],
    this.canonical,
    this.readingMinutes,
    this.archived = false,
  });

  final String publicId;
  final String culture;
  final String title;
  final String? summary;
  final String permalink;
  final DateTime publishedAt;
  final DateTime? updatedAt;
  final String? kind;
  final NamedRef? section;
  final List<NamedRef> authors;

  /// Keywords concepts: id (as text) and label; they open topic lists.
  final List<NamedRef> keywords;
  final List<Media> media;
  final List<String> languages;
  final String? canonical;
  final int? readingMinutes;
  final bool archived;

  Media? get lead => media.where((m) => m.role == 'lead').firstOrNull;

  Media? mediaById(String id) => media.where((m) => m.id == id).firstOrNull;

  factory ReaderPost.fromJson(Json json) => ReaderPost(
    publicId: _string(json['publicId']) ?? '',
    culture: _string(json['culture']) ?? 'ar',
    title: _string(json['title']) ?? '',
    summary: _string(json['summary']),
    permalink: _string(json['permalink']) ?? '/',
    publishedAt: _date(json['publishedAt']) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    updatedAt: _date(json['updatedAt']),
    kind: _string(json['kind']),
    section: NamedRef.fromJson(json['section']),
    authors: _objects(json['authors']).map(NamedRef.fromJson).whereType<NamedRef>().toList(),
    keywords: _objects(json['keywords'])
        .where((k) => _int(k['conceptId']) != null)
        .map((k) => NamedRef('${_int(k['conceptId'])}', _string(k['label']) ?? ''))
        .toList(),
    media: _objects(json['media']).map(Media.fromJson).whereType<Media>().toList(),
    languages: (json['languages'] as List?)?.whereType<String>().toList() ?? const [],
    canonical: json['seo'] is Map ? _string((json['seo'] as Map)['canonical']) : null,
    readingMinutes: _int(json['readingMinutes']),
    archived: json['archived'] == true,
  );
}

/// What `/v1/resolve` says about a site path.
sealed class Resolution {
  const Resolution();
}

class ResolvedPost extends Resolution {
  const ResolvedPost(this.publicId, this.culture);
  final String publicId;
  final String culture;
}

class MovedTo extends Resolution {
  const MovedTo(this.path);
  final String path;
}

class GonePost extends Resolution {
  const GonePost();
}

class NotFoundPath extends Resolution {
  const NotFoundPath();
}
