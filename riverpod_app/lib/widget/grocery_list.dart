import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:riverpod_app/data/categories.dart';
import 'package:riverpod_app/data/dummy_items.dart';
import 'package:riverpod_app/model/grocery_item.dart';
import 'package:riverpod_app/widget/new_item.dart';
import 'package:http/http.dart' as http;

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => _GroceryListState();
}

class _GroceryListState extends State<GroceryList> {
  final List<GroceryItem> _groceryItems = [];
  bool isloading = true;
  String? _error;
  // @override
  _loadItems() async {
    final Uri url = Uri.https(
        'https://fluttertest-69c66-default-rtdb.firebaseio.com',
        '/shopping-list.json');
    try {
      final http.Response response = await http.get(url);
      if (response.statusCode >= 404) {
        setState(() {
          _error = 'Something went wrong';
        });
        return;
      }
      if (response.body == 'null') {
        setState(() {
          isloading = false;
        });
        return;
      }
      final Map<String, dynamic> loadedtData = json.decode(response.body);

      final List<GroceryItem> lodeditems = [];
      for (final item in loadedtData.entries) {
        final category = categories.entries
            .firstWhere(
                (catItem) => catItem.value.title == item.value['category'])
            .value;
        lodeditems.add(GroceryItem(
            id: item.key,
            name: item.value['name'],
            quantity: item.value['quantity'],
            category: category));
      }
      setState(() {
        _groceryItems.addAll(lodeditems);
        isloading = false;
      });
    } catch (err) {
      setState(() {
        _error = 'Failed to fetch data<please try again later';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    Widget contect = const Center(
      child: Text('No items added yet.'),
    );
    if (isloading) {
      contect = const Center(
        child: CircularProgressIndicator(),
      );
    }
    if (_groceryItems.isNotEmpty) {
      contect = ListView.builder(
        itemCount: _groceryItems.length,
        itemBuilder: (context, index) {
          return Dismissible(
            key: ValueKey(_groceryItems[index].id),
            direction: DismissDirection.endToStart,
            onDismissed: (direction) {
              removeitem(groceryItems[index]);
            },
            child: ListTile(
              title: Text(_groceryItems[index].name),
              leading: Container(
                height: 24,
                width: 24,
                color: _groceryItems[index].category.color,
              ),
              trailing: Text('x${_groceryItems[index].quantity}'),
            ),
          );
        },
      );
    }
    if (_error != null) {
      contect = Center(
        child: Text(_error!),
      );
    }
    return Scaffold(
        appBar: AppBar(
          title: const Text('Grocery List'),
          actions: [
            IconButton(
              onPressed: _addItem,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        body: contect);
  }

  void removeitem(GroceryItem item) async {
    final index = _groceryItems.indexOf(item);
    setState(() {
      _groceryItems.remove(item);
    });

    final Uri url = Uri.https(
        'https://fluttertest-69c66-default-rtdb.firebaseio.com',
        '/shopping-list/${item.id}.json');
    final res = await http.delete(url);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Deleted ${item.name}')));
    if (res.statusCode >= 400) {
      setState(() {
        _groceryItems.insert(index, item);
      });
    }
  }

  _addItem() async {
    final newItem = await Navigator.push<GroceryItem>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const NewItem(), // Replace with NewItem() when implemented
      ),
    );
    if (newItem == null) {
      return;
    }
    setState(() {
      _groceryItems.add(newItem);
    });
  }
}
