import 'models.dart';

// The answers of `POST /v1/search` and `GET /v1/search/suggest`.

String? _string(Object? value) => value is String && value.isNotEmpty ? value : null;
int _int(Object? value) => value is num ? value.toInt() : 0;
List<Json> _objects(Object? value) =>
    value is List ? value.whereType<Map<dynamic, dynamic>>().map((m) => m.cast<String, dynamic>()).toList() : const [];

/// Which posts a search looks at.
enum SearchScope {
  all,
  current,
  archive;

  String get wire => name;
}

/// What the reader asked: the words and the filters chosen from the facets.
class SearchQuery {
  const SearchQuery(this.q, {this.scope = SearchScope.all, this.section, this.kind, this.year, this.topic});
  final String q;
  final SearchScope scope;
  final String? section;
  final String? kind;
  final int? year;
  final int? topic;

  SearchQuery withScope(SearchScope value) =>
      SearchQuery(q, scope: value, section: section, kind: kind, year: year, topic: topic);

  /// Null clears the filter.
  SearchQuery withSection(String? value) =>
      SearchQuery(q, scope: scope, section: value, kind: kind, year: year, topic: topic);

  /// Null clears the filter.
  SearchQuery withYear(int? value) =>
      SearchQuery(q, scope: scope, section: section, kind: kind, year: value, topic: topic);

  Map<String, Object?> toJson(String culture, {String? cursor, int take = 20}) => {
    'q': q,
    'culture': culture,
    'scope': scope.wire,
    'section': ?section,
    'kind': ?kind,
    'year': ?year,
    'topic': ?topic,
    'take': take,
    'cursor': ?cursor,
  };

  @override
  bool operator ==(Object other) =>
      other is SearchQuery &&
      other.q == q &&
      other.scope == scope &&
      other.section == section &&
      other.kind == kind &&
      other.year == year &&
      other.topic == topic;

  @override
  int get hashCode => Object.hash(q, scope, section, kind, year, topic);
}

/// A piece of a title or snippet; [hit] when it matched the query.
class Run {
  const Run(this.text, this.hit);
  final String text;
  final bool hit;

  static List<Run> listFromJson(Object? json) =>
      _objects(json).where((r) => r['text'] is String).map((r) => Run(r['text'] as String, r['hit'] == true)).toList();
}

class SearchHit {
  const SearchHit(this.post, this.title, this.snippet);
  final PostCard post;
  final List<Run> title;
  final List<Run> snippet;
}

class Facet {
  const Facet(this.id, this.name, this.count);
  final String id;
  final String name;
  final int count;

  static List<Facet> listFromJson(Object? json) =>
      _objects(json)
          .where((f) => _string(f['id']) != null)
          .map((f) => Facet(f['id'] as String, _string(f['name']) ?? f['id'] as String, _int(f['count'])))
          .toList();
}

class SearchFacets {
  const SearchFacets({
    this.sections = const [],
    this.kinds = const [],
    this.topics = const [],
    this.years = const [],
    this.current = 0,
    this.archive = 0,
  });
  final List<Facet> sections;
  final List<Facet> kinds;
  final List<Facet> topics;
  final List<Facet> years;
  final int current;
  final int archive;

  static SearchFacets? fromJson(Object? json) => json is Map
      ? SearchFacets(
          sections: Facet.listFromJson(json['sections']),
          kinds: Facet.listFromJson(json['kinds']),
          topics: Facet.listFromJson(json['topics']),
          years: Facet.listFromJson(json['years']),
          current: _int(json['current']),
          archive: _int(json['archive']),
        )
      : null;
}

/// A concept the query names (a topic the reader may open).
class Topic {
  const Topic(this.id, this.label);
  final int id;
  final String label;

  static List<Topic> listFromJson(Object? json) =>
      _objects(json)
          .where((t) => t['id'] is num && _string(t['label']) != null)
          .map((t) => Topic((t['id'] as num).toInt(), t['label'] as String))
          .toList();
}

class SearchPage {
  const SearchPage({
    required this.total,
    required this.fuzzy,
    required this.items,
    this.next,
    this.topics = const [],
    this.facets,
  });
  final int total;

  /// Few posts matched exactly, so similar words matched too.
  final bool fuzzy;
  final List<SearchHit> items;
  final String? next;
  final List<Topic> topics;

  /// First page only.
  final SearchFacets? facets;

  factory SearchPage.fromJson(Json json) => SearchPage(
    total: _int(json['total']),
    fuzzy: json['fuzzy'] == true,
    next: _string(json['next']),
    topics: Topic.listFromJson(json['topics']),
    facets: SearchFacets.fromJson(json['facets']),
    items: _objects(json['items'])
        .map((i) {
          final post = i['post'] is Map ? PostCard.fromJson((i['post'] as Map).cast<String, dynamic>()) : null;
          if (post == null) return null;
          final title = Run.listFromJson(i['title']);
          return SearchHit(post, title.isEmpty ? [Run(post.title, false)] : title, Run.listFromJson(i['snippet']));
        })
        .whereType<SearchHit>()
        .toList(),
  );
}

class SuggestedPost {
  const SuggestedPost(this.publicId, this.title);
  final String publicId;
  final String title;
}

class Suggestions {
  const Suggestions(this.topics, this.posts);
  final List<Topic> topics;
  final List<SuggestedPost> posts;

  static const empty = Suggestions([], []);

  factory Suggestions.fromJson(Json json) => Suggestions(
    Topic.listFromJson(json['topics']),
    _objects(json['posts'])
        .where((p) => _string(p['publicId']) != null && _string(p['title']) != null)
        .map((p) => SuggestedPost(p['publicId'] as String, p['title'] as String))
        .toList(),
  );
}
