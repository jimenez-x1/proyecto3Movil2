import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'model_form.dart';

class ModelsPage extends StatelessWidget {
  const ModelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modelos'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('models').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final models = snapshot.data!.docs;

          return ListView.builder(
            itemCount: models.length,
            itemBuilder: (context, index) {
              final model = models[index];

              return FutureBuilder<DocumentSnapshot>(
                future: model['brandId'].get(),
                builder: (context, brandSnapshot) {
                  if (!brandSnapshot.hasData) {
                    return const ListTile(title: Text('Cargando...'));
                  }

                  final brand = brandSnapshot.data!;

                  return ListTile(
                    title: Text(model['name']),
                    subtitle: Text('Marca: ${brand['name']}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        FirebaseFirestore.instance
                            .collection('models')
                            .doc(model.id)
                            .delete();
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ModelForm(model: model),
                        ),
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
              builder: (_) => const ModelForm(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}