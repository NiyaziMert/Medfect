class Drug {
  final String brandName;
  final String genericName;
  final String rxcui;
  final String atc;
  final List<String> sideEffects;
  final String drugClass;
  final int minAge; // Minimum age for use (0 = no restriction)

  Drug({
    required this.brandName,
    required this.genericName,
    required this.rxcui,
    required this.atc,
    required this.sideEffects,
    required this.drugClass,
    this.minAge = 0,
  });

  factory Drug.fromJson(Map<String, dynamic> json) {
    return Drug(
      brandName: json['brand_name'] ?? '',
      genericName: json['generic_name'] ?? '',
      rxcui: json['rxcui'] ?? '',
      atc: json['atc'] ?? '',
      sideEffects: (json['side_effects'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      drugClass: json['drug_class'] ?? '',
      minAge: json['min_age'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'brand_name': brandName,
        'generic_name': genericName,
        'rxcui': rxcui,
        'atc': atc,
        'side_effects': sideEffects,
        'drug_class': drugClass,
        'min_age': minAge,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Drug &&
          runtimeType == other.runtimeType &&
          rxcui == other.rxcui &&
          brandName == other.brandName;

  @override
  int get hashCode => rxcui.hashCode ^ brandName.hashCode;

  @override
  String toString() => '$brandName ($genericName)';
}
