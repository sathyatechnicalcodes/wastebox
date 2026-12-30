class WasteItemInfo {
  const WasteItemInfo({
    required this.name,
    required this.category,
    required this.mainCategory,
    required this.binName,
    required this.disposalTag,
    required this.description,
    required this.tip,
    required this.keywords,
  });

  final String name;
  final String category;
  final String mainCategory;
  final String binName;
  final String disposalTag;
  final String description;
  final String tip;
  final List<String> keywords;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        mainCategory.toLowerCase().contains(q) ||
        binName.toLowerCase().contains(q) ||
        disposalTag.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q) ||
        tip.toLowerCase().contains(q) ||
        keywords.any((k) => k.toLowerCase().contains(q));
  }
}

List<WasteItemInfo> wasteItemsForCategory(String mainCategory) =>
    kWasteItemsCatalog
        .where((item) => item.mainCategory == mainCategory)
        .toList();

const List<WasteItemInfo> kWasteItemsCatalog = [
  // Wet Waste (Green Bin)
  WasteItemInfo(
    name: 'Vegetable Peels',
    category: 'Organic',
    mainCategory: 'Wet Waste',
    binName: 'Green Bin',
    disposalTag: 'Compostable',
    description:
        'Skins, stalks, and trimmings from potatoes, carrots, onions, and greens.',
    tip: 'Great for composting — breaks down naturally into rich soil.',
    keywords: ['vegetable', 'veggie', 'peels', 'food', 'kitchen', 'wet', 'green'],
  ),
  WasteItemInfo(
    name: 'Fruit Waste',
    category: 'Organic',
    mainCategory: 'Wet Waste',
    binName: 'Green Bin',
    disposalTag: 'Compostable',
    description:
        'Banana peels, apple cores, mango skins, and spoiled fruit pieces.',
    tip: 'Remove any plastic fruit stickers before dropping into the green bin.',
    keywords: ['fruit', 'peel', 'banana', 'apple', 'mango', 'food', 'wet'],
  ),
  WasteItemInfo(
    name: 'Leftover Food',
    category: 'Organic',
    mainCategory: 'Wet Waste',
    binName: 'Green Bin',
    disposalTag: 'Compostable',
    description:
        'Cooked rice, bread, curry, pasta, and unfinished meals from the kitchen.',
    tip: 'Keep leftover food out of plastic bags and separate from dry waste.',
    keywords: ['leftover', 'food', 'rice', 'bread', 'meal', 'scraps', 'wet'],
  ),
  WasteItemInfo(
    name: 'Coffee Grounds & Tea Leaves',
    category: 'Organic',
    mainCategory: 'Wet Waste',
    binName: 'Green Bin',
    disposalTag: 'Compostable',
    description:
        'Used coffee grounds, loose tea leaves, and biodegradable filter waste.',
    tip: 'Remove staples or synthetic tea bags before composting.',
    keywords: ['coffee', 'tea', 'grounds', 'leaves', 'organic', 'wet'],
  ),
  WasteItemInfo(
    name: 'Garden Leaves & Flowers',
    category: 'Organic',
    mainCategory: 'Wet Waste',
    binName: 'Green Bin',
    disposalTag: 'Compostable',
    description:
        'Fallen leaves, small plant trimmings, grass clippings, and dried flowers.',
    tip: 'Mix dry leaves with wet kitchen waste for balanced compost.',
    keywords: ['garden', 'leaves', 'flowers', 'plant', 'grass', 'wet'],
  ),

  // Dry Waste (Blue Bin)
  WasteItemInfo(
    name: 'Paper',
    category: 'Paper',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Recyclable',
    description: 'Clean writing sheets, notebooks, envelopes, and office paper.',
    tip: 'Keep paper dry and remove metal spirals or plastic covers first.',
    keywords: ['paper', 'notebook', 'office', 'pages', 'sheets', 'dry'],
  ),
  WasteItemInfo(
    name: 'Cardboard',
    category: 'Paper',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Recyclable',
    description: 'Delivery cartons, shoe boxes, and clean packaging cardboard.',
    tip: 'Flatten boxes to save space; avoid grease-soaked pizza boxes.',
    keywords: ['paper', 'cardboard', 'carton', 'box', 'packaging', 'dry'],
  ),
  WasteItemInfo(
    name: 'Plastic Bottles',
    category: 'Plastic',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Recyclable',
    description: 'Empty water, juice, and soft-drink PET bottles.',
    tip: 'Rinse and crush bottles before dropping them into the blue bin.',
    keywords: ['plastic', 'bottle', 'bottles', 'pet', 'water', 'drink', 'dry'],
  ),
  WasteItemInfo(
    name: 'Glass',
    category: 'General',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Recyclable',
    description: 'Clean glass bottles, food jars, and beverage containers.',
    tip: 'Rinse jars first and wrap any broken glass safely before disposal.',
    keywords: ['glass', 'jar', 'bottle', 'bottles', 'container', 'dry'],
  ),
  WasteItemInfo(
    name: 'Newspaper & Magazines',
    category: 'Paper',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Recyclable',
    description: 'Daily newspapers, flyers, catalogs, and dry printed magazines.',
    tip: 'Bundle dry newspapers together away from wet food waste.',
    keywords: ['paper', 'newspaper', 'magazine', 'pamphlet', 'print', 'dry'],
  ),
  WasteItemInfo(
    name: 'Plastic Food Containers',
    category: 'Plastic',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Recyclable',
    description: 'Rigid takeaway boxes, yogurt tubs, and clean plastic jars.',
    tip: 'Wash out leftover oil or sauce so the plastic can be recycled.',
    keywords: ['plastic', 'container', 'tub', 'box', 'takeaway', 'jar', 'dry'],
  ),
  WasteItemInfo(
    name: 'Aluminum Cans & Metal Tins',
    category: 'Plastic',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Recyclable',
    description: 'Soda cans, food tins, and clean dry metal containers.',
    tip: 'Rinse cans thoroughly before recycling with dry waste.',
    keywords: ['can', 'tin', 'aluminum', 'metal', 'drink', 'recycle', 'dry'],
  ),

  // Hazardous Waste (Red Bin)
  WasteItemInfo(
    name: 'Batteries',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    description: 'Used AA/AAA, button cell, rechargeable, and phone batteries.',
    tip: 'Never throw batteries in regular trash; tape terminals and use red bin drop-off.',
    keywords: ['batteries', 'battery', 'aa', 'aaa', 'lithium', 'cell', 'hazardous'],
  ),
  WasteItemInfo(
    name: 'Expired Medicines',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    description: 'Outdated tablets, syrups, ointments, and unused prescriptions.',
    tip: 'Do not flush medicines down the sink; keep sealed for safe disposal.',
    keywords: ['medicine', 'medicines', 'tablet', 'syrup', 'medical', 'hazardous'],
  ),
  WasteItemInfo(
    name: 'Paint & Chemicals',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    description: 'Leftover paint tins, thinners, pesticides, and harsh cleaners.',
    tip: 'Keep containers tightly closed and never mix with wet or dry waste.',
    keywords: ['paint', 'chemical', 'chemicals', 'cleaner', 'pesticide', 'hazardous'],
  ),
  WasteItemInfo(
    name: 'CFL & LED Bulbs',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    description: 'Burnt-out CFL tubes, LED bulbs, and fragile lighting glass.',
    tip: 'Wrap bulbs carefully so they do not break; dispose in the red bin.',
    keywords: ['bulb', 'bulbs', 'cfl', 'led', 'lamp', 'glass', 'hazardous'],
  ),
  WasteItemInfo(
    name: 'E-Waste & Chargers',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    description: 'Damaged cables, old chargers, earphones, and broken gadgets.',
    tip: 'Electronic parts contain toxic metals — always recycle at an e-waste point.',
    keywords: ['e-waste', 'charger', 'chargers', 'cable', 'electronics', 'hazardous'],
  ),
  WasteItemInfo(
    name: 'Aerosol & Spray Cans',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    description: 'Pressurized insecticide sprays, deodorants, and chemical cans.',
    tip: 'Never puncture or burn pressurized cans; keep away from heat.',
    keywords: ['aerosol', 'spray', 'can', 'gas', 'insecticide', 'hazardous'],
  ),
];
