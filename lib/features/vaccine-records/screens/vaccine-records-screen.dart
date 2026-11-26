import 'package:flutter/material.dart';
import 'package:my_vaccine_app/features/shared/widgets/side_menu.dart';

class VaccineRecordsScreen extends StatelessWidget {
  VaccineRecordsScreen({super.key});

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: SideMenu(scaffoldKey: scaffoldKey),
      appBar: AppBar(
        title: const Text('Vaccination Records'),
      ),
      body: const Center(
        child: Text('Registros de Vacunación'),
      ),
    );
  }
}
