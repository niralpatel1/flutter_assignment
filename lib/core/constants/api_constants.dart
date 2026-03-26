class ApiConstants {
  // Exercise 1 - reqres.in
  static const String baseUrlReqres = 'https://reqres.in/api';
  static const String login = '$baseUrlReqres/login';
  static const String users = '$baseUrlReqres/users';

  static const String reqresApiKey =
      'reqres_b5ae207cb85a4a8b8675394e1d79081b';

  // Exercise 2 - Student
  static const String baseUrlStudent =
      'http://angulartest.ducem.in/api/Candidate';
  static const String subjectList = '$baseUrlStudent/GetSubjectList';
  static const String saveStudent = '$baseUrlStudent/SaveStudentDetails';
}