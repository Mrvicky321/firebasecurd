import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  final CollectionReference users =
  FirebaseFirestore.instance.collection('users');

  // Create
  Future<void> addUser(String name, String age) async {
    await users.add({'name': name, 'age': int.parse(age)});
  }

  // Update
  Future<void> updateUser(String id, String newName) async {
    await users.doc(id).update({'name': newName});
  }

  // Delete
  Future<void> deleteUser(String id) async {
    await users.doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Firebase CRUD Example")),
      body: Column(
        children: [
          // Input Fields
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Enter Name"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Enter Age"),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  ageController.text.isNotEmpty) {
                addUser(nameController.text, ageController.text);
                nameController.clear();
                ageController.clear();
              }
            },
            child: const Text("Add User"),
          ),
          const SizedBox(height: 20),

          // Show Users
          Expanded(
            child: StreamBuilder(
              stream: users.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var docs = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index];
                    return ListTile(
                      title: Text("${data['name']}"),
                      subtitle: Text("Age: ${data['age']}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Update
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  TextEditingController updateController =
                                  TextEditingController(
                                      text: data['name']);
                                  return AlertDialog(
                                    title: const Text("Update User"),
                                    content: TextField(
                                      controller: updateController,
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          updateUser(
                                              data.id, updateController.text);
                                          Navigator.pop(context);
                                        },
                                        child: const Text("Update"),
                                      )
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                          // Delete
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteUser(data.id),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
