class CategoryModel {
  CategoryModel({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
    this.isDefault = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String name;
  final int color;
  final String icon;
  final bool isDefault;
  final DateTime createdAt;

  CategoryModel copyWith({
    String? id,
    String? name,
    int? color,
    String? icon,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color,
        'icon': icon,
        'isDefault': isDefault,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String,
        name: json['name'] as String,
        color: json['color'] as int,
        icon: json['icon'] as String,
        isDefault: json['isDefault'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
