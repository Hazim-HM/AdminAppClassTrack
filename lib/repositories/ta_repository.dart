import '../models/models.dart';
import '../services/ta_service.dart';
import 'base_repository.dart';

/// Repository layer for Teaching Assistant entity
class TARepository extends BaseRepository {
  final TAService _service = TAService();

  Future<List<TA>> getTAs() async {
    try {
      return await _service.getAllTAs();
    } catch (e) {
      throw handleError('Load TAs', e);
    }
  }

  Future<void> createTA(TA ta) async {
    try {
      validateNotEmpty(ta.fullName, 'TA name');
      validateNotEmpty(ta.email, 'TA email');
      validateLength(ta.tasnn, 'TA SSN', 14);
      
      await _service.createTA(ta);
    } catch (e) {
      throw handleError('Create TA', e);
    }
  }

  Future<void> updateTA(String snn, TA ta) async {
    try {
      validateNotEmpty(ta.fullName, 'TA name');
      await _service.updateTA(snn, ta);
    } catch (e) {
      throw handleError('Update TA', e);
    }
  }

  Future<void> deleteTA(String snn) async {
    try {
      await _service.deleteTA(snn);
    } catch (e) {
      throw handleError('Delete TA', e);
    }
  }

  Future<List<TA>> searchTAs(String query) async {
    try {
      if (query.trim().isEmpty) return await getTAs();
      return await _service.searchTAs(query);
    } catch (e) {
      throw handleError('Search TAs', e);
    }
  }

  Future<int> getTACount() async {
    try {
      return await _service.getTACount();
    } catch (e) {
      throw handleError('Get TA count', e);
    }
  }
}
