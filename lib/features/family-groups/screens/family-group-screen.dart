import 'package:flutter/material.dart';
import 'package:my_vaccine_app/features/shared/shared.dart';

class FamilyGroupsScreen extends StatelessWidget {
  FamilyGroupsScreen({super.key});

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: SideMenu(scaffoldKey: scaffoldKey),
      appBar: AppBar(
        title: const Text('Family Groups'),
      ),
      body: const Center(
        child: Text('Grupos Familiares'),
      ),
    );
  }
}
