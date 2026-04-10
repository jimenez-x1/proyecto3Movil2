import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BrandForm extends StatefulWidget {
  final DocumentSnapshot? brand;

  const BrandForm({super.key, this.brand});

  @override
  State<BrandForm> createState() => _BrandFormState();
}

class _BrandFormState extends State<BrandForm> {
  final codeController = TextEditingController();
  final nameController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.brand != null) {
      codeController.text = widget.brand!['code'];
      nameController.text = widget.brand!['name'];
    }
  }

  void saveBrand() {
    if (widget.brand == null) {
      FirebaseFirestore.instance.collection('brands').add({
        'code': codeController.text,
        'name': nameController.text,
      });
    } else {
      FirebaseFirestore.instance
          .collection('brands')
          .doc(widget.brand!.id)
          .update({
        'code': codeController.text,
        'name': nameController.text,
      });
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.brand == null ? 'Nueva Marca' : 'Editar Marca'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: codeController,
              decoration: const InputDecoration(labelText: 'Código'),
            ),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveBrand,
              child: const Text('Guardar'),
            )
          ],
        ),
      ),
    );
  }
}