import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mac_vendor_store/gloabl_variables.dart';
import 'package:mac_vendor_store/models/order.dart';
import 'package:mac_vendor_store/services/manage_http_response.dart';
import 'package:shared_preferences/shared_preferences.dart';


class OrderController {
  
  uploadOrders({
    required String id,
    required String fullName,
    required String email,
    required String state,
    required String city,
    required String locality,
    required String productName,
    required int productPrice,
    required int quantity,
    required String category,
    required String image,
    required String buyerId,
    required String vendorId,
    required bool processing,
    required bool delivered,
    required context,
  }) async {
    try {
      
      final Order order = Order(
        id: id,
        fullName: fullName,
        email: email,
        state: state,
        city: city,
        locality: locality,
        productName: productName,
        productPrice: productPrice,
        quantity: quantity,
        category: category,
        image: image,
        buyerId: buyerId,
        vendorId: vendorId,
        processing: processing,
        delivered: delivered,
      );

      http.Response response = await http.post(
        Uri.parse("$uri/api/orders"),
        body: order.toJson(),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
         
        },
      );

      manageHttpResponse(
          response: response,
          context: context,
          onSuccess: () {
            showSnackBar(context, 'You have placed an order');
          });
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  Future<List<Order>> loadOrders({required String vendorId}) async {
    try {
      SharedPreferences preferences=await SharedPreferences.getInstance();
      String? token=preferences.getString('auth_token');

      http.Response response = await http
          .get(Uri.parse('$uri/api/orders/vendors/$vendorId'), headers: <String, String>{
        "Content-Type": 'application/json; charset=UTF-8',
        "x-auth-token":token!,
      },);

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);

        List<Order> orders =
            data.map((order) => Order.fromJson(order)).toList();
        return orders;
      } else {
        throw Exception('Failed to load orders');
      }
    } catch (e) {
      throw Exception('Error loading Orders');
    }
  }

  //Delete orders
  Future<void> deleteOrders({required String id, required context}) async {
    try {
      http.Response response = await http
          .delete(Uri.parse('$uri/api/orders/$id'), headers: <String, String>{
        "Content-Type": 'application/json; charset=UTF-8'
      });
      manageHttpResponse(
          response: response,
          context: context,
          onSuccess: () {
            manageHttpResponse(
                response: response,
                context: context,
                onSuccess: () {
                  showSnackBar(context, 'Order deleted successfully');
                });
          });



    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  Future<void> updateDeliveryStatus({required String id,required context})async{
    try {
     http.Response response= await http.patch(Uri.parse('$uri/api/orders/$id/delivered'),
      headers: <String, String>{
        "Content-Type": 'application/json; charset=UTF-8'
      },
      body:jsonEncode({"delivered":true,"processing":false,}) 
      );
      manageHttpResponse(response: response, context: context, onSuccess: (){
        showSnackBar(context, 'Order Updated');
      });
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  Future<void> cancelOrder({required String id,required context}) async {
    try {
     http.Response response= await http.patch(Uri.parse('$uri/api/orders/$id/processing'),
      headers: <String, String>{
        "Content-Type": 'application/json; charset=UTF-8'
      },
      body:jsonEncode({"processing":false,"delivered":false,}) 
      );
      manageHttpResponse(response: response, context: context, onSuccess: (){
        showSnackBar(context, 'Order cancelled');
      });
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }
}
