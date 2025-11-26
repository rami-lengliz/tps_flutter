class Absence {
  int? id;
  String codMat;
  int nce;
  DateTime dateA;
  double nha;

  Absence({
    this.id,
    required this.codMat,
    required this.nce,
    required this.dateA,
    required this.nha,
  });

  factory Absence.fromMap(Map<String, dynamic> map) {
    return Absence(
      id: map['id'],
      codMat: map['codMat'] ?? '',
      nce: map['nce'] ?? 0,
      dateA: DateTime.parse(map['dateA'] ?? DateTime.now().toIso8601String()),
      nha: (map['nha'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'codMat': codMat,
      'nce': nce,
      'dateA': dateA.toIso8601String(),
      'nha': nha,
    };
  }
}
