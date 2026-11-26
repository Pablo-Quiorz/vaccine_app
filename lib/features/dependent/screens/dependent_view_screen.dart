import 'package:flutter/material.dart';
import 'package:my_vaccine_app/features/dependent/domain/entities/dependent.dart';
import 'package:my_vaccine_app/features/dependent/infrastructure/repositories/dependent_repository_impl.dart';
import 'package:my_vaccine_app/features/shared/infrastructure/services/key_value_storage_service_impl.dart';
import 'package:my_vaccine_app/features/shared/widgets/side_menu.dart';

class DependentsListScreen extends StatelessWidget {
  DependentsListScreen({super.key});

  final DependentRepositoryImpl repository = DependentRepositoryImpl();
  final keyValueStorageService = KeyValueStorageServiceImpl();
  final token = '';

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      drawer: SideMenu(scaffoldKey: scaffoldKey),
      appBar: AppBar(
        title: const Text('Dependents'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => showAddDialog(context),
          ),
        ],
      ),
      body: const Center(
        child: Text('Gestión de Dependientes'),
      ),
    );
  }
}

class DependentDetailCard extends StatelessWidget {
  final Dependent dependent;

  const DependentDetailCard({super.key, required this.dependent});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.person),
        title: Text(dependent.name),
        subtitle: Text('DOB: ${dependent.dateOfBirth}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.medical_services),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

void showAddDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Agregar Nuevo Dependiente'),
        content: Form(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Guardar'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    },
  );
}
