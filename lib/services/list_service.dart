import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/call_list.dart';
import '../models/list_details.dart';

/// Fetches calling lists and call details from the Calley API.
class ListService {
  ListService(this._client);

  final ApiClient _client;

  /// Fetches calling lists for [userId]. Handles both single-object and list responses.
  Future<List<CallList>> getLists(String userId) async {
    final response = await _client.get(
      ApiConstants.lists,
      queryParameters: {'userId': userId},
    );

    final data = response.data;
    if (data == null || data == '') return const [];

    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(CallList.fromJson)
          .toList();
    }

    if (data is Map<String, dynamic>) {
      if (data.containsKey('_id')) {
        return [CallList.fromJson(data)];
      }
      if (data['lists'] is List) {
        return (data['lists'] as List)
            .whereType<Map<String, dynamic>>()
            .map(CallList.fromJson)
            .toList();
      }
      return const [];
    }

    throw const ApiException('Unexpected response format while loading lists.');
  }

  Future<ListDetails> getListDetails(String listId) async {
    final response = await _client.get(ApiConstants.listDetails(listId));
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return ListDetails.fromJson(data);
    }
    throw const ApiException('Unexpected response format for list details.');
  }
}
