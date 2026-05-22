class Group {
  final int id;
  final String name;
  final int createdBy;
  final List<int> members;
  final String createdAt;

  Group({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.members,
    required this.createdAt,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'],
      name: json['name'],
      createdBy: json['created_by'],
      members: List<int>.from(json['members']),
      createdAt: json['created_at'],
    );
  }
}
