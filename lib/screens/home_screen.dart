import 'package:cuaderno_caza/services/firebase_services.dart';
import 'package:flutter/material.dart';

Future<void> marcarComoCazado(String uid, bool estadoActual) async {
  await db.collection("monstruos").doc(uid).update({"cazado": !estadoActual});
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cuaderno de Caza')),
      body: FutureBuilder(
        future: getMonstruos(),
        builder: ((context, snapshot) {
          if (snapshot.hasData) {
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              padding: const EdgeInsets.all(10),
              itemCount: snapshot.data?.length,
              itemBuilder: (context, index) {
                return Dismissible(
                  onDismissed: (direction) async {
                    await eliminarMonstruo(snapshot.data?[index]['uid']);
                    setState(() {
                      snapshot.data?.removeAt(index);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Monstruo eliminado")),
                    );
                  },
                  confirmDismiss: (direction) async {
                    bool result = false;

                    result = await showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text(
                            '¿Seguro que desea borrar ${snapshot.data?[index]['nombre']}?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                return Navigator.pop(context, false);
                              },
                              child: Text("Cancelar"),
                            ),
                            TextButton(
                              onPressed: () {
                                return Navigator.pop(context, true);
                              },
                              child: Text("Borrar"),
                            ),
                          ],
                        );
                      },
                    );
                    return result;
                  },
                  background: Container(
                    color: Colors.red,
                    child: Icon(Icons.delete),
                  ),
                  direction: DismissDirection.startToEnd,
                  key: Key(snapshot.data?[index]['uid']),
                  child: Card(
                    margin: const EdgeInsets.all(10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: InkWell(
                      onTap: () async {
                        await Navigator.pushNamed(
                          context,
                          'actualizar',
                          arguments: {
                            "nombre": snapshot.data?[index]['nombre'],
                            "uid": snapshot.data?[index]["uid"],
                            "imagen": snapshot.data?[index]["imagen"],
                          },
                        );
                        setState(() {});
                      },
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                height: 150,
                                width: 150,
                                decoration: BoxDecoration(
                                  color: Colors.blueGrey[50],
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(15),
                                    topRight: Radius.circular(15),
                                  ),
                                  image: snapshot.data?[index]['imagen'] != null
                                      ? DecorationImage(
                                          image: NetworkImage(
                                            snapshot.data?[index]['imagen'],
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: snapshot.data?[index]['imagen'] == null
                                    ? const Center(
                                        child: Icon(
                                          Icons.image,
                                          size: 50,
                                          color: Colors.red,
                                        ),
                                      )
                                    : null,
                              ),
                              if (snapshot.data?[index]['cazado'] == true)
                                Positioned(
                                  top: 10,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: Color.fromARGB(255, 0, 0, 0),
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(10),
                                        bottomLeft: Radius.circular(10),
                                      ),
                                    ),
                                    child: const Text(
                                      "Cazado",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    snapshot.data?[index]['nombre'] ??
                                        'Sin Nombre',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                                InkWell(
                                  onTap: () async {
                                    await marcarComoCazado(
                                      snapshot.data?[index]['uid'],
                                      snapshot.data?[index]['cazado'] ?? false,
                                    );
                                    setState(() {});
                                  },
                                  child: Image.asset(
                                    (snapshot.data?[index]['cazado'] ?? false)
                                        ? 'assets/sword_on.png'
                                        : 'assets/sword_off.png',
                                    width: 30,
                                    color:
                                        (snapshot.data?[index]['cazado'] ??
                                            false)
                                        ? Colors.black
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          } else {
            return Center(child: CircularProgressIndicator());
          }
        }),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, 'insertar');
          setState(() {});
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
