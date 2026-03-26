/// Represents a single subject entry in the save-student request body.
/// Maps to: { "SubjectId": "1" }
class SubjectItem {
  final String subjectId;

  SubjectItem({required this.subjectId});

  Map<String, dynamic> toJson() => {'SubjectId': subjectId};
}

/// Full student payload sent to SaveStudentDetails API.
///
/// API body:
/// {
///   "StudentName":      "Rahi",
///   "StudentAddress":   "Bharundi",
///   "DOB":              "2022-11-01 11:10:00",
///   "DateOfAddmition":  "2022-11-16 11:10:00",
///   "MobileNo":         "9409586802",
///   "DOBCertificate":   "<base64>",
///   "AttchmentExt":     "pdf",
///   "subject":          [{ "SubjectId": "1" }, ...]
/// }
class StudentModel {
  final String studentName;
  final String studentAddress;
  final String dob;             // formatted: yyyy-MM-dd HH:mm:ss
  final String dateOfAdmission; // formatted: yyyy-MM-dd HH:mm:ss
  final String mobileNo;
  final String dobCertificate;  // base64 string
  final String attachmentExt;   // e.g. "pdf", "jpg", "png"
  final List<SubjectItem> subjects;

  StudentModel({
    required this.studentName,
    required this.studentAddress,
    required this.dob,
    required this.dateOfAdmission,
    required this.mobileNo,
    required this.dobCertificate,
    required this.attachmentExt,
    required this.subjects,
  });

  Map<String, dynamic> toJson() => {
    'StudentName': studentName,
    'StudentAddress': studentAddress,
    'DOB': dob,
    'DateOfAddmition': dateOfAdmission, // note: API typo preserved
    'MobileNo': mobileNo,
    'DOBCertificate': dobCertificate,
    'AttchmentExt': attachmentExt,      // note: API typo preserved
    'subject': subjects.map((s) => s.toJson()).toList(),
  };
}