import 'package:equatable/equatable.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';

abstract class JobsState extends Equatable {
  const JobsState();

  @override
  List<Object?> get props => [];
}

class JobsInitial extends JobsState {}

class JobsLoading extends JobsState {}

class JobsLoaded extends JobsState {
  final List<Job> jobs;

  const JobsLoaded(this.jobs);

  @override
  List<Object?> get props => [jobs];
}

class JobLoaded extends JobsState {
  final Job job;

  const JobLoaded(this.job);

  @override
  List<Object?> get props => [job];
}

class ApplicationsLoaded extends JobsState {
  final List<JobApplication> applications;

  const ApplicationsLoaded(this.applications);

  @override
  List<Object?> get props => [applications];
}

class ApplicationLoaded extends JobsState {
  final JobApplication application;

  const ApplicationLoaded(this.application);

  @override
  List<Object?> get props => [application];
}

class LocationsLoaded extends JobsState {
  final List<String> locations;

  const LocationsLoaded(this.locations);

  @override
  List<Object?> get props => [locations];
}

class JobsError extends JobsState {
  final String message;

  const JobsError(this.message);

  @override
  List<Object?> get props => [message];
}
