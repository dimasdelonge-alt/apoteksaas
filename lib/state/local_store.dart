import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_state.dart';

/// Persistensi lokal (SharedPreferences / browser localStorage di web).
/// Data utama apotek tetap ada setelah refresh / restart.
class LocalStore {
  static const _key = 'apotek_saas_v1';
  static const _version = 1;

  static Future<Map<String, dynamic>?> readRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) return map;
      if (map is Map) return Map<String, dynamic>.from(map);
    } catch (_) {}
    return null;
  }

  static Future<void> writeRaw(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(data));
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Map<String, dynamic> exportState(AppState s) {
    return {
      'v': _version,
      'categories': s.categories,
      'units': s.units,
      'shelves': s.shelves,
      'warehouses': s.warehouses,
      'customerCategories': s.customerCategories.map(_customerCategory).toList(),
      'serviceTypes': s.serviceTypes.map(_serviceType).toList(),
      'queueTypes': s.queueTypes.map(_queueType).toList(),
      'labProducts': s.labProducts.map(_labProduct).toList(),
      'examinationItems': s.examinationItems.map(_examinationItem).toList(),
      'taxes': s.taxes.map(_tax).toList(),
      'products': s.products.map(_product).toList(),
      'customers': s.customers.map(_customer).toList(),
      'salesmen': s.salesmen.map(_salesman).toList(),
      'doctors': s.doctors.map(_doctor).toList(),
      'suppliers': s.suppliers.map(_supplier).toList(),
      'purchasePlans': s.purchasePlans.map(_purchasePlan).toList(),
      'purchaseOrders': s.purchaseOrders.map(_purchaseOrder).toList(),
      'purchaseInvoices': s.purchaseInvoices.map(_purchaseInvoice).toList(),
      'purchaseReturns': s.purchaseReturns.map(_purchaseReturn).toList(),
      'transactionHistory': s.transactionHistory.map(_receipt).toList(),
      'salesReturns': s.salesReturns.map(_salesReturn).toList(),
      'salesOrders': s.salesOrders.map(_salesOrder).toList(),
      'stockOpnames': s.stockOpnames.map(_stockOpname).toList(),
      'stockAdjustments': s.stockAdjustments.map(_stockAdjustment).toList(),
      'stockTransfers': s.stockTransfers.map(_stockTransfer).toList(),
      'cashAccounts': s.cashAccounts.map(_cashAccount).toList(),
      'cashTransactions': s.cashTransactions.map(_cashTx).toList(),
      'cart': s.cart.map(_cartItem).toList(),
      'selectedPaymentMethod': s.selectedPaymentMethod,
      'discount': s.discount,
    };
  }

  static void importState(AppState s, Map<String, dynamic> data) {
    s.applyPersistedSnapshot(data);
  }

  // --- serializers ---

  static Map<String, dynamic> _product(Product p) => {
        'code': p.code,
        'name': p.name,
        'category': p.category,
        'sellingPrice': p.sellingPrice,
        'stock': p.stock,
        'unit': p.unit,
        'productType': p.productType,
        'factoryName': p.factoryName,
        'barcode': p.barcode,
        'taxType': p.taxType,
        'purchasePrice': p.purchasePrice,
        'minStock': p.minStock,
        'maxStock': p.maxStock,
        'activeIngredient': p.activeIngredient,
        'storageShelf': p.storageShelf,
        'requiresPrescription': p.requiresPrescription,
        'expiryDate': p.expiryDate,
      };

  static Product productFrom(Map<String, dynamic> m) => Product(
        code: '${m['code'] ?? ''}',
        name: '${m['name'] ?? ''}',
        category: '${m['category'] ?? ''}',
        sellingPrice: _d(m['sellingPrice']),
        stock: _i(m['stock']),
        unit: '${m['unit'] ?? 'Pcs'}',
        productType: '${m['productType'] ?? 'Obat'}',
        factoryName: '${m['factoryName'] ?? 'Generik'}',
        barcode: '${m['barcode'] ?? ''}',
        taxType: '${m['taxType'] ?? 'PPN'}',
        purchasePrice: _d(m['purchasePrice']),
        minStock: _i(m['minStock'], 10),
        maxStock: _i(m['maxStock'], 1000),
        activeIngredient: '${m['activeIngredient'] ?? ''}',
        storageShelf: '${m['storageShelf'] ?? 'Utama'}',
        requiresPrescription: m['requiresPrescription'] == true,
        expiryDate: '${m['expiryDate'] ?? ''}',
      );

  static Map<String, dynamic> _cartItem(CartItem c) => {
        'product': _product(c.product),
        'quantity': c.quantity,
      };

  static CartItem cartItemFrom(Map<String, dynamic> m) => CartItem(
        product: productFrom(Map<String, dynamic>.from(m['product'] as Map? ?? {})),
        quantity: _i(m['quantity'], 1),
      );

  static Map<String, dynamic> _receipt(TransactionReceipt r) => {
        'id': r.id,
        'timestamp': r.timestamp.toIso8601String(),
        'items': r.items.map(_cartItem).toList(),
        'subtotal': r.subtotal,
        'discount': r.discount,
        'tax': r.tax,
        'total': r.total,
        'paymentMethod': r.paymentMethod,
        'cashierName': r.cashierName,
        'profit': r.profit,
        'customerName': r.customerName,
        'isCancelled': r.isCancelled,
      };

  static TransactionReceipt receiptFrom(Map<String, dynamic> m) => TransactionReceipt(
        id: '${m['id'] ?? ''}',
        timestamp: DateTime.tryParse('${m['timestamp'] ?? ''}') ?? DateTime.now(),
        items: _list(m['items']).map((e) => cartItemFrom(Map<String, dynamic>.from(e as Map))).toList(),
        subtotal: _d(m['subtotal']),
        discount: _d(m['discount']),
        tax: _d(m['tax']),
        total: _d(m['total']),
        paymentMethod: '${m['paymentMethod'] ?? 'Tunai'}',
        cashierName: '${m['cashierName'] ?? 'Kasir'}',
        profit: _d(m['profit']),
        customerName: '${m['customerName'] ?? ''}',
        isCancelled: m['isCancelled'] == true,
      );

  static Map<String, dynamic> _customerCategory(CustomerCategory c) => {
        'code': c.code,
        'name': c.name,
        'description': c.description,
      };

  static CustomerCategory customerCategoryFrom(Map<String, dynamic> m) => CustomerCategory(
        code: '${m['code'] ?? ''}',
        name: '${m['name'] ?? ''}',
        description: '${m['description'] ?? ''}',
      );

  static Map<String, dynamic> _serviceType(ServiceType s) => {
        'name': s.name,
        'description': s.description,
        'workflow': s.workflow,
      };

  static ServiceType serviceTypeFrom(Map<String, dynamic> m) => ServiceType(
        name: '${m['name'] ?? ''}',
        description: '${m['description'] ?? ''}',
        workflow: '${m['workflow'] ?? ''}',
      );

  static Map<String, dynamic> _queueType(QueueType q) => {
        'name': q.name,
        'description': q.description,
        'prefixCode': q.prefixCode,
      };

  static QueueType queueTypeFrom(Map<String, dynamic> m) => QueueType(
        name: '${m['name'] ?? ''}',
        description: '${m['description'] ?? ''}',
        prefixCode: '${m['prefixCode'] ?? ''}',
      );

  static Map<String, dynamic> _labProduct(LabProduct p) => {
        'name': p.name,
        'sellingPrice': p.sellingPrice,
        'discount': p.discount,
        'quota': p.quota,
        'lastUpdated': p.lastUpdated,
        'testItems': p.testItems,
        'includedProducts': p.includedProducts,
        'notes': p.notes,
      };

  static LabProduct labProductFrom(Map<String, dynamic> m) => LabProduct(
        name: '${m['name'] ?? ''}',
        sellingPrice: _d(m['sellingPrice']),
        discount: _d(m['discount']),
        quota: _i(m['quota']),
        lastUpdated: '${m['lastUpdated'] ?? ''}',
        testItems: _list(m['testItems']).map((e) => '$e').toList(),
        includedProducts: _list(m['includedProducts']).map((e) => '$e').toList(),
        notes: '${m['notes'] ?? ''}',
      );

  static Map<String, dynamic> _examinationItem(ExaminationItem e) => {
        'code': e.code,
        'name': e.name,
        'referenceType': e.referenceType,
        'referenceValue': e.referenceValue,
        'unit': e.unit,
        'lastUpdated': e.lastUpdated,
      };

  static ExaminationItem examinationItemFrom(Map<String, dynamic> m) => ExaminationItem(
        code: '${m['code'] ?? ''}',
        name: '${m['name'] ?? ''}',
        referenceType: '${m['referenceType'] ?? ''}',
        referenceValue: '${m['referenceValue'] ?? ''}',
        unit: '${m['unit'] ?? ''}',
        lastUpdated: '${m['lastUpdated'] ?? ''}',
      );

  static Map<String, dynamic> _tax(TaxModel t) => {
        'name': t.name,
        'rate': t.rate,
        'description': t.description,
        'notes': t.notes,
      };

  static TaxModel taxFrom(Map<String, dynamic> m) => TaxModel(
        name: '${m['name'] ?? ''}',
        rate: _d(m['rate']),
        description: '${m['description'] ?? ''}',
        notes: '${m['notes'] ?? ''}',
      );

  static Map<String, dynamic> _purchasePlan(PurchasePlan p) => {
        'id': p.id,
        'productName': p.productName,
        'sku': p.sku,
        'spType': p.spType,
        'supplierName': p.supplierName,
        'quantity': p.quantity,
        'remainingStock': p.remainingStock,
        'purchasePrice': p.purchasePrice,
        'unit': p.unit,
        'notes': p.notes,
        'isSelected': p.isSelected,
      };

  static PurchasePlan purchasePlanFrom(Map<String, dynamic> m) => PurchasePlan(
        id: '${m['id'] ?? ''}',
        productName: '${m['productName'] ?? ''}',
        sku: '${m['sku'] ?? ''}',
        spType: '${m['spType'] ?? 'Tidak ditentukan'}',
        supplierName: '${m['supplierName'] ?? ''}',
        quantity: _i(m['quantity']),
        remainingStock: _d(m['remainingStock']),
        purchasePrice: _d(m['purchasePrice']),
        unit: '${m['unit'] ?? ''}',
        notes: '${m['notes'] ?? ''}',
        isSelected: m['isSelected'] == true,
      );

  static Map<String, dynamic> _purchaseOrderItem(PurchaseOrderItem i) => {
        'productName': i.productName,
        'sku': i.sku,
        'systemStock': i.systemStock,
        'quantity': i.quantity,
        'unit': i.unit,
        'purchasePrice': i.purchasePrice,
        'notes': i.notes,
      };

  static PurchaseOrderItem purchaseOrderItemFrom(Map<String, dynamic> m) => PurchaseOrderItem(
        productName: '${m['productName'] ?? ''}',
        sku: '${m['sku'] ?? ''}',
        systemStock: _d(m['systemStock']),
        quantity: _i(m['quantity']),
        unit: '${m['unit'] ?? ''}',
        purchasePrice: _d(m['purchasePrice']),
        notes: '${m['notes'] ?? ''}',
      );

  static Map<String, dynamic> _purchaseOrder(PurchaseOrder o) => {
        'id': o.id,
        'orderDate': o.orderDate,
        'spNumber': o.spNumber,
        'supplierName': o.supplierName,
        'items': o.items.map(_purchaseOrderItem).toList(),
        'spType': o.spType,
        'paymentMethod': o.paymentMethod,
        'dueDate': o.dueDate,
        'orderer': o.orderer,
        'notes': o.notes,
        'receiptStatus': o.receiptStatus,
        'status': o.status,
      };

  static PurchaseOrder purchaseOrderFrom(Map<String, dynamic> m) => PurchaseOrder(
        id: '${m['id'] ?? ''}',
        orderDate: '${m['orderDate'] ?? ''}',
        spNumber: '${m['spNumber'] ?? ''}',
        supplierName: '${m['supplierName'] ?? ''}',
        items: _list(m['items']).map((e) => purchaseOrderItemFrom(Map<String, dynamic>.from(e as Map))).toList(),
        spType: '${m['spType'] ?? ''}',
        paymentMethod: '${m['paymentMethod'] ?? ''}',
        dueDate: '${m['dueDate'] ?? ''}',
        orderer: '${m['orderer'] ?? ''}',
        notes: '${m['notes'] ?? ''}',
        receiptStatus: '${m['receiptStatus'] ?? 'Belum Diterima'}',
        status: '${m['status'] ?? 'OPEN'}',
      );

  static Map<String, dynamic> _purchaseInvoiceItem(PurchaseInvoiceItem i) => {
        'product': _product(i.product),
        'quantity': i.quantity,
        'purchasePrice': i.purchasePrice,
        'expiredDate': i.expiredDate,
        'batchNumber': i.batchNumber,
        'discountPercent': i.discountPercent,
        'taxPercent': i.taxPercent,
        'unitCost': i.unitCost,
        'unitName': i.unitName,
      };

  static PurchaseInvoiceItem purchaseInvoiceItemFrom(Map<String, dynamic> m) => PurchaseInvoiceItem(
        product: productFrom(Map<String, dynamic>.from(m['product'] as Map? ?? {})),
        quantity: _i(m['quantity']),
        purchasePrice: _d(m['purchasePrice']),
        expiredDate: '${m['expiredDate'] ?? ''}',
        batchNumber: '${m['batchNumber'] ?? ''}',
        discountPercent: _d(m['discountPercent']),
        taxPercent: _d(m['taxPercent'], 11),
        unitCost: _d(m['unitCost']),
        unitName: '${m['unitName'] ?? 'STRIP'}',
      );

  static Map<String, dynamic> _purchaseInvoice(PurchaseInvoice inv) => {
        'id': inv.id,
        'invoiceNumber': inv.invoiceNumber,
        'distributorName': inv.distributorName,
        'date': inv.date.toIso8601String(),
        'items': inv.items.map(_purchaseInvoiceItem).toList(),
        'subtotal': inv.subtotal,
        'tax': inv.tax,
        'total': inv.total,
        'isPaid': inv.isPaid,
        'spNumber': inv.spNumber,
        'officer': inv.officer,
        'invoiceDateStr': inv.invoiceDateStr,
        'receiptDateStr': inv.receiptDateStr,
        'invoiceType': inv.invoiceType,
        'warehouse': inv.warehouse,
        'paymentType': inv.paymentType,
        'cashAccount': inv.cashAccount,
        'invoiceDiscount': inv.invoiceDiscount,
        'cashback': inv.cashback,
        'otherFee': inv.otherFee,
        'notes': inv.notes,
      };

  static PurchaseInvoice purchaseInvoiceFrom(Map<String, dynamic> m) => PurchaseInvoice(
        id: '${m['id'] ?? ''}',
        invoiceNumber: '${m['invoiceNumber'] ?? ''}',
        distributorName: '${m['distributorName'] ?? ''}',
        date: DateTime.tryParse('${m['date'] ?? ''}') ?? DateTime.now(),
        items: _list(m['items']).map((e) => purchaseInvoiceItemFrom(Map<String, dynamic>.from(e as Map))).toList(),
        subtotal: _d(m['subtotal']),
        tax: _d(m['tax']),
        total: _d(m['total']),
        isPaid: m['isPaid'] == true,
        spNumber: '${m['spNumber'] ?? ''}',
        officer: '${m['officer'] ?? 'Admin'}',
        invoiceDateStr: '${m['invoiceDateStr'] ?? ''}',
        receiptDateStr: '${m['receiptDateStr'] ?? ''}',
        invoiceType: '${m['invoiceType'] ?? 'Harga Sudah Termasuk Pajak'}',
        warehouse: '${m['warehouse'] ?? 'Gudang Utama'}',
        paymentType: '${m['paymentType'] ?? 'Tunai'}',
        cashAccount: '${m['cashAccount'] ?? 'Kas Utama'}',
        invoiceDiscount: _d(m['invoiceDiscount']),
        cashback: _d(m['cashback']),
        otherFee: _d(m['otherFee']),
        notes: '${m['notes'] ?? ''}',
      );

  static Map<String, dynamic> _purchaseReturnItem(PurchaseReturnItem i) => {
        'product': _product(i.product),
        'expiredDate': i.expiredDate,
        'batchNumber': i.batchNumber,
        'quantity': i.quantity,
        'unitName': i.unitName,
        'purchaseCost': i.purchaseCost,
        'returnPrice': i.returnPrice,
        'warehouseStock': i.warehouseStock,
      };

  static PurchaseReturnItem purchaseReturnItemFrom(Map<String, dynamic> m) => PurchaseReturnItem(
        product: productFrom(Map<String, dynamic>.from(m['product'] as Map? ?? {})),
        expiredDate: '${m['expiredDate'] ?? ''}',
        batchNumber: '${m['batchNumber'] ?? ''}',
        quantity: _i(m['quantity']),
        unitName: '${m['unitName'] ?? ''}',
        purchaseCost: _d(m['purchaseCost']),
        returnPrice: _d(m['returnPrice']),
        warehouseStock: _i(m['warehouseStock']),
      );

  static Map<String, dynamic> _purchaseReturn(PurchaseReturn r) => {
        'id': r.id,
        'returnDate': r.returnDate.toIso8601String(),
        'invoiceNumber': r.invoiceNumber,
        'supplierName': r.supplierName,
        'warehouse': r.warehouse,
        'paymentMethod': r.paymentMethod,
        'targetAccount': r.targetAccount,
        'notes': r.notes,
        'items': r.items.map(_purchaseReturnItem).toList(),
        'totalAmount': r.totalAmount,
      };

  static PurchaseReturn purchaseReturnFrom(Map<String, dynamic> m) => PurchaseReturn(
        id: '${m['id'] ?? ''}',
        returnDate: DateTime.tryParse('${m['returnDate'] ?? ''}') ?? DateTime.now(),
        invoiceNumber: '${m['invoiceNumber'] ?? ''}',
        supplierName: '${m['supplierName'] ?? ''}',
        warehouse: '${m['warehouse'] ?? ''}',
        paymentMethod: '${m['paymentMethod'] ?? ''}',
        targetAccount: '${m['targetAccount'] ?? ''}',
        notes: '${m['notes'] ?? ''}',
        items: _list(m['items']).map((e) => purchaseReturnItemFrom(Map<String, dynamic>.from(e as Map))).toList(),
        totalAmount: _d(m['totalAmount']),
      );

  static Map<String, dynamic> _salesReturnItem(SalesReturnItem i) => {
        'product': _product(i.product),
        'quantity': i.quantity,
        'unitPrice': i.unitPrice,
      };

  static SalesReturnItem salesReturnItemFrom(Map<String, dynamic> m) => SalesReturnItem(
        product: productFrom(Map<String, dynamic>.from(m['product'] as Map? ?? {})),
        quantity: _i(m['quantity']),
        unitPrice: _d(m['unitPrice']),
      );

  static Map<String, dynamic> _salesReturn(SalesReturn r) => {
        'id': r.id,
        'returnDate': r.returnDate.toIso8601String(),
        'originalReceiptId': r.originalReceiptId,
        'customerName': r.customerName,
        'reason': r.reason,
        'items': r.items.map(_salesReturnItem).toList(),
        'totalAmount': r.totalAmount,
        'refundMethod': r.refundMethod,
        'officer': r.officer,
      };

  static SalesReturn salesReturnFrom(Map<String, dynamic> m) => SalesReturn(
        id: '${m['id'] ?? ''}',
        returnDate: DateTime.tryParse('${m['returnDate'] ?? ''}') ?? DateTime.now(),
        originalReceiptId: '${m['originalReceiptId'] ?? ''}',
        customerName: '${m['customerName'] ?? ''}',
        reason: '${m['reason'] ?? ''}',
        items: _list(m['items']).map((e) => salesReturnItemFrom(Map<String, dynamic>.from(e as Map))).toList(),
        totalAmount: _d(m['totalAmount']),
        refundMethod: '${m['refundMethod'] ?? 'Tunai'}',
        officer: '${m['officer'] ?? 'Kasir'}',
      );

  static Map<String, dynamic> _salesOrderItem(SalesOrderItem i) => {
        'product': _product(i.product),
        'quantity': i.quantity,
        'unitPrice': i.unitPrice,
      };

  static SalesOrderItem salesOrderItemFrom(Map<String, dynamic> m) => SalesOrderItem(
        product: productFrom(Map<String, dynamic>.from(m['product'] as Map? ?? {})),
        quantity: _i(m['quantity']),
        unitPrice: _d(m['unitPrice']),
      );

  static Map<String, dynamic> _salesOrder(SalesOrder o) => {
        'id': o.id,
        'orderDate': o.orderDate.toIso8601String(),
        'customerName': o.customerName,
        'status': o.status,
        'items': o.items.map(_salesOrderItem).toList(),
        'notes': o.notes,
        'officer': o.officer,
      };

  static SalesOrder salesOrderFrom(Map<String, dynamic> m) => SalesOrder(
        id: '${m['id'] ?? ''}',
        orderDate: DateTime.tryParse('${m['orderDate'] ?? ''}') ?? DateTime.now(),
        customerName: '${m['customerName'] ?? ''}',
        status: '${m['status'] ?? 'Draft'}',
        items: _list(m['items']).map((e) => salesOrderItemFrom(Map<String, dynamic>.from(e as Map))).toList(),
        notes: '${m['notes'] ?? ''}',
        officer: '${m['officer'] ?? 'Kasir'}',
      );

  static Map<String, dynamic> _customer(Customer c) => {
        'id': c.id,
        'dateCreated': c.dateCreated,
        'name': c.name,
        'emrNumber': c.emrNumber,
        'code': c.code,
        'phone': c.phone,
        'email': c.email,
        'nik': c.nik,
        'birthPlace': c.birthPlace,
        'birthDate': c.birthDate,
        'province': c.province,
        'address': c.address,
        'gender': c.gender,
        'occupation': c.occupation,
        'institution': c.institution,
        'category': c.category,
        'isMitra': c.isMitra,
        'insuranceName': c.insuranceName,
        'insuranceNumber': c.insuranceNumber,
      };

  static Customer customerFrom(Map<String, dynamic> m) => Customer(
        id: '${m['id'] ?? ''}',
        dateCreated: '${m['dateCreated'] ?? ''}',
        name: '${m['name'] ?? ''}',
        emrNumber: '${m['emrNumber'] ?? ''}',
        code: '${m['code'] ?? ''}',
        phone: '${m['phone'] ?? ''}',
        email: '${m['email'] ?? ''}',
        nik: '${m['nik'] ?? ''}',
        birthPlace: '${m['birthPlace'] ?? ''}',
        birthDate: '${m['birthDate'] ?? ''}',
        province: '${m['province'] ?? ''}',
        address: '${m['address'] ?? ''}',
        gender: '${m['gender'] ?? ''}',
        occupation: '${m['occupation'] ?? ''}',
        institution: '${m['institution'] ?? ''}',
        category: '${m['category'] ?? 'Tidak Terkategori'}',
        isMitra: m['isMitra'] == true,
        insuranceName: '${m['insuranceName'] ?? ''}',
        insuranceNumber: '${m['insuranceNumber'] ?? ''}',
      );

  static Map<String, dynamic> _salesman(Salesman s) => {
        'id': s.id,
        'dateCreated': s.dateCreated,
        'name': s.name,
        'code': s.code,
        'phone': s.phone,
        'email': s.email,
        'address': s.address,
      };

  static Salesman salesmanFrom(Map<String, dynamic> m) => Salesman(
        id: '${m['id'] ?? ''}',
        dateCreated: '${m['dateCreated'] ?? ''}',
        name: '${m['name'] ?? ''}',
        code: '${m['code'] ?? ''}',
        phone: '${m['phone'] ?? ''}',
        email: '${m['email'] ?? ''}',
        address: '${m['address'] ?? ''}',
      );

  static Map<String, dynamic> _doctor(Doctor d) => {
        'id': d.id,
        'dateCreated': d.dateCreated,
        'name': d.name,
        'phone': d.phone,
        'email': d.email,
        'sipNumber': d.sipNumber,
        'address': d.address,
        'ktpNumber': d.ktpNumber,
        'specialization': d.specialization,
      };

  static Doctor doctorFrom(Map<String, dynamic> m) => Doctor(
        id: '${m['id'] ?? ''}',
        dateCreated: '${m['dateCreated'] ?? ''}',
        name: '${m['name'] ?? ''}',
        phone: '${m['phone'] ?? ''}',
        email: '${m['email'] ?? ''}',
        sipNumber: '${m['sipNumber'] ?? ''}',
        address: '${m['address'] ?? ''}',
        ktpNumber: '${m['ktpNumber'] ?? ''}',
        specialization: '${m['specialization'] ?? ''}',
      );

  static Map<String, dynamic> _supplier(Supplier s) => {
        'id': s.id,
        'dateCreated': s.dateCreated,
        'name': s.name,
        'phone': s.phone,
        'email': s.email,
        'picName': s.picName,
        'npwp': s.npwp,
        'address': s.address,
        'isActive': s.isActive,
        'creditTempo': s.creditTempo,
        'minOrder': s.minOrder,
        'isMitra': s.isMitra,
      };

  static Supplier supplierFrom(Map<String, dynamic> m) => Supplier(
        id: '${m['id'] ?? ''}',
        dateCreated: '${m['dateCreated'] ?? ''}',
        name: '${m['name'] ?? ''}',
        phone: '${m['phone'] ?? ''}',
        email: '${m['email'] ?? ''}',
        picName: '${m['picName'] ?? ''}',
        npwp: '${m['npwp'] ?? ''}',
        address: '${m['address'] ?? ''}',
        isActive: m['isActive'] != false,
        creditTempo: _i(m['creditTempo'], 7),
        minOrder: _d(m['minOrder']),
        isMitra: m['isMitra'] == true,
      );

  static Map<String, dynamic> _stockOpname(StockOpname o) => {
        'id': o.id,
        'dateCreated': o.dateCreated,
        'productCode': o.productCode,
        'productName': o.productName,
        'systemStock': o.systemStock,
        'physicalStock': o.physicalStock,
        'difference': o.difference,
        'note': o.note,
      };

  static StockOpname stockOpnameFrom(Map<String, dynamic> m) => StockOpname(
        id: '${m['id'] ?? ''}',
        dateCreated: '${m['dateCreated'] ?? ''}',
        productCode: '${m['productCode'] ?? ''}',
        productName: '${m['productName'] ?? ''}',
        systemStock: _i(m['systemStock']),
        physicalStock: _i(m['physicalStock']),
        difference: _i(m['difference']),
        note: '${m['note'] ?? ''}',
      );

  static Map<String, dynamic> _stockAdjustment(StockAdjustment a) => {
        'id': a.id,
        'dateCreated': a.dateCreated,
        'productCode': a.productCode,
        'productName': a.productName,
        'type': a.type,
        'qty': a.qty,
        'note': a.note,
      };

  static StockAdjustment stockAdjustmentFrom(Map<String, dynamic> m) => StockAdjustment(
        id: '${m['id'] ?? ''}',
        dateCreated: '${m['dateCreated'] ?? ''}',
        productCode: '${m['productCode'] ?? ''}',
        productName: '${m['productName'] ?? ''}',
        type: '${m['type'] ?? ''}',
        qty: _i(m['qty']),
        note: '${m['note'] ?? ''}',
      );

  static Map<String, dynamic> _stockTransfer(StockTransfer t) => {
        'id': t.id,
        'dateCreated': t.dateCreated,
        'productCode': t.productCode,
        'productName': t.productName,
        'fromWarehouse': t.fromWarehouse,
        'toWarehouse': t.toWarehouse,
        'qty': t.qty,
        'note': t.note,
      };

  static StockTransfer stockTransferFrom(Map<String, dynamic> m) => StockTransfer(
        id: '${m['id'] ?? ''}',
        dateCreated: '${m['dateCreated'] ?? ''}',
        productCode: '${m['productCode'] ?? ''}',
        productName: '${m['productName'] ?? ''}',
        fromWarehouse: '${m['fromWarehouse'] ?? ''}',
        toWarehouse: '${m['toWarehouse'] ?? ''}',
        qty: _i(m['qty']),
        note: '${m['note'] ?? ''}',
      );

  static Map<String, dynamic> _cashAccount(CashAccount a) => {
        'id': a.id,
        'name': a.name,
        'balance': a.balance,
      };

  static CashAccount cashAccountFrom(Map<String, dynamic> m) => CashAccount(
        id: '${m['id'] ?? ''}',
        name: '${m['name'] ?? ''}',
        balance: _d(m['balance']),
      );

  static Map<String, dynamic> _cashTx(CashTransaction t) => {
        'id': t.id,
        'dateCreated': t.dateCreated,
        'accountId': t.accountId,
        'accountName': t.accountName,
        'type': t.type,
        'category': t.category,
        'amount': t.amount,
        'note': t.note,
      };

  static CashTransaction cashTxFrom(Map<String, dynamic> m) => CashTransaction(
        id: '${m['id'] ?? ''}',
        dateCreated: '${m['dateCreated'] ?? ''}',
        accountId: '${m['accountId'] ?? ''}',
        accountName: '${m['accountName'] ?? ''}',
        type: '${m['type'] ?? 'Masuk'}',
        category: '${m['category'] ?? ''}',
        amount: _d(m['amount']),
        note: '${m['note'] ?? ''}',
      );

  static double _d(dynamic v, [double fallback = 0]) {
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? fallback;
  }

  static int _i(dynamic v, [int fallback = 0]) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? fallback;
  }

  static List<dynamic> _list(dynamic v) {
    if (v is List) return v;
    return const [];
  }
}
