import 'package:flutter/foundation.dart';

import '../models/continuous_medication.dart';

class ConsultationMedicationsDraftController extends ChangeNotifier {
  ConsultationMedicationsDraftController({
    List<ContinuousMedicationDraft> initialDrafts =
        const <ContinuousMedicationDraft>[],
  }) {
    setDrafts(initialDrafts, notify: false);
  }

  List<ContinuousMedicationDraft> _drafts = const <ContinuousMedicationDraft>[];
  int _nextDraftIndex = 0;

  List<ContinuousMedicationDraft> get drafts => List.unmodifiable(_drafts);

  void setDrafts(List<ContinuousMedicationDraft> drafts, {bool notify = true}) {
    _drafts = List<ContinuousMedicationDraft>.unmodifiable(drafts);
    _nextDraftIndex = _inferNextDraftIndex(drafts);
    if (notify) {
      notifyListeners();
    }
  }

  void addDraft() {
    _drafts = List<ContinuousMedicationDraft>.unmodifiable([
      ..._drafts,
      ContinuousMedicationDraft(
        draftKey: 'draft-${_nextDraftIndex++}',
        name: '',
        active: true,
      ),
    ]);
    notifyListeners();
  }

  void addDraftWithValues({
    String? id,
    required String name,
    String? dosage,
    String? notes,
    required bool active,
  }) {
    _drafts = List<ContinuousMedicationDraft>.unmodifiable([
      ..._drafts,
      ContinuousMedicationDraft(
        draftKey: 'draft-${_nextDraftIndex++}',
        id: id,
        name: name,
        dosage: dosage,
        notes: notes,
        active: active,
      ),
    ]);
    notifyListeners();
  }

  void updateDraft(
    int index, {
    String? name,
    String? dosage,
    String? notes,
    bool? active,
  }) {
    if (index < 0 || index >= _drafts.length) {
      return;
    }
    final next = [..._drafts];
    next[index] = next[index].copyWith(
      name: name,
      dosage: dosage,
      notes: notes,
      active: active,
    );
    _drafts = List<ContinuousMedicationDraft>.unmodifiable(next);
    notifyListeners();
  }

  void removeDraft(int index) {
    if (index < 0 || index >= _drafts.length) {
      return;
    }
    _drafts = List<ContinuousMedicationDraft>.unmodifiable([
      for (var i = 0; i < _drafts.length; i++)
        if (i != index) _drafts[i],
    ]);
    notifyListeners();
  }

  void replaceDraft(int index, ContinuousMedicationDraft draft) {
    if (index < 0 || index >= _drafts.length) {
      return;
    }
    final next = [..._drafts];
    next[index] = draft;
    _drafts = List<ContinuousMedicationDraft>.unmodifiable(next);
    notifyListeners();
  }

  int _inferNextDraftIndex(List<ContinuousMedicationDraft> drafts) {
    var maxIndex = -1;
    for (final draft in drafts) {
      final value = draft.draftKey;
      if (!value.startsWith('draft-')) {
        continue;
      }
      final parsed = int.tryParse(value.substring('draft-'.length));
      if (parsed != null && parsed > maxIndex) {
        maxIndex = parsed;
      }
    }
    return maxIndex + 1;
  }
}
