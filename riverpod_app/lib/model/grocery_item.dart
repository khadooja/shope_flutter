
import 'catoegry.dart';

class  GroceryItem {
  final String id;
  final String name;
  final Category category;
  final int quantity;
  //final bool isComplete;

  GroceryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    //this.isComplete = false,
  });
}
