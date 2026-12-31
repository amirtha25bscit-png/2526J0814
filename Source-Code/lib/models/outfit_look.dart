class OutfitLook {
  const OutfitLook({
    required this.attire,
    required this.jewellery,
    required this.footwear,
    required this.accessories,
    this.paletteId = 'ruby-gold',
  });

  final String attire;
  final String jewellery;
  final String footwear;
  final String accessories;
  final String paletteId;

  Map<String, dynamic> toJson() => {
    'attire': attire,
    'jewellery': jewellery,
    'footwear': footwear,
    'accessories': accessories,
    'paletteId': paletteId,
  };

  factory OutfitLook.fromJson(Map<String, dynamic> json) {
    final attire = json['attire'];
    final jewellery = json['jewellery'];
    final footwear = json['footwear'];
    final accessories = json['accessories'];
    final paletteId = json['paletteId'];
    if (attire is! String ||
        jewellery is! String ||
        footwear is! String ||
        accessories is! String ||
        (paletteId != null && paletteId is! String)) {
      throw const FormatException('Stored outfit look is invalid.');
    }
    return OutfitLook(
      attire: attire,
      jewellery: jewellery,
      footwear: footwear,
      accessories: accessories,
      paletteId: paletteId is String ? paletteId : 'ruby-gold',
    );
  }
}
