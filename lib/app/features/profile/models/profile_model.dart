class MyProfile {
  final String id;
  final String employeeCode;
  final String fullName;
  final String email;
  final String? avatarUrl;
  final String? designation;
  final String? phone;
  final String? address;
  final String? dateOfBirth; // ISO date string, e.g. '1997-12-10'
  final String? country;
  final String? state;
  final String? city;
  final List<Map<String, dynamic>> education;
  final List<String> techSkills;
  final double? experienceYears;

  MyProfile({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.email,
    this.avatarUrl,
    this.designation,
    this.phone,
    this.address,
    this.dateOfBirth,
    this.country,
    this.state,
    this.city,
    this.education = const [],
    this.techSkills = const [],
    this.experienceYears,
  });

  /// The design splits the single stored full name into First/Last fields
  /// for editing. We don't store these separately in the database — this
  /// splits on the first space and recombines on save (see toFullName).
  String get firstName =>
      fullName.contains(' ') ? fullName.split(' ').first : fullName;
  String get lastName =>
      fullName.contains(' ') ? fullName.split(' ').skip(1).join(' ') : '';

  static String toFullName(String first, String last) =>
      last.trim().isEmpty ? first.trim() : '${first.trim()} ${last.trim()}';

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  factory MyProfile.fromJson(Map<String, dynamic> json) => MyProfile(
    id: json['id'] as String,
    employeeCode: json['employee_code'] as String? ?? '—',
    fullName: json['full_name'] as String? ?? '—',
    email: json['email'] as String? ?? '',
    avatarUrl: json['avatar_url'] as String?,
    designation: json['designation'] as String?,
    phone: json['phone'] as String?,
    address: json['address'] as String?,
    dateOfBirth: json['date_of_birth'] as String?,
    country: json['country'] as String?,
    state: json['state'] as String?,
    city: json['city'] as String?,
    education: (json['education'] as List?)?.cast<Map<String, dynamic>>() ?? [],
    techSkills: (json['tech_skills'] as List?)?.cast<String>() ?? [],
    experienceYears: _parseDouble(json['experience_years']),
  );
}
