import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:riverpod_app/data/categories.dart';
import 'package:riverpod_app/model/catoegry.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_app/model/grocery_item.dart';

class NewItem extends StatefulWidget {
  const NewItem({super.key});

  @override
  State<NewItem> createState() => _NewItemState();
}

class _NewItemState extends State<NewItem> {
  final _formKey = GlobalKey<FormState>();
  String _enteredName = '';
  int _enterQuantity = 0;
  var _selectedCategory = categories[Categories.vegetables]!;
  bool isloading = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('Add new Item')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  maxLength: 50,
                  onSaved: (newValue) => _enteredName = newValue!,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                  ),
                  validator: (value) => (value == null ||
                          value.isEmpty ||
                          value.trim().length <= 1)
                      ? 'Please enter a name'
                      : null,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField(
                        value: _selectedCategory,
                        items: [
                          for (final category in categories.entries)
                            DropdownMenuItem(
                              value: category.value,
                              child: Row(
                                children: [
                                  Container(
                                    width: 16,
                                    height: 16,
                                    color: category.value.color,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(category.value.title),
                                ],
                              ),
                            )
                        ],
                        onChanged: (Category? value) {
                          setState(() {
                            _selectedCategory = value!;
                          });
                        },
                        decoration: const InputDecoration(
                          labelText: 'Category',
                        ),
                        validator: (value) =>
                            value == null ? 'Please select a category' : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        initialValue: '1',
                        keyboardType: TextInputType.number,
                        onSaved: (newValue) =>
                            _enterQuantity = int.parse(newValue!),
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                        ),
                        validator: (value) => (value == null ||
                                value.isEmpty ||
                                int.tryParse(value) == null ||
                                int.parse(value) <= 0)
                            ? 'Please enter a valid quantity'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        _formKey.currentState!.reset();
                      },
                      child: const Text('Reset'),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: isloading ? null : _saveItem,
                      child: isloading
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(),
                            )
                          : const Text('Add Item'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ));
  }

  void _saveItem() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        isloading = true;
      });
      final Uri url = Uri.https(
          'https://fluttertest-69c66-default-rtdb.firebaseio.com',
          '/shopping-list.json');
      // Send data to the server
      final http.Response response = await http.post(url,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'name': _enteredName,
            'quantity': _enterQuantity,
            'category': _selectedCategory.title
          }));
      final Map<String, dynamic> responseData = json.decode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.of(context).pop(GroceryItem(
            id: responseData['name'],
            name: _enteredName,
            category: _selectedCategory,
            quantity: _enterQuantity));
        log(response.body);
        log(response.statusCode as String);

        //Navigator.of(context).pop(GroceryItem(
        // id: DateTime.now().toString(),
        // name: _enteredName,
        // category: _selectedCategory,
        // quantity: _enterQuantity));
      }
    }
  }
}
