class WasteItemInfo {
  const WasteItemInfo({
    required this.name,
    required this.category,
    required this.binName,
    required this.disposalTag,
    required this.tip,
    required this.keywords,
  });

  final String name;
  final String category;
  final String binName;
  final String disposalTag;
  final String tip;
  final List<String> keywords;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        binName.toLowerCase().contains(q) ||
        disposalTag.toLowerCase().contains(q) ||
        tip.toLowerCase().contains(q) ||
        keywords.any((k) => k.toLowerCase().contains(q));
  }
}

const List<WasteItemInfo> kWasteItemsCatalog = [
  WasteItemInfo(
    name: 'Paper & Notebooks',
    category: 'Paper',
    binName: 'Yellow Bin',
    disposalTag: 'Recyclable',
    tip: 'Keep paper clean and dry. Remove metal spirals or plastic covers first.',
    keywords: ['paper', 'notebook', 'office', 'pages', 'sheets', 'envelope'],
  ),
  WasteItemInfo(
    name: 'Newspaper & Magazines',
    category: 'Paper',
    binName: 'Yellow Bin',
    disposalTag: 'Recyclable',
    tip: 'Bundle dry newspapers together and avoid mixing with wet food waste.',
    keywords: ['paper', 'newspaper', 'magazine', 'pamphlet', 'print'],
  ),
  WasteItemInfo(
    name: 'Cardboard Boxes',
    category: 'Paper',
    binName: 'Yellow Bin',
    disposalTag: 'Recyclable',
    tip: 'Flatten boxes to save space. Avoid recycling grease-soaked pizza boxes.',
    keywords: ['paper', 'cardboard', 'carton', 'box', 'packaging'],
  ),
  WasteItemInfo(
    name: 'Plastic Bottles',
    category: 'Plastic',
    binName: 'Blue Recycle Bin',
    disposalTag: 'Recyclable',
    tip: 'Empty, rinse, and crush bottles before dropping them into the bin.',
    keywords: ['plastic', 'bottle', 'pet', 'water', 'drink', 'soda'],
  ),
  WasteItemInfo(
    name: 'Plastic Food Containers',
    category: 'Plastic',
    binName: 'Blue Recycle Bin',
    disposalTag: 'Recyclable',
    tip: 'Wash out leftover oil or sauce so the plastic can be recycled.',
    keywords: ['plastic', 'container', 'tub', 'box', 'takeaway', 'jar'],
  ),
  WasteItemInfo(
    name: 'Food Scraps & Leftovers',
    category: 'Organic',
    binName: 'Green Bin',
    disposalTag: 'Compostable',
    tip: 'Put cooked and raw food waste in the green bin for composting.',
    keywords: ['food', 'leftovers', 'kitchen', 'meal', 'rice', 'scraps', 'wet'],
  ),
  WasteItemInfo(
    name: 'Fruit & Vegetable Peels',
    category: 'Organic',
    binName: 'Green Bin',
    disposalTag: 'Compostable',
    tip: 'Great for home compost — remove any plastic produce stickers first.',
    keywords: ['food', 'fruit', 'vegetable', 'peel', 'banana', 'compost', 'organic'],
  ),
  WasteItemInfo(
    name: 'Coffee Grounds & Tea Leaves',
    category: 'Organic',
    binName: 'Green Bin',
    disposalTag: 'Compostable',
    tip: 'Remove staples or synthetic tea bags before composting.',
    keywords: ['food', 'coffee', 'tea', 'grounds', 'organic', 'leaves'],
  ),
  WasteItemInfo(
    name: 'AA / AAA Batteries',
    category: 'E-Waste',
    binName: 'Red Safe Bin',
    disposalTag: 'Hazardous',
    tip: 'Never throw batteries in regular trash. Tape terminals and use e-waste drop-off.',
    keywords: ['batteries', 'battery', 'aa', 'aaa', 'cell', 'alkaline', 'power'],
  ),
  WasteItemInfo(
    name: 'Phone Batteries & Chargers',
    category: 'E-Waste',
    binName: 'Red Safe Bin',
    disposalTag: 'Hazardous',
    tip: 'Lithium batteries can catch fire if crushed. Take them to an e-waste bin.',
    keywords: ['batteries', 'battery', 'phone', 'lithium', 'charger', 'cable', 'wire'],
  ),
  WasteItemInfo(
    name: 'LED Bulbs & Small Electronics',
    category: 'E-Waste',
    binName: 'Red Safe Bin',
    disposalTag: 'Hazardous',
    tip: 'Handle bulbs carefully so they do not break; recycle as e-waste.',
    keywords: ['bulb', 'led', 'lamp', 'electronics', 'earphones', 'gadget', 'e-waste'],
  ),
  WasteItemInfo(
    name: 'Aluminum Cans & Metal Tins',
    category: 'Plastic',
    binName: 'Blue Recycle Bin',
    disposalTag: 'Recyclable',
    tip: 'Rinse cans thoroughly before recycling them with dry containers.',
    keywords: ['can', 'tin', 'aluminum', 'metal', 'drink', 'recycle'],
  ),
  WasteItemInfo(
    name: 'Used Tissues & Snack Wrappers',
    category: 'General',
    binName: 'Dry Waste Bin',
    disposalTag: 'General Waste',
    tip: 'Foil-lined chip wrappers and soiled tissues cannot be recycled.',
    keywords: ['tissue', 'napkin', 'wrapper', 'chips', 'packet', 'dry', 'general'],
  ),
];
