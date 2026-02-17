import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mac_vendor_store/models/vendor.dart';

class VendorProvider extends StateNotifier<Vendor?>{
  VendorProvider():super(Vendor(id: '', fullName: '', email: '', state: '', locality: '', city: '', role: '', password: '',token: '',storeImage: '',storeDescription: ''));

  @override
  Vendor? get state => super.state;
  //Method to set vendor user state from json
  //purpose: updates the user state base on json String respresentaion of the user vendor object

  void setVendor(String vendorJson){
    state=Vendor.fromJson(vendorJson);
  }

  //Clear the vendor user state
  void signOut(){
    state=null;
  }

}
final vendorProvider=StateNotifierProvider<VendorProvider,Vendor?>((ref) =>VendorProvider() );