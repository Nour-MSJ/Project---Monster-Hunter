import 'dart:io';

import 'package:cuaderno_caza/services/firebase_services.dart';
import 'package:flutter/material.dart';

class InsertarMonstruoScreen extends StatefulWidget {
  const InsertarMonstruoScreen({super.key});

  @override
  State<InsertarMonstruoScreen> createState() => _InsertarMonstruoScreenState();
}

class _InsertarMonstruoScreenState extends State<InsertarMonstruoScreen> {
  TextEditingController monstruoController = TextEditingController(text: "");
  File? imagen_to_upload;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Insertar Monstruo')),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            TextField(
              controller: monstruoController,
              decoration: InputDecoration(
                hintText: 'Inserta un nombre de un Monstruo',
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final imagen = await getImage();
                setState(() {
                  if (imagen != null) {
                    imagen_to_upload = File(imagen.path);
                  }
                });
              },
              child: const Text("Seleccionar una Imagen"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (monstruoController.text.isEmpty ||
                    imagen_to_upload == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Faltan datos, debes poner nombre y foto."),
                      backgroundColor: Colors.red,
                      duration: Duration(seconds: 2),
                    ),
                  );
                  return;
                } else {
                  final String urlImagen = await uploadImage(imagen_to_upload!);
                  await insertarMonstruo(
                    monstruoController.text,
                    urlImagen,
                  ).then((_) {
                    Navigator.pop(context);
                  });
                }
              },
              child: Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
