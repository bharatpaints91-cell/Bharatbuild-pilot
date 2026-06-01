import 'package:flutter_test/flutter_test.dart';
import 'package:bharatbuild/shared/models/lead.dart';
import 'package:bharatbuild/shared/models/site_update.dart';
import 'package:bharatbuild/shared/models/construction_stage.dart';

void main() {
  group('Lead model', () {
    test('fromJson parses all fields', () {
      final json = {
        'id': 'abc-123',
        'name': 'Sharma Villa',
        'address': 'Sector 22, Chandigarh',
        'current_stage_id': 'brickwork',
        'client_name': 'Ravi Sharma',
        'client_phone': '+919876543210',
        'business_id': 'biz-001',
        'is_active': true,
        'created_at': '2024-01-15T10:00:00Z',
      };
      final lead = Lead.fromJson(json);
      expect(lead.id, 'abc-123');
      expect(lead.name, 'Sharma Villa');
      expect(lead.currentStage, 'brickwork');
      expect(lead.clientName, 'Ravi Sharma');
    });

    test('fromJson defaults stage to excavation', () {
      final json = {
        'id': 'x',
        'name': 'Test',
        'created_at': '2024-01-01T00:00:00Z',
      };
      final lead = Lead.fromJson(json);
      expect(lead.currentStage, 'excavation');
    });
  });

  group('SiteUpdate model', () {
    test('fromJson and toJson round-trip', () {
      final json = {
        'id': 'upd-001',
        'lead_id': 'abc-123',
        'created_by': 'user-001',
        'update_type': 'image',
        'content_text': null,
        'media_url': 'https://example.com/img.jpg',
        'is_visible_to_client': true,
        'created_at': '2024-01-15T12:00:00Z',
      };
      final update = SiteUpdate.fromJson(json);
      expect(update.updateType, 'image');
      expect(update.mediaUrl, 'https://example.com/img.jpg');
      final exported = update.toJson();
      expect(exported['media_url'], 'https://example.com/img.jpg');
    });
  });

  group('ConstructionStage', () {
    test('has 13 stages', () {
      expect(ConstructionStage.all.length, 13);
    });

    test('labelFor returns correct label', () {
      expect(ConstructionStage.labelFor('brickwork'), 'Brickwork');
      expect(ConstructionStage.labelFor('putty'), 'Putty & Primer');
    });
  });
}
