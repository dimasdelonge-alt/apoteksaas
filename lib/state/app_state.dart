import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import 'local_store.dart';

class CustomerCategory {
  final String code;
  final String name;
  final String description;

  CustomerCategory({
    required this.code,
    required this.name,
    this.description = '',
  });
}

class ServiceType {
  final String name;
  final String description;
  final String workflow;

  ServiceType({
    required this.name,
    this.description = '',
    this.workflow = '',
  });
}

class QueueType {
  final String name;
  final String description;
  final String prefixCode;

  QueueType({
    required this.name,
    this.description = '',
    this.prefixCode = '',
  });
}

class LabProduct {
  final String name;
  final double sellingPrice;
  final double discount;
  final int quota;
  final String lastUpdated;
  final List<String> testItems;
  final List<String> includedProducts;
  final String notes;

  LabProduct({
    required this.name,
    this.sellingPrice = 0.0,
    this.discount = 0.0,
    this.quota = 0,
    required this.lastUpdated,
    this.testItems = const [],
    this.includedProducts = const [],
    this.notes = '',
  });
}

class ExaminationItem {
  final String code;
  final String name;
  final String referenceType;
  final String referenceValue;
  final String unit;
  final String lastUpdated;

  ExaminationItem({
    required this.code,
    required this.name,
    required this.referenceType,
    required this.referenceValue,
    this.unit = '',
    required this.lastUpdated,
  });
}

class TaxModel {
  final String name;
  final double rate;
  final String description;
  final String notes;

  TaxModel({
    required this.name,
    required this.rate,
    this.description = '',
    this.notes = '',
  });
}

class PurchasePlan {
  final String id;
  final String productName;
  final String sku;
  final String spType;
  final String supplierName;
  final int quantity;
  final double remainingStock;
  final double purchasePrice;
  final String unit;
  final String notes;
  bool isSelected;

  PurchasePlan({
    required this.id,
    required this.productName,
    required this.sku,
    this.spType = 'Tidak ditentukan',
    required this.supplierName,
    required this.quantity,
    required this.remainingStock,
    required this.purchasePrice,
    required this.unit,
    this.notes = '',
    this.isSelected = false,
  });
}

class PurchaseOrderItem {
  final String productName;
  final String sku;
  final double systemStock;
  int quantity;
  final String unit;
  double purchasePrice;
  final String notes;

  PurchaseOrderItem({
    required this.productName,
    required this.sku,
    required this.systemStock,
    required this.quantity,
    required this.unit,
    required this.purchasePrice,
    this.notes = '',
  });

  double get subtotal => quantity * purchasePrice;
}

class PurchaseOrder {
  final String id;
  final String orderDate;
  final String spNumber;
  final String supplierName;
  final List<PurchaseOrderItem> items;
  final String spType;
  final String paymentMethod;
  final String dueDate;
  final String orderer;
  final String notes;
  final String receiptStatus;
  final String status;

  PurchaseOrder({
    required this.id,
    required this.orderDate,
    required this.spNumber,
    required this.supplierName,
    required this.items,
    required this.spType,
    required this.paymentMethod,
    required this.dueDate,
    required this.orderer,
    this.notes = '',
    this.receiptStatus = 'Belum Diterima',
    this.status = 'OPEN',
  });

  double get totalAmount => items.fold(0.0, (sum, item) => sum + item.subtotal);
}

class Product {
  final String code;
  final String name;
  final String category;
  final double sellingPrice;
  int stock;
  final String unit;
  
  // Product detail fields
  final String productType; // Umum, Obat, Alkes, Jasa
  final String factoryName; // Nama Pabrik
  final String barcode;
  final String taxType; // PPN, Non PPN
  final double purchasePrice; // HPP (Harga Pokok)
  final int minStock;
  final int maxStock;
  final String activeIngredient; // Zat Aktif
  final String storageShelf; // Rak Penyimpanan
  final bool requiresPrescription; // Wajib Resep Dokter
  final String expiryDate; // Expiry Date (YYYY-MM-DD)

  Product({
    required this.code,
    required this.name,
    required this.category,
    required this.sellingPrice,
    required this.stock,
    required this.unit,
    this.productType = 'Obat',
    this.factoryName = 'Generik',
    this.barcode = '',
    this.taxType = 'PPN',
    required this.purchasePrice,
    this.minStock = 10,
    this.maxStock = 1000,
    this.activeIngredient = '',
    this.storageShelf = 'Utama',
    this.requiresPrescription = false,
    this.expiryDate = '',
  });

  Product copyWith({
    String? code,
    String? name,
    String? category,
    double? sellingPrice,
    int? stock,
    String? unit,
    String? productType,
    String? factoryName,
    String? barcode,
    String? taxType,
    double? purchasePrice,
    int? minStock,
    int? maxStock,
    String? activeIngredient,
    String? storageShelf,
    bool? requiresPrescription,
    String? expiryDate,
  }) {
    return Product(
      code: code ?? this.code,
      name: name ?? this.name,
      category: category ?? this.category,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      stock: stock ?? this.stock,
      unit: unit ?? this.unit,
      productType: productType ?? this.productType,
      factoryName: factoryName ?? this.factoryName,
      barcode: barcode ?? this.barcode,
      taxType: taxType ?? this.taxType,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      minStock: minStock ?? this.minStock,
      maxStock: maxStock ?? this.maxStock,
      activeIngredient: activeIngredient ?? this.activeIngredient,
      storageShelf: storageShelf ?? this.storageShelf,
      requiresPrescription: requiresPrescription ?? this.requiresPrescription,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    required this.quantity,
  });

  double get subtotal => product.sellingPrice * quantity;
}

class TransactionReceipt {
  final String id;
  final DateTime timestamp;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final String paymentMethod;
  final String cashierName;
  final double profit; // True gross profit
  final String customerName;
  final bool isCancelled;

  TransactionReceipt({
    required this.id,
    required this.timestamp,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.paymentMethod,
    required this.cashierName,
    required this.profit,
    this.customerName = '',
    this.isCancelled = false,
  });

  String get productSummary {
    if (items.isEmpty) return '-';
    final first = items.first;
    final label = '${first.quantity} ${first.product.unit} x ${first.product.name}';
    if (items.length == 1) return label;
    return '$label (+${items.length - 1} lainnya)';
  }

  int get extraItemCount => items.length > 1 ? items.length - 1 : 0;
}

class SalesReturnItem {
  final Product product;
  final int quantity;
  final double unitPrice;

  SalesReturnItem({
    required this.product,
    required this.quantity,
    required this.unitPrice,
  });

  double get subtotal => unitPrice * quantity;
}

class SalesReturn {
  final String id;
  final DateTime returnDate;
  final String originalReceiptId;
  final String customerName;
  final String reason;
  final List<SalesReturnItem> items;
  final double totalAmount;
  final String refundMethod;
  final String officer;

  SalesReturn({
    required this.id,
    required this.returnDate,
    required this.originalReceiptId,
    this.customerName = '',
    this.reason = '',
    required this.items,
    required this.totalAmount,
    this.refundMethod = 'Tunai',
    this.officer = 'Kasir',
  });
}

class SalesOrderItem {
  final Product product;
  int quantity;
  final double unitPrice;

  SalesOrderItem({
    required this.product,
    required this.quantity,
    required this.unitPrice,
  });

  double get subtotal => unitPrice * quantity;
}

