class OutfitLook {
  const OutfitLook({
    required this.attire,
    required this.jewellery,
    required this.footwear,
    required this.accessories,
  });

  final String attire;
  final String jewellery;
  final String footwear;
  final String accessories;

  Map<String, dynamic> toJson() => {
    'attire': attire,
    'jewellery': jewellery,
    'footwear': footwear,
    'accessories': accessories,
  };

  factory OutfitLook.fromJson(Map<String, dynamic> json) {
    final attire = json['attire'];
    final jewellery = json['jewellery'];
    final footwear = json['footwear'];
    final accessories = json['accessories'];
    if (attire is! String ||
        jewellery is! String ||
        footwear is! String ||
        accessories is! String) {
      throw const FormatException('Stored outfit look is invalid.');
    }
    return OutfitLook(
      attire: attire,
      jewellery: jewellery,
      footwear: footwear,
      accessories: accessories,
    );
  }
}
