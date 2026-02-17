import 'dart:convert';
import 'dart:io';

import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mac_vendor_store/gloabl_variables.dart';
import 'package:mac_vendor_store/models/vendor.dart';
import 'package:http/http.dart' as http;
import 'package:mac_vendor_store/provider/vendor_provider.dart';
import 'package:mac_vendor_store/services/manage_http_response.dart';
import 'package:mac_vendor_store/views/screens/authentication/login_screen.dart';
import 'package:mac_vendor_store/views/screens/main_vendor_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

final providerContainer = ProviderContainer();

class VendorAuthController {
  Future<void> signUpVendor(
      {required String fullName,
      required String email,
      required String password,
      required context}) async {
    try {
      Vendor vendor = Vendor(
          id: '',
          fullName: fullName,
          email: email,
          state: '',
          locality: '',
          city: '',
          role: '',
          password: password,
          token: ''
          );

      http.Response response = await http.post(
          Uri.parse("$uri/api/v2/vendor/signup"),
          body: vendor.toJson(),
          headers: <String, String>{
            "Content-Type": 'application/json; charset=UTF-8',
          });
      manageHttpResponse(
          response: response,
          context: context,
          onSuccess: () {
            showSnackBar(context, 'Vendor Account Created');
          });
    } catch (e) {
      showSnackBar(context, '$e');
    }
  }

  //code for reference before token lifespan

  // Future<void> signInVendor({
  //   required String email,
  //   required String password,
  //   required context,
  // }) async {
  //   try {
  //     http.Response response = await http.post(
  //         Uri.parse("$uri/api/v2/vendor/signin"),
  //         body: jsonEncode({"email": email, "password": password}),
  //         headers: <String, String>{
  //           "Content-Type": 'application/json; charset=UTF-8',
  //         });
  //     manageHttpResponse(
  //         response: response,
  //         context: context,
  //         onSuccess: () async {
  //           SharedPreferences preferences =
  //               await SharedPreferences.getInstance();
  //           //Extract the authentication token from the response body
  //           String token = jsonDecode(response.body)['token'];

  //           //store the authentication token securely in sharedPreference
  //           await preferences.setString('auth_token', token);

  //           //Encode the vendor data recived from the backend as json
  //           final vendorJson = jsonEncode(jsonDecode(response.body)['vendor']);
  //           providerContainer
  //               .read(vendorProvider.notifier)
  //               .setVendor(vendorJson);

  //           await preferences.setString('vendor', vendorJson);

  //           Navigator.of(context).pushAndRemoveUntil(
  //               MaterialPageRoute(builder: (context) {
  //             return MainVendorScreen();
  //           }), (route) => false);
  //           showSnackBar(context, "Signin succesfully");
  //         });
  //   } catch (e) {
  //     showSnackBar(context, '$e');
  //   }
  // }

  Future<void> signInVendor({
    required String email,
    required String password,
    required WidgetRef ref,
    required context,
  }) async {
    try {
      http.Response response = await http.post(
          Uri.parse("$uri/api/v2/vendor/signin"),
          body: jsonEncode({"email": email, "password": password}),
          headers: <String, String>{
            "Content-Type": 'application/json; charset=UTF-8',
          });
      manageHttpResponse(
          response: response,
          context: context,
          onSuccess: () async {
            //Access the shared prefrence for token and user data storage
          SharedPreferences preferences = await SharedPreferences.getInstance();
          //Extract the authToken from the response body
          String token = jsonDecode(response.body)['token'];

          //Store the Authentication token securely in shared preffrence
          await preferences.setString('auth_token', token);

          //Encode the user data recive from the backend as json
          final vendorJson = jsonEncode(jsonDecode(response.body));

          //Update the application state with the user data with riverpod
          ref.read(vendorProvider.notifier).setVendor(response.body);

          //Store the data in sharedPrefference for future use
          await preferences.setString('vendor', vendorJson);
          
          if(ref.read(vendorProvider)!.token.isNotEmpty){
             Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const MainVendorScreen()),
            (route) => false,
          );
          showSnackBar(context, "Account Login successfully");
          }

          });

          


    } catch (e) {
      showSnackBar(context, '$e');
    }
  }

  Future<void> upadteVendorData({
    required BuildContext context,
    required String id,
    required File? storeImage,
    required String storeDescription,
    required WidgetRef ref,
    
  }) async {
    try {
      final cloudinary = CloudinaryPublic("dhy0yndfd", "vbga2fwj");

      CloudinaryResponse imageResponse = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(storeImage!.path,
            identifier: 'pickedImage', folder: 'storeImage'),
      );

      String image = imageResponse.secureUrl;
      final http.Response response = await http.put(
        Uri.parse("$uri/api/vendor/$id"),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
        //Encode and update the data {state,city,locality} As json object
        body: jsonEncode({'storeImage': image, 'storeDesctiption':storeDescription}),
      );

      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () async {
          final updatedUser= jsonDecode(response.body);
          final userJson=jsonEncode(updatedUser);
          ref.read(vendorProvider.notifier).setVendor(userJson);

          
          showSnackBar(context, 'Data updated successfully');

        },
      );
    } catch (e) {
      showSnackBar(context, 'Error updating location');
    }
  }

  Future<void> signOutUser({
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      //Clear the token and user from the shredprefference
      await preferences.remove('auth_token');
      await preferences.remove('user');

      //clear the user state
      ref.read(vendorProvider.notifier).signOut();


      //Navigate the user back to the loginScreen
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) {
            return LoginScreen();
          },
        ),
        (route) => false,
      );

      showSnackBar(context, 'Sign out successfully');
    } catch (e) {
      showSnackBar(context, 'Error While Sign out: ${e} ');
    }
  }

  getUserData(context,WidgetRef ref) async{
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String? token=preferences.getString('auth_token');

      if(token==null){
        preferences.setString('auth_token', '');
      }

     var tokenResponse= await http.post(Uri.parse('$uri/vendor-tokenIsValid'),
       headers: <String, String>{
        "Content-Type": 'application/json; charset=UTF-8',
        "x-auth-token":token!,
      },
      );
    var response =jsonDecode(tokenResponse.body);

    if(response==true){
    http.Response userResponse= await http.get(Uri.parse('$uri/get-vendor'),
       headers: <String, String>{
        "Content-Type": 'application/json; charset=UTF-8',
        "x-auth-token":token,
      },
      );
    ref.read(vendorProvider.notifier).setVendor(userResponse.body);
    }


    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  
}
