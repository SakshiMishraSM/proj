// lib/services/company_tree_state.dart
import 'dart:convert';
import 'package:nyota_user/presentation/create_family_tree/Colleague/colleague_tree/colleague_member.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CompanyTreeState {
  Map<String, CompanyMember> members = {};

  Future<void> saveMember(CompanyMember member) async {
    final prefs = await SharedPreferences.getInstance();
    members[member.id] = member;
    await prefs.setString('member_${member.id}', jsonEncode(member.toJson()));
  }

  Future<void> loadMembers() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((key) => key.startsWith('member_'));

    for (var key in keys) {
      final memberJson = prefs.getString(key);
      if (memberJson != null) {
        final memberMap = jsonDecode(memberJson);
        final member = CompanyMember.fromJson(memberMap);
        members[member.id] = member;
      }
    }
  }
}
