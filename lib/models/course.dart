class Course {
  final int id;
  String name;
  String code;
  String instructor;
  String description;
  int colorIndex;

  Course({
    required this.id,
    required this.name,
    required this.code,
    required this.instructor,
    required this.description,
    this.colorIndex = 0,
  });
}
