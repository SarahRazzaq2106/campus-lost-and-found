enum ItemStatus { pending, approved, rejected }

class ItemModel {
  final String id;
  final String name;
  final String itemIdentity;
  final String description;
  final String location;
  final String date;
  final String category;
  final String imageUrl;
  final String serialNumber;
  final String color;
  final ItemStatus status;
  final String ownerId;

  ItemModel({
    required this.id,
    required this.name,
    required this.itemIdentity,
    required this.description,
    required this.location,
    required this.date,
    required this.category,
    required this.imageUrl,
    this.serialNumber = 'N/A',
    this.color = 'Unknown',
    this.status = ItemStatus.approved,
    this.ownerId = 'system',
  });

  bool verifyClaim(String providedSerial) {
    if (serialNumber == 'N/A') return true;
    return providedSerial.toLowerCase() == serialNumber.toLowerCase();
  }

  ItemModel copyWith({ItemStatus? status}) {
    return ItemModel(
      id: id,
      name: name,
      itemIdentity: itemIdentity,
      description: description,
      location: location,
      date: date,
      category: category,
      imageUrl: imageUrl,
      serialNumber: serialNumber,
      color: color,
      status: status ?? this.status,
      ownerId: ownerId,
    );
  }
}

List<ItemModel> dummyItems = [
  ItemModel(
    id: "1",
    name: "Blue Water Bottle",
    itemIdentity: "Tupperware Bottle",
    description: "I lost my blue Tupperware water bottle in the cafeteria.",
    location: "Cafeteria",
    date: "2024-04-12",
    category: "Lost",
    imageUrl: "https://via.placeholder.com/150",
    color: "Blue",
    status: ItemStatus.approved,
  ),
  ItemModel(
    id: "2",
    name: "Apple AirPods",
    itemIdentity: "AirPods Pro",
    description: "Found a pair of AirPods in Library, 2nd floor.",
    location: "Library",
    date: "2024-04-13",
    category: "Found",
    imageUrl: "https://via.placeholder.com/150",
    serialNumber: "SN12345",
    color: "White",
    status: ItemStatus.approved,
  ),
  ItemModel(
    id: "3",
    name: "Notebook",
    itemIdentity: "Spiral Notebook",
    description: "Black spiral notebook with physics notes.",
    location: "Room 304",
    date: "2024-04-10",
    category: "Lost",
    imageUrl: "https://via.placeholder.com/150",
    color: "Black",
    status: ItemStatus.approved,
  ),
];
