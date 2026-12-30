class WasteItemInfo {
  const WasteItemInfo({
    required this.name,
    required this.category,
    required this.mainCategory,
    required this.binName,
    required this.disposalTag,
    required this.tip,
    required this.keywords,
  });

  final String name;
  final String category;
  final String mainCategory;
  final String binName;
  final String disposalTag;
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
        tip.toLowerCase().contains(q) ||
        keywords.any((k) => k.toLowerCase().contains(q));
  }
}

const List<WasteItemInfo> kWasteItemsCatalog = [
  WasteItemInfo(
    name: 'Food Scraps & Leftovers',
    category: 'Organic',
    mainCategory: 'Wet Waste',
    binName: 'Green Bin',
    disposalTag: 'Wet Waste',
    tip: 'Put cooked and raw food waste in the green bin for composting.',
    keywords: ['food', 'leftovers', 'kitchen', 'meal', 'rice', 'scraps', 'wet'],
  ),
  WasteItemInfo(
    name: 'Fruit & Vegetable Peels',
    category: 'Organic',
    mainCategory: 'Wet Waste',
    binName: 'Green Bin',
    disposalTag: 'Wet Waste',
    tip: 'Great for home compost — remove any plastic produce stickers first.',
    keywords: ['food', 'fruit', 'vegetable', 'peel', 'banana', 'compost', 'wet'],
  ),
  WasteItemInfo(
    name: 'Coffee Grounds & Tea Leaves',
    category: 'Organic',
    mainCategory: 'Wet Waste',
    binName: 'Green Bin',
    disposalTag: 'Wet Waste',
    tip: 'Remove staples or synthetic tea bags before composting.',
    keywords: ['food', 'coffee', 'tea', 'grounds', 'organic', 'leaves', 'wet'],
  ),
  WasteItemInfo(
    name: 'Paper & Notebooks',
    category: 'Paper',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Dry Waste',
    tip: 'Keep paper clean and dry. Remove metal spirals or plastic covers first.',
    keywords: ['paper', 'notebook', 'office', 'pages', 'sheets', 'dry'],
  ),
  WasteItemInfo(
    name: 'Newspaper & Magazines',
    category: 'Paper',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Dry Waste',
    tip: 'Bundle dry newspapers together and avoid mixing with wet food waste.',
    keywords: ['paper', 'newspaper', 'magazine', 'pamphlet', 'print', 'dry'],
  ),
  WasteItemInfo(
    name: 'Cardboard Boxes',
    category: 'Paper',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Dry Waste',
    tip: 'Flatten boxes to save space. Avoid recycling grease-soaked pizza boxes.',
    keywords: ['paper', 'cardboard', 'carton', 'box', 'packaging', 'dry'],
  ),
  WasteItemInfo(
    name: 'Plastic Bottles',
    category: 'Plastic',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Dry Waste',
    tip: 'Empty, rinse, and crush bottles before dropping them into the blue bin.',
    keywords: ['plastic', 'bottle', 'pet', 'water', 'drink', 'soda', 'dry'],
  ),
  WasteItemInfo(
    name: 'Plastic Food Containers',
    category: 'Plastic',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Dry Waste',
    tip: 'Wash out leftover oil or sauce so the plastic can be recycled.',
    keywords: ['plastic', 'container', 'tub', 'box', 'takeaway', 'jar', 'dry'],
  ),
  WasteItemInfo(
    name: 'Aluminum Cans & Metal Tins',
    category: 'Plastic',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Dry Waste',
    tip: 'Rinse cans thoroughly before recycling them with dry containers.',
    keywords: ['can', 'tin', 'aluminum', 'metal', 'drink', 'recycle', 'dry'],
  ),
  WasteItemInfo(
    name: 'Used Tissues & Snack Wrappers',
    category: 'General',
    mainCategory: 'Dry Waste',
    binName: 'Blue Bin',
    disposalTag: 'Dry Waste',
    tip: 'Keep dry non-recyclable wrappers separated from wet compostable waste.',
    keywords: ['tissue', 'napkin', 'wrapper', 'chips', 'packet', 'dry'],
  ),
  WasteItemInfo(
    name: 'AA / AAA Batteries',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    tip: 'Never throw batteries in regular trash. Tape terminals and use hazardous drop-off.',
    keywords: ['batteries', 'battery', 'aa', 'aaa', 'cell', 'alkaline', 'hazardous'],
  ),
  WasteItemInfo(
    name: 'Phone Batteries & Chargers',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    tip: 'Lithium batteries can catch fire if crushed. Use the red hazardous bin.',
    keywords: ['batteries', 'battery', 'phone', 'lithium', 'charger', 'wire', 'hazardous'],
  ),
  WasteItemInfo(
    name: 'LED Bulbs & Small Electronics',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    tip: 'Handle bulbs carefully so they do not break; dispose as hazardous e-waste.',
    keywords: ['bulb', 'led', 'lamp', 'electronics', 'earphones', 'gadget', 'hazardous'],
  ),
  WasteItemInfo(
    name: 'Expired Medicines & Chemicals',
    category: 'E-Waste',
    mainCategory: 'Hazardous Waste',
    binName: 'Red Bin',
    disposalTag: 'Hazardous',
    tip: 'Keep medicines, paint, and cleaners sealed and away from regular bins.',
    keywords: ['medicine', 'chemical', 'paint', 'cleaner', 'spray', 'hazardous'],
  ),
];
