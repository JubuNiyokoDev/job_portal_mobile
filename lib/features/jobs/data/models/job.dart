import 'package:equatable/equatable.dart';

class Job extends Equatable {
  final String id;
  final String title;
  final String description;
  final String company;
  final String location;
  final double? minSalary;
  final double? maxSalary;
  final String? statusId;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String publisherName;
  final String publisherId;
  final bool isExpired;
  final bool? hasApplied;
  final int? totalApplications;

  const Job({
    required this.id,
    required this.title,
    required this.description,
    required this.company,
    required this.location,
    this.minSalary,
    this.maxSalary,
    this.statusId,
    required this.createdAt,
    required this.expiresAt,
    required this.publisherName,
    required this.publisherId,
    required this.isExpired,
    this.hasApplied,
    this.totalApplications,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    print('Parsing job: $json');
    return Job(
      id: json['id'].toString(),
      title: json['title'] as String? ?? 'Unknown title',
      description: json['description'] as String? ?? 'Unknown description',
      company: json['company'] as String? ?? 'Unknown company',
      location: json['location'] as String? ?? 'Unknown location',
      minSalary: (json['minSalary'] as num?)?.toDouble(),
      maxSalary: (json['maxSalary'] as num?)?.toDouble(),
      statusId: json['statusId']?.toString(),
      createdAt: DateTime.parse(
        json['createdAt'] as String? ?? '1970-01-01T00:00:00Z',
      ),
      expiresAt: DateTime.parse(
        json['expiresAt'] as String? ?? '1970-01-01T00:00:00Z',
      ),
      publisherName: json['publisherName'] as String? ?? 'Unknown',
      publisherId: json['publisherId'].toString(), // Added
      isExpired: json['expired'] as bool? ?? false,
      hasApplied: json['hasApplied'] as bool?,
      totalApplications: json['totalApplications'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'company': company,
      'location': location,
      'minSalary': minSalary,
      'maxSalary': maxSalary,
      'statusId': statusId,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'publisherName': publisherName,
      'publisherId': publisherId,
      'expired': isExpired,
      'hasApplied': hasApplied,
      'totalApplications': totalApplications,
    };
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    company,
    location,
    minSalary,
    maxSalary,
    statusId,
    createdAt,
    expiresAt,
    publisherName,
    publisherId,
    isExpired,
    hasApplied,
    totalApplications,
  ];
}
