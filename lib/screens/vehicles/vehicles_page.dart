import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'vehicle_form.dart';

class VehiclesPage extends StatelessWidget {
  const VehiclesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehículos'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('vehicles').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final vehicles = snapshot.data!.docs;

          return ListView.builder(
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];

              return FutureBuilder<DocumentSnapshot>(
                future: vehicle['modelId'].get(),
                builder: (context, modelSnapshot) {
                  if (!modelSnapshot.hasData) {
                    return const ListTile(title: Text('Cargando...'));
                  }

                  final model = modelSnapshot.data!;

                  return FutureBuilder<DocumentSnapshot>(
                    future: model['brandId'].get(),
                    builder: (context, brandSnapshot) {
                      if (!brandSnapshot.hasData) {
                        return const ListTile(title: Text('Cargando...'));
                      }

                      final brand = brandSnapshot.data!;

                      return ListTile(
                        title: Text(vehicle['plate']),
                        subtitle: Text(
                          'Modelo: ${model['name']} - Marca: ${brand['name']}\n'
                          'Combustible: ${vehicle['fuelType']} | Tipo: ${vehicle['vehicleType']}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            FirebaseFirestore.instance
                                .collection('vehicles')
                                .doc(vehicle.id)
                                .delete();
                          },
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VehicleForm(vehicle: vehicle),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const VehicleForm(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}