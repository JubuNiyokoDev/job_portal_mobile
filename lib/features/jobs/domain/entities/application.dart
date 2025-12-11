import 'package:equatable/equatable.dart';

class JobApplicationEntity extends Equatable {
  final String id;
  final String jobId;
  final String jobTitle;
  final String applicantName;
  final String? statusId;
  final DateTime appliedAt;
  final String? coverLetter;
  final String? notes;

  const JobApplicationEntity({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.applicantName,
    this.statusId,
    required this.appliedAt,
    this.coverLetter,
    this.notes,
  });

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
  ];
}
