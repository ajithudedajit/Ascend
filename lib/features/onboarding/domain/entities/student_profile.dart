/// Allowed academic years. Values mirror the server-side schema.
enum Year {
  first('1', '1st Year'),
  second('2', '2nd Year'),
  third('3', '3rd Year'),
  fourth('4', '4th Year');

  const Year(this.value, this.label);
  final String value;
  final String label;
}

/// Allowed engineering branches. Values mirror the server-side schema.
enum Branch {
  cse('CSE', 'Computer Science'),
  ise('ISE', 'Information Science'),
  ece('ECE', 'Electronics & Communication'),
  mech('MECH', 'Mechanical'),
  civil('CIVIL', 'Civil'),
  eee('EEE', 'Electrical'),
  other('OTHER', 'Other');

  const Branch(this.value, this.label);
  final String value;
  final String label;
}

/// Data captured during onboarding. Pure domain, no framework imports.
class StudentProfile {
  final String displayName;
  final Year year;
  final Branch branch;

  const StudentProfile({
    required this.displayName,
    required this.year,
    required this.branch,
  });

  Map<String, Object?> toPayload() => {
        'displayName': displayName.trim(),
        'year': year.value,
        'branch': branch.value,
      };
}
