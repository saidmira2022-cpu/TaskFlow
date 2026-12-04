class Task {
  final int? id;
  final String titre;
  final String description;
  final String priorite;
  final String dateEcheance;
  final bool terminee;

  Task({
    this.id,
    required this.titre,
    required this.description,
    required this.priorite,
    required this.dateEcheance,
    this.terminee = false,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      titre: json['titre'] ?? '',
      description: json['description'] ?? '',
      priorite: json['priorite'] ?? 'Moyenne',
      dateEcheance: json['dateEcheance'] ?? '',
      terminee: json['terminee'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titre': titre,
      'description': description,
      'priorite': priorite,
      'dateEcheance': dateEcheance,
      'terminee': terminee,
    };
  }
}
