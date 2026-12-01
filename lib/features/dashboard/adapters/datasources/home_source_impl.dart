import 'package:dompetqu/features/assets/core/model/asset.dart' as domain;
import 'package:dompetqu/features/assets/core/model/asset_mutation.dart'
    as domain;
import 'package:dompetqu/features/contacts/core/model/contact.dart' as domain;
import 'package:dompetqu/features/contacts/core/model/contact_page.dart'
    as domain;
import 'package:dompetqu/features/dashboard/adapters/datasources/home_datasources.dart';
import 'package:dompetqu/features/dashboard/core/sources/home_source.dart';
import 'package:dompetqu/features/inventory/core/model/product.dart' as domain;
import 'package:dompetqu/features/statistics/core/model/statistics.dart'
    as domain;
import 'package:dompetqu/features/transactions/core/model/transaction.dart'
    as domain;
import 'package:dompetqu/features/transactions/core/model/transaction_page.dart'
    as domain;

class HomeSourceImpl implements HomeSource {
  const HomeSourceImpl(
    this._assets,
    this._contacts,
    this._inventory,
    this._statistics,
    this._transactions,
  );

  final AssetsDataSource _assets;
  final ContactsDataSource _contacts;
  final InventoryDataSource _inventory;
  final StatisticsDataSource _statistics;
  final TransactionsDataSource _transactions;

  @override
  Future<List<domain.Asset>> assets() => _assets.assets();

  @override
  Future<domain.Asset> createAsset({
    required String name,
    required String type,
    required String balance,
  }) => _assets.create(name: name, type: type, balance: balance);

  @override
  Future<domain.Asset> updateAsset(
    String id, {
    String? name,
    String? type,
    String? balance,
  }) => _assets.update(id, name: name, type: type, balance: balance);

  @override
  Future<bool> deleteAsset(String name) => _assets.delete(name);

  @override
  Future<domain.Asset> addBalance(String assetId, String amount) =>
      _assets.addBalance(assetId, amount);

  @override
  Future<({domain.Asset from, domain.Asset to})> swapBalance(
    String fromAssetId,
    String toAssetId,
    String amount,
  ) => _assets.swapBalance(fromAssetId, toAssetId, amount);

  @override
  Future<List<domain.AssetMutation>> assetMutations(String assetId) =>
      _assets.assetMutations(assetId);

  @override
  Future<List<domain.Contact>> contacts() => _contacts.contacts();

  @override
  Future<domain.ContactPage> contactsPage({
    int? first,
    String? after,
    int? last,
    String? before,
  }) => _contacts.contactsPage(
    first: first,
    after: after,
    last: last,
    before: before,
  );

  @override
  Future<domain.Contact> createContact({
    required String name,
    String? email,
    String? phone,
    List<String>? phones,
    String? group,
  }) => _contacts.create(
    name: name,
    email: email,
    phone: phone,
    phones: phones,
    group: group,
  );

  @override
  Future<domain.Contact> updateContact(
    String id, {
    String? name,
    String? email,
    String? phone,
    List<String>? phones,
  }) => _contacts.update(
    id,
    name: name,
    email: email,
    phone: phone,
    phones: phones,
  );

  @override
  Future<bool> deleteContact(String id) => _contacts.delete(id);

  @override
  Future<List<domain.Product>> products() => _inventory.products();

  @override
  Future<domain.Product> createProduct({
    required String name,
    String? description,
    required num price,
    num? capital,
    int stock = 0,
    bool trackStock = false,
  }) => _inventory.create(
    name: name,
    description: description,
    price: price,
    capital: capital,
    stock: stock,
    trackStock: trackStock,
  );

  @override
  Future<domain.Product> updateProduct(
    String id, {
    String? name,
    String? description,
    num? price,
    num? capital,
    int? stock,
    bool? trackStock,
  }) => _inventory.update(
    id,
    name: name,
    description: description,
    price: price,
    capital: capital,
    stock: stock,
    trackStock: trackStock,
  );

  @override
  Future<bool> deleteProduct(String id) => _inventory.delete(id);

  @override
  Future<domain.Statistics> statistics() => _statistics.statistics();

  @override
  Future<List<domain.Transaction>> transactions() =>
      _transactions.transactions();

  @override
  Future<domain.TransactionPage> transactionsPage({
    int? first,
    String? after,
    int? last,
    String? before,
  }) => _transactions.transactionsPage(
    first: first,
    after: after,
    last: last,
    before: before,
  );

  @override
  Future<domain.Transaction> updatePaymentStatus(
    String id, {
    required String paymentStatus,
    String? customerId,
  }) => _transactions.updatePaymentStatus(
    id,
    paymentStatus: paymentStatus,
    customerId: customerId,
  );
}
