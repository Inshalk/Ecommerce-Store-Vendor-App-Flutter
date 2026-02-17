import 'dart:convert';
import 'dart:io';

import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';
import 'package:mac_vendor_store/gloabl_variables.dart';
import 'package:mac_vendor_store/models/product.dart';
import 'package:mac_vendor_store/services/manage_http_response.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProductController {
  Future<void> uploadProduct({
    required String productName,
    required int productPrice,
    required int quantity,
    required String description,
    required String category,
    required String vendorId,
    required String fullName,
    required String subCategory,
    required List<File>? pickedImages,
    required context,
  }) async {
    
    SharedPreferences preferences=await SharedPreferences.getInstance();
    String? token=preferences.getString('auth_token');

      if (pickedImages != null) {
        final cloudinary = CloudinaryPublic("dhy0yndfd", "vbga2fwj");
        List<String> images = [];
        for (var i = 0; i < pickedImages.length; i++) {
          CloudinaryResponse cloudinaryResponse = await cloudinary.uploadFile(
              CloudinaryFile.fromFile(pickedImages[i].path,
                  folder: productName));
        images.add(cloudinaryResponse.secureUrl);
        }

        if(category.isNotEmpty&&subCategory.isNotEmpty){
          final Product product=Product(id: '', productName: productName, productPrice: productPrice, quantity: quantity, description: description, category: category, vendorId: vendorId, fullName: fullName, subCategory: subCategory, images: images);
         http.Response response= await http.post(Uri.parse('$uri/api/add-product'),
          body: product.toJson(),
          headers: <String,String>{
            "Content-Type":"application/json; charset=UTF-8",
            "x-auth-token":token!,
          }
          );
          manageHttpResponse(response: response, context: context, onSuccess: (){
            showSnackBar(context, 'Product uploaded');
          });

        }else{
          showSnackBar(context, 'Select Category or Subcategory');
        }



      }else{
        showSnackBar(context, 'Select Image');
      }
    
  }

  Future<List<Product>> loadVendorsProducts(
      String vendorId) async {
    try {
        SharedPreferences preferences= await SharedPreferences.getInstance();
    String? token = preferences.getString('auth_token');

      http.Response response = await http.get(
          Uri.parse('$uri/api/products/vendor/$vendorId'),
          headers: <String, String>{
            "Content-Type": 'application/json; charset=UTF-8',
            "x-auth-token":token!,
          });
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;

        final List<Product> vendorProducts = data
            .map((product) => Product.fromMap(product as Map<String, dynamic>))
            .toList();
        return vendorProducts;
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to load products ');
      }
    } catch (e) {
      throw Exception('Failed to load products: $e ');
    }
  }

  Future<List<String>> uploadImagesToCloudinary(List<File>? pickedImages,Product product)async{
    final cloudinary = CloudinaryPublic("dhy0yndfd", "vbga2fwj");
      List<String> uploadImages = [];

      for(var image in pickedImages!){
      CloudinaryResponse cloudinaryResponse=  await cloudinary.uploadFile(CloudinaryFile.fromFile(image.path,folder: product.productName));
      uploadImages.add(cloudinaryResponse.secureUrl);
      }

      return uploadImages;

  }

  Future<void> updateProduct({
    required Product product,
    required List<File>? pickedImages,
    required BuildContext context,
  })async{
    SharedPreferences preferences=await SharedPreferences.getInstance();
    String? token= preferences.getString('auth_token');

    // List<String> images=product.images;

    if(pickedImages!=null){
      await uploadImagesToCloudinary(pickedImages, product);


      // final cloudinary = CloudinaryPublic("dhy0yndfd", "vbga2fwj");
      // List<String> images = [];
      //   for (var i = 0; i < pickedImages.length; i++) {
      //     CloudinaryResponse cloudinaryResponse = await cloudinary.uploadFile(
      //         CloudinaryFile.fromFile(pickedImages[i].path,
      //             folder: product.productName));
      //   images.add(cloudinaryResponse.secureUrl);
      //   }
    }

    final updateDateData=product.toMap();
    // updateDateData['images']=images;

   http.Response response= await http.put(Uri.parse('$uri/api/edit-product/${product.id}'),
    headers: <String, String>{
            "Content-Type": 'application/json; charset=UTF-8',
            "x-auth-token":token!,
          },
    body: jsonEncode(updateDateData),
    );

manageHttpResponse(response: response, context: context, onSuccess: (){
  showSnackBar(context, 'Product Upadeted successfully');
});

  }
}
