class SubjectModel {
  final String subjectId;
  final String subjectName;

  SubjectModel({required this.subjectId, required this.subjectName});

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    final id = json['Sub_Id'] ?? json['SubjectId'] ?? '';
    final name = json['Sub_Name'] ?? json['SubjectName'] ?? json['Name'] ?? '';
    return SubjectModel(subjectId: id.toString(), subjectName: name.toString());
  }

  Map<String, dynamic> toJson() => {
    'SubjectId': subjectId,
    'SubjectName': subjectName,
  };
}