class SalesOrder {
  final String id;
  final DateTime orderDate;
  final String customerName;
  final String status; // Draft, Dikonfirmasi, Selesai, Dibatalkan
  final List<SalesOrderItem> items;
  final String notes;
  final String officer;

  SalesOrder({
    required this.id,
    required this.orderDate,
    this.customerName = '',
    this.status = 'Draft',
    required this.items,
    this.notes = '',
    this.officer = 'Kasir',
  });

  double get totalAmount => items.fold(0.0, (sum, i) => sum + i.subtotal);
}

class PurchaseInvoiceItem {
  final Product product;
  final int quantity;
  final double purchasePrice;
  final String expiredDate;
  final String batchNumber;
  final double discountPercent;
  final double taxPercent;
  final double unitCost;
  final String unitName;

  PurchaseInvoiceItem({
    required this.product,
    required this.quantity,
    required this.purchasePrice,
    this.expiredDate = '2029-01-01',
    this.batchNumber = 'EW82',
    this.discountPercent = 0.0,
    this.taxPercent = 11.0,
    this.unitCost = 51000.0,
    this.unitName = 'STRIP',
  });

  double get subtotal => purchasePrice * quantity;
}

class PurchaseInvoice {
  final String id;
  final String invoiceNumber;
  final String distributorName;
  final DateTime date;
  final List<PurchaseInvoiceItem> items;
  final double subtotal;
  final double tax;
  final double total;
  final bool isPaid;
  final String spNumber;
  final String officer;
  final String invoiceDateStr;
  final String receiptDateStr;
  final String invoiceType;
  final String warehouse;
  final String paymentType;
  final String cashAccount;
  final double invoiceDiscount;
  final double cashback;
  final double otherFee;
  final String notes;

  PurchaseInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.distributorName,
    required this.date,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.isPaid,
    this.spNumber = '',
    this.officer = 'Admin',
    this.invoiceDateStr = '',
    this.receiptDateStr = '',
    this.invoiceType = 'Harga Sudah Termasuk Pajak',
    this.warehouse = 'Gudang Utama',
    this.paymentType = 'Tunai',
    this.cashAccount = 'Kas Utama',
    this.invoiceDiscount = 0.0,
    this.cashback = 0.0,
    this.otherFee = 0.0,
    this.notes = '',
  });
}

class PurchaseReturnItem {
  final Product product;
  final String expiredDate;
  final String batchNumber;
  final int quantity;
  final String unitName;
  final double purchaseCost;
  final double returnPrice;
  final int warehouseStock;

  PurchaseReturnItem({
    required this.product,
    required this.expiredDate,
    required this.batchNumber,
    required this.quantity,
    required this.unitName,
    required this.purchaseCost,
    required this.returnPrice,
    required this.warehouseStock,
  });

  double get subtotal => returnPrice * quantity;
}

class PurchaseReturn {
  final String id;
  final DateTime returnDate;
  final String invoiceNumber; // No. Faktur / Kode Transaksi
  final String supplierName;
  final String warehouse;
  final String paymentMethod;
  final String targetAccount;
  final String notes;
  final List<PurchaseReturnItem> items;
  final double totalAmount;

  PurchaseReturn({
    required this.id,
    required this.returnDate,
    required this.invoiceNumber,
    required this.supplierName,
    required this.warehouse,
    required this.paymentMethod,
    required this.targetAccount,
    required this.notes,
    required this.items,
    required this.totalAmount,
  });
}

class Customer {
  final String id;
  final String dateCreated;
  final String name;
  final String emrNumber;
  final String code;
  final String phone;
  final String email;
  final String nik;
  final String birthPlace;
  final String birthDate;
  final String province;
  final String address;
  final String gender;
  final String occupation;
  final String institution;
  final String category;
  final bool isMitra;
  final String insuranceName;
  final String insuranceNumber;

  Customer({
    required this.id,
    required this.dateCreated,
    required this.name,
    required this.emrNumber,
    required this.code,
    required this.phone,
    this.email = '',
    this.nik = '',
    this.birthPlace = '',
    this.birthDate = '',
    this.province = '',
    this.address = '',
    this.gender = '',
    this.occupation = '',
    this.institution = '',
    this.category = 'Tidak Terkategori',
    this.isMitra = false,
    this.insuranceName = '',
    this.insuranceNumber = '',
  });
}

class Salesman {
  final String id;
  final String dateCreated;
  final String name;
  final String code;
  final String phone;
  final String email;
  final String address;

  Salesman({
    required this.id,
    required this.dateCreated,
    required this.name,
    required this.code,
    required this.phone,
    this.email = '',
    this.address = '',
  });
}

class Doctor {
  final String id;
  final String dateCreated;
  final String name;
  final String phone;
  final String email;
  final String sipNumber;
  final String address;
  final String ktpNumber;
  final String specialization;

  Doctor({
    required this.id,
    required this.dateCreated,
    required this.name,
    required this.phone,
    this.email = '',
    this.sipNumber = '',
    this.address = '',
    this.ktpNumber = '',
    this.specialization = '',
  });
}

class Supplier {
  final String id;
  final String dateCreated;
  final String name;
  final String phone;
  final String email;
  final String picName;
  final String npwp;
  final String address;
  final bool isActive;
  final int creditTempo;
  final double minOrder;
  final bool isMitra;

  Supplier({
    required this.id,
    required this.dateCreated,
    required this.name,
    required this.phone,
    this.email = '',
    this.picName = '',
    this.npwp = '',
    this.address = '',
    this.isActive = true,
    this.creditTempo = 7,
    this.minOrder = 0.0,
    this.isMitra = false,
  });
}

class StockOpname {
  final String id;
  final String dateCreated;
  final String productCode;
  final String productName;
  final int systemStock;
  final int physicalStock;
  final int difference;
  final String note;

  StockOpname({
    required this.id,
    required this.dateCreated,
    required this.productCode,
    required this.productName,
    required this.systemStock,
    required this.physicalStock,
    required this.difference,
    this.note = '',
  });
}

class StockAdjustment {
  final String id;
  final String dateCreated;
  final String productCode;
  final String productName;
  final String type; // Rusak, Hilang, Hadiah, Penyesuaian Lain
  final int qty; // positive or negative
  final String note;

  StockAdjustment({
    required this.id,
    required this.dateCreated,
    required this.productCode,
    required this.productName,
    required this.type,
    required this.qty,
    this.note = '',
  });
}

class StockTransfer {
  final String id;
  final String dateCreated;
  final String productCode;
  final String productName;
  final String fromWarehouse;
  final String toWarehouse;
  final int qty;
  final String note;

  StockTransfer({
    required this.id,
    required this.dateCreated,
    required this.productCode,
    required this.productName,
    required this.fromWarehouse,
    required this.toWarehouse,
    required this.qty,
    this.note = '',
  });
}
class CashAccount {
  final String id;
  final String name;
  double balance;

  CashAccount({
    required this.id,
    required this.name,
    required this.balance,
  });
}

class CashTransaction {
  final String id;
  final String dateCreated;
  final String accountId;
  final String accountName;
  final String type; // Masuk, Keluar
  final String category; // e.g. Gaji, Listrik, Sewa, Penjualan, Pembelian
  final double amount;
  final String note;

  CashTransaction({
    required this.id,
    required this.dateCreated,
    required this.accountId,
    required this.accountName,
    required this.type,
    required this.category,
    required this.amount,
    this.note = '',
  });
}

class AppState extends ChangeNotifier {
  AppState() {
    // Empty state — data diisi manual lewat UI / diload dari storage
  }

  bool _persistEnabled = false;
  bool _isHydrating = false;
  Timer? _saveDebounce;
  bool isLoaded = false;

  /// Load snapshot lokal (SharedPreferences / localStorage web).
  Future<void> loadFromDisk() async {
    _isHydrating = true;
    try {
      final data = await LocalStore.readRaw();
      if (data != null) {
        applyPersistedSnapshot(data);
      }
    } catch (_) {
      // Jika corrupt, biarkan state kosong
    } finally {
      _isHydrating = false;
      _persistEnabled = true;
      isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> saveNow() async {
    if (!_persistEnabled) return;
    try {
      await LocalStore.writeRaw(LocalStore.exportState(this));
    } catch (_) {}
  }

  /// Export full snapshot as pretty JSON (untuk backup manual / unduh file).
  String exportBackupJson() {
    final data = LocalStore.exportState(this);
    data['exportedAt'] = DateTime.now().toIso8601String();
    data['app'] = 'apotek_saas';
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Restore dari string JSON backup. Return pesan error atau null jika sukses.
  Future<String?> restoreFromJsonString(String raw) async {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return 'Format backup tidak valid (bukan objek JSON).';
      }
      final map = Map<String, dynamic>.from(decoded);
      // Minimal validasi: harus punya salah satu kunci data inti
      final hasData = map.containsKey('products') ||
          map.containsKey('categories') ||
          map.containsKey('transactionHistory') ||
          map.containsKey('v');
      if (!hasData) {
        return 'File JSON bukan backup Apotek SaaS yang dikenali.';
      }

      _isHydrating = true;
      applyPersistedSnapshot(map);
      _isHydrating = false;
      await LocalStore.writeRaw(LocalStore.exportState(this));
      notifyListeners();
      return null;
    } catch (e) {
      _isHydrating = false;
      return 'Gagal memulihkan backup: $e';
    }
  }

  /// Hapus semua data bisnis (kembali kosong) + bersihkan storage.
  Future<void> clearAllData() async {
    _isHydrating = true;
    applyPersistedSnapshot({
      'v': 1,
      'categories': <String>[],
      'units': <String>[],
      'shelves': <String>[],
      'warehouses': <String>['Gudang Utama'],
      'customerCategories': <Map>[],
      'serviceTypes': <Map>[],
      'queueTypes': <Map>[],
      'labProducts': <Map>[],
      'examinationItems': <Map>[],
      'taxes': <Map>[],
      'products': <Map>[],
      'customers': <Map>[],
      'salesmen': <Map>[],
      'doctors': <Map>[],
      'suppliers': <Map>[],
      'purchasePlans': <Map>[],
      'purchaseOrders': <Map>[],
      'purchaseInvoices': <Map>[],
      'purchaseReturns': <Map>[],
      'transactionHistory': <Map>[],
      'salesReturns': <Map>[],
      'salesOrders': <Map>[],
      'stockOpnames': <Map>[],
      'stockAdjustments': <Map>[],
      'stockTransfers': <Map>[],
      'cashAccounts': [
        {'id': 'acc1', 'name': 'Kas Utama', 'balance': 0.0},
      ],
      'cashTransactions': <Map>[],
      'cart': <Map>[],
      'selectedPaymentMethod': 'Tunai',
      'discount': 0.0,
    });
    _cart.clear();
    _discount = 0.0;
    _selectedPaymentMethod = 'Tunai';
    _isHydrating = false;
    await LocalStore.clear();
    await LocalStore.writeRaw(LocalStore.exportState(this));
    notifyListeners();
  }

  void _scheduleSave() {
    if (!_persistEnabled || _isHydrating) return;
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), () {
      saveNow();
    });
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _scheduleSave();
  }

  /// Restore full snapshot dari storage (tanpa auto-save di tengah proses).
  void applyPersistedSnapshot(Map<String, dynamic> data) {
    _categories
      ..clear()
      ..addAll((data['categories'] as List? ?? []).map((e) => '$e'));
    _units
      ..clear()
      ..addAll((data['units'] as List? ?? []).map((e) => '$e'));
    _shelves
      ..clear()
      ..addAll((data['shelves'] as List? ?? []).map((e) => '$e'));
    _warehouses
      ..clear()
      ..addAll((data['warehouses'] as List? ?? []).map((e) => '$e'));
    if (_warehouses.isEmpty) {
      _warehouses.add('Gudang Utama');
    }

    _customerCategories
      ..clear()
      ..addAll(_maps(data['customerCategories']).map(LocalStore.customerCategoryFrom));
    _serviceTypes
      ..clear()
      ..addAll(_maps(data['serviceTypes']).map(LocalStore.serviceTypeFrom));
    _queueTypes
      ..clear()
      ..addAll(_maps(data['queueTypes']).map(LocalStore.queueTypeFrom));
    _labProducts
      ..clear()
      ..addAll(_maps(data['labProducts']).map(LocalStore.labProductFrom));
    _examinationItems
      ..clear()
      ..addAll(_maps(data['examinationItems']).map(LocalStore.examinationItemFrom));
    _taxes
      ..clear()
      ..addAll(_maps(data['taxes']).map(LocalStore.taxFrom));

    _products
      ..clear()
      ..addAll(_maps(data['products']).map(LocalStore.productFrom));

    Product resolveProduct(Product p) {
      final idx = _products.indexWhere((x) => x.code == p.code);
      return idx >= 0 ? _products[idx] : p;
    }

    _customers
      ..clear()
      ..addAll(_maps(data['customers']).map(LocalStore.customerFrom));
    _salesmen
      ..clear()
      ..addAll(_maps(data['salesmen']).map(LocalStore.salesmanFrom));
    _doctors
      ..clear()
      ..addAll(_maps(data['doctors']).map(LocalStore.doctorFrom));
    _suppliers
      ..clear()
      ..addAll(_maps(data['suppliers']).map(LocalStore.supplierFrom));

    _purchasePlans
      ..clear()
      ..addAll(_maps(data['purchasePlans']).map(LocalStore.purchasePlanFrom));
    _purchaseOrders
      ..clear()
      ..addAll(_maps(data['purchaseOrders']).map(LocalStore.purchaseOrderFrom));

    _purchaseInvoices
      ..clear()
      ..addAll(_maps(data['purchaseInvoices']).map((m) {
        final inv = LocalStore.purchaseInvoiceFrom(m);
        return PurchaseInvoice(
          id: inv.id,
          invoiceNumber: inv.invoiceNumber,
          distributorName: inv.distributorName,
          date: inv.date,
          items: inv.items
              .map((i) => PurchaseInvoiceItem(
                    product: resolveProduct(i.product),
                    quantity: i.quantity,
                    purchasePrice: i.purchasePrice,
                    expiredDate: i.expiredDate,
                    batchNumber: i.batchNumber,
                    discountPercent: i.discountPercent,
                    taxPercent: i.taxPercent,
                    unitCost: i.unitCost,
                    unitName: i.unitName,
                  ))
              .toList(),
          subtotal: inv.subtotal,
          tax: inv.tax,
          total: inv.total,
          isPaid: inv.isPaid,
          spNumber: inv.spNumber,
          officer: inv.officer,
          invoiceDateStr: inv.invoiceDateStr,
          receiptDateStr: inv.receiptDateStr,
          invoiceType: inv.invoiceType,
          warehouse: inv.warehouse,
          paymentType: inv.paymentType,
          cashAccount: inv.cashAccount,
          invoiceDiscount: inv.invoiceDiscount,
          cashback: inv.cashback,
          otherFee: inv.otherFee,
          notes: inv.notes,
        );
      }));

    _purchaseReturns
      ..clear()
      ..addAll(_maps(data['purchaseReturns']).map((m) {
        final r = LocalStore.purchaseReturnFrom(m);
        return PurchaseReturn(
          id: r.id,
          returnDate: r.returnDate,
          invoiceNumber: r.invoiceNumber,
          supplierName: r.supplierName,
          warehouse: r.warehouse,
          paymentMethod: r.paymentMethod,
          targetAccount: r.targetAccount,
          notes: r.notes,
          items: r.items
              .map((i) => PurchaseReturnItem(
                    product: resolveProduct(i.product),
                    expiredDate: i.expiredDate,
                    batchNumber: i.batchNumber,
                    quantity: i.quantity,
                    unitName: i.unitName,
                    purchaseCost: i.purchaseCost,
                    returnPrice: i.returnPrice,
                    warehouseStock: i.warehouseStock,
                  ))
              .toList(),
          totalAmount: r.totalAmount,
        );
      }));

    _transactionHistory
      ..clear()
      ..addAll(_maps(data['transactionHistory']).map((m) {
        final r = LocalStore.receiptFrom(m);
        return TransactionReceipt(
          id: r.id,
          timestamp: r.timestamp,
          items: r.items
              .map((i) => CartItem(product: resolveProduct(i.product), quantity: i.quantity))
              .toList(),
          subtotal: r.subtotal,
          discount: r.discount,
          tax: r.tax,
          total: r.total,
          paymentMethod: r.paymentMethod,
          cashierName: r.cashierName,
          profit: r.profit,
          customerName: r.customerName,
          isCancelled: r.isCancelled,
        );
      }));

    _salesReturns
      ..clear()
      ..addAll(_maps(data['salesReturns']).map((m) {
        final r = LocalStore.salesReturnFrom(m);
        return SalesReturn(
          id: r.id,
          returnDate: r.returnDate,
          originalReceiptId: r.originalReceiptId,
          customerName: r.customerName,
          reason: r.reason,
          items: r.items
              .map((i) => SalesReturnItem(
                    product: resolveProduct(i.product),
                    quantity: i.quantity,
                    unitPrice: i.unitPrice,
                  ))
              .toList(),
          totalAmount: r.totalAmount,
          refundMethod: r.refundMethod,
          officer: r.officer,
        );
      }));

    _salesOrders
      ..clear()
      ..addAll(_maps(data['salesOrders']).map((m) {
        final o = LocalStore.salesOrderFrom(m);
        return SalesOrder(
          id: o.id,
          orderDate: o.orderDate,
          customerName: o.customerName,
          status: o.status,
          items: o.items
              .map((i) => SalesOrderItem(
                    product: resolveProduct(i.product),
                    quantity: i.quantity,
                    unitPrice: i.unitPrice,
                  ))
              .toList(),
          notes: o.notes,
          officer: o.officer,
        );
      }));

    _stockOpnames
      ..clear()
      ..addAll(_maps(data['stockOpnames']).map(LocalStore.stockOpnameFrom));
    _stockAdjustments
      ..clear()
      ..addAll(_maps(data['stockAdjustments']).map(LocalStore.stockAdjustmentFrom));
    _stockTransfers
      ..clear()
      ..addAll(_maps(data['stockTransfers']).map(LocalStore.stockTransferFrom));

    _cashAccounts
      ..clear()
      ..addAll(_maps(data['cashAccounts']).map(LocalStore.cashAccountFrom));
    if (_cashAccounts.isEmpty) {
      _cashAccounts.add(CashAccount(id: 'acc1', name: 'Kas Utama', balance: 0.0));
    }
    _cashTransactions
      ..clear()
      ..addAll(_maps(data['cashTransactions']).map(LocalStore.cashTxFrom));

    _cart
      ..clear()
      ..addAll(_maps(data['cart']).map((m) {
        final c = LocalStore.cartItemFrom(m);
        return CartItem(product: resolveProduct(c.product), quantity: c.quantity);
      }));

    _selectedPaymentMethod = '${data['selectedPaymentMethod'] ?? 'Tunai'}';
    final disc = data['discount'];
    _discount = disc is num ? disc.toDouble() : double.tryParse('$disc') ?? 0.0;
  }

  List<Map<String, dynamic>> _maps(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // 1b. Core Categories List
  final List<String> _categories = [];
  List<String> get categories => _categories;

  void addCategory(String name) {
    final cleaned = name.trim();
    if (cleaned.isNotEmpty && !_categories.any((c) => c.toLowerCase() == cleaned.toLowerCase())) {
      _categories.add(cleaned);
      notifyListeners();
    }
  }

  void removeCategory(String name) {
    _categories.removeWhere((c) => c.toLowerCase() == name.trim().toLowerCase());
    notifyListeners();
  }

  // 1c. Core Units List
  final List<String> _units = [];
  List<String> get units => _units;

  void addUnit(String name) {
    final cleaned = name.trim();
    if (cleaned.isNotEmpty && !_units.any((u) => u.toLowerCase() == cleaned.toLowerCase())) {
      _units.add(cleaned);
      notifyListeners();
    }
  }

  void removeUnit(String name) {
    _units.removeWhere((u) => u.toLowerCase() == name.trim().toLowerCase());
    notifyListeners();
  }

  // 1d. Core Shelves List
  final List<String> _shelves = [];
  List<String> get shelves => _shelves;

  void addShelf(String name) {
    final cleaned = name.trim();
    if (cleaned.isNotEmpty && !_shelves.any((s) => s.toLowerCase() == cleaned.toLowerCase())) {
      _shelves.add(cleaned);
      notifyListeners();
    }
  }

  void removeShelf(String name) {
    _shelves.removeWhere((s) => s.toLowerCase() == name.trim().toLowerCase());
    notifyListeners();
  }

  // 1e. Core Warehouses List
  final List<String> _warehouses = [
    'Gudang Utama',
  ];
  List<String> get warehouses => _warehouses;

  void addWarehouse(String name) {
    final cleaned = name.trim();
    if (cleaned.isNotEmpty && !_warehouses.any((w) => w.toLowerCase() == cleaned.toLowerCase())) {
      _warehouses.add(cleaned);
      notifyListeners();
    }
  }

  void removeWarehouse(String name) {
    _warehouses.removeWhere((w) => w.toLowerCase() == name.trim().toLowerCase());
    notifyListeners();
  }

  // 1f. Core Customer Categories List
  final List<CustomerCategory> _customerCategories = [];
  List<CustomerCategory> get customerCategories => _customerCategories;

  void addCustomerCategory(CustomerCategory cat) {
    final cleanedCode = cat.code.trim();
    if (cleanedCode.isNotEmpty && !_customerCategories.any((c) => c.code.toLowerCase() == cleanedCode.toLowerCase())) {
      _customerCategories.add(cat);
      notifyListeners();
    }
  }

  void removeCustomerCategory(String code) {
    _customerCategories.removeWhere((c) => c.code.toLowerCase() == code.trim().toLowerCase());
    notifyListeners();
  }

  // 1g. Core Service Types List
  final List<ServiceType> _serviceTypes = [];
  List<ServiceType> get serviceTypes => _serviceTypes;

  void addServiceType(ServiceType type) {
    final cleanedName = type.name.trim();
    if (cleanedName.isNotEmpty && !_serviceTypes.any((t) => t.name.toLowerCase() == cleanedName.toLowerCase())) {
      _serviceTypes.add(type);
      notifyListeners();
    }
  }

  void removeServiceType(String name) {
    _serviceTypes.removeWhere((t) => t.name.toLowerCase() == name.trim().toLowerCase());
    notifyListeners();
  }

  // 1h. Core Queue Types List
  final List<QueueType> _queueTypes = [];
  List<QueueType> get queueTypes => _queueTypes;

  void addQueueType(QueueType type) {
    final cleanedName = type.name.trim();
    if (cleanedName.isNotEmpty && !_queueTypes.any((q) => q.name.toLowerCase() == cleanedName.toLowerCase())) {
      _queueTypes.add(type);
      notifyListeners();
    }
  }

  void removeQueueType(String name) {
    _queueTypes.removeWhere((q) => q.name.toLowerCase() == name.trim().toLowerCase());
    notifyListeners();
  }

  // 1i. Core Lab Products List
  final List<LabProduct> _labProducts = [];
  List<LabProduct> get labProducts => _labProducts;

  void addLabProduct(LabProduct type) {
    final cleanedName = type.name.trim();
    if (cleanedName.isNotEmpty && !_labProducts.any((l) => l.name.toLowerCase() == cleanedName.toLowerCase())) {
      _labProducts.add(type);
      notifyListeners();
    }
  }

  void removeLabProduct(String name) {
    _labProducts.removeWhere((l) => l.name.toLowerCase() == name.trim().toLowerCase());
    notifyListeners();
  }

  // 1j. Core Examination Items List
  final List<ExaminationItem> _examinationItems = [];
  List<ExaminationItem> get examinationItems => _examinationItems;

  void addExaminationItem(ExaminationItem item) {
    final cleanedCode = item.code.trim();
    if (cleanedCode.isNotEmpty && !_examinationItems.any((e) => e.code.toLowerCase() == cleanedCode.toLowerCase())) {
      _examinationItems.add(item);
      notifyListeners();
    }
  }

  void removeExaminationItem(String code) {
    _examinationItems.removeWhere((e) => e.code.toLowerCase() == code.trim().toLowerCase());
    notifyListeners();
  }

  // 1k. Core Taxes List
  final List<TaxModel> _taxes = [];
  List<TaxModel> get taxes => _taxes;

  void addTax(TaxModel tax) {
    final cleaned = tax.name.trim();
    if (cleaned.isNotEmpty && !_taxes.any((t) => t.name.toLowerCase() == cleaned.toLowerCase())) {
      _taxes.add(tax);
      notifyListeners();
    }
  }

  void removeTax(String name) {
    _taxes.removeWhere((t) => t.name.toLowerCase() == name.trim().toLowerCase());
    notifyListeners();
  }

  // 1l. Core Purchase Plans List
  final List<PurchasePlan> _purchasePlans = [];
  List<PurchasePlan> get purchasePlans => _purchasePlans;

  void addPurchasePlan(PurchasePlan plan) {
    _purchasePlans.add(plan);
    notifyListeners();
  }

  void removePurchasePlan(String id) {
    _purchasePlans.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void togglePurchasePlanSelection(String id, bool selected) {
    final idx = _purchasePlans.indexWhere((p) => p.id == id);
    if (idx != -1) {
      _purchasePlans[idx].isSelected = selected;
      notifyListeners();
    }
  }

  void toggleAllPurchasePlans(bool selected) {
    for (var plan in _purchasePlans) {
      plan.isSelected = selected;
    }
    notifyListeners();
  }

  // 1m. Core Purchase Orders List
  final List<PurchaseOrder> _purchaseOrders = [];
  List<PurchaseOrder> get purchaseOrders => _purchaseOrders;

  void addPurchaseOrder(PurchaseOrder order) {
    _purchaseOrders.add(order);
    notifyListeners();
  }

  void removePurchaseOrder(String id) {
    _purchaseOrders.removeWhere((o) => o.id == id);
    notifyListeners();
  }

  // 1. Core Products List
  final List<Product> _products = [];

  List<Product> get products => _products;

  // 2. Active Transaction Cart
  final List<CartItem> _cart = [];
  List<CartItem> get cart => _cart;

  // 3. Transaction History Log
  final List<TransactionReceipt> _transactionHistory = [];
  List<TransactionReceipt> get transactionHistory => _transactionHistory;

  // 4. Purchase Invoices (Belanja ke Distributor PBF)
  final List<PurchaseInvoice> _purchaseInvoices = [];
  List<PurchaseInvoice> get purchaseInvoices => _purchaseInvoices;

  // 4b. Purchase Returns (Retur Pembelian)
  final List<PurchaseReturn> _purchaseReturns = [];
  List<PurchaseReturn> get purchaseReturns => _purchaseReturns;

  void addPurchaseReturn(PurchaseReturn ret) {
    _purchaseReturns.insert(0, ret);
    for (var item in ret.items) {
      final idx = _products.indexWhere((p) => p.code.toLowerCase() == item.product.code.toLowerCase());
      if (idx >= 0) {
        _products[idx].stock = (_products[idx].stock - item.quantity).clamp(0, 999999);
      }
    }
    if (ret.totalAmount > 0) {
      _postCash(
        type: 'Masuk',
        category: 'Retur Pembelian',
        amount: ret.totalAmount,
        paymentMethod: ret.paymentMethod,
        note: 'Retur Pembelian ${ret.invoiceNumber}',
        at: ret.returnDate,
      );
    } else {
      notifyListeners();
    }
  }

  // 4c. Customers (Pelanggan)
  final List<Customer> _customers = [];
  List<Customer> get customers => _customers;

  void addCustomer(Customer customer) {
    _customers.add(customer);
    notifyListeners();
  }

  void updateCustomer(Customer customer) {
    final idx = _customers.indexWhere((c) => c.id == customer.id);
    if (idx >= 0) {
      _customers[idx] = customer;
      notifyListeners();
    }
  }

  void removeCustomer(String id) {
    _customers.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  // 4d. Salesmen (Sales/Pelayan)
  final List<Salesman> _salesmen = [];
  List<Salesman> get salesmen => _salesmen;

  void addSalesman(Salesman salesman) {
    _salesmen.add(salesman);
    notifyListeners();
  }

  void updateSalesman(Salesman salesman) {
    final idx = _salesmen.indexWhere((s) => s.id == salesman.id);
    if (idx >= 0) {
      _salesmen[idx] = salesman;
      notifyListeners();
    }
  }

  void removeSalesman(String id) {
    _salesmen.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  // 4e. Doctors (Dokter)
  final List<Doctor> _doctors = [];
  List<Doctor> get doctors => _doctors;

  void addDoctor(Doctor doctor) {
    _doctors.add(doctor);
    notifyListeners();
  }

  void updateDoctor(Doctor doctor) {
    final idx = _doctors.indexWhere((d) => d.id == doctor.id);
    if (idx >= 0) {
      _doctors[idx] = doctor;
      notifyListeners();
    }
  }

  void removeDoctor(String id) {
    _doctors.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  // 4f. Suppliers
  final List<Supplier> _suppliers = [];
  List<Supplier> get suppliers => _suppliers;

  void addSupplier(Supplier supplier) {
    _suppliers.add(supplier);
    notifyListeners();
  }

  void updateSupplier(Supplier supplier) {
    final idx = _suppliers.indexWhere((s) => s.id == supplier.id);
    if (idx >= 0) {
      _suppliers[idx] = supplier;
      notifyListeners();
    }
  }

  void removeSupplier(String id) {
    _suppliers.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  // 4g. Inventory Logs (Opname, Adjustment, Transfer)
  final List<StockOpname> _stockOpnames = [];
  List<StockOpname> get stockOpnames => _stockOpnames;

  void addStockOpname(StockOpname opname) {
    _stockOpnames.add(opname);
    final idx = _products.indexWhere((p) => p.code == opname.productCode);
    if (idx >= 0) {
      _products[idx].stock = opname.physicalStock;
    }
    notifyListeners();
  }

  final List<StockAdjustment> _stockAdjustments = [];
  List<StockAdjustment> get stockAdjustments => _stockAdjustments;

  void addStockAdjustment(StockAdjustment adj) {
    _stockAdjustments.add(adj);
    final idx = _products.indexWhere((p) => p.code == adj.productCode);
    if (idx >= 0) {
      _products[idx].stock = (_products[idx].stock + adj.qty).clamp(-99999, 999999);
    }
    notifyListeners();
  }

  final List<StockTransfer> _stockTransfers = [];
  List<StockTransfer> get stockTransfers => _stockTransfers;

  void addStockTransfer(StockTransfer transfer) {
    if (transfer.fromWarehouse == transfer.toWarehouse) return;
    final idx = _products.indexWhere((p) => p.code == transfer.productCode);
    if (idx < 0) return;
    if (_products[idx].stock < transfer.qty) return;
    // Single-warehouse model: transfer records movement log only when both warehouses exist.
    // Stock stays on product; warehouse assignment is informational until multi-warehouse stock map is added.
    if (!_warehouses.contains(transfer.fromWarehouse) || !_warehouses.contains(transfer.toWarehouse)) {
      return;
    }
    _stockTransfers.add(transfer);
    notifyListeners();
  }

  // 4h. Cash Book & Finance
  final List<CashAccount> _cashAccounts = [
    CashAccount(id: 'acc1', name: 'Kas Utama', balance: 0.0),
  ];
  List<CashAccount> get cashAccounts => _cashAccounts;

  final List<CashTransaction> _cashTransactions = [];
  List<CashTransaction> get cashTransactions => _cashTransactions;

  void addCashTransaction(CashTransaction tx) {
    _cashTransactions.add(tx);
    final idx = _cashAccounts.indexWhere((a) => a.id == tx.accountId);
    if (idx >= 0) {
      if (tx.type == 'Masuk') {
        _cashAccounts[idx].balance += tx.amount;
      } else {
        _cashAccounts[idx].balance -= tx.amount;
      }
    }
    notifyListeners();
  }



  // 5. POS Config
  String _selectedPaymentMethod = 'Tunai';
  String get selectedPaymentMethod => _selectedPaymentMethod;
  set selectedPaymentMethod(String val) {
    _selectedPaymentMethod = val;
    notifyListeners();
  }

  double _discount = 0.0; // Flat discount
  double get discount => _discount;
  set discount(double val) {
    _discount = val;
    notifyListeners();
  }

  // 6. Cart calculations
  double get cartSubtotal => _cart.fold(0, (sum, item) => sum + item.subtotal);
  double get cartTax {
    double taxSum = 0.0;
    final totalSub = cartSubtotal;
    for (var item in _cart) {
      if (item.product.taxType != 'Non PPN') {
        final itemDiscount = totalSub > 0 ? (_discount * (item.subtotal / totalSub)) : 0.0;
        final itemTaxable = (item.subtotal - itemDiscount).clamp(0.0, 999999999.0);
        taxSum += itemTaxable * 0.11;
      }
    }
    return taxSum;
  }
  double get cartTotal => (cartSubtotal - _discount) + cartTax;

  // 7. Product Management Operations
  void addProduct(Product product) {
    final exists = _products.any((p) => p.code.toLowerCase() == product.code.toLowerCase());
    if (!exists) {
      _products.add(product);
      notifyListeners();
    }
  }

  void updateProduct(Product product) {
    final idx = _products.indexWhere((p) => p.code.toLowerCase() == product.code.toLowerCase());
    if (idx >= 0) {
      final oldStock = _products[idx].stock;
      _products[idx] = product.copyWith(stock: product.stock >= 0 ? product.stock : oldStock);
      notifyListeners();
    }
  }

  void removeProduct(String code) {
    _products.removeWhere((p) => p.code.toLowerCase() == code.toLowerCase());
    _cart.removeWhere((c) => c.product.code.toLowerCase() == code.toLowerCase());
    notifyListeners();
  }

  // 8. POS Cart Operations
  void addToCart(Product product) {
    if (product.stock <= 0) return;

    final existingIndex = _cart.indexWhere((item) => item.product.code == product.code);
    if (existingIndex >= 0) {
      if (_cart[existingIndex].quantity < product.stock) {
        _cart[existingIndex].quantity++;
      }
    } else {
      _cart.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
  }

  void updateCartQuantity(Product product, int qty) {
    final index = _cart.indexWhere((item) => item.product.code == product.code);
    if (index >= 0) {
      if (qty <= 0) {
        _cart.removeAt(index);
      } else if (qty <= product.stock) {
        _cart[index].quantity = qty;
      }
      notifyListeners();
    }
  }

  void removeFromCart(Product product) {
    _cart.removeWhere((item) => item.product.code == product.code);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _discount = 0.0;
    _selectedPaymentMethod = 'Tunai';
    notifyListeners();
  }

  CashAccount _resolveCashAccount(String paymentMethod) {
    final method = paymentMethod.toLowerCase();
    if (method.contains('transfer') || method.contains('bank') || method.contains('qris')) {
      return _cashAccounts.firstWhere(
        (a) => a.name.toLowerCase().contains('bca') || a.name.toLowerCase().contains('bank'),
        orElse: () => _cashAccounts.first,
      );
    }
    return _cashAccounts.first;
  }

  String _formatCashDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} $h:$m';
  }

  void _postCash({
    required String type,
    required String category,
    required double amount,
    required String paymentMethod,
    required String note,
    DateTime? at,
  }) {
    if (amount <= 0 || _cashAccounts.isEmpty) return;
    final account = _resolveCashAccount(paymentMethod);
    final when = at ?? DateTime.now();
    addCashTransaction(CashTransaction(
      id: 'CTX-${when.millisecondsSinceEpoch}-${_cashTransactions.length}',
      dateCreated: _formatCashDate(when),
      accountId: account.id,
      accountName: account.name,
      type: type,
      category: category,
      amount: amount,
      note: note,
    ));
  }

  // 9. Complete Checkout Transaction
  bool checkout({String customerName = ''}) {
    if (_cart.isEmpty) return false;

    // Check if stock is sufficient
    for (var item in _cart) {
      final dbProduct = _products.firstWhere((p) => p.code == item.product.code);
      if (dbProduct.stock < item.quantity) {
        return false;
      }
    }

    // Snapshot cart lines with current prices/stock references before mutation
    final soldItems = _cart
        .map((item) => CartItem(
              product: item.product,
              quantity: item.quantity,
            ))
        .toList();

    // Deduct stock
    for (var item in soldItems) {
      final dbProduct = _products.firstWhere((p) => p.code == item.product.code);
      dbProduct.stock -= item.quantity;
    }

    // Calculate real profit: (SellingPrice - PurchasePrice) * quantity - discount
    final double totalHpp = soldItems.fold(0.0, (sum, item) => sum + (item.product.purchasePrice * item.quantity));
    final double subtotal = soldItems.fold(0.0, (sum, item) => sum + item.subtotal);
    final double tax = cartTax;
    final double total = (subtotal - _discount) + tax;
    final double transactionProfit = (subtotal - totalHpp) - _discount;
    final now = DateTime.now();
    final payMethod = _selectedPaymentMethod;

    // Log transaction
    final receipt = TransactionReceipt(
      id: 'TRX-${now.millisecondsSinceEpoch}',
      timestamp: now,
      items: soldItems,
      subtotal: subtotal,
      discount: _discount,
      tax: tax,
      total: total,
      paymentMethod: payMethod,
      cashierName: 'Kasir',
      profit: transactionProfit,
      customerName: customerName,
    );
    _transactionHistory.insert(0, receipt);

    // Post cash Masuk from POS
    _postCash(
      type: 'Masuk',
      category: 'Penjualan',
      amount: total,
      paymentMethod: payMethod,
      note: 'Penjualan ${receipt.id}',
      at: now,
    );

    // Reset checkout state (avoid double notify)
    _cart.clear();
    _discount = 0.0;
    _selectedPaymentMethod = 'Tunai';
    notifyListeners();
    return true;
  }

  // 4i. Sales Returns
  final List<SalesReturn> _salesReturns = [];
  List<SalesReturn> get salesReturns => _salesReturns;

  double get totalSalesReturnAmount =>
      _salesReturns.fold(0.0, (sum, r) => sum + r.totalAmount);

  bool addSalesReturn({
    required String originalReceiptId,
    required List<SalesReturnItem> items,
    String reason = '',
    String refundMethod = 'Tunai',
    String officer = 'Kasir',
  }) {
    if (items.isEmpty) return false;
    final receiptIdx = _transactionHistory.indexWhere((t) => t.id == originalReceiptId);
    if (receiptIdx < 0) return false;
    final receipt = _transactionHistory[receiptIdx];
    if (receipt.isCancelled) return false;

    for (final item in items) {
      final sold = receipt.items.where((c) => c.product.code == item.product.code);
      final soldQty = sold.fold(0, (s, c) => s + c.quantity);
      final alreadyReturned = _salesReturns
          .where((r) => r.originalReceiptId == originalReceiptId)
          .expand((r) => r.items)
          .where((i) => i.product.code == item.product.code)
          .fold(0, (s, i) => s + i.quantity);
      if (item.quantity <= 0 || item.quantity > (soldQty - alreadyReturned)) {
        return false;
      }
    }

    final total = items.fold(0.0, (s, i) => s + i.subtotal);
    final now = DateTime.now();

    // Restore stock
    for (final item in items) {
      final idx = _products.indexWhere((p) => p.code == item.product.code);
      if (idx >= 0) {
        _products[idx].stock += item.quantity;
      }
    }

    final ret = SalesReturn(
      id: 'SR-${now.millisecondsSinceEpoch}',
      returnDate: now,
      originalReceiptId: originalReceiptId,
      customerName: receipt.customerName,
      reason: reason,
      items: items,
      totalAmount: total,
      refundMethod: refundMethod,
      officer: officer,
    );
    _salesReturns.insert(0, ret);

    // Cash Keluar (refund)
    _postCash(
      type: 'Keluar',
      category: 'Retur Penjualan',
      amount: total,
      paymentMethod: refundMethod,
      note: 'Retur ${ret.id} dari ${receipt.id}',
      at: now,
    );

    notifyListeners();
    return true;
  }

  // 4j. Sales Orders
  final List<SalesOrder> _salesOrders = [];
  List<SalesOrder> get salesOrders => _salesOrders;

  void addSalesOrder(SalesOrder order) {
    _salesOrders.insert(0, order);
    notifyListeners();
  }

  void updateSalesOrderStatus(String id, String status) {
    final idx = _salesOrders.indexWhere((o) => o.id == id);
    if (idx < 0) return;
    final old = _salesOrders[idx];
    _salesOrders[idx] = SalesOrder(
      id: old.id,
      orderDate: old.orderDate,
      customerName: old.customerName,
      status: status,
      items: old.items,
      notes: old.notes,
      officer: old.officer,
    );
    notifyListeners();
  }

  void removeSalesOrder(String id) {
    _salesOrders.removeWhere((o) => o.id == id);
    notifyListeners();
  }

  /// Convert confirmed sales order into POS cart (does not auto-checkout).
  bool loadSalesOrderToCart(String orderId) {
    final idx = _salesOrders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return false;
    final order = _salesOrders[idx];
    if (order.status == 'Selesai' || order.status == 'Dibatalkan') return false;
    clearCart();
    for (final line in order.items) {
      final product = _products.firstWhere(
        (p) => p.code == line.product.code,
        orElse: () => line.product,
      );
      if (product.stock <= 0) continue;
      final qty = line.quantity.clamp(1, product.stock);
      _cart.add(CartItem(product: product, quantity: qty));
    }
    notifyListeners();
    return _cart.isNotEmpty;
  }

  // 10. Purchase Invoice Operation (Tambah Faktur / Belanja Distributor)
  void addPurchaseInvoice(PurchaseInvoice invoice) {
    _purchaseInvoices.insert(0, invoice);

    // Increment medicine stocks + update HPP / ED when provided
    for (var item in invoice.items) {
      final index = _products.indexWhere((p) => p.code == item.product.code);
      if (index >= 0) {
        _products[index].stock += item.quantity;
        if (item.purchasePrice > 0) {
          _products[index] = _products[index].copyWith(
            purchasePrice: item.purchasePrice,
            stock: _products[index].stock,
            expiryDate: item.expiredDate.isNotEmpty ? item.expiredDate : _products[index].expiryDate,
          );
        } else if (item.expiredDate.isNotEmpty) {
          _products[index] = _products[index].copyWith(
            stock: _products[index].stock,
            expiryDate: item.expiredDate,
          );
        }
      }
    }

    // Post cash Keluar when paid
    if (invoice.isPaid && invoice.total > 0) {
      _postCash(
        type: 'Keluar',
        category: 'Pembelian',
        amount: invoice.total,
        paymentMethod: invoice.paymentType,
        note: 'Faktur Pembelian ${invoice.invoiceNumber}',
        at: invoice.date,
      );
    } else {
      notifyListeners();
    }
  }

  void removePurchaseInvoice(String id) {
    final idx = _purchaseInvoices.indexWhere((i) => i.id == id);
    if (idx < 0) return;
    final invoice = _purchaseInvoices[idx];
    // Reverse stock
    for (var item in invoice.items) {
      final pIdx = _products.indexWhere((p) => p.code == item.product.code);
      if (pIdx >= 0) {
        _products[pIdx].stock = (_products[pIdx].stock - item.quantity).clamp(0, 999999);
      }
    }
    _purchaseInvoices.removeAt(idx);
    notifyListeners();
  }

  // 11. Seeding Mock History for Dashboards




  // 12. Dashboard dynamic aggregators
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime? _tryParseProductDate(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      return DateTime.parse(raw.trim());
    } catch (_) {
      return null;
    }
  }

  double get totalPurchaseAmount =>
      _purchaseInvoices.fold(0.0, (sum, i) => sum + i.total);

  double get inventoryValue =>
      _products.fold(0.0, (sum, p) => sum + (p.stock * p.sellingPrice));

  double get inventoryHppValue =>
      _products.fold(0.0, (sum, p) => sum + (p.stock * p.purchasePrice));

  double get todaySales => _transactionHistory
      .where((t) => _isSameDay(t.timestamp, DateTime.now()) && !t.isCancelled)
      .fold(0.0, (sum, t) => sum + t.total);

  int get todayTransactionCount => _transactionHistory
      .where((t) => _isSameDay(t.timestamp, DateTime.now()) && !t.isCancelled)
      .length;

  double get todayProfit => _transactionHistory
      .where((t) => _isSameDay(t.timestamp, DateTime.now()) && !t.isCancelled)
      .fold(0.0, (sum, t) => sum + t.profit);

  double get purchasePlanTotal =>
      _purchasePlans.fold(0.0, (sum, p) => sum + (p.purchasePrice * p.quantity));

  double get activePurchaseOrderTotal => _purchaseOrders
      .where((o) => o.status.toUpperCase() != 'CLOSED' && o.status.toUpperCase() != 'SELESAI')
      .fold(0.0, (sum, o) => sum + o.totalAmount);

  double get unpaidPurchaseTotal => _purchaseInvoices
      .where((i) => !i.isPaid)
      .fold(0.0, (sum, i) => sum + i.total);

  double get totalPurchaseReturnAmount =>
      _purchaseReturns.fold(0.0, (sum, r) => sum + r.totalAmount);

  double get soldHppTotal => _transactionHistory
      .where((t) => !t.isCancelled)
      .expand((t) => t.items)
      .fold(0.0, (sum, i) => sum + (i.product.purchasePrice * i.quantity));

  double get purchaseHppTotal => _purchaseInvoices
      .expand((inv) => inv.items)
      .fold(0.0, (sum, i) => sum + (i.purchasePrice * i.quantity));

  double get stockAdjustmentValue => _stockAdjustments.fold(0.0, (sum, a) {
        final p = _products.where((x) => x.code == a.productCode);
        final price = p.isEmpty ? 0.0 : p.first.purchasePrice;
        return sum + (a.qty * price);
      });

  int get stockTransferCount => _stockTransfers.length;

  int get lossPotentialProductCount =>
      _products.where((p) => p.sellingPrice > 0 && p.sellingPrice < p.purchasePrice).length;

  int get negativeStockCount => _products.where((p) => p.stock < 0).length;

  int get nearExpiryCount {
    final now = DateTime.now();
    final limit = now.add(const Duration(days: 90));
    return _products.where((p) {
      final d = _tryParseProductDate(p.expiryDate);
      if (d == null) return false;
      return !d.isBefore(now) && !d.isAfter(limit);
    }).length;
  }

  int get expiredCount {
    final now = DateTime.now();
    return _products.where((p) {
      final d = _tryParseProductDate(p.expiryDate);
      if (d == null) return false;
      return d.isBefore(now);
    }).length;
  }

  /// Last [days] daily sales totals, oldest → newest.
  List<MapEntry<DateTime, double>> salesTrend(int days) {
    final now = DateTime.now();
    final result = <MapEntry<DateTime, double>>[];
    for (int i = days - 1; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final total = _transactionHistory
          .where((t) => _isSameDay(t.timestamp, day) && !t.isCancelled)
          .fold(0.0, (s, t) => s + t.total);
      result.add(MapEntry(day, total));
    }
    return result;
  }

  /// Sales frequency by hour buckets for last 7 days.
  List<MapEntry<String, int>> salesByHourBuckets() {
    final buckets = <int, int>{for (final h in [7, 9, 11, 13, 15, 17, 19, 21]) h: 0};
    final since = DateTime.now().subtract(const Duration(days: 7));
    for (final t in _transactionHistory) {
      if (t.isCancelled || t.timestamp.isBefore(since)) continue;
      final h = t.timestamp.hour;
      int key = 7;
      for (final b in buckets.keys) {
        if (h >= b) key = b;
      }
      buckets[key] = (buckets[key] ?? 0) + 1;
    }
    return buckets.entries
        .map((e) => MapEntry('${e.key.toString().padLeft(2, '0')}:00', e.value))
        .toList();
  }

  /// Transaction count by weekday for last 28 days (Mon..Sun labels in ID).
  List<MapEntry<String, int>> salesByWeekday() {
    const labels = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    final counts = List<int>.filled(7, 0);
    final since = DateTime.now().subtract(const Duration(days: 28));
    for (final t in _transactionHistory) {
      if (t.isCancelled || t.timestamp.isBefore(since)) continue;
      counts[t.timestamp.weekday - 1]++;
    }
    return List.generate(7, (i) => MapEntry(labels[i], counts[i]));
  }

  /// Product type distribution as ratios + labels.
  List<MapEntry<String, double>> productTypeDistribution() {
    if (_products.isEmpty) return [];
    final map = <String, int>{};
    for (final p in _products) {
      final key = p.productType.isEmpty ? 'Umum' : p.productType;
      map[key] = (map[key] ?? 0) + 1;
    }
    final total = _products.length.toDouble();
    return map.entries
        .map((e) => MapEntry(e.key, e.value / total))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Top sold products by qty from transaction history.
  List<MapEntry<Product, int>> topSellingProducts({int limit = 10}) {
    final qtyMap = <String, int>{};
    final productMap = <String, Product>{};
    for (final t in _transactionHistory) {
      if (t.isCancelled) continue;
      for (final item in t.items) {
        qtyMap[item.product.code] = (qtyMap[item.product.code] ?? 0) + item.quantity;
        productMap[item.product.code] = item.product;
      }
    }
    final list = qtyMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(limit).map((e) {
      final p = productMap[e.key] ??
          _products.firstWhere(
            (x) => x.code == e.key,
            orElse: () => Product(
              code: e.key,
              name: e.key,
              category: '-',
              sellingPrice: 0,
              stock: 0,
              unit: 'Pcs',
              purchasePrice: 0,
            ),
          );
      return MapEntry(p, e.value);
    }).toList();
  }

  /// Top customers by total spend.
  List<MapEntry<String, double>> topCustomers({int limit = 10}) {
    final map = <String, double>{};
    for (final t in _transactionHistory) {
      if (t.isCancelled) continue;
      final name = t.customerName.trim().isEmpty ? 'Tidak terdaftar (Umum)' : t.customerName.trim();
      map[name] = (map[name] ?? 0) + t.total;
    }
    final list = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(limit).toList();
  }

  /// Sales share by cashier name.
  List<MapEntry<String, double>> salesByCashier() {
    final map = <String, double>{};
    double total = 0;
    for (final t in _transactionHistory) {
      if (t.isCancelled) continue;
      map[t.cashierName] = (map[t.cashierName] ?? 0) + t.total;
      total += t.total;
    }
    if (total <= 0) return [];
    final list = map.entries.map((e) => MapEntry(e.key, e.value / total)).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  /// Unpaid invoices for jatuh tempo table (newest first).
  List<PurchaseInvoice> get unpaidInvoices {
    final list = _purchaseInvoices.where((i) => !i.isPaid).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Active purchase orders for dashboard table.
  List<PurchaseOrder> get activePurchaseOrders {
    final list = _purchaseOrders
        .where((o) => o.status.toUpperCase() != 'CLOSED' && o.status.toUpperCase() != 'SELESAI')
        .toList();
    return list;
  }


}

final globalAppState = AppState();
