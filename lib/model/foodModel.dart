class FoodModel {
  final String name;
  final int price;
  final String image;
  final String category; // Foods / Vegetables / Fruits / Eggs / Chicken
  final String type;     // Veg / Non-Veg
  final double rating;

  FoodModel({
    required this.name,
    required this.price,
    required this.image,
    required this.category,
    this.type = "Veg",
    this.rating = 0.0,
  });

  get mrp => null;
}
