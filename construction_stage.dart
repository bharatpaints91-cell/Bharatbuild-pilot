class ConstructionStage {
  final String id;
  final String label;
  final int rank;

  const ConstructionStage({
    required this.id,
    required this.label,
    required this.rank,
  });

  factory ConstructionStage.fromJson(Map<String, dynamic> json) =>
      ConstructionStage(
        id: json['id'] as String,
        label: json['label'] as String,
        rank: json['rank'] as int,
      );

  // All 13 hardcoded stages for offline use
  static const List<ConstructionStage> all = [
    ConstructionStage(id: 'excavation',         label: 'Excavation',            rank: 10),
    ConstructionStage(id: 'foundation',          label: 'Foundation',            rank: 20),
    ConstructionStage(id: 'plinth',              label: 'Plinth Beam',           rank: 30),
    ConstructionStage(id: 'waterproofing_base',  label: 'Waterproofing',         rank: 40),
    ConstructionStage(id: 'brickwork',           label: 'Brickwork',             rank: 50),
    ConstructionStage(id: 'plumbing_concealed',  label: 'Plumbing Concealed',    rank: 60),
    ConstructionStage(id: 'electrical_concealed',label: 'Electrical Concealed',  rank: 70),
    ConstructionStage(id: 'plastering',          label: 'Plastering',            rank: 80),
    ConstructionStage(id: 'putty',               label: 'Putty & Primer',        rank: 90),
    ConstructionStage(id: 'painting',            label: 'Final Painting',        rank: 100),
    ConstructionStage(id: 'interior',            label: 'Interior & Woodwork',   rank: 110),
    ConstructionStage(id: 'solar',               label: 'Solar Installation',    rank: 120),
    ConstructionStage(id: 'finishing',           label: 'Final Finishing',       rank: 130),
  ];

  static String labelFor(String id) =>
      all.firstWhere((s) => s.id == id, orElse: () => ConstructionStage(id: id, label: id, rank: 0)).label;
}
