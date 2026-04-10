import 'package:flutter/material.dart';
import '../brands/brands_page.dart';
import '../models/models_page.dart';
import '../vehicles/vehicles_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget buildButton(BuildContext context, String title, Widget page) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 60),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
        child: Text(title, style: const TextStyle(fontSize: 18)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Concesionaria'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildButton(context, 'Gestión de Marcas', const BrandsPage()),
            buildButton(context, 'Gestión de Modelos', const ModelsPage()),
            buildButton(context, 'Gestión de Vehículos', const VehiclesPage()),
          ],
        ),
      ),
    );
  }
}