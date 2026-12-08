import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/datasources/local/app_database.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'order_local_datasource.dart';

class OrderSqliteLocalDatasource implements OrderLocalDatasource {
  static const String _ordersTable = 'orders';
  static const String _itemsTable = 'order_items';

  final AppDatabase _appDatabase;

  OrderSqliteLocalDatasource(this._appDatabase);

  @override
  Future<List<OrderModel>> getAll() async {
    final db = await _appDatabase.database;
    final orderRows = await db.query(_ordersTable, orderBy: 'rowid');
    final itemRows = await db.query(_itemsTable, orderBy: 'id');

    final itemsByOrder = <String, List<OrderItem>>{};
    for (final row in itemRows) {
      final orderId = row['order_id'] as String;
      itemsByOrder.putIfAbsent(orderId, () => []).add(_itemFromMap(row));
    }

    return orderRows.map((row) {
      final items = itemsByOrder[row['id'] as String] ?? [];
      return _orderFromMap(row, items);
    }).toList();
  }

  @override
  Future<void> add(OrderModel order) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.insert(_ordersTable, _orderToMap(order));
      await _insertItems(txn, order);
    });
  }

  @override
  Future<void> update(OrderModel order) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      final updated = await txn.update(
        _ordersTable,
        _orderToMap(order),
        where: 'id = ?',
        whereArgs: [order.id],
      );
      if (updated == 0) return;

      await txn.delete(
        _itemsTable,
        where: 'order_id = ?',
        whereArgs: [order.id],
      );
      await _insertItems(txn, order);
    });
  }

  @override
  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.delete(_itemsTable, where: 'order_id = ?', whereArgs: [id]);
      await txn.delete(_ordersTable, where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<void> _insertItems(Transaction txn, OrderModel order) async {
    final batch = txn.batch();
    for (final item in order.items) {
      batch.insert(_itemsTable, _itemToMap(order.id, item));
    }
    await batch.commit(noResult: true);
  }

  Map<String, Object?> _orderToMap(OrderModel order) {
    return {
      'id': order.id,
      'client_id': order.client.id,
      'client_name': order.client.name,
      'client_email': order.client.email,
      'client_phone': order.client.phone,
      'date': order.date.toIso8601String(),
    };
  }

  Map<String, Object?> _itemToMap(String orderId, OrderItem item) {
    return {
      'order_id': orderId,
      'product_id': item.product.id,
      'product_name': item.product.name,
      'unit_price': item.product.price,
      'image_url': item.product.imageUrl,
      'category': item.product.category,
      'quantity': item.quantity,
    };
  }

  OrderModel _orderFromMap(Map<String, Object?> map, List<OrderItem> items) {
    return OrderModel(
      id: map['id'] as String,
      client: ClientModel(
        id: map['client_id'] as String,
        name: map['client_name'] as String,
        email: map['client_email'] as String,
        phone: map['client_phone'] as String,
      ),
      items: items,
      date: DateTime.parse(map['date'] as String),
    );
  }

  OrderItem _itemFromMap(Map<String, Object?> map) {
    return OrderItem(
      product: ProductModel(
        id: map['product_id'] as String,
        name: map['product_name'] as String,
        price: (map['unit_price'] as num).toDouble(),
        imageUrl: map['image_url'] as String,
        category: map['category'] as String,
      ),
      quantity: map['quantity'] as int,
    );
  }
}
