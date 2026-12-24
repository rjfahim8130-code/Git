import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'github_api.dart';
import 'models_actions.dart';

extension GitHubApiExt3 on GitHubApi {
  Future<List<GhWorkflow>> listWorkflows(String o, String r) async {
    final res = await dioExt.get('/repos/$o/$r/actions/workflows');
    final list = (res.data as Map)['workflows'] as List? ?? [];
    return list.map((e) => GhWorkflow.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> dispatchWorkflow({required String o, required String r,
      required Object workflowId, required String ref, Map<String, dynamic>? inputs}) async {
    await dioExt.post('/repos/$o/$r/actions/workflows/$workflowId/dispatches', data: {
      'ref': ref, if (inputs != null && inputs.isNotEmpty) 'inputs': inputs,
    });
  }

  Future<List<GhWorkflowRun>> listWorkflowRuns(String o, String r, {int page = 1, int perPage = 20}) async {
    final res = await dioExt.get('/repos/$o/$r/actions/runs',
        queryParameters: {'page': page, 'per_page': perPage});
    final list = (res.data as Map)['workflow_runs'] as List? ?? [];
    return list.map((e) => GhWorkflowRun.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<GhWorkflowRun> getWorkflowRun(String o, String r, int runId) async {
    final res = await dioExt.get('/repos/$o/$r/actions/runs/$runId');
    return GhWorkflowRun.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  Future<List<GhWorkflowJob>> listRunJobs(String o, String r, int runId) async {
    final res = await dioExt.get('/repos/$o/$r/actions/runs/$runId/jobs');
    final list = (res.data as Map)['jobs'] as List? ?? [];
    return list.map((e) => GhWorkflowJob.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> cancelRun(String o, String r, int runId) async {
    await dioExt.post('/repos/$o/$r/actions/runs/$runId/cancel');
  }

  Future<void> rerunRun(String o, String r, int runId) async {
    await dioExt.post('/repos/$o/$r/actions/runs/$runId/rerun');
  }

  Future<void> rerunFailedJobs(String o, String r, int runId) async {
    await dioExt.post('/repos/$o/$r/actions/runs/$runId/rerun-failed-jobs');
  }

  Future<Uint8List> downloadRunLogs(String o, String r, int runId) async {
    final res = await dioExt.get<List<int>>(
      '/repos/$o/$r/actions/runs/$runId/logs',
      options: Options(responseType: ResponseType.bytes, followRedirects: true, maxRedirects: 5),
    );
    return Uint8List.fromList(res.data ?? const []);
  }

  Future<List<GhArtifact>> listRunArtifacts(String o, String r, int runId) async {
    final res = await dioExt.get('/repos/$o/$r/actions/runs/$runId/artifacts');
    final list = (res.data as Map)['artifacts'] as List? ?? [];
    return list.map((e) => GhArtifact.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Uint8List> downloadArtifactZip(String o, String r, int artifactId) async {
    final res = await dioExt.get<List<int>>(
      '/repos/$o/$r/actions/artifacts/$artifactId/zip',
      options: Options(responseType: ResponseType.bytes, followRedirects: true, maxRedirects: 5),
    );
    return Uint8List.fromList(res.data ?? const []);
  }
}
