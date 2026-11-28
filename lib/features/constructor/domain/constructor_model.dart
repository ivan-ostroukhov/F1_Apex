class ConstructorModel {
  final String id;
  final String name;
  final String nationality;
  final int position;
  final int points;
  final int wins;

  const ConstructorModel({
    required this.id,
    required this.name,
    required this.nationality,
    required this.position,
    required this.points,
    required this.wins,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nationality': nationality,
        'position': position,
        'points': points,
        'wins': wins,
      };

  factory ConstructorModel.fromJson(Map<String, dynamic> json) {
    return ConstructorModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nationality: json['nationality'] as String? ?? '',
      position: (json['position'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
    );
  }
}