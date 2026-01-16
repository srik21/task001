import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/product_model.dart';

class ProductController extends GetxController {
  var products = <Product>[].obs;
  var filteredProducts = <Product>[].obs;
  late Database db;

  // Form State
  final idController = TextEditingController();
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final stockController = TextEditingController();
  var selectedImage = Rxn<File>();
  final ImagePicker _picker = ImagePicker();

  // QR Scanner State
  final MobileScannerController scannerController = MobileScannerController();
  var isFlashOn = false.obs; // Manual flash state

  @override
  void onInit() {
    super.onInit();
    initDatabase();
  }

  @override
  void onClose() {
    scannerController.dispose();
    idController.dispose();
    nameController.dispose();
    descController.dispose();
    stockController.dispose();
    super.onClose();
  }

  // Flash Toggle Logic
  void toggleFlash() {
    isFlashOn.value = !isFlashOn.value;
    scannerController.toggleTorch();
  }

  // Database Logic
  Future<void> initDatabase() async {
    db = await openDatabase(
      join(await getDatabasesPath(), 'inventory.db'),
      onCreate: (db, version) {
        return db.execute(
          "CREATE TABLE products(id TEXT PRIMARY KEY, name TEXT, description TEXT, stock INTEGER, imagePath TEXT, addedBy TEXT, timestamp TEXT)",
        );
      },
      version: 1,
    );
    loadProducts();
  }

  Future<void> loadProducts() async {
    final List<Map<String, dynamic>> maps = await db.query('products');
    products.value = maps.map((e) => Product.fromMap(e)).toList();
    filteredProducts.value = products;
  }

  void searchProduct(String query) {
    if (query.isEmpty) {
      filteredProducts.value = products;
    } else {
      filteredProducts.value = products
          .where((p) => p.id.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }

  void prepareForm(Product? existingProduct) {
    if (existingProduct != null) {
      idController.text = existingProduct.id;
      nameController.text = existingProduct.name;
      descController.text = existingProduct.description;
      stockController.text = existingProduct.stock.toString();
      selectedImage.value = existingProduct.imagePath != null ? File(existingProduct.imagePath!) : null;
    } else {
      idController.clear();
      nameController.clear();
      descController.clear();
      stockController.clear();
      selectedImage.value = null;
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      selectedImage.value = File(pickedFile.path);
    }
  }

  Future<void> addProduct(Product product) async {
    await db.insert('products', product.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    loadProducts();
  }

  Future<void> updateStock(String id, int change) async {
    final index = products.indexWhere((p) => p.id == id);
    if (index != -1) {
      int newStock = products[index].stock + change;
      if (newStock < 0) newStock = 0;
      await db.update('products', {'stock': newStock}, where: 'id = ?', whereArgs: [id]);
      loadProducts();
    }
  }

  Future<void> deleteProduct(String id) async {
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
    loadProducts();
  }
}