import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:dompetqu/utils/isolate_utils.dart';

import 'transaction.dart';

part 'generated/transaction_page.freezed.dart';

/// Satu halaman transaksi dengan bentuk publik yang dipakai store.
@freezed
abstract class TransactionPage with _$TransactionPage {
  const factory TransactionPage({
    required List<Transaction> items,
    required bool hasNextPage,
    required String? nextCursor,
  }) = _TransactionPage;

  const TransactionPage._();

  factory TransactionPage.fromJson(Map<String, dynamic> json) {
    final edges = _parseEdges(_readEdges(json));
    final pageInfo = _readPageInfo(json);
    return TransactionPage(
      items: edges.map((edge) => edge.node).toList(growable: false),
      hasNextPage: pageInfo.hasNextPage,
      nextCursor: pageInfo.endCursor,
    );
  }

  /// Memindahkan decode daftar edge berukuran besar ke isolate terpisah.
  static Future<TransactionPage> fromJsonAsync(
    Map<String, dynamic> json,
  ) async {
    final edges = await _parseEdgesInIsolate(_readEdges(json));
    final pageInfo = _readPageInfo(json);
    return TransactionPage(
      items: edges.map((edge) => edge.node).toList(growable: false),
      hasNextPage: pageInfo.hasNextPage,
      nextCursor: pageInfo.endCursor,
    );
  }

  static List<dynamic> _readEdges(Map<String, dynamic> json) {
    final rawEdges = json['edges'];
    if (rawEdges is! List) {
      throw const FormatException('TransactionPage: `edges` harus berupa list');
    }
    return rawEdges;
  }

  static TransactionPageInfo _readPageInfo(Map<String, dynamic> json) {
    final rawPageInfo = json['pageInfo'];
    if (rawPageInfo is! Map<String, dynamic>) {
      throw const FormatException('TransactionPage: `pageInfo` wajib diisi');
    }
    return TransactionPageInfo.fromJson(rawPageInfo);
  }

  static List<TransactionEdge> _parseEdges(List<dynamic> rawEdges) {
    return rawEdges
        .map((edge) => TransactionEdge.fromJson(edge as Map<String, dynamic>))
        .toList(growable: false);
  }

  static Future<List<TransactionEdge>> _parseEdgesInIsolate(
    List<dynamic> rawEdges,
  ) async {
    final parsed = await compute(parseTransactionPageJson, rawEdges);
    return _parseEdges(parsed as List<dynamic>);
  }
}

/// Navigasi halaman dari koneksi GraphQL.
class TransactionPageInfo {
  const TransactionPageInfo({
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.startCursor,
    this.endCursor,
  });

  final bool hasNextPage;
  final bool hasPreviousPage;
  final String? startCursor;
  final String? endCursor;

  factory TransactionPageInfo.fromJson(Map<String, dynamic> json) =>
      TransactionPageInfo(
        hasNextPage: json['hasNextPage'] as bool? ?? false,
        hasPreviousPage: json['hasPreviousPage'] as bool? ?? false,
        startCursor: json['startCursor']?.toString(),
        endCursor: json['endCursor']?.toString(),
      );
}

/// Edge sementara untuk mengubah koneksi GraphQL menjadi bentuk domain.
class TransactionEdge {
  const TransactionEdge({required this.cursor, required this.node});

  final String cursor;
  final Transaction node;

  factory TransactionEdge.fromJson(Map<String, dynamic> json) {
    final node = json['node'];
    if (node is! Map<String, dynamic>) {
      throw const FormatException('TransactionEdge: `node` wajib diisi');
    }
    return TransactionEdge(
      cursor: json['cursor']?.toString() ?? '',
      node: Transaction.fromJson(node),
    );
  }
}
