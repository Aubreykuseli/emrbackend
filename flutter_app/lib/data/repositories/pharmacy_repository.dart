// ADDED (pharmacy screen build-out): mirrors PrescriptionRepository's shape.
// Online-first, no offline queue — unlike prescriptions/patients, stock
// edits aren't something pharmacy staff need to make while disconnected,
// so this stays a plain CRUD repository over ApiClient.
import 'package:mustteach_emr/data/models/stock_item_model.dart';

abstract class PharmacyRepository {
  Future<StockItemSearchResult> searchStockItems({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'item_name',
    String orderDir = 'asc',
    String? locationId,
    String? itemType,
    bool? lowStock,
    bool? expired,
  });

  Future<StockItemModel> getStockItem(String itemId);

  Future<StockItemModel> createStockItem({
    String? locationId,
    String? drugId,
    required String itemName,
    String itemType = 'drug',
    String? batchNo,
    String? expiryDate,
    num quantityInStock = 0,
    num? reorderLevel,
    String? unit,
    num? unitCost,
    String? supplier,
    String? receivedDate,
  });

  Future<StockItemModel> updateStockItem(
    String itemId, {
    String? locationId,
    String? drugId,
    String? itemName,
    String? itemType,
    String? batchNo,
    String? expiryDate,
    num? quantityInStock,
    num? reorderLevel,
    String? unit,
    num? unitCost,
    String? supplier,
    String? receivedDate,
  });

  Future<void> deleteStockItem(String itemId);

  Future<List<StockLocationModel>> listStockLocations();
}
