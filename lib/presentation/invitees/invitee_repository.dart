import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'invitee_model.dart';

class InviteeRepository {
  final NetworkApiServices _apiService = NetworkApiServices();

  Future<List<Invitee>> fetchInvitees() async {
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    final url = '${AppUrl.baseUrl}/masters/invitees/';
    final data = await _apiService.getApi(url, token: token);
    return (data['results'] as List).map((e) => Invitee.fromJson(e)).toList();
  }

  Future<Invitee> createInvitee(Invitee invitee) async {
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    final url = '${AppUrl.baseUrl}/masters/invitees/';
    final data = await _apiService.postApi(invitee.toJson(), url, token);
    return Invitee.fromJson(data);
  }

  Future<Invitee> updateInvitee(Invitee invitee) async {
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    final url = '${AppUrl.baseUrl}/masters/invitees/${invitee.id}/';
    final data = await _apiService.patchApi(invitee.toJson(), url, token);
    return Invitee.fromJson(data);
  }

  Future<void> deleteInvitee(int id) async {
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    final url = '${AppUrl.baseUrl}/masters/invitees/$id/';
    await _apiService.deleteApi(url, token);
  }

  Future<List<Invitee>> searchInvitees(String query) async {
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    final url = '${AppUrl.baseUrl}/masters/invitees/?search=$query';
    final data = await _apiService.getApi(url, token: token);
    return (data['results'] as List).map((e) => Invitee.fromJson(e)).toList();
  }
}