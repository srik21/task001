import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../controller/product_controller.dart';
import '../model/product_model.dart';

class AddProductScreen extends StatelessWidget {
  final Product? existingProduct;
  final ProductController controller = Get.find();
  final _formKey = GlobalKey<FormState>();

  AddProductScreen({super.key, this.existingProduct}) {
    // Initialize form fields through the controller
    controller.prepareForm(existingProduct);
  }

  void _saveProduct() {
    if (_formKey.currentState!.validate()) {
      final newProduct = Product(
        id: controller.idController.text.toUpperCase(),
        name: controller.nameController.text,
        description: controller.descController.text,
        stock: int.parse(controller.stockController.text),
        imagePath: controller.selectedImage.value?.path,
        timestamp: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
        addedBy: existingProduct?.addedBy ?? "AlgoBotix_User",
      );

      controller.addProduct(newProduct);
      Get.back();

      Get.snackbar(
        "Success",
        existingProduct == null ? "Product Added Successfully" : "Product Updated Successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green[800],
        margin: const EdgeInsets.all(15),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = existingProduct != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEditing ? "Update Product" : "New Product",
            style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImagePickerSection(),
              const SizedBox(height: 32),
              _buildTextField(
                controller: controller.idController,
                label: "Product ID",
                hint: "5-digit Alphanumeric",
                isId: true,
                enabled: !isEditing,
              ),
              _buildTextField(
                  controller: controller.nameController,
                  label: "Product Name",
                  hint: "Enter product name"
              ),
              _buildTextField(
                  controller: controller.descController,
                  label: "Description",
                  hint: "Brief product details",
                  maxLines: 3
              ),
              _buildTextField(
                  controller: controller.stockController,
                  label: "Current Stock",
                  hint: "0",
                  isNumber: true
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _saveProduct,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    isEditing ? "Update Inventory" : "Add to Inventory",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePickerSection() {
    return Center(
      child: Obx(() => Column(
        children: [
          GestureDetector(
            onTap: _showPickerOptions,
            child: Container(
              height: 140,
              width: 140,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.blueAccent.withOpacity(0.2), width: 2),
                image: controller.selectedImage.value != null
                    ? DecorationImage(image: FileImage(controller.selectedImage.value!), fit: BoxFit.cover)
                    : null,
              ),
              child: controller.selectedImage.value == null
                  ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.blueAccent),
                  SizedBox(height: 8),
                  Text("Add Photo", style: TextStyle(color: Colors.blueAccent, fontSize: 12)),
                ],
              )
                  : null,
            ),
          ),
          if (controller.selectedImage.value != null)
            TextButton.icon(
              onPressed: _showPickerOptions,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text("Change Image"),
            ),
        ],
      )),
    );
  }

  void _showPickerOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Wrap(
          children: [
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.camera_alt)),
              title: const Text("Take a Photo"),
              onTap: () { Get.back(); controller.pickImage(ImageSource.camera); },
            ),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.photo_library)),
              title: const Text("Choose from Gallery"),
              onTap: () { Get.back(); controller.pickImage(ImageSource.gallery); },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool isId = false,
    int maxLines = 1,
    bool isNumber = false,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black54)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            enabled: enabled,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            decoration: InputDecoration(
              hintText: hint,
              filled: !enabled,
              fillColor: enabled ? Colors.transparent : Colors.grey[50],
              prefixIcon: isId ? const Icon(Icons.vpn_key_outlined, size: 20) : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return "This field is required";
              if (isId && (value.length != 5 || !RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value))) {
                return "ID must be exactly 5 alphanumeric characters";
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}