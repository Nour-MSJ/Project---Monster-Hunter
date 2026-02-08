import 'dart:io';

import 'package:cuaderno_caza/services/firebase_services.dart';
import 'package:flutter/material.dart';

class ActualizarMonstruoScreen extends StatefulWidget {
  const ActualizarMonstruoScreen({super.key});

  @override
  State<ActualizarMonstruoScreen> createState() =>
      _ActualizarMonstruoScreenState();
}

class _ActualizarMonstruoScreenState extends State<ActualizarMonstruoScreen> {
  TextEditingController monstruoController = TextEditingController(text: "");
  File? imagen_to_upload;

  @override
  Widget build(BuildContext context) {
    final Map argumentos = ModalRoute.of(context)!.settings.arguments as Map;
    monstruoController.text = argumentos['nombre'];

    if (monstruoController.text.isEmpty) {
      monstruoController.text = argumentos['nombre'];
    }

    return Scaffold(
      appBar: AppBar(title: Text('Actualizar Monstruo')),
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
              child: const Text("Cambiar Imagen"),
            ),

            ElevatedButton(
              onPressed: () async {
                String? urlFinal;
                if (imagen_to_upload != null) {
                  urlFinal = await uploadImage(imagen_to_upload!);
                }
                await actualizarMonstruo(
                  argumentos['uid'],
                  monstruoController.text,
                  urlFinal,
                ).then((value) {
                  Navigator.pop(context);
                });
              },
              child: const Text('Actualizar'),
            ),
          ],
        ),
      ),
    );
  }
}
