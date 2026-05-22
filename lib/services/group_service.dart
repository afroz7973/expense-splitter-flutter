import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api.dart';
import '../models/group.dart';

class GroupService {
  Future<Map<String, String>> _headers(String token) async {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<Group>> getGroups(String token) async {
    final response = await http.get(
      Uri.parse(ApiConstants.groups),
      headers: await _headers(token),
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Group.fromJson(e)).toList();
    }
    return [];
  }

  Future<Group?> createGroup(String token, String name) async {
    final response = await http.post(
      Uri.parse(ApiConstants.groups),
      headers: await _headers(token),
      body: jsonEncode({'name': name}),
    );
    if (response.statusCode == 201) {
      return Group.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<bool> addMember(String token, int groupId, String email) async {
    final response = await http.post(
      Uri.parse(ApiConstants.groupMembers(groupId)),
      headers: await _headers(token),
      body: jsonEncode({'email': email}),
    );
    return response.statusCode == 200;
  }

  Future<Map<String, dynamic>> getBalances(String token, int groupId) async {
    final response = await http.get(
      Uri.parse(ApiConstants.groupBalances(groupId)),
      headers: await _headers(token),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return {};
  }
}
