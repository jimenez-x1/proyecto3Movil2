import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ModelForm extends StatefulWidget {
  final DocumentSnapshot? model;

  const ModelForm({super.key, this.model});

  @override
  State<ModelForm> createState() => _ModelFormState();
}

class _ModelFormState extends State<ModelForm> {
  final codeController = TextEditingController();
  final nameController = TextEditingController();

  DocumentReference? selectedBrand;

  @override
  void initState() {
    super.initState();

    if (widget.model != null) {
      codeController.text = widget.model!['code'];
      nameController.text = widget.model!['name'];
      selectedBrand = widget.model!['brandId'];
    }
  }

  void saveModel() async {
    if (codeController.text.isEmpty ||
        nameController.text.isEmpty ||
        selectedBrand == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todos los campos son obligatorios')),
      );
      return;
    }

    if (widget.model == null) {
      await FirebaseFirestore.instance.collection('models').add({
        'code': codeController.text,
        'name': nameController.text,
        'brandId': selectedBrand,
      });
    } else {
      await FirebaseFirestore.instance
          .collection('models')
          .doc(widget.model!.id)
          .update({
        'code': codeController.text,
        'name': nameController.text,
        'brandId': selectedBrand,
      });
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    codeController.dispose();
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.model == null ? 'Nuevo Modelo' : 'Editar Modelo'),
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
            const SizedBox(height: 10),

            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('brands').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final brands = snapshot.data!.docs;

                return DropdownButtonFormField<DocumentReference>(
                  initialValue: selectedBrand, // ✅ CORREGIDO
                  hint: const Text('Seleccionar marca'),
                  items: brands.map((brand) {
                    return DropdownMenuItem<DocumentReference>(
                      value: brand.reference,
                      child: Text(brand['name']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedBrand = value;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: saveModel,
              child: const Text('Guardar'),
            )
          ],
        ),
      ),
    );
  }
}