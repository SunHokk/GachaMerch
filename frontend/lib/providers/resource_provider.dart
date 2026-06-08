// lib/providers/resource_provider.dart

import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class ResourceProvider extends ChangeNotifier {
  List<ResourceModel> _resources = [];
  ResourceModel? _detail;
  bool _isLoading = false;
  String? _error;

  List<ResourceModel> get resources => _resources;
  ResourceModel? get detail => _detail;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchResources({String? type, String? search}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.getResources(type: type, search: search);
      _resources = (res['data'] as List)
          .map((e) => ResourceModel.fromJson(e))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load resources.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDetail(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiService.getResourceDetail(id);
      _detail = ResourceModel.fromJson(res['data']);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createResource(Map<String, dynamic> data) async {
    try {
      await ApiService.createResource(data);
      await fetchResources();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateResource(int id, Map<String, dynamic> data) async {
    try {
      await ApiService.updateResource(id, data);
      await fetchResources();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteResource(int id) async {
    try {
      await ApiService.deleteResource(id);
      _resources.removeWhere((r) => r.id == id);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }
}
