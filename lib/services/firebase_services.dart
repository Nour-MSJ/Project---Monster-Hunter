import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

FirebaseFirestore db = FirebaseFirestore.instance;
Future<List> getMonstruos() async {
  List monstruos = [];
  CollectionReference collectionReferenceMonstruos = db.collection('monstruos');

  QuerySnapshot queryMonstruos = await collectionReferenceMonstruos.get();

  for (var documento in queryMonstruos.docs) {
    final Map<String, dynamic> data = documento.data() as Map<String, dynamic>;
    final monstruo = {
      "nombre": data['nombre'],
      "uid": documento.id,
      "imagen": data['imagen'],
      "cazado": data['cazado'],
    };

    monstruos.add(monstruo);
  }

  return monstruos;
}

Future<void> insertarMonstruo(String nombre, String urlImagen) async {
  await db.collection("monstruos").add({
    'nombre': nombre,
    "imagen": urlImagen,
    "cazado": false,
  });
}

Future<void> actualizarMonstruo(
  String uid,
  String nuevoNombre,
  String? urlImagen,
) async {
  Map<String, dynamic> datos = {"nombre": nuevoNombre};
  if (urlImagen != null) {
    datos["imagen"] = urlImagen;
  }
  await db.collection("monstruos").doc(uid).update(datos);
}

Future<void> eliminarMonstruo(String uid) async {
  await db.collection('monstruos').doc(uid).delete();
}

Future<XFile?> getImage() async {
  final ImagePicker picker = ImagePicker();
  final XFile? imagen = await picker.pickImage(source: ImageSource.gallery);
  return imagen;
}

final FirebaseStorage storage = FirebaseStorage.instance;
Future<String> uploadImage(File imagen) async {
  print(imagen.path);
  final String nameFile = imagen.path.split("/").last;
  final Reference ref = storage.ref().child("imagen").child(nameFile);
  final UploadTask uploadTask = ref.putFile(imagen);
  print(uploadTask);
  final TaskSnapshot snapshot = await uploadTask.whenComplete(() => true);
  print(snapshot);
  final String url = await snapshot.ref.getDownloadURL();
  print(url);
  return url;
}
