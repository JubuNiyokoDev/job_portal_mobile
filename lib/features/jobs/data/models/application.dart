import 'package:equatable/equatable.dart';

class JobApplication extends Equatable {
  final String id;
  final String jobId;
  final String jobTitle;
  final String applicantName;
  final String? statusId;
  final DateTime appliedAt;
  final String? coverLetter;
  final String? notes;
  final String? status;

  const JobApplication({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.applicantName,
    this.statusId,
    required this.appliedAt,
    this.coverLetter,
    this.notes,
    this.status,
  });

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
      id: json['id'].toString(),
      jobId: json['jobId'].toString(),
      jobTitle: json['jobTitle'] as String,
      applicantName: json['applicantName'] as String,
      statusId: json['statusId']?.toString(),
      appliedAt: DateTime.parse(json['appliedAt'] as String),
      coverLetter: json['coverLetter'] as String?,
      notes: json['notes'] as String?,
      status: json['status']?['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobId': jobId,
      'jobTitle': jobTitle,
      'applicantName': applicantName,
      'statusId': statusId,
      'appliedAt': appliedAt.toIso8601String(),
      'coverLetter': coverLetter,
      'notes': notes,
      'status': status,
    };
  }

  @override
  List<Object?> get props => [
    id,
    jobId,
    jobTitle,
    applicantName,
    statusId,
    appliedAt,
    coverLetter,
    notes,
    status,
  ];
}
