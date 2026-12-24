class GhWorkflow {
  final int id; final String name; final String path; final String state;
  const GhWorkflow({required this.id, required this.name, required this.path, required this.state});
  factory GhWorkflow.fromJson(Map<String, dynamic> j) => GhWorkflow(
    id: (j['id'] as num?)?.toInt() ?? 0, name: j['name'] as String? ?? '',
    path: j['path'] as String? ?? '', state: j['state'] as String? ?? '',
  );
}

class GhWorkflowRun {
  final int id; final String name; final String status; final String? conclusion;
  final String htmlUrl; final String? headBranch; final int runNumber;
  final DateTime? createdAt; final DateTime? updatedAt; final String? event;
  const GhWorkflowRun({required this.id, required this.name, required this.status,
    this.conclusion, required this.htmlUrl, this.headBranch, this.runNumber = 0,
    this.createdAt, this.updatedAt, this.event});
  bool get isRunning => status == 'in_progress' || status == 'queued' || status == 'waiting';
  bool get isSuccess => conclusion == 'success';
  bool get isFailure => conclusion == 'failure' || conclusion == 'timed_out' || conclusion == 'cancelled';
  factory GhWorkflowRun.fromJson(Map<String, dynamic> j) => GhWorkflowRun(
    id: (j['id'] as num?)?.toInt() ?? 0, name: j['name'] as String? ?? j['display_title'] as String? ?? '',
    status: j['status'] as String? ?? '', conclusion: j['conclusion'] as String?,
    htmlUrl: j['html_url'] as String? ?? '', headBranch: j['head_branch'] as String?,
    runNumber: (j['run_number'] as num?)?.toInt() ?? 0,
    createdAt: DateTime.tryParse(j['created_at']?.toString() ?? ''),
    updatedAt: DateTime.tryParse(j['updated_at']?.toString() ?? ''),
    event: j['event'] as String?,
  );
}

class GhWorkflowStep {
  final String name; final String status; final String? conclusion; final int number;
  const GhWorkflowStep({required this.name, required this.status, this.conclusion, this.number = 0});
  bool get isRunning => status == 'in_progress';
  bool get isSuccess => conclusion == 'success';
  factory GhWorkflowStep.fromJson(Map<String, dynamic> j) => GhWorkflowStep(
    name: j['name'] as String? ?? '', status: j['status'] as String? ?? '',
    conclusion: j['conclusion'] as String?, number: (j['number'] as num?)?.toInt() ?? 0,
  );
}

class GhWorkflowJob {
  final int id; final String name; final String status; final String? conclusion;
  final List<GhWorkflowStep> steps; final DateTime? startedAt; final DateTime? completedAt;
  const GhWorkflowJob({required this.id, required this.name, required this.status,
    this.conclusion, this.steps = const [], this.startedAt, this.completedAt});
  bool get isRunning => status == 'in_progress' || status == 'queued';
  factory GhWorkflowJob.fromJson(Map<String, dynamic> j) {
    final steps = (j['steps'] as List? ?? []).map((e) => GhWorkflowStep.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    return GhWorkflowJob(
      id: (j['id'] as num?)?.toInt() ?? 0, name: j['name'] as String? ?? '',
      status: j['status'] as String? ?? '', conclusion: j['conclusion'] as String?,
      steps: steps, startedAt: DateTime.tryParse(j['started_at']?.toString() ?? ''),
      completedAt: DateTime.tryParse(j['completed_at']?.toString() ?? ''),
    );
  }
}

class GhArtifact {
  final int id; final String name; final int sizeInBytes; final bool expired;
  final DateTime? createdAt; final DateTime? expiresAt;
  const GhArtifact({required this.id, required this.name, this.sizeInBytes = 0,
    this.expired = false, this.createdAt, this.expiresAt});
  factory GhArtifact.fromJson(Map<String, dynamic> j) => GhArtifact(
    id: (j['id'] as num?)?.toInt() ?? 0, name: j['name'] as String? ?? '',
    sizeInBytes: (j['size_in_bytes'] as num?)?.toInt() ?? 0,
    expired: j['expired'] as bool? ?? false,
    createdAt: DateTime.tryParse(j['created_at']?.toString() ?? ''),
    expiresAt: DateTime.tryParse(j['expires_at']?.toString() ?? ''),
  );
}
