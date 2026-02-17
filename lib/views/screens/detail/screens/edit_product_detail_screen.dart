import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mac_vendor_store/controllers/product_controller.dart';
import 'package:mac_vendor_store/models/product.dart';

class EditProductDetailScreen extends StatefulWidget {
  final Product product;

  const EditProductDetailScreen({super.key, required this.product});

  @override
  State<EditProductDetailScreen> createState() =>
      _EditProductDetailScreenState();
}

class _EditProductDetailScreenState extends State<EditProductDetailScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ProductController _productController = ProductController();
  late TextEditingController productNameController;
  late TextEditingController productPriceController;
  late TextEditingController quantityController;
  late TextEditingController descriptionController;
  List<File>? pickedImages;

  @override
  void initState() {
    super.initState();
    productNameController = TextEditingController(
      text: widget.product.productName,
    );
    productPriceController = TextEditingController(
      text: widget.product.productPrice.toString(),
    );
    quantityController = TextEditingController(
      text: widget.product.quantity.toString(),
    );
    descriptionController = TextEditingController(
      text: widget.product.description,
    );
  }

  Future<void> _pickedImages() async {
    final pickedFiles = await ImagePicker().pickMultiImage();
    setState(() {
      pickedImages = pickedFiles.map((file) => File(file.path)).toList();
    });
  }

  Future<void> _updateProduct() async {
    if (_formKey.currentState!.validate()) {
      List<String> uploadedImages =
          pickedImages != null && pickedImages!.isNotEmpty
          ? await _productController.uploadImagesToCloudinary(
              pickedImages,
              widget.product,
            )
          : widget.product.images;

      final updatedProduct = Product(
        id: widget.product.id,
        productName: productNameController.text,
        productPrice: int.parse(productPriceController.text),
        quantity: int.parse(quantityController.text),
        description: descriptionController.text,
        category: widget.product.category,
        vendorId: widget.product.vendorId,
        fullName: widget.product.fullName,
        subCategory: widget.product.subCategory,
        images: pickedImages != null && pickedImages!.isNotEmpty
            ? uploadedImages
            : widget.product.images,
            averageRating: widget.product.averageRating,
            totalRatings: widget.product.totalRatings,
      );

      await _productController.updateProduct(product: updatedProduct, pickedImages: pickedImages, context: context);
    } else {
      print('fill all the feilds');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize:
            Size.fromHeight(MediaQuery.of(context).size.height * 0.20),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: 118,
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(
            image: DecorationImage(
                image: AssetImage('assets/icons/cartb.png'), fit: BoxFit.cover),
          ),
          child: Stack(
            children: [              
              Positioned(
                  left: 61,
                  top: 51,
                  child: Text(
                    'Edit Product Details',
                    style: GoogleFonts.lato(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  )),
            ],
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(            
              children: [
                // Product Name TextFormField
                TextFormField(
                  validator: (value) =>
                      value!.isEmpty ? "Enter product name" : null,
                  controller: productNameController,
                  decoration: const InputDecoration(labelText: 'Product Name'),
                ),
            
                // Price TextFormField
                TextFormField(
                  validator: (value) => value!.isEmpty ? "Enter price" : null,
                  controller: productPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price'),
                ),
            
                // Quantity TextFormField
                TextFormField(
                  validator: (value) => value!.isEmpty ? "Enter quantity" : null,
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
            
                // Description TextFormField
                TextFormField(
                  validator: (value) =>
                      value!.isEmpty ? "Enter description" : null,
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 20),
                //Display current product image
                if (widget.product.images.isNotEmpty)
                  Wrap(
                    spacing: 10,
                    children: widget.product.images.map((imageUrl) {
                      return InkWell(
                        onTap: () {
                          _pickedImages();
                        },
                        child: Image.network(imageUrl, width: 100, height: 100),
                      );
                    }).toList(),
                  ),
            
                const SizedBox(height: 20),
            
                if (pickedImages != null)
                  Wrap(
                    spacing: 10,
                    children: pickedImages!.map((image) {
                      return Image.file(image, width: 100, height: 100);
                    }).toList(),
                  ),
            
                  ElevatedButton(onPressed: ()async{
                    await _updateProduct();
                    
                  }, child: Text('Update product')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
