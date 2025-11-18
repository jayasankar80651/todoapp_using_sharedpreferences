import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TodoUsingSharedPreferences extends StatefulWidget {
  TodoUsingSharedPreferences({super.key});

  @override
  State<TodoUsingSharedPreferences> createState() =>
      _TodoUsingSharedPreferencesState();
}

class _TodoUsingSharedPreferencesState
    extends State<TodoUsingSharedPreferences> {
  List<Map<String, dynamic>> todos = [];

  TextEditingController todoController = TextEditingController();
  void initState() {
    super.initState();
    loadTodos();
  }

  Future<void> loadTodos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? saveData = prefs.getString("todos");
    if (saveData != null) {
      setState(() {
        todos = List<Map<String, dynamic>>.from(jsonDecode(saveData));
      });
    }
  }

  void toggleTodos(int index) {
    setState(() {
      todos[index]["completed"] = !todos[index]["completed"];
    });
    saveTodos();
  }

  void deleteTodo(int index) {
    setState(() {
      todos.removeAt(index);
    });
    saveTodos();
  }

  Future<void> saveTodos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('todos', jsonEncode(todos));
  }

  void addTodo() {
    if (todoController.text.isEmpty) {
      return;
    }
    setState(() {
      todos.add({'task': todoController.text, "completed": false});
      todoController.clear();
    });
    saveTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Todo App "),backgroundColor: Colors.blue,),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: todoController,
                    decoration: InputDecoration(
                      hintText: "enter task",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 5),
                ElevatedButton(
                  onPressed: () {
                    addTodo();
                  },
                  child: Text("Add"),
                ),
              ],
            ),
            Expanded(
              child: todos.isEmpty
                  ? Center(child: Text("no task yets"))
                  : ListView.builder(
                      itemCount: todos.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: Checkbox(
                            value: todos[index]['completed'],
                            onChanged: (value) {
                              toggleTodos(index);
                            },
                          ),
                          title: Text(
                            todos[index]['task'],
                            style: TextStyle(
                              decoration: todos[index]['completed']
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          trailing: IconButton(
                            onPressed: () {
                              deleteTodo(index);
                            },
                            icon: Icon(Icons.delete, color: Colors.red),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
