import 'package:freezed_annotation/freezed_annotation.dart';

import 'contact.dart';

part 'generated/contact_page.freezed.dart';

/// Satu halaman kontak — padanan `ContactPage`
/// (`contact-page.model.ts`) yang diekspos sebagai `ContactConnection` lewat
/// query `contactConnection`.
@freezed
abstract class ContactPage with _$ContactPage {
  const factory ContactPage({
    @Default([]) List<Contact> items,
    @Default(false) bool hasNextPage,
    String? nextCursor,
  }) = _ContactPage;

  const ContactPage._();

  factory ContactPage.fromJson(Map<String, dynamic> json) {
    final rawEdges = json['edges'];
    if (rawEdges is! List) {
      throw const FormatException('ContactPage: `edges` harus berupa list');
    }
    final rawPageInfo = json['pageInfo'];
    if (rawPageInfo is! Map<String, dynamic>) {
      throw const FormatException('ContactPage: `pageInfo` wajib diisi');
    }
    final edges = rawEdges
        .map((e) => ContactEdge.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    final pageInfo = ContactPageInfo.fromJson(rawPageInfo);
    return ContactPage(
      items: edges.map((e) => e.node).toList(growable: false),
      hasNextPage: pageInfo.hasNextPage,
      nextCursor: pageInfo.endCursor,
    );
  }

  bool get isEmpty => items.isEmpty;
}

/// Navigasi halaman — padanan `PageInfo` di schema GraphQL.
class ContactPageInfo {
  const ContactPageInfo({
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.startCursor,
    this.endCursor,
  });

  final bool hasNextPage;
  final bool hasPreviousPage;
  final String? startCursor;
  final String? endCursor;

  factory ContactPageInfo.fromJson(Map<String, dynamic> json) {
    return ContactPageInfo(
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPreviousPage: json['hasPreviousPage'] as bool? ?? false,
      startCursor: json['startCursor']?.toString(),
      endCursor: json['endCursor']?.toString(),
    );
  }
}

/// Satu baris halaman beserta cursor opaque-nya — padanan `ContactEdge`.
class ContactEdge {
  const ContactEdge({required this.cursor, required this.node});

  final String cursor;
  final Contact node;

  factory ContactEdge.fromJson(Map<String, dynamic> json) {
    final node = json['node'];
    if (node is! Map<String, dynamic>) {
      throw const FormatException('ContactEdge: `node` wajib diisi');
    }
    return ContactEdge(
      cursor: json['cursor']?.toString() ?? '',
      node: Contact.fromJson(node),
    );
  }
}
