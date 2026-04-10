import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VehicleForm extends StatefulWidget {
  final DocumentSnapshot? vehicle;

  const VehicleForm({super.key, this.vehicle});

  @override
  State<VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<VehicleForm> {
  final codeController = TextEditingController();
  final plateController = TextEditingController();
  final descriptionController = TextEditingController();

  DocumentReference? selectedModel;
  String? fuelType;
  String? vehicleType;

  @override
  void initState() {
    super.initState();

    if (widget.vehicle != null) {
      codeController.text = widget.vehicle!['code'];
      plateController.text = widget.vehicle!['plate'];
      descriptionController.text = widget.vehicle!['description'];
      selectedModel = widget.vehicle!['modelId'];
      fuelType = widget.vehicle!['fuelType'];
      vehicleType = widget.vehicle!['vehicleType'];
    }
  }

  void saveVehicle() async {
    if (codeController.text.isEmpty ||
        plateController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        selectedModel == null ||
        fuelType == null ||
        vehicleType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todos los campos son obligatorios')),
      );
      return;
    }

    if (widget.vehicle == null) {
      await FirebaseFirestore.instance.collection('vehicles').add({
        'code': codeController.text,
        'plate': plateController.text,
        'description': descriptionController.text,
        'modelId': selectedModel,
        'fuelType': fuelType,
        'vehicleType': vehicleType,
      });
    } else {
      await FirebaseFirestore.instance
          .collection('vehicles')
          .doc(widget.vehicle!.id)
          .update({
        'code': codeController.text,
        'plate': plateController.text,
        'description': descriptionController.text,
        'modelId': selectedModel,
        'fuelType': fuelType,
        'vehicleType': vehicleType,
      });
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    codeController.dispose();
    plateController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.vehicle == null ? 'Nuevo Vehículo' : 'Editar Vehículo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: 'Código'),
              ),
              TextField(
                controller: plateController,
                decoration: const InputDecoration(labelText: 'Placa'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              const SizedBox(height: 10),

              StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance.collection('models').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final models = snapshot.data!.docs;

                  return DropdownButtonFormField<DocumentReference>(
                    initialValue: selectedModel, // ✅ CORREGIDO
                    hint: const Text('Seleccionar modelo'),
                    items: models.map((model) {
                      return DropdownMenuItem<DocumentReference>(
                        value: model.reference,
                        child: Text(model['name']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedModel = value;
                      });
                    },
                  );
                },
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                initialValue: fuelType, // ✅ CORREGIDO
                hint: const Text('Tipo de combustible'),
                items: ['Gasolina', 'Diesel']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    fuelType = value;
                  });
                },
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                initialValue: vehicleType, // ✅ CORREGIDO
                hint: const Text('Tipo de vehículo'),
                items: [
                  'Turismo',
                  'SUV',
                  'Pick Up',
                  'Hatchback',
                  'Camioneta'
                ]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    vehicleType = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: saveVehicle,
                child: const Text('Guardar'),
              )
            ],
          ),
        ),
      ),
    );
  }
}