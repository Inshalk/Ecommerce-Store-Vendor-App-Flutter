import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mac_vendor_store/views/screens/nav_screens/earnings_screen.dart';
import 'package:mac_vendor_store/views/screens/nav_screens/edit_screen.dart';
import 'package:mac_vendor_store/views/screens/nav_screens/orders_screen.dart';
import 'package:mac_vendor_store/views/screens/nav_screens/upload_screen.dart';
import 'package:mac_vendor_store/views/screens/nav_screens/vendor_profile_screen.dart';

class MainVendorScreen extends StatefulWidget {
  const MainVendorScreen({super.key});

  @override
  State<MainVendorScreen> createState() => _MainVendorScreenState();
}

class _MainVendorScreenState extends State<MainVendorScreen> {
  int _pageIndex=0;
  List<Widget> _pages=[
    EarningsScreen(),
    UploadScreen(),
    EditScreen(),
    OrderScreen(),
    VendorProfileScreen(),
  ];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _pageIndex,
        unselectedItemColor: Colors.grey,
        onTap: (value) {
          setState(() {
            _pageIndex=value;
          });
        },
        selectedItemColor: Colors.purple,
        type: BottomNavigationBarType.fixed,
        items: const[
        BottomNavigationBarItem(icon: Icon(CupertinoIcons.money_dollar),label: 'Earning'),
        BottomNavigationBarItem(icon: Icon(CupertinoIcons.upload_circle),label: 'Upload'),
        BottomNavigationBarItem(icon: Icon(Icons.edit),label: 'Edit'),
        BottomNavigationBarItem(icon: Icon(CupertinoIcons.shopping_cart),label: 'Orders'),
        BottomNavigationBarItem(icon: Icon(Icons.person),label: 'Profile'),


      ],),
      body: _pages[_pageIndex],
    );
  }
}